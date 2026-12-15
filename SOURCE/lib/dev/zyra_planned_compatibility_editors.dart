import 'zyra_language_routes.dart';
import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../theme/zyra_button_style.dart';
import '../widgets/zyra_developer_title.dart';
import '../widgets/zyra_floating_surface.dart';
import '../widgets/zyra_tap_feedback.dart';
import 'package:flutter/foundation.dart' show mapEquals, setEquals;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'zyra_app_gold_preview.dart';
import 'zyra_existing_question_answer_move.dart';

import '../data/chapter3_categories.dart';
import '../models/onboarding_question.dart';
import '../models/journey_bio.dart';
import '../services/zyra_onboarding_answers_service.dart';
import '../state/app_state.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_card_metrics.dart';
import '../theme/zyra_preview_spacing.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_pull_down_back_scope.dart';
import '../screens/onboarding/generic_select_question_screen.dart';
import '../screens/onboarding/traffic_light_question_screen.dart';

void showZyraPreferenceToast(BuildContext context, String text) {
  final message = SnackBar(
    content: Text(
      text,
      textAlign: TextAlign.center,
      style: ZyraText.subtext(size: 13, color: const Color(0xFFFFFFFE)),
    ),
    duration: const Duration(milliseconds: 1700),
    backgroundColor: const Color(0xF02B2420),
    behavior: SnackBarBehavior.floating,
    margin: EdgeInsets.fromLTRB(
      20,
      0,
      20,
      100 - MediaQuery.viewPaddingOf(context).bottom,
    ),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  );
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(message);
}

enum CompatibilityEditorKind {
  aboutYou,
  lifestyle,
  marriagePreferences,
  trafficLights,
  hardRequirements,
}

extension CompatibilityEditorKindUi on CompatibilityEditorKind {
  String get label => switch (this) {
    CompatibilityEditorKind.aboutYou => 'About you',
    CompatibilityEditorKind.lifestyle => 'Lifestyle',
    CompatibilityEditorKind.marriagePreferences => 'Marriage preferences',
    CompatibilityEditorKind.trafficLights => 'Partner preferences',
    CompatibilityEditorKind.hardRequirements => 'Hard requirements',
  };

  String get description => switch (this) {
    CompatibilityEditorKind.aboutYou =>
      'Your faith, values, personality and connection style.',
    CompatibilityEditorKind.lifestyle =>
      'Your work, finances, wellbeing, digital life and daily choices.',
    CompatibilityEditorKind.marriagePreferences =>
      'Your intentions, family expectations, home life and communication.',
    CompatibilityEditorKind.trafficLights =>
      'How every possible partner answer feels to you.',
    CompatibilityEditorKind.hardRequirements =>
      'Answers that must prevent an introduction.',
  };

  IconData get icon => switch (this) {
    CompatibilityEditorKind.aboutYou => Icons.person_outline_rounded,
    CompatibilityEditorKind.lifestyle => Icons.wb_sunny_outlined,
    CompatibilityEditorKind.marriagePreferences => Icons.tune_rounded,
    CompatibilityEditorKind.trafficLights => Icons.traffic_outlined,
    CompatibilityEditorKind.hardRequirements => Icons.gpp_maybe_outlined,
  };

  List<String> get categoryIds => switch (this) {
    CompatibilityEditorKind.aboutYou => const [
      'deen_practice',
      'personality_connection',
    ],
    CompatibilityEditorKind.lifestyle => const [
      'finances_provision',
      'education_career',
      'lifestyle_wellbeing',
      'digital_boundaries',
    ],
    CompatibilityEditorKind.marriagePreferences => const [
      'marriage_intentions',
      'children_parenting',
      'family_in_laws',
      'home_roles',
      'communication_conflict',
    ],
    CompatibilityEditorKind.trafficLights ||
    CompatibilityEditorKind.hardRequirements => const [],
  };
}

class ZyraCompatibilityDraft {
  ZyraCompatibilityDraft({
    required this.gender,
    required this.answers,
    required this.preferences,
    required this.hardRequirements,
    Set<ZyraPreferenceOption> canonicalAmberOptions = const {},
    this.localQuestionBankRevision = 0,
    this.localOpaqueAnswers = const {},
  }) : canonicalAmberOptions = Set.of(canonicalAmberOptions);

  /// Explicit local-only restore. A new draft already uses the current bank;
  /// only an older saved preview checkpoint needs the versioned answer move.
  factory ZyraCompatibilityDraft.fromPreviewSnapshot({
    required String? gender,
    ZyraOnboardingAnswersSnapshot? snapshot,
  }) {
    if (snapshot == null) {
      return ZyraCompatibilityDraft.fromSnapshot(
        gender: gender,
        snapshot: const ZyraOnboardingAnswersSnapshot(
          ch3Answers: {},
          ch4Preferences: {},
          ch4HardRequirements: {},
          journeyBio: JourneyBio(),
          localQuestionBankRevision: existingQuestionAnswerMoveRevision,
        ),
      );
    }
    if (gender == null) throw StateError('The preview gender is unavailable.');
    return ZyraCompatibilityDraft.fromSnapshot(
      gender: gender,
      snapshot: moveExistingQuestionAnswers(snapshot, gender: gender),
    );
  }

  factory ZyraCompatibilityDraft.fromSnapshot({
    required String? gender,
    ZyraOnboardingAnswersSnapshot? snapshot,
  }) {
    final answers = <String, dynamic>{};
    final preferences = <String, Map<String, TrafficLight>>{};
    final hard = <String, Set<String>>{};
    final rawAnswers = <String, dynamic>{
      ...?snapshot?.journeyBio.toOnboardingAnswers(),
      ...?snapshot?.ch3Answers,
    };
    final activeIds = {
      for (final category in chapter3Categories)
        for (final question in category.questions) question.id,
    };
    final ownIds = {
      for (final category in chapter3Categories)
        for (final question in category.questions)
          if (question.visibleFor(gender)) question.id,
    };
    final localOpaqueAnswers = <String, dynamic>{
      if ((snapshot?.localQuestionBankRevision ?? 0) > 0)
        for (final entry in rawAnswers.entries)
          if (activeIds.contains(entry.key) && !ownIds.contains(entry.key))
            entry.key: _copyAnswerValue(entry.value),
    };

    for (final entry in rawAnswers.entries) {
      if (entry.key.startsWith('bio_') ||
          retiredChapter3QuestionIds.contains(entry.key) ||
          ((snapshot?.localQuestionBankRevision ?? 0) > 0 &&
              !activeIds.contains(entry.key.split('::').first))) {
        answers[entry.key] = _copyAnswerValue(entry.value);
      }
    }
    final counterpart = _counterpartGender(gender);
    final preferenceKeys = <String, String>{};
    for (final category in chapter3Categories) {
      for (final question in category.questions) {
        if (question.visibleFor(gender) &&
            rawAnswers.containsKey(question.id)) {
          answers[question.responseKey] = _copyAnswerValue(
            rawAnswers[question.id],
          );
        }
        if (question.ch4Status != Ch4Status.none &&
            question.visibleFor(counterpart)) {
          preferenceKeys[question.id] = question.responseKey;
        }
      }
    }
    for (final entry
        in (snapshot?.ch4Preferences ??
                const <String, Map<String, TrafficLight>>{})
            .entries) {
      preferences[preferenceKeys[entry.key] ?? entry.key] = Map.of(entry.value);
    }
    for (final entry
        in (snapshot?.ch4HardRequirements ?? const <String, Set<String>>{})
            .entries) {
      hard[preferenceKeys[entry.key] ?? entry.key] = Set.of(entry.value);
    }

    final draft = ZyraCompatibilityDraft(
      gender: gender,
      answers: answers,
      preferences: preferences,
      hardRequirements: hard,
      canonicalAmberOptions: snapshot?.canonicalAmberOptions ?? const {},
      localQuestionBankRevision: snapshot?.localQuestionBankRevision ?? 0,
      localOpaqueAnswers: localOpaqueAnswers,
    );
    draft.pruneHiddenAnswers();
    return draft;
  }

  final String? gender;
  final Map<String, dynamic> answers;
  final Map<String, Map<String, TrafficLight>> preferences;
  final Map<String, Set<String>> hardRequirements;
  final Set<ZyraPreferenceOption> canonicalAmberOptions;
  final int localQuestionBankRevision;

  /// Unrelated saved values outside this local profile's gendered bank.
  /// Kept opaque: never used in visibility, progress or matching.
  final Map<String, dynamic> localOpaqueAnswers;

  ZyraCompatibilityDraft copy() => ZyraCompatibilityDraft(
    gender: gender,
    answers: {
      for (final entry in answers.entries)
        entry.key: _copyAnswerValue(entry.value),
    },
    preferences: {
      for (final entry in preferences.entries)
        entry.key: Map<String, TrafficLight>.from(entry.value),
    },
    hardRequirements: {
      for (final entry in hardRequirements.entries)
        entry.key: Set<String>.from(entry.value),
    },
    canonicalAmberOptions: canonicalAmberOptions,
    localQuestionBankRevision: localQuestionBankRevision,
    localOpaqueAnswers: {
      for (final entry in localOpaqueAnswers.entries)
        entry.key: _copyAnswerValue(entry.value),
    },
  );

  /// A detached own-draft checkpoint. Uses the established canonical question
  /// IDs without consulting AppState, a member ledger or a network service.
  ZyraOnboardingAnswersSnapshot toSnapshot() {
    final normalized = <String, dynamic>{
      for (final entry in localOpaqueAnswers.entries)
        entry.key: _copyAnswerValue(entry.value),
      for (final entry in answers.entries)
        ZyraOnboardingAnswersService.persistedQuestionId(entry.key):
            _copyAnswerValue(entry.value),
    };
    return ZyraOnboardingAnswersSnapshot(
      ch3Answers: normalized,
      ch4Preferences: {
        for (final entry in preferences.entries)
          ZyraOnboardingAnswersService.persistedQuestionId(entry.key):
              Map<String, TrafficLight>.from(entry.value),
      },
      ch4HardRequirements: {
        for (final entry in hardRequirements.entries)
          ZyraOnboardingAnswersService.persistedQuestionId(entry.key):
              Set<String>.from(entry.value),
      },
      journeyBio: JourneyBio.fromOnboardingAnswers(normalized),
      canonicalAmberOptions: Set.of(canonicalAmberOptions),
      localQuestionBankRevision: localQuestionBankRevision,
    );
  }

  Map<String, dynamic> get _answersByQuestionId {
    final result = <String, dynamic>{};
    for (final category in chapter3Categories) {
      for (final question in category.questions) {
        if (answers.containsKey(question.responseKey)) {
          result[question.id] = answers[question.responseKey];
        }
      }
    }
    return result;
  }

  List<OnboardingQuestion> visibleQuestions(OnboardingCategory category) =>
      category.questions
          .where(
            (question) => question.visibleGiven(gender, _answersByQuestionId),
          )
          .toList(growable: false);

  static String? _counterpartGender(String? ownerGender) =>
      switch (ownerGender) {
        'male' => 'female',
        'female' => 'male',
        _ => null,
      };

  List<OnboardingQuestion> preferenceQuestions(OnboardingCategory category) {
    final counterpart = _counterpartGender(gender);
    final answersById = _answersByQuestionId;
    return category.questions
        .where(
          (question) =>
              question.ch4Status != Ch4Status.none &&
              question.visibleGiven(counterpart, answersById),
        )
        .toList(growable: false);
  }

  Iterable<OnboardingQuestion> get preferenceQuestionBank =>
      chapter3Categories.expand(preferenceQuestions);

  Map<String, TrafficLight> valuesFor(OnboardingQuestion question) {
    final saved = preferences[question.responseKey];
    return {
      for (final option in question.options)
        if (saved?[option] case final TrafficLight value) option: value,
    };
  }

  Set<String> hardRequirementsFor(OnboardingQuestion question) =>
      hardRequirements[question.responseKey]?.intersection(
        question.options.toSet(),
      ) ??
      {};

  void savePreferenceQuestion(
    OnboardingQuestion question,
    Map<String, TrafficLight> values,
    Set<String> hard,
  ) {
    final previous = preferences[question.responseKey] ?? const {};
    preferences[question.responseKey] = {
      for (final entry in previous.entries)
        if (!question.options.contains(entry.key)) entry.key: entry.value,
      ...values,
    };
    final previousHard =
        hardRequirements[question.responseKey] ?? const <String>{};
    final nextHard = {
      ...previousHard.difference(question.options.toSet()),
      ...hard,
    };
    if (nextHard.isEmpty) {
      hardRequirements.remove(question.responseKey);
    } else {
      hardRequirements[question.responseKey] = nextHard;
    }
  }

  void applyConfirmedPreference(
    OnboardingQuestion question,
    String option,
    TrafficLight light,
  ) {
    (preferences[question.responseKey] ??= {})[option] = light;
    final key = (questionId: question.id, optionValue: option);
    if (light == TrafficLight.yellow) {
      canonicalAmberOptions.add(key);
    } else {
      canonicalAmberOptions.remove(key);
    }
    if (light != TrafficLight.red) {
      hardRequirements[question.responseKey]?.remove(option);
    }
  }

  void setAnswer(OnboardingQuestion question, dynamic value) {
    answers[question.responseKey] = value;
    pruneHiddenAnswers();
  }

  void pruneHiddenAnswers() {
    // Local checkpoints retain unrelated hidden answers without counting or
    // displaying them. The ordinary server-backed draft keeps its old policy.
    if (localQuestionBankRevision > 0) return;
    final visibleKeys = <String>{
      for (final category in chapter3Categories)
        for (final question in visibleQuestions(category)) question.responseKey,
    };
    answers.removeWhere(
      (key, _) =>
          !key.startsWith('bio_') &&
          !retiredChapter3QuestionIds.contains(key) &&
          !visibleKeys.contains(key),
    );
    // Hidden preference values keep their original keys and are excluded from
    // the visible bank. A plain save must not clear an unmatched legacy light.
  }

  int answeredIn(Iterable<OnboardingCategory> categories) => categories
      .expand(visibleQuestions)
      .where((question) => _hasValue(answers[question.responseKey]))
      .length;

  int questionsIn(Iterable<OnboardingCategory> categories) =>
      categories.expand(visibleQuestions).length;

  int get preferenceAnswerCount => preferenceQuestionBank.fold<int>(
    0,
    (total, question) => total + valuesFor(question).length,
  );

  int get preferenceOptionCount => chapter3Categories
      .expand(preferenceQuestions)
      .fold<int>(0, (total, question) => total + question.options.length);

  int get hardRequirementCount => preferenceQuestionBank.fold<int>(
    0,
    (total, question) => total + hardRequirementsFor(question).length,
  );

  static bool _hasValue(dynamic value) => switch (value) {
    List<dynamic> values => values.isNotEmpty,
    String value => value.trim().isNotEmpty,
    null => false,
    _ => true,
  };
}

class ZyraPreferenceQuickCheck {
  ZyraPreferenceQuickCheck({
    required Set<ZyraPreferenceOption> items,
    Set<ZyraPreferenceOption> missing = const {},
    required this.confirm,
    this.onConfirmed,
    this.setup,
  }) : _items = {...items, ...missing},
       _missing = Set.of(missing);

  final Set<ZyraPreferenceOption> _items;
  final Set<ZyraPreferenceOption> _missing;
  final Future<void> Function(ZyraPreferenceOption, TrafficLight) confirm;
  final void Function(OnboardingQuestion, String, TrafficLight)? onConfirmed;
  final ZyraSetupPreferenceLights? setup;

  Iterable<OnboardingQuestion> questionsFor(
    ZyraCompatibilityDraft draft,
  ) sync* {
    for (final category in chapter3Categories) {
      if (category.id == 'deen_practice') yield* setup?.questions ?? const [];
      yield* draft.preferenceQuestions(category);
    }
  }

  List<OnboardingQuestion> setupQuestionsFor(OnboardingCategory category) =>
      category.id == 'deen_practice' ? setup?.questions ?? const [] : const [];

  bool isSetup(OnboardingQuestion question) =>
      setup?.questions.contains(question) ?? false;

  ZyraPreferenceOption _key(OnboardingQuestion question, String option) =>
      isSetup(question)
      ? setup!.key(question, option)
      : (questionId: question.id, optionValue: option);

  Set<String> optionsFor(OnboardingQuestion question) => {
    for (final option in question.options)
      if (_items.contains(_key(question, option))) option,
  };

  bool get hasMissing => _missing.isNotEmpty;

  Set<String> missingOptionsFor(OnboardingQuestion question) => {
    for (final option in question.options)
      if (_missing.contains(_key(question, option))) option,
  };

  int countFor(Iterable<OnboardingQuestion> questions) => questions.fold(
    0,
    (count, question) => count + optionsFor(question).length,
  );

  int countForDraft(ZyraCompatibilityDraft draft) =>
      countFor(questionsFor(draft));

  Future<void> check(
    OnboardingQuestion question,
    String option,
    TrafficLight light,
  ) async {
    final key = _key(question, option);
    final setupQuestion = isSetup(question);
    if (!_items.contains(key) && !setupQuestion) return;
    await confirm(key, light);
    _items.remove(key);
    _missing.remove(key);
    if (setupQuestion) {
      setup!.lights[key] = light;
    } else {
      onConfirmed?.call(question, option, light);
    }
  }
}

class ZyraSetupPreferenceLights {
  ZyraSetupPreferenceLights({
    Map<ZyraPreferenceOption, TrafficLight> lights = const {},
    this.otherSect = 'other',
  }) : lights = Map.of(lights);

  final Map<ZyraPreferenceOption, TrafficLight> lights;
  final String otherSect;

  static const _sect = OnboardingQuestion(
    id: 'ch2.sect.matrix',
    prompt: "Your partner's sect",
    options: ['Sunni', 'Shia', 'Other'],
    hardRequirementSupported: false,
  );
  static const _outside = OnboardingQuestion(
    id: 'ch2.sect.outside_flexibility',
    prompt: 'Someone from outside your preferred sect',
    options: ['Outside my preferred sect'],
    hardRequirementSupported: false,
  );
  static const _revert = OnboardingQuestion(
    id: 'ch2.revert.flexibility',
    prompt: 'Someone who reverted to Islam',
    options: ['A partner who reverted to Islam'],
    hardRequirementSupported: false,
  );

  static bool isSetupOption(ZyraPreferenceOption option) =>
      option.questionId == _sect.id ||
      (option.optionValue == '*' &&
          (option.questionId == _outside.id ||
              option.questionId == _revert.id));

  List<OnboardingQuestion> get questions => [_sect, _outside, _revert];

  ZyraPreferenceOption key(OnboardingQuestion question, String label) => (
    questionId: question.id,
    optionValue: question == _sect
        ? (label == 'Other' ? otherSect : label.toLowerCase())
        : '*',
  );

  Map<String, TrafficLight> valuesFor(OnboardingQuestion question) => {
    for (final label in question.options)
      if (lights[key(question, label)] case final TrafficLight light)
        label: light,
  };
}

dynamic _copyAnswerValue(dynamic value) => switch (value) {
  List<String> values => List<String>.from(values),
  Map<String, String> values => Map<String, String>.from(values),
  Set<String> values => Set<String>.from(values),
  List values => [for (final item in values) _copyAnswerValue(item)],
  Map values => {
    for (final entry in values.entries)
      entry.key: _copyAnswerValue(entry.value),
  },
  Set values => {for (final item in values) _copyAnswerValue(item)},
  _ => value,
};

class _CompatibilityPreviewOwner extends ChangeNotifier {
  _CompatibilityPreviewOwner(
    this.guard,
    this.gender,
    this.canEdit, {
    required this.canAct,
    required this.preview,
  });
  final bool Function() guard;
  final String? gender;
  final bool Function() canEdit;
  final bool Function() canAct;
  final bool preview;
  bool revoked = false;
  bool _disposed = false;
  bool _notificationPending = false;

  void revoke() {
    if (revoked || _disposed) return;
    revoked = true;
    final binding = WidgetsBinding.instance;
    if (binding.schedulerPhase != SchedulerPhase.persistentCallbacks) {
      notifyListeners();
      return;
    }
    if (_notificationPending) return;
    _notificationPending = true;
    binding.addPostFrameCallback((_) {
      _notificationPending = false;
      if (!_disposed) notifyListeners();
    });
    binding.ensureVisualUpdate();
  }

  bool get alive {
    if (revoked || _disposed) return false;
    try {
      if (guard()) return true;
    } catch (_) {
      // A failed caller-owner check is permanent denial, not live fallback.
    }
    revoke();
    return false;
  }

  // Temporary route coverage denies actions without retiring the owner.
  bool get hasFocus {
    if (revoked || _disposed) return false;
    try {
      return canAct();
    } catch (_) {
      revoke();
      return false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

bool _editorCurrent(
  BuildContext context,
  _CompatibilityPreviewOwner? owner, {
  bool editing = true,
}) {
  if (!context.mounted) return false;
  final routeCurrent = ModalRoute.of(context)?.isCurrent;
  return (owner == null ? routeCurrent ?? true : routeCurrent == true) &&
      (owner == null ||
          (owner.alive && owner.hasFocus && (!editing || owner.canEdit())));
}

bool _preferenceReadingLayout(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 360 ||
    MediaQuery.textScalerOf(context).scale(12) > 15.6;

List<OnboardingCategory> categoriesForKind(CompatibilityEditorKind kind) {
  final ids = kind.categoryIds;
  if (ids.isEmpty) return chapter3Categories;
  return [
    for (final id in ids)
      chapter3Categories.firstWhere((category) => category.id == id),
  ];
}

class CompatibilityEditorScreen extends StatefulWidget {
  const CompatibilityEditorScreen({
    super.key,
    required this.kind,
    required this.initialDraft,
    required this.onPersist,
    this.canAct,
    bool Function()? canRetain,
    this.canActChanges,
    this.quickCheck,
    this.openQuickCheck = false,
  }) : canRetain = canRetain ?? canAct,
       _preview = false,
       preferenceSetup = false,
       onPreferenceChanged = null,
       onPreviewReturn = null;

  const CompatibilityEditorScreen.preview({
    super.key,
    required this.kind,
    required this.initialDraft,
    required this.onPersist,
    required bool Function() canAct,
    bool Function()? canRetain,
    this.canActChanges,
    this.onPreviewReturn,
    this.quickCheck,
    this.openQuickCheck = false,
    this.preferenceSetup = false,
    this.onPreferenceChanged,
  }) : assert(
         !preferenceSetup ||
             (kind == CompatibilityEditorKind.trafficLights &&
                 onPreferenceChanged != null),
       ),
       _preview = true,
       canRetain = canRetain ?? canAct,
       // Keep preview's guard non-nullable while ordinary callers may omit it.
       // ignore: prefer_initializing_formals
       canAct = canAct;

  final CompatibilityEditorKind kind;
  final ZyraCompatibilityDraft initialDraft;
  final Future<bool> Function(ZyraCompatibilityDraft draft) onPersist;
  final bool _preview;
  final ZyraPreferenceQuickCheck? quickCheck;
  final bool openQuickCheck;

  /// Setup reuses the existing preference pages while its caller owns the
  /// continuation bar and local persistence. Every active answer emits a
  /// detached draft; ordinary profile editing retains its explicit save.
  final bool preferenceSetup;
  final ValueChanged<ZyraCompatibilityDraft>? onPreferenceChanged;

  /// Local standalone preview owners return through their own page stack.
  /// Existing hub-pushed editors keep Navigator.pop as their default.
  final ValueChanged<ZyraCompatibilityDraft?>? onPreviewReturn;

  /// Optional deny-only ordinary ownership; no account or save authority is
  /// conferred by the guard. Unbound callers retain their existing behavior.
  final bool Function()? canAct;
  // A stable owner lease may survive temporary coverage. Every action still
  // requires canAct and the current route; omitted retention keeps old guards.
  final bool Function()? canRetain;
  final Listenable? canActChanges;

  @override
  State<CompatibilityEditorScreen> createState() =>
      _CompatibilityEditorScreenState();
}

class _CompatibilityEditorScreenState extends State<CompatibilityEditorScreen> {
  late final CompatibilityEditorScreen _opening;
  late final ZyraCompatibilityDraft _draft;
  late final bool _previewMode;
  late final _CompatibilityPreviewOwner? _owner;
  bool _bindingRevoked = false;
  bool _saving = false;
  int _saveEpoch = 0;
  bool get _current =>
      mounted &&
      !_bindingRevoked &&
      _editorCurrent(context, _owner, editing: false);

  bool get _openingBindingsCurrent =>
      widget._preview == _previewMode &&
      widget.kind == _opening.kind &&
      identical(widget.initialDraft, _opening.initialDraft) &&
      widget.onPersist == _opening.onPersist &&
      widget.onPreviewReturn == _opening.onPreviewReturn &&
      identical(widget.quickCheck, _opening.quickCheck) &&
      widget.openQuickCheck == _opening.openQuickCheck &&
      widget.preferenceSetup == _opening.preferenceSetup &&
      widget.onPreferenceChanged == _opening.onPreferenceChanged &&
      widget.canAct == _opening.canAct &&
      widget.canRetain == _opening.canRetain &&
      identical(widget.canActChanges, _opening.canActChanges);

  bool _openingRetention() =>
      mounted &&
      !_bindingRevoked &&
      _openingBindingsCurrent &&
      _opening.canRetain?.call() == true &&
      widget.canRetain?.call() == true;

  bool _openingAdmission() =>
      mounted &&
      !_bindingRevoked &&
      _openingBindingsCurrent &&
      _opening.canAct?.call() == true &&
      widget.canAct?.call() == true;

  @override
  void initState() {
    super.initState();
    _opening = widget;
    _draft = widget.initialDraft.copy();
    _previewMode = widget._preview;
    _owner = widget.canAct == null
        ? null
        : _CompatibilityPreviewOwner(
            _openingRetention,
            _draft.gender,
            () => mounted && !_saving,
            canAct: _openingAdmission,
            preview: _previewMode,
          );
    _opening.canActChanges?.addListener(_ownerChanged);
    _ownerChanged();
  }

  void _withdrawDraft() {
    ++_saveEpoch;
    _saving = false;
    _draft.answers.clear();
    _draft.preferences.clear();
    _draft.hardRequirements.clear();
    _draft.canonicalAmberOptions.clear();
  }

  void _ownerChanged() {
    if (!mounted || _owner == null || _owner.alive) return;
    _withdrawDraft();
  }

  @override
  void didUpdateWidget(covariant CompatibilityEditorScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget._preview != _previewMode ||
        (_owner == null && widget.canAct != null) ||
        (_owner != null && !_openingBindingsCurrent)) {
      _bindingRevoked = true;
      _owner?.revoke();
      _withdrawDraft();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_owner != null &&
        _saving &&
        !(ModalRoute.of(context)?.isCurrent ?? true)) {
      ++_saveEpoch;
      if (_previewMode) _saving = false;
    }
  }

  @override
  void dispose() {
    ++_saveEpoch;
    _bindingRevoked = true;
    _opening.canActChanges?.removeListener(_ownerChanged);
    _owner?.revoke();
    _owner?.dispose();
    super.dispose();
  }

  void _back() {
    if (!_current || _saving) return;
    if (_previewMode && _opening.onPreviewReturn != null) {
      _opening.onPreviewReturn!(null);
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  void _preferenceChanged() {
    // A category or question can be the active child route while this root
    // remains covered. That child checks its own focus before publishing;
    // this root checks the pinned caller lease rather than its route focus.
    if (!mounted ||
        _bindingRevoked ||
        !_previewMode ||
        !_opening.preferenceSetup ||
        _owner?.alive != true ||
        _owner?.hasFocus != true ||
        _saving) {
      return;
    }
    final snapshot = _draft.copy();
    setState(() {});
    _opening.onPreferenceChanged?.call(snapshot);
  }

  Future<void> _save() async {
    if (_saving || !_current) return;
    final epoch = ++_saveEpoch;
    final route = ModalRoute.of(context);
    final candidate = _draft.copy();
    setState(() => _saving = true);
    bool saved;
    try {
      final persist = _owner == null ? widget.onPersist : _opening.onPersist;
      saved = await persist(candidate).timeout(const Duration(seconds: 10));
    } catch (_) {
      saved = false;
    }
    if (!mounted) return;
    if (epoch != _saveEpoch) {
      // A cover invalidates navigation, not a write already dispatched. The
      // guarded ordinary editor keeps one flight until its acknowledgement
      // settles, then becomes usable without popping an unrelated route.
      if (!_previewMode && _owner?.alive == true && _saving) {
        setState(() => _saving = false);
      }
      return;
    }
    setState(() => _saving = false);
    if (!_current || !identical(route, ModalRoute.of(context))) return;
    if (saved) {
      if (_previewMode && _opening.onPreviewReturn != null) {
        _opening.onPreviewReturn!(candidate);
      } else {
        Navigator.of(context).pop(candidate);
      }
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: ZyraAppText(
          'Your changes could not be saved. Please try again.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _owner == null
      ? _buildEditor(context)
      : AnimatedBuilder(
          animation: _owner,
          builder: (context, _) => _buildEditor(context),
        );

  Widget _buildEditor(BuildContext context) {
    if (_bindingRevoked || (_owner != null && !_owner.alive)) {
      return SizedBox.shrink(
        key: ValueKey(
          _previewMode
              ? 'compatibility_editor_preview_denied'
              : 'compatibility_editor_owner_unavailable',
        ),
      );
    }
    final kind = _owner == null ? widget.kind : _opening.kind;
    final scrollSetupHeading =
        _opening.preferenceSetup && _preferenceReadingLayout(context);
    final heading = <Widget>[
      if (_previewMode)
        Padding(
          padding: EdgeInsets.fromLTRB(
            scrollSetupHeading ? 0 : 20,
            16,
            scrollSetupHeading ? 0 : 20,
            0,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ZyraDeveloperTitle(
              child: ZyraAppText(kind.label, style: ZyraText.heading(size: 28)),
            ),
          ),
        ),
      Padding(
        padding: EdgeInsets.fromLTRB(
          scrollSetupHeading ? 0 : 20,
          12,
          scrollSetupHeading ? 0 : 20,
          12,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: ZyraAppText(
            kind.description,
            style: ZyraText.subtext(size: 13, color: ZyraColors.ink(0.56)),
          ),
        ),
      ),
    ];
    final content = Column(
      children: [
        if (!scrollSetupHeading) ...heading,
        Expanded(
          child: IgnorePointer(
            ignoring: _saving,
            child: switch (kind) {
              CompatibilityEditorKind.aboutYou ||
              CompatibilityEditorKind.lifestyle ||
              CompatibilityEditorKind.marriagePreferences => _AnswerGroups(
                kind: kind,
                draft: _draft,
                owner: _owner,
                onChanged: () {
                  if (mounted && _editorCurrent(context, _owner)) {
                    setState(() {});
                  }
                },
              ),
              CompatibilityEditorKind.trafficLights => _PreferenceGroups(
                draft: _draft,
                owner: _owner,
                quickCheck: _opening.quickCheck,
                openQuickCheck: _opening.openQuickCheck,
                plannedSpacing: _previewMode,
                heading: scrollSetupHeading ? heading : const [],
                onPreferenceChanged: _opening.preferenceSetup
                    ? _preferenceChanged
                    : null,
                onChanged: () {
                  if (mounted && _editorCurrent(context, _owner)) {
                    setState(() {});
                  }
                },
              ),
              CompatibilityEditorKind.hardRequirements =>
                _HardRequirementsEditor(
                  draft: _draft,
                  owner: _owner,
                  onChanged: () {
                    if (mounted && _editorCurrent(context, _owner)) {
                      setState(() {});
                    }
                  },
                ),
            },
          ),
        ),
        if (!_opening.preferenceSetup)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
            child: SizedBox(
              width: double.infinity,
              child: ZyraFloatingSurface(
                radius: 999,
                child: FilledButton(
                  key: const ValueKey('compatibility-save'),
                  onPressed: ZyraTapFeedback.onTap(
                    context,
                    _saving ? null : _save,
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 1.5),
                        )
                      : const ZyraAppText(ZyraPlannedCopy.kdd0ae7a5cbcf),
                ),
              ),
            ),
          ),
      ],
    );
    final page = Scaffold(
      backgroundColor: Colors.transparent,
      appBar: _previewMode
          ? null
          : AppBar(
              automaticallyImplyLeading: _owner == null,
              leading: _owner != null && Navigator.of(context).canPop()
                  ? BackButton(onPressed: ZyraTapFeedback.onTap(context, _back))
                  : null,
              title: ZyraDeveloperTitle(
                child: Text(kind.label, style: ZyraText.pageTitle()),
              ),
              iconTheme: IconThemeData(color: ZyraColors.ink(0.70)),
            ),
      body: Container(
        decoration: _previewMode
            ? BoxDecoration(gradient: ZyraColors.genderGradient(_draft.gender))
            : ZyraAppGoldDecoration(
                gradient: ZyraColors.genderGradient(AppState.instance.gender),
              ),
        child: SafeArea(
          top: _previewMode,
          bottom: !_previewMode,
          child: content,
        ),
      ),
    );
    return _previewMode
        ? ZyraPullDownBackScope(
            onBack: _back,
            routeIdentity: this,
            enabled: !_saving && _owner!.alive,
            child: page,
          )
        : page;
  }
}

class _AnswerGroups extends StatelessWidget {
  const _AnswerGroups({
    required this.kind,
    required this.draft,
    required this.onChanged,
    this.owner,
  });

  final CompatibilityEditorKind kind;
  final ZyraCompatibilityDraft draft;
  final VoidCallback onChanged;
  final _CompatibilityPreviewOwner? owner;

  @override
  Widget build(BuildContext context) {
    final categories = categoriesForKind(kind);
    return ListView(
      physics: const ScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        for (final category in categories)
          _CategoryDoor(
            key: ValueKey('edit-category-${category.id}'),
            label: category.name,
            status:
                '${draft.answeredIn([category])} of '
                '${draft.questionsIn([category])} answered',
            onTap: () async {
              if (!_editorCurrent(context, owner)) return;
              await Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => _AnswerCategoryEditor(
                    category: category,
                    draft: draft,
                    owner: owner,
                  ),
                ),
              );
              if (context.mounted && _editorCurrent(context, owner)) {
                onChanged();
              }
            },
          ),
      ],
    );
  }
}

class _AnswerCategoryEditor extends StatefulWidget {
  const _AnswerCategoryEditor({
    required this.category,
    required this.draft,
    this.owner,
  });

  final OnboardingCategory category;
  final ZyraCompatibilityDraft draft;
  final _CompatibilityPreviewOwner? owner;

  @override
  State<_AnswerCategoryEditor> createState() => _AnswerCategoryEditorState();
}

class _AnswerCategoryEditorState extends State<_AnswerCategoryEditor> {
  @override
  Widget build(BuildContext context) {
    final questions = widget.draft.visibleQuestions(widget.category);
    return _EditorScaffold(
      title: widget.category.name,
      owner: widget.owner,
      child: ListView.builder(
        physics: const ScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 90),
        itemCount: questions.length,
        itemBuilder: (context, index) {
          final question = questions[index];
          return _QuestionDoor(
            key: ValueKey('edit-answer-${question.responseKey}'),
            question: question.prompt,
            value: _answerLabel(widget.draft.answers[question.responseKey]),
            onTap: () async {
              if (!_editorCurrent(context, widget.owner)) return;
              final value = await Navigator.of(context).push<dynamic>(
                MaterialPageRoute(
                  builder: (_) => _AnswerQuestionEditor(
                    question: question,
                    initialValue: widget.draft.answers[question.responseKey],
                    owner: widget.owner,
                  ),
                ),
              );
              if (value == null ||
                  !mounted ||
                  !context.mounted ||
                  !_editorCurrent(context, widget.owner)) {
                return;
              }
              setState(() => widget.draft.setAnswer(question, value));
            },
          );
        },
      ),
    );
  }
}

class _AnswerQuestionEditor extends StatefulWidget {
  const _AnswerQuestionEditor({
    required this.question,
    required this.initialValue,
    this.owner,
  });

  final OnboardingQuestion question;
  final dynamic initialValue;
  final _CompatibilityPreviewOwner? owner;

  @override
  State<_AnswerQuestionEditor> createState() => _AnswerQuestionEditorState();
}

class _AnswerQuestionEditorState extends State<_AnswerQuestionEditor> {
  late dynamic _value = _copyAnswerValue(widget.initialValue);

  bool get _complete => ZyraCompatibilityDraft._hasValue(_value);

  @override
  Widget build(BuildContext context) => _EditorScaffold(
    title: 'Edit answer',
    owner: widget.owner,
    bottom: _BottomSave(
      enabled: _complete,
      onPressed: () {
        if (_editorCurrent(context, widget.owner)) {
          Navigator.of(context).pop(_value);
        }
      },
    ),
    child: ListView(
      physics: const ScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      children: [
        Text(widget.question.prompt, style: ZyraText.smallTitle()),
        const SizedBox(height: 20),
        GenericSelectQuestionScreen(
          key: ValueKey('answer-options-${widget.question.responseKey}'),
          prompt: widget.question.prompt,
          options: widget.question.options,
          selectionType: widget.question.selectionType,
          initialValue: _copyAnswerValue(widget.initialValue),
          onChanged: (value) {
            if (mounted && _editorCurrent(context, widget.owner)) {
              setState(() => _value = _copyAnswerValue(value));
            }
          },
        ),
      ],
    ),
  );
}

class _PreferenceGroups extends StatefulWidget {
  const _PreferenceGroups({
    required this.draft,
    required this.onChanged,
    required this.plannedSpacing,
    required this.quickCheck,
    required this.openQuickCheck,
    this.owner,
    this.onPreferenceChanged,
    this.heading = const [],
  });

  final ZyraCompatibilityDraft draft;
  final VoidCallback onChanged;
  final bool plannedSpacing;
  final ZyraPreferenceQuickCheck? quickCheck;
  final bool openQuickCheck;
  final _CompatibilityPreviewOwner? owner;
  final VoidCallback? onPreferenceChanged;
  final List<Widget> heading;

  @override
  State<_PreferenceGroups> createState() => _PreferenceGroupsState();
}

class _PreferenceGroupsState extends State<_PreferenceGroups> {
  Future<void> _openCategory(OnboardingCategory category) async {
    if (!_editorCurrent(context, widget.owner)) return;
    await Navigator.of(context).push<void>(
      zyraLanguageMaterialRoute(
        sourceContext: context,
        builder: (_) => _PreferenceCategoryEditor(
          category: category,
          draft: widget.draft,
          owner: widget.owner,
          quickCheck: widget.quickCheck,
          onPreferenceChanged: widget.onPreferenceChanged,
        ),
      ),
    );
    if (mounted && _editorCurrent(context, widget.owner)) widget.onChanged();
  }

  @override
  void initState() {
    super.initState();
    if (widget.openQuickCheck && !widget.plannedSpacing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkNow());
    }
  }

  Future<void> _checkNow() async {
    if (!mounted || !_editorCurrent(context, widget.owner)) return;
    final quickCheck = widget.quickCheck;
    if (quickCheck == null) return;
    for (final question in quickCheck.questionsFor(widget.draft)) {
      if (quickCheck.optionsFor(question).isEmpty) continue;
      await _openPreferenceQuestion(
        context,
        widget.draft,
        question,
        widget.owner,
        quickCheck,
        onPreferenceChanged: widget.onPreferenceChanged,
      );
      if (mounted && _editorCurrent(context, widget.owner)) widget.onChanged();
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    final quickCheck = widget.quickCheck;
    final count = widget.plannedSpacing
        ? 0
        : quickCheck?.countForDraft(draft) ?? 0;
    final categories = chapter3Categories
        .where((category) => draft.preferenceQuestions(category).isNotEmpty)
        .toList();
    final gap = widget.plannedSpacing ? ZyraPreviewSpacing.cardToCard : 14.0;
    return ListView(
      physics: const ScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        ...widget.heading,
        if (count > 0) ...[
          _QuickCheckCard(
            count: count,
            onCheck: _checkNow,
            hasMissing: quickCheck!.hasMissing,
          ),
          const SizedBox(height: 14),
        ],
        _MeaningCard(),
        if (!widget.plannedSpacing || categories.isNotEmpty)
          SizedBox(height: gap),
        if (widget.plannedSpacing)
          _PreferenceRowsCard(
            key: const ValueKey('partner_preferences_areas_card'),
            children: [
              for (final category in categories)
                _PreferenceRow(
                  key: ValueKey('edit-preferences-${category.id}'),
                  label: category.name,
                  labelCopy: ZyraSourceCopy(category.name),
                  valueCopy: _preferenceCategoryCountCopy(draft, category),
                  value: _preferenceCategoryStatus(
                    draft,
                    category,
                  ).replaceFirst(' preferences set', ''),
                  onTap: () => _openCategory(category),
                ),
            ],
          )
        else
          for (final (index, category) in categories.indexed)
            _CategoryDoor(
              key: ValueKey('edit-preferences-${category.id}'),
              bottomGap: widget.plannedSpacing && index < categories.length - 1
                  ? ZyraPreviewSpacing.cardToCard
                  : 11,
              label: category.name,
              status: _preferenceCategoryStatus(draft, category),
              toCheck:
                  quickCheck?.countFor([
                    ...quickCheck.setupQuestionsFor(category),
                    ...draft.preferenceQuestions(category),
                  ]) ??
                  0,
              onTap: () async {
                if (!_editorCurrent(context, widget.owner)) return;
                await Navigator.of(context).push<void>(
                  zyraLanguageMaterialRoute(
                    sourceContext: context,
                    builder: (_) => _PreferenceCategoryEditor(
                      category: category,
                      draft: draft,
                      owner: widget.owner,
                      quickCheck: quickCheck,
                      onPreferenceChanged: widget.onPreferenceChanged,
                    ),
                  ),
                );
                if (context.mounted && _editorCurrent(context, widget.owner)) {
                  widget.onChanged();
                }
              },
            ),
      ],
    );
  }
}

class _PreferenceCategoryEditor extends StatefulWidget {
  const _PreferenceCategoryEditor({
    required this.category,
    required this.draft,
    this.owner,
    this.quickCheck,
    this.onPreferenceChanged,
  });

  final OnboardingCategory category;
  final ZyraCompatibilityDraft draft;
  final _CompatibilityPreviewOwner? owner;
  final ZyraPreferenceQuickCheck? quickCheck;
  final VoidCallback? onPreferenceChanged;

  @override
  State<_PreferenceCategoryEditor> createState() =>
      _PreferenceCategoryEditorState();
}

class _PreferenceCategoryEditorState extends State<_PreferenceCategoryEditor> {
  Widget _plannedRows(List<OnboardingQuestion> questions, bool setup) =>
      _PreferenceRowsCard(
        key: ValueKey(
          setup
              ? 'partner_preferences_setup_card'
              : 'partner_preferences_questions_card',
        ),
        children: [
          for (final question in questions)
            _PreferenceRow(
              key: ValueKey('edit-lights-${question.responseKey}'),
              label: question.prompt,
              labelCopy: ZyraSourceCopy(question.prompt),
              valueCopy: () {
                final values = setup
                    ? widget.quickCheck!.setup!.valuesFor(question)
                    : widget.draft.valuesFor(question);
                return values.isEmpty
                    ? const ZyraSourceCopy('Not set')
                    : ZyraSourceCopy.capture(
                        '{0} of {1}',
                        arguments: {
                          '0': values.length,
                          '1': question.options.length,
                        },
                      );
              }(),
              value: () {
                final values = setup
                    ? widget.quickCheck!.setup!.valuesFor(question)
                    : widget.draft.valuesFor(question);
                return values.isEmpty
                    ? 'Not set'
                    : '${values.length} of ${question.options.length}';
              }(),
              onTap: () async {
                await _openPreferenceQuestion(
                  context,
                  widget.draft,
                  question,
                  widget.owner,
                  widget.quickCheck,
                  onPreferenceChanged: widget.onPreferenceChanged,
                );
                if (mounted && _editorCurrent(context, widget.owner)) {
                  setState(() {});
                }
              },
            ),
        ],
      );

  Widget _plannedLabel(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 2, 2, 8),
    child: ZyraAppText(text, style: ZyraText.label()),
  );

  @override
  Widget build(BuildContext context) {
    final setupQuestions =
        widget.quickCheck?.setupQuestionsFor(widget.category) ??
        const <OnboardingQuestion>[];
    final questions = [
      ...setupQuestions,
      ...widget.draft.preferenceQuestions(widget.category),
    ];
    final scrollTitle =
        widget.onPreferenceChanged != null && _preferenceReadingLayout(context);
    if (widget.owner?.preview == true) {
      return _EditorScaffold(
        title: widget.category.name,
        owner: widget.owner,
        scrollTitle: scrollTitle,
        child: ListView(
          physics: const ScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 90),
          children: [
            if (scrollTitle) ...[
              Semantics(
                header: true,
                child: ZyraDeveloperTitle(
                  child: ZyraAppText(
                    widget.category.name,
                    style: ZyraText.heading(size: 28),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (setupQuestions.isNotEmpty) ...[
              _plannedLabel('FROM YOUR PROFILE SET-UP'),
              _plannedRows(setupQuestions, true),
              const SizedBox(height: 14),
              _plannedLabel('PARTNER PREFERENCES'),
            ],
            _plannedRows(
              widget.draft.preferenceQuestions(widget.category),
              false,
            ),
          ],
        ),
      );
    }
    return _EditorScaffold(
      title: widget.category.name,
      owner: widget.owner,
      scrollTitle: scrollTitle,
      child: ListView.builder(
        physics: const ScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 90),
        itemCount: questions.length + (scrollTitle ? 1 : 0),
        itemBuilder: (context, itemIndex) {
          if (scrollTitle && itemIndex == 0) {
            return Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 16),
              child: Semantics(
                header: true,
                child: ZyraDeveloperTitle(
                  child: ZyraAppText(
                    widget.category.name,
                    style: ZyraText.heading(size: 28),
                  ),
                ),
              ),
            );
          }
          final index = itemIndex - (scrollTitle ? 1 : 0);
          final question = questions[index];
          final isSetup = index < setupQuestions.length;
          final values = isSetup
              ? widget.quickCheck!.setup!.valuesFor(question)
              : widget.draft.valuesFor(question);
          final toCheck = widget.quickCheck?.optionsFor(question).length ?? 0;
          final door = _QuestionDoor(
            key: ValueKey('edit-lights-${question.responseKey}'),
            question: question.prompt,
            value: toCheck > 0
                ? '$toCheck to check'
                : values.isEmpty
                ? 'Not set'
                : '${values.length} of ${question.options.length} set',
            needsCheck: toCheck > 0,
            onTap: () async {
              await _openPreferenceQuestion(
                context,
                widget.draft,
                question,
                widget.owner,
                widget.quickCheck,
                onPreferenceChanged: widget.onPreferenceChanged,
              );
              if (mounted &&
                  context.mounted &&
                  _editorCurrent(context, widget.owner)) {
                setState(() {});
              }
            },
          );
          if (setupQuestions.isEmpty ||
              (index != 0 && index != setupQuestions.length)) {
            return door;
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(2, isSetup ? 2 : 14, 2, 8),
                child: ZyraAppText(
                  isSetup ? 'FROM YOUR PROFILE SET-UP' : 'PARTNER PREFERENCES',
                  style: ZyraText.label(),
                ),
              ),
              door,
            ],
          );
        },
      ),
    );
  }
}

Future<void> _openPreferenceQuestion(
  BuildContext context,
  ZyraCompatibilityDraft draft,
  OnboardingQuestion question,
  _CompatibilityPreviewOwner? owner,
  ZyraPreferenceQuickCheck? quickCheck, {
  VoidCallback? onPreferenceChanged,
}) async {
  if (!_editorCurrent(context, owner)) return;
  final result = await Navigator.of(context).push<_PreferenceEditResult>(
    zyraLanguageMaterialRoute(
      sourceContext: context,
      builder: (_) => _PreferenceQuestionEditor(
        question: question,
        draft: draft,
        owner: owner,
        quickCheck: quickCheck,
        onPreferenceChanged: onPreferenceChanged,
      ),
    ),
  );
  if (result == null ||
      !context.mounted ||
      !_editorCurrent(context, owner) ||
      quickCheck?.isSetup(question) == true) {
    return;
  }
  draft.savePreferenceQuestion(question, result.values, result.hard);
}

class _PreferenceEditResult {
  const _PreferenceEditResult(this.values, this.hard);

  final Map<String, TrafficLight> values;
  final Set<String> hard;
}

class _PreferenceQuestionEditor extends StatefulWidget {
  const _PreferenceQuestionEditor({
    required this.question,
    required this.draft,
    this.owner,
    this.quickCheck,
    this.onPreferenceChanged,
  });

  final OnboardingQuestion question;
  final ZyraCompatibilityDraft draft;
  final _CompatibilityPreviewOwner? owner;
  final ZyraPreferenceQuickCheck? quickCheck;
  final VoidCallback? onPreferenceChanged;

  @override
  State<_PreferenceQuestionEditor> createState() =>
      _PreferenceQuestionEditorState();
}

class _PreferenceQuestionEditorState extends State<_PreferenceQuestionEditor> {
  bool get _setup => widget.quickCheck?.isSetup(widget.question) == true;
  late Map<String, TrafficLight> _values = Map.of(
    _setup
        ? widget.quickCheck!.setup!.valuesFor(widget.question)
        : widget.draft.valuesFor(widget.question),
  );
  late Set<String> _hard = Set.of(
    widget.draft.hardRequirementsFor(widget.question),
  );
  bool _confirming = false;

  bool _scrollTitle(BuildContext context) =>
      widget.onPreferenceChanged != null && _preferenceReadingLayout(context);

  bool get _complete =>
      (widget.owner?.preview == true ||
          (widget.quickCheck?.optionsFor(widget.question).isEmpty ?? true)) &&
      widget.question.options.every(_values.containsKey);

  void _publishPreferenceChange() {
    if (widget.onPreferenceChanged == null ||
        _setup ||
        !mounted ||
        !_editorCurrent(context, widget.owner)) {
      return;
    }
    // The shared light control reports its light map before its hard-choice
    // map. Publish one coherent snapshot even when a red light turns green.
    _hard.removeWhere((option) => _values[option] != TrafficLight.red);
    if (mapEquals(widget.draft.valuesFor(widget.question), _values) &&
        setEquals(widget.draft.hardRequirementsFor(widget.question), _hard)) {
      return;
    }
    widget.draft.savePreferenceQuestion(widget.question, _values, _hard);
    widget.onPreferenceChanged!();
  }

  Future<bool> _reconfirm(String option, TrafficLight light) async {
    final quickCheck = widget.quickCheck;
    if (quickCheck == null ||
        _confirming ||
        !_editorCurrent(context, widget.owner)) {
      return false;
    }
    setState(() => _confirming = true);
    final wasFlagged = quickCheck.optionsFor(widget.question).contains(option);
    try {
      await quickCheck.check(widget.question, option, light);
      if (widget.owner?.alive == false) return false;
      if (!_setup && widget.owner?.preview != true) {
        widget.draft.applyConfirmedPreference(widget.question, option, light);
      }
      if (!mounted || !_editorCurrent(context, widget.owner)) return false;
      if (widget.owner?.preview != true &&
          wasFlagged &&
          quickCheck.optionsFor(widget.question).isEmpty) {
        final left = quickCheck.countForDraft(widget.draft);
        _message(
          left == 0 ? 'All checked. Thank you.' : 'Saved. $left left to check.',
          confirmed: true,
        );
      }
      return true;
    } catch (_) {
      if (mounted && _editorCurrent(context, widget.owner)) {
        _message(
          'Your changes could not be saved. Please try again.',
          copy: const ZyraSourceCopy(
            'Your changes could not be saved. Please try again.',
          ),
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _confirming = false);
    }
  }

  void _message(String text, {bool confirmed = false, ZyraSourceCopy? copy}) {
    if (confirmed) {
      showZyraPreferenceToast(context, copy?.display(context) ?? text);
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(copy?.display(context) ?? text)));
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_confirming,
    child: _EditorScaffold(
      title: 'Partner preference',
      owner: widget.owner,
      allowBack: !_confirming,
      scrollTitle: _scrollTitle(context),
      bottom: _BottomSave(
        enabled: _complete && !_confirming,
        onPressed: () {
          if (!_confirming && _editorCurrent(context, widget.owner)) {
            Navigator.of(
              context,
            ).pop(_PreferenceEditResult(Map.from(_values), Set.from(_hard)));
          }
        },
      ),
      child: ListView(
        physics: const ScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
        children: [
          if (_scrollTitle(context)) ...[
            Semantics(
              header: true,
              child: ZyraDeveloperTitle(
                child: ZyraAppText(
                  ZyraPlannedCopy.k2a3851bb1170,
                  style: ZyraText.heading(size: 28),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(
            (widget.owner?.preview == true
                ? zyraAppCopy(context, widget.question.prompt)
                : widget.question.prompt),
            style: (widget.owner?.preview == true
                ? zyraAppReadingStyle(
                    context,
                    (ZyraText.smallTitle()),
                    text: ((widget.owner?.preview == true
                        ? zyraAppCopy(context, widget.question.prompt)
                        : widget.question.prompt)),
                  )
                : (ZyraText.smallTitle())),
          ),
          const SizedBox(height: 20),
          TrafficLightQuestionScreen(
            copyText: widget.owner?.preview == true
                ? (context, source, arguments) => zyraAppCopy(
                    context,
                    source,
                    arguments: arguments.map(
                      (name, value) =>
                          MapEntry(name, zyraAppArgument(context, value)),
                    ),
                  )
                : null,
            key: ValueKey('edit-preference-${widget.question.responseKey}'),
            yourAnswer: '',
            yourAnswers: _asStringSet(
              widget.draft.answers[widget.question.responseKey],
            ),
            options: widget.question.options,
            hardRequirementSupported: widget.question.hardRequirementSupported,
            initialValues: _values,
            initialHardRequirement: _hard,
            optionsToCheck: widget.owner?.preview == true
                ? const {}
                : widget.quickCheck?.optionsFor(widget.question) ?? const {},
            missingOptions: widget.owner?.preview == true
                ? const {}
                : widget.quickCheck?.missingOptionsFor(widget.question) ??
                      const {},
            confirmEveryTap: _setup,
            confirming: _confirming,
            onReconfirm: widget.owner?.preview == true && !_setup
                ? null
                : _reconfirm,
            onChanged: (values) {
              if (mounted && _editorCurrent(context, widget.owner)) {
                setState(() => _values = Map.from(values));
                _publishPreferenceChange();
              }
            },
            onHardRequirementChanged: (values) {
              if (mounted && _editorCurrent(context, widget.owner)) {
                setState(() => _hard = Set.from(values));
                _publishPreferenceChange();
              }
            },
          ),
        ],
      ),
    ),
  );
}

class _HardRequirementsEditor extends StatelessWidget {
  const _HardRequirementsEditor({
    required this.draft,
    required this.onChanged,
    this.owner,
  });

  final ZyraCompatibilityDraft draft;
  final VoidCallback onChanged;
  final _CompatibilityPreviewOwner? owner;

  @override
  Widget build(BuildContext context) {
    final eligible = <(OnboardingCategory, OnboardingQuestion, List<String>)>[];
    for (final category in chapter3Categories) {
      for (final question in draft.preferenceQuestions(category)) {
        if (!question.hardRequirementSupported) continue;
        final reds = question.options
            .where(
              (option) =>
                  draft.preferences[question.responseKey]?[option] ==
                  TrafficLight.red,
            )
            .toList(growable: false);
        if (reds.isNotEmpty) eligible.add((category, question, reds));
      }
    }

    if (eligible.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(34),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.gpp_good_outlined,
                size: 30,
                color: ZyraColors.ink(0.42),
              ),
              const SizedBox(height: 14),
              Text('No hard requirements', style: ZyraText.smallTitle()),
              const SizedBox(height: 8),
              Text(
                'First mark an answer Not for me in Partner preferences. You can then decide here whether it must block an introduction.',
                textAlign: TextAlign.center,
                style: ZyraText.subtext(size: 13),
              ),
            ],
          ),
        ),
      );
    }

    final children = <Widget>[];
    String? previousCategory;
    for (final item in eligible) {
      if (previousCategory != item.$1.id) {
        if (previousCategory != null) children.add(const SizedBox(height: 18));
        children
          ..add(
            Text(
              item.$1.name.toUpperCase(),
              style: ZyraText.chapterLabel(color: ZyraColors.ink(0.54)),
            ),
          )
          ..add(const SizedBox(height: 10));
        previousCategory = item.$1.id;
      }
      final question = item.$2;
      final selected =
          draft.hardRequirements[question.responseKey] ?? const <String>{};
      children
        ..add(
          _HardQuestionCard(
            question: question,
            redOptions: item.$3,
            selected: selected,
            onToggle: (option) {
              if (!_editorCurrent(context, owner)) return;
              final next = Set<String>.from(selected);
              if (!next.remove(option)) next.add(option);
              if (next.isEmpty) {
                draft.hardRequirements.remove(question.responseKey);
              } else {
                draft.hardRequirements[question.responseKey] = next;
              }
              onChanged();
            },
          ),
        )
        ..add(const SizedBox(height: 12));
    }
    return ListView(
      physics: const ScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: children,
    );
  }
}

class _HardQuestionCard extends StatelessWidget {
  const _HardQuestionCard({
    required this.question,
    required this.redOptions,
    required this.selected,
    required this.onToggle,
  });

  final OnboardingQuestion question;
  final List<String> redOptions;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) => ZyraFloatingSurface(
    radius: 16,
    child: Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: ZyraColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ZyraColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question.prompt, style: ZyraText.mainText()),
          const SizedBox(height: 12),
          for (final option in redOptions)
            InkWell(
              key: ValueKey('hard-option-${question.responseKey}-$option'),
              onTap: ZyraTapFeedback.onTap(context, () => onToggle(option)),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      selected.contains(option)
                          ? Icons.check_box_rounded
                          : Icons.check_box_outline_blank_rounded,
                      size: 19,
                      color: selected.contains(option)
                          ? ZyraColors.negativeRed
                          : ZyraColors.ink(0.50),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(option, style: ZyraText.subtext(size: 13)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// LOCK30 V6: one Settings-style surface per list, with the count on the right.
class _PreferenceRowsCard extends StatelessWidget {
  const _PreferenceRowsCard({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ZyraFloatingSurface(
    radius: ZyraCardMetrics.floatingRadius,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      decoration: BoxDecoration(
        color: ZyraColors.cardSurface,
        borderRadius: BorderRadius.circular(ZyraCardMetrics.floatingRadius),
        border: Border.all(color: ZyraColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, row) in children.indexed) ...[
            if (index > 0)
              Divider(height: 1, thickness: 1, color: ZyraColors.surfaceBorder),
            row,
          ],
        ],
      ),
    ),
  );
}

class _PreferenceRow extends StatelessWidget {
  const _PreferenceRow({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.labelCopy,
    this.valueCopy,
  });
  final String label, value;
  final ZyraSourceCopy? labelCopy, valueCopy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: ZyraTapFeedback.onTap(context, onTap),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child:
              box.maxWidth < 280 &&
                  MediaQuery.textScalerOf(context).scale(14) > 20
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      labelCopy?.display(context) ?? label,
                      style: ZyraText.mainText().copyWith(height: 1.35),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          valueCopy?.display(context) ?? value,
                          style: ZyraText.helper(),
                        ),
                        const SizedBox(width: 10),
                        Icon(
                          Icons.chevron_right,
                          size: 18,
                          color: ZyraColors.foreground.withValues(alpha: .3),
                        ),
                      ],
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: Text(
                        labelCopy?.display(context) ?? label,
                        style: ZyraText.mainText().copyWith(height: 1.35),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: box.maxWidth * .4),
                      child: Text(
                        valueCopy?.display(context) ?? value,
                        textAlign: TextAlign.end,
                        style: ZyraText.helper(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: ZyraColors.foreground.withValues(alpha: .3),
                    ),
                  ],
                ),
        ),
      ),
    ),
  );
}

const _quickCheckInk = Color(0xFF845F24);

class _QuickCheckCard extends StatelessWidget {
  const _QuickCheckCard({
    required this.count,
    required this.onCheck,
    required this.hasMissing,
  });

  final int count;
  final VoidCallback onCheck;
  final bool hasMissing;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: ZyraColors.cardSurface,
      borderRadius: BorderRadius.circular(ZyraCardMetrics.floatingRadius),
      border: Border.all(color: ZyraColors.surfaceBorder),
      boxShadow: ZyraColors.cardShadows,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ZyraAppText('QUICK CHECK', style: ZyraText.label()),
        const SizedBox(height: 6),
        Text(
          '$count ${count == 1 ? 'answer' : 'answers'} to check',
          style: ZyraText.smallTitle(),
        ),
        if (!hasMissing) ...[
          const SizedBox(height: 4),
          Text.rich(
            zyraAppRichCopy(
              context,
              'The amber light now means {meaning}. Tap a light again on each one, even if it stays amber, so it counts.',
              highlighted: {
                'meaning': ZyraRichCopyPart(
                  '“Open to this”',
                  style: ZyraText.subtext(
                    size: 13,
                  ).copyWith(fontWeight: FontWeight.w500),
                ),
              },
              style: ZyraText.subtext(size: 13),
            ),
            style: ZyraText.subtext(size: 13),
          ),
        ],
        const SizedBox(height: 12),
        FilledButton(
          key: const ValueKey('partner-preferences-check-now'),
          onPressed: ZyraTapFeedback.onTap(context, onCheck),
          style: ZyraButtonStyle.inCard(
            FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              backgroundColor: ZyraColors.ivoryTop,
              foregroundColor: ZyraColors.espresso,
            ),
          ),
          child: const ZyraAppText('Check now'),
        ),
      ],
    ),
  );
}

class _MeaningCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ZyraFloatingSurface(
    radius: 16,
    child: Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: ZyraColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ZyraColors.surfaceBorder),
      ),
      child: const Row(
        children: [
          Expanded(
            child: _LightMeaning(
              color: ZyraColors.positiveGreen,
              label: 'Prefer',
            ),
          ),
          Expanded(
            child: _LightMeaning(
              color: ZyraColors.journeyGold,
              label: 'Open to this',
            ),
          ),
          Expanded(
            child: _LightMeaning(
              color: ZyraColors.negativeRed,
              label: 'Not for me',
            ),
          ),
        ],
      ),
    ),
  );
}

class _LightMeaning extends StatelessWidget {
  const _LightMeaning({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(height: 6),
      ZyraAppText(label, style: ZyraText.detail()),
    ],
  );
}

class _CategoryDoor extends StatelessWidget {
  const _CategoryDoor({
    super.key,
    required this.label,
    required this.status,
    required this.onTap,
    this.bottomGap = 11,
    this.toCheck = 0,
  });

  final String label;
  final String status;
  final VoidCallback onTap;
  final double bottomGap;
  final int toCheck;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: bottomGap),
    child: ZyraFloatingSurface(
      radius: 16,
      child: Material(
        color: ZyraColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: ZyraColors.surfaceBorder),
          ),
          child: InkWell(
            onTap: ZyraTapFeedback.onTap(context, onTap),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(15, 14, 12, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: ZyraText.body(size: 14)),
                        const SizedBox(height: 4),
                        Text.rich(
                          TextSpan(
                            children: [
                              if (toCheck > 0)
                                TextSpan(
                                  text: '$toCheck to check',
                                  style: ZyraText.subtext(
                                    size: 12,
                                    color: _quickCheckInk,
                                  ),
                                ),
                              TextSpan(
                                text: toCheck > 0
                                    ? ' · ${status.replaceFirst(' preferences set', ' set')}'
                                    : status,
                              ),
                            ],
                          ),
                          style: ZyraText.detail(),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 19,
                    color: ZyraColors.ink(0.48),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _QuestionDoor extends StatelessWidget {
  const _QuestionDoor({
    super.key,
    required this.question,
    required this.value,
    required this.onTap,
    this.needsCheck = false,
  });

  final String question;
  final String value;
  final VoidCallback onTap;
  final bool needsCheck;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: ZyraFloatingSurface(
      radius: 16,
      child: Material(
        color: ZyraColors.cardSurface,
        borderRadius: BorderRadius.circular(ZyraCardMetrics.tileRadius),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ZyraCardMetrics.tileRadius),
            border: Border.all(color: ZyraColors.surfaceBorder),
          ),
          child: InkWell(
            onTap: ZyraTapFeedback.onTap(context, onTap),
            borderRadius: BorderRadius.circular(ZyraCardMetrics.tileRadius),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(question, style: ZyraText.mainText()),
                        const SizedBox(height: 6),
                        Text(
                          value,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: ZyraText.subtext(
                            size: 12,
                            color: needsCheck
                                ? _quickCheckInk
                                : value == 'Not answered'
                                ? ZyraColors.negativeRed
                                : ZyraColors.ink(0.58),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: ZyraColors.ink(0.44),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _EditorScaffold extends StatelessWidget {
  const _EditorScaffold({
    required this.title,
    required this.child,
    this.bottom,
    this.owner,
    this.allowBack = true,
    this.scrollTitle = false,
  });

  final String title;
  final Widget child;
  final Widget? bottom;
  final _CompatibilityPreviewOwner? owner;
  final bool allowBack;
  final bool scrollTitle;

  @override
  Widget build(BuildContext context) => owner == null
      ? _buildScaffold(context)
      : AnimatedBuilder(
          animation: owner!,
          builder: (context, _) => _buildScaffold(context),
        );

  Widget _buildScaffold(BuildContext context) {
    if (owner != null && !owner!.alive) {
      return SizedBox.shrink(
        key: ValueKey(
          owner!.preview
              ? 'compatibility_editor_preview_denied'
              : 'compatibility_editor_owner_unavailable',
        ),
      );
    }
    final preview = owner?.preview ?? false;
    final content = Stack(
      // The fixed footer keeps its box while its gold glow fades through
      // the bottom SafeArea instead of stopping at that painting boundary.
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: child),
        if (bottom != null)
          Positioned(left: 0, right: 0, bottom: 0, child: bottom!),
      ],
    );
    final page = Scaffold(
      backgroundColor: Colors.transparent,
      appBar: preview
          ? null
          : AppBar(
              automaticallyImplyLeading: owner == null && allowBack,
              leading: owner != null && Navigator.of(context).canPop()
                  ? BackButton(
                      onPressed: ZyraTapFeedback.onTap(
                        context,
                        allowBack
                            ? () {
                                if (_editorCurrent(context, owner) &&
                                    Navigator.of(context).canPop()) {
                                  Navigator.of(context).pop();
                                }
                              }
                            : null,
                      ),
                    )
                  : null,
              title: ZyraDeveloperTitle(
                child: Text(title, style: ZyraText.pageTitle()),
              ),
              iconTheme: IconThemeData(color: ZyraColors.ink(0.70)),
            ),
      body: Container(
        decoration: preview
            ? BoxDecoration(gradient: ZyraColors.genderGradient(owner!.gender))
            : ZyraAppGoldDecoration(
                gradient: ZyraColors.genderGradient(AppState.instance.gender),
              ),
        child: SafeArea(
          top: preview,
          bottom: !preview,
          child: preview
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!scrollTitle)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                        child: ZyraDeveloperTitle(
                          child: ZyraAppText(
                            title,
                            style: ZyraText.heading(size: 28),
                          ),
                        ),
                      ),
                    Expanded(child: content),
                  ],
                )
              : content,
        ),
      ),
    );
    if (!preview) return page;
    return ZyraPullDownBackScope(
      routeIdentity: (ModalRoute.of(context), owner),
      onBack: () {
        if (allowBack &&
            _editorCurrent(context, owner) &&
            Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      },
      enabled: allowBack && owner!.alive,
      child: page,
    );
  }
}

class _BottomSave extends StatelessWidget {
  const _BottomSave({required this.enabled, required this.onPressed});

  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => CustomPaint(
    key: const ValueKey('compatibility-editor-scroll-edge-fade'),
    // Continue the existing fade beneath the SafeArea. Painting clearance
    // does not change the footer box, hit area or scroll padding.
    painter: const _FooterFadePainter(),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
      child: SizedBox(
        width: double.infinity,
        child: ZyraFloatingSurface(
          radius: 999,
          gold: true,
          child: FilledButton(
            key: const ValueKey('question-save'),
            style: ZyraButtonStyle.main(
              FilledButton.styleFrom(
                backgroundColor: ZyraColors.ivoryTop,
                foregroundColor: ZyraColors.espresso,
              ),
            ),
            onPressed: ZyraTapFeedback.onTap(
              context,
              enabled ? onPressed : null,
            ),
            child: ZyraAppText(
              ZyraPlannedCopy.kba0b0418e3c3,
              style: ZyraText.button(size: 14, color: ZyraColors.espresso),
            ),
          ),
        ),
      ),
    ),
  );
}

class _FooterFadePainter extends CustomPainter {
  const _FooterFadePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        ZyraColors.ivoryBottom.withValues(alpha: 0),
        ZyraColors.ivoryBottom.withValues(alpha: 0.94),
      ],
    ).createShader(Offset.zero & size);
    canvas.drawRect(
      Rect.fromLTRB(0, 0, size.width, size.height + 64),
      Paint()..shader = shader,
    );
  }

  @override
  bool shouldRepaint(_FooterFadePainter oldDelegate) => false;
}

String _answerLabel(dynamic value) {
  if (value is List) return value.isEmpty ? 'Not answered' : value.join(', ');
  if (value == null || value.toString().trim().isEmpty) return 'Not answered';
  return value.toString();
}

Set<String> _asStringSet(dynamic value) {
  if (value is List) return value.map((item) => item.toString()).toSet();
  if (value == null) return const {};
  return {value.toString()};
}

ZyraSourceCopy _preferenceCategoryCountCopy(
  ZyraCompatibilityDraft draft,
  OnboardingCategory category,
) {
  final questions = draft.preferenceQuestions(category);
  final total = questions.fold<int>(
    0,
    (count, question) => count + question.options.length,
  );
  final answered = questions.fold<int>(
    0,
    (count, question) => count + draft.valuesFor(question).length,
  );
  return ZyraSourceCopy.capture(
    '{0} of {1}',
    arguments: {'0': answered, '1': total},
  );
}

String _preferenceCategoryStatus(
  ZyraCompatibilityDraft draft,
  OnboardingCategory category,
) {
  final questions = draft.preferenceQuestions(category);
  final total = questions.fold<int>(
    0,
    (count, question) => count + question.options.length,
  );
  final answered = questions.fold<int>(
    0,
    (count, question) => count + draft.valuesFor(question).length,
  );
  return '$answered of $total preferences set';
}
