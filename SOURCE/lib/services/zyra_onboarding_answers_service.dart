// Chapter 3/4 onboarding answer persistence — DR-ZYRA-082 (PROPOSED,
// awaiting Founder ratification). Syncs ValuesPreferencesFlow's local
// widget state (_ch3Answers/_ch4Preferences/_ch4HardRequirement) to
// the onboarding_answers table so answers survive beyond the widget's
// lifetime — previously they were held only in memory and lost the
// moment the flow was disposed.
//
// Checkpoints return confirmed own-row persistence. Onboarding callers await
// them and retain entered answers for retry when a save fails; they never
// present unsaved answers as durable progress.

// VERIFIED AGAINST THE LIVE DATABASE 2026-08-04, because the table had
// zero rows and it was not obvious whether that meant "broken" or "nobody
// has got there yet". Everything on the write path checks out:
//
//   PRIMARY KEY (user_id)      the upsert below has a real conflict target,
//                              so a second sync updates rather than
//                              duplicating or failing.
//   RLS insert/select/update   all three `user_id = auth.uid()`. An upsert
//                              needs BOTH insert and update policies to
//                              exist; both do.
//   FK -> profiles(id)         satisfied by Chapter 1, which runs first.
//   Payload shape              a test row carrying all three JSONB
//                              structures — including the nested
//                              question -> option -> traffic-light map —
//                              round-tripped exactly. Test row deleted;
//                              table confirmed back to zero rows.
//   Call site                  values_preferences_flow `_next()` fires this
//                              at every category summary.
//
// So the table is empty because no one has walked Chapter 3 while signed
// in to a real Supabase session — not because this is broken. Recorded so
// the next person does not re-investigate from scratch.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../main.dart';
import '../models/journey_bio.dart';
import '../models/onboarding_question.dart';
import '../state/app_state.dart';
import 'zyra_auth.dart';
import 'zyra_account_state.dart';
import 'zyra_internal_preview_client.dart';

typedef ZyraPreferenceOption = ({String questionId, String optionValue});
typedef ZyraVisiblePreferenceChecks = ({
  Set<ZyraPreferenceOption> legacyAmber,
  Set<ZyraPreferenceOption> missing,
});

class ZyraOnboardingAnswersSnapshot {
  final Map<String, dynamic> ch3Answers;
  final Map<String, Map<String, TrafficLight>> ch4Preferences;
  final Map<String, Set<String>> ch4HardRequirements;
  final Set<ZyraPreferenceOption> canonicalAmberOptions;
  final JourneyBio journeyBio;

  /// Detached preview checkpoint revision; never serialized to a member row.
  final int localQuestionBankRevision;

  const ZyraOnboardingAnswersSnapshot({
    required this.ch3Answers,
    required this.ch4Preferences,
    required this.ch4HardRequirements,
    required this.journeyBio,
    this.canonicalAmberOptions = const {},
    this.localQuestionBankRevision = 0,
  });
}

class ZyraOnboardingAnswersService {
  ZyraOnboardingAnswersService._();

  static bool? _clientReadyForTesting;

  static bool get clientReady => _clientReadyForTesting ?? supabaseReady;

  static const _preferenceRpcTimeout = Duration(seconds: 10);
  static const _visiblePreferenceRpc = 'zyra_my_lights_needing_reconfirmation';

  static final preferenceConfirmationRevision = ValueNotifier<int>(0);

  @visibleForTesting
  static void setClientReadyForTesting(bool? ready) {
    assert(() {
      _clientReadyForTesting = ready;
      return true;
    }());
  }

  static (String, int) _captureActor(String? expectedUserId) {
    if (!clientReady ||
        ZyraInternalPreviewClient.isActive ||
        ZyraAccountState.isSigningOut) {
      throw StateError('The setup account is no longer available.');
    }
    final userId = ZyraAuth.currentUser?.id;
    if (userId == null ||
        userId.isEmpty ||
        (expectedUserId != null && expectedUserId != userId)) {
      throw StateError('The setup account is no longer available.');
    }
    return (userId, ZyraAccountState.generation);
  }

  static void _requireActor((String, int) actor) {
    if (!clientReady ||
        ZyraInternalPreviewClient.isActive ||
        ZyraAccountState.isSigningOut ||
        ZyraAuth.currentUser?.id != actor.$1 ||
        ZyraAccountState.generation != actor.$2) {
      throw StateError('The setup account changed.');
    }
  }

  /// `ch3_q26` has male and female client variants, but the persisted bank
  /// deliberately has one canonical qid. Strip only the explicit variant
  /// suffix at the persistence boundary; ordinary qids and Journey Bio keys
  /// pass through unchanged.
  static String persistedQuestionId(String responseKey) =>
      responseKey.split('::').first;

  static String _preferenceRpcAuthorization() {
    final token = supabase.auth.currentSession?.accessToken;
    if (token == null || token.isEmpty) {
      throw StateError('The setup account is no longer available.');
    }
    return 'Bearer $token';
  }

  /// Returns only the signed-in Seeker's legacy Amber controls to check.
  static Future<Set<ZyraPreferenceOption>> lightsNeedingReconfirmation({
    String? expectedUserId,
  }) async => _decodeVisiblePreferenceChecks(
    await _readPreferenceLights(
      _visiblePreferenceRpc,
      actor: _captureActor(expectedUserId),
    ),
  ).legacyAmber;

  /// Includes unset Chapter 2 sect lights alongside legacy Amber.
  static Future<ZyraVisiblePreferenceChecks> visiblePreferenceChecks({
    String? expectedUserId,
  }) async {
    final actor = _captureActor(expectedUserId);
    try {
      return _decodeVisiblePreferenceChecks(
        await _readPreferenceLights(
          _visiblePreferenceRpc,
          actor: actor,
          params: const {'p_include_missing': true},
        ),
        includeMissing: true,
      );
    } on PostgrestException catch (error) {
      // The older schema only has the no-argument, Amber-only reader.
      if (error.code != 'PGRST202') rethrow;
      _requireActor(actor);
      return _decodeVisiblePreferenceChecks(
        await _readPreferenceLights(_visiblePreferenceRpc, actor: actor),
      );
    }
  }

  static ZyraVisiblePreferenceChecks _decodeVisiblePreferenceChecks(
    List<Map> rows, {
    bool includeMissing = false,
  }) {
    final legacyAmber = <ZyraPreferenceOption>{};
    final missing = <ZyraPreferenceOption>{};
    for (final row in rows) {
      final option = _readPreferenceOption(row);
      if (legacyAmber.contains(option) || missing.contains(option)) {
        throw _invalidPreferenceCheck;
      }
      if (row['light'] == 'amber' &&
          (row.length == 3 ||
              (includeMissing &&
                  row.length == 4 &&
                  row.containsKey('reason') &&
                  row['reason'] == null))) {
        legacyAmber.add(option);
      } else if (includeMissing &&
          row.length == 4 &&
          row['light'] == null &&
          row['reason'] == 'missing' &&
          option.questionId == 'ch2.sect.matrix') {
        missing.add(option);
      } else {
        throw _invalidPreferenceCheck;
      }
    }
    return (legacyAmber: legacyAmber, missing: missing);
  }

  /// The caller's own hidden legacy Amber controls that can affect a result.
  static Future<Set<ZyraPreferenceOption>> lightsNeededForCompatibility({
    String? expectedUserId,
  }) async {
    final rows = await _readPreferenceLights(
      'zyra_my_lights_needed_for_compatibility',
      actor: _captureActor(expectedUserId),
    );
    final options = <ZyraPreferenceOption>{};
    for (final row in rows) {
      final option = _readPreferenceOption(row);
      if (row.length != 4 ||
          row['light'] != 'amber' ||
          row['reason'] != 'hidden_but_applicable' ||
          !options.add(option)) {
        throw _invalidPreferenceCheck;
      }
    }
    return options;
  }

  static const _invalidPreferenceCheck = FormatException(
    'Invalid preference check response.',
  );

  static ZyraPreferenceOption _readPreferenceOption(Object? row) {
    if (row case {
      'question_id': final String questionId,
      'option_value': final String optionValue,
      'light': _,
    } when questionId.isNotEmpty && optionValue.isNotEmpty) {
      return (questionId: questionId, optionValue: optionValue);
    }
    throw _invalidPreferenceCheck;
  }

  static Future<List<Map>> _readPreferenceLights(
    String functionName, {
    required (String, int) actor,
    Map<String, Object> params = const {},
  }) async {
    _requireActor(actor);
    final rows = await supabase
        .rpc<List<dynamic>>(functionName, params: params)
        .setHeader('Authorization', _preferenceRpcAuthorization())
        .timeout(_preferenceRpcTimeout);
    _requireActor(actor);

    if (rows.any((row) => row is! Map)) throw _invalidPreferenceCheck;
    return rows.cast<Map>();
  }

  /// Records an explicit tap on a light through the owner-only RPC.
  static Future<void> confirmPreferenceLight({
    required String expectedUserId,
    required ZyraPreferenceOption option,
    required TrafficLight light,
  }) => confirmPreferenceLights(
    expectedUserId: expectedUserId,
    selections: {option: light},
  );

  /// Records explicit taps from a completed Quick check in one transaction.
  static Future<void> confirmPreferenceLights({
    required String expectedUserId,
    required Map<ZyraPreferenceOption, TrafficLight> selections,
  }) async {
    final actor = _captureActor(expectedUserId);
    if (selections.isEmpty) {
      throw ArgumentError(
        'A preference confirmation requires an explicit tap.',
      );
    }
    final keys = <ZyraPreferenceOption>{};
    final items = <Map<String, String>>[];
    for (final MapEntry(key: option, value: light) in selections.entries) {
      final key = (
        questionId: persistedQuestionId(option.questionId),
        optionValue: option.optionValue,
      );
      if (!keys.add(key)) {
        throw ArgumentError(
          'A preference can be confirmed only once per call.',
        );
      }
      items.add({
        'question_id': key.questionId,
        'option_value': key.optionValue,
        'light': light == TrafficLight.yellow ? 'amber' : light.name,
      });
    }
    final acknowledgement = await supabase
        .rpc<Object?>(
          'zyra_confirm_preference_lights',
          params: {'p_items': items},
        )
        .setHeader('Authorization', _preferenceRpcAuthorization())
        .timeout(_preferenceRpcTimeout);
    _requireActor(actor);
    if (acknowledgement != null) {
      throw const FormatException('Invalid preference confirmation response.');
    }
    preferenceConfirmationRevision.value++;
  }

  /// Reads the signed-in Seeker's saved compatibility and Journey Bio draft.
  ///
  /// The former flow persisted category checkpoints but never read them on
  /// re-entry, so "continue later" restarted at question one and could
  /// overwrite already-saved answers. This is the inverse of [syncAnswers].
  static Future<ZyraOnboardingAnswersSnapshot?> fetchOwn({
    String? expectedUserId,
    bool throwOnError = false,
  }) async {
    try {
      final actor = _captureActor(expectedUserId);
      final row = await supabase
          .from('onboarding_answers')
          .select('ch3_answers, ch4_preferences, ch4_hard_requirements')
          .eq('user_id', actor.$1)
          .maybeSingle();
      _requireActor(actor);
      if (row == null) return null;

      final rawCh3 = Map<String, dynamic>.from(
        row['ch3_answers'] as Map? ?? const {},
      );
      final preferences = <String, Map<String, TrafficLight>>{};
      final canonicalAmberOptions = <ZyraPreferenceOption>{};
      final rawPreferences = row['ch4_preferences'];
      if (rawPreferences is Map) {
        for (final question in rawPreferences.entries) {
          if (question.key is! String || question.value is! Map) continue;
          final values = <String, TrafficLight>{};
          for (final option in (question.value as Map).entries) {
            if (option.key is! String || option.value is! String) continue;
            final light = switch (option.value as String) {
              'green' => TrafficLight.green,
              'yellow' || 'amber' => TrafficLight.yellow,
              'red' => TrafficLight.red,
              _ => null,
            };
            if (light != null) values[option.key as String] = light;
            if (option.value == 'amber') {
              canonicalAmberOptions.add((
                questionId: question.key as String,
                optionValue: option.key as String,
              ));
            }
          }
          if (values.isNotEmpty) {
            preferences[question.key as String] = values;
          }
        }
      }

      final hardRequirements = <String, Set<String>>{};
      final rawHard = row['ch4_hard_requirements'];
      if (rawHard is Map) {
        for (final question in rawHard.entries) {
          if (question.key is! String || question.value is! List) continue;
          final options = (question.value as List).whereType<String>().toSet();
          if (options.isNotEmpty) {
            hardRequirements[question.key as String] = options;
          }
        }
      }

      return ZyraOnboardingAnswersSnapshot(
        ch3Answers: rawCh3,
        ch4Preferences: preferences,
        ch4HardRequirements: hardRequirements,
        journeyBio: JourneyBio.fromOnboardingAnswers(rawCh3),
        canonicalAmberOptions: canonicalAmberOptions,
      );
    } catch (e) {
      debugPrint('ZYRA: onboarding answer restore failed (${e.runtimeType}).');
      if (throwOnError) rethrow;
      return null;
    }
  }

  /// Upserts the supplied answer sections for the signed-in user.
  /// Omitted sections remain untouched on an existing row and use the
  /// schema defaults on a new row. An empty map explicitly clears a section.
  static Future<bool> syncAnswers({
    Map<String, dynamic>? ch3Answers,
    Map<String, Map<String, TrafficLight>>? ch4Preferences,
    Map<String, Set<String>>? ch4HardRequirements,
    Set<ZyraPreferenceOption> canonicalAmberOptions = const {},
    String? expectedUserId,
  }) async {
    if (ch3Answers == null &&
        ch4Preferences == null &&
        ch4HardRequirements == null) {
      return false;
    }
    try {
      final actor = _captureActor(expectedUserId);
      final payload = Map<String, dynamic>.from(
        jsonDecode(
          jsonEncode({
            'user_id': actor.$1,
            if (ch3Answers != null)
              'ch3_answers': {
                // Preserve the preceding Journey Bio at a Values checkpoint.
                ...AppState.instance.journeyBio.toOnboardingAnswers(),
                for (final entry in ch3Answers.entries)
                  persistedQuestionId(entry.key): entry.value,
              },
            if (ch4Preferences != null)
              'ch4_preferences': {
                for (final entry in ch4Preferences.entries)
                  persistedQuestionId(entry.key): {
                    for (final option in entry.value.entries)
                      option.key:
                          option.value == TrafficLight.yellow &&
                              canonicalAmberOptions.contains((
                                questionId: persistedQuestionId(entry.key),
                                optionValue: option.key,
                              ))
                          ? 'amber'
                          : option.value.name,
                  },
              },
            // PER-OPTION SINCE 2026-08-10 —
            // {question_id: [option_label, ...]}. WAS {question_id: bool}.
            // Empty sets are dropped rather than written as `[]`.
            if (ch4HardRequirements != null)
              'ch4_hard_requirements': {
                for (final entry in ch4HardRequirements.entries)
                  if (entry.value.isNotEmpty)
                    persistedQuestionId(entry.key): entry.value.toList(),
              },
          }),
        ),
      );
      _requireActor(actor);
      final saved = await supabase
          .from('onboarding_answers')
          .upsert(payload, defaultToNull: false)
          // A successful request is not enough proof under RLS: an UPDATE
          // can match zero rows without throwing. Returning the own row makes
          // Profile editing confirm that the write actually landed.
          .select('user_id')
          .single();
      _requireActor(actor);
      return saved['user_id'] == actor.$1;
    } catch (e) {
      // LOGGED 2026-08-04. This was `catch (_) {}` — completely silent.
      //
      // The entered draft remains in the calling screen. False means retry;
      // it must never be translated into a saved/complete claim.
      debugPrint(
        'ZYRA: onboarding answer sync failed — Chapter 3/4 answers '
        'not saved for this checkpoint. Compatibility cannot be computed '
        'without them (${e.runtimeType}).',
      );
      return false;
    }
  }

  /// Saves the optional Journey Bio before Chapter 3 begins, using the
  /// existing own-row-only onboarding JSON. No schema change is needed and
  /// the public `profiles.bio` column is deliberately not used: its profile
  /// visibility is broader than the Founder-approved Journey-only reveal.
  static Future<bool> syncJourneyBio(
    JourneyBio bio, {
    String? expectedUserId,
  }) async {
    try {
      final actor = _captureActor(expectedUserId);
      final incoming = Map<String, dynamic>.from(
        jsonDecode(jsonEncode(bio.toOnboardingAnswers())),
      );
      final existing = await supabase
          .from('onboarding_answers')
          .select('ch3_answers')
          .eq('user_id', actor.$1)
          .maybeSingle();
      _requireActor(actor);

      final existingCh3 = Map<String, dynamic>.from(
        (existing?['ch3_answers'] as Map?) ?? const {},
      );
      existingCh3.removeWhere((key, _) => key.startsWith('bio_'));
      existingCh3.addAll(incoming);

      final saved = await supabase
          .from('onboarding_answers')
          .upsert({
            'user_id': actor.$1,
            'ch3_answers': existingCh3,
          }, defaultToNull: false)
          .select('user_id')
          .single();
      _requireActor(actor);
      return saved['user_id'] == actor.$1;
    } catch (e) {
      debugPrint(
        'ZYRA: Journey Bio sync failed — the draft remains available in '
        'this onboarding session (${e.runtimeType}).',
      );
      return false;
    }
  }
}
