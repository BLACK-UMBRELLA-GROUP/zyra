import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart'
    show TextStyle, TextSpan, FontWeight, Color, Locale;
import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:zyra/dev/zyra_app_copy.dart';
import 'package:zyra/dev/zyra_circle_sender_copy.dart';
import 'package:zyra/dev/zyra_language_controller.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:zyra/data/chapter3_categories.dart';
import 'package:zyra/data/help_content.dart';
import 'package:zyra/data/zyra_reference_data.dart';
import 'package:zyra/data/zyra_journey_stages.dart';
import 'package:zyra/data/journey_questions.dart';
import 'package:zyra/dev/zyra_legal_preview_content.dart';
import 'package:zyra/dev/zyra_one_journey_inside_content.dart';
import 'package:zyra/models/journey_bio.dart';
import 'package:zyra/models/zyra_compatibility_area.dart';
import 'package:zyra/services/zyra_family_messaging_service.dart';
import 'package:zyra/models/zyra_error_state.dart';
import 'package:zyra/services/zyra_photo_service.dart';
import 'package:zyra/services/zyra_profile_video_service.dart';

import 'support/line191_source_scan.dart';
import 'support/line191_source_banks.dart';
import 'package:zyra/theme/zyra_interaction_style.dart';

/// This is a source scan and pure-data check. It never renders pages or invokes
/// services, native translation, model downloads, signing or a device.
void main() {
  final source = Directory.current;
  Map<String, String>? latestSourceHashes;
  final english =
      (jsonDecode(File('lib/dev/l10n/en.json').readAsStringSync())
              as Map<String, dynamic>)
          .cast<String, String>();

  test(
    'source rich copy follows translated slot order and retains original member data',
    () {
      const key = '{member} reads {meaning}';
      const member = 'Language أحمد 27';
      const emphasis = TextStyle(
        fontWeight: FontWeight.w500,
        color: Color(0xff123456),
      );
      final recognizer = TapGestureRecognizer();
      addTearDown(recognizer.dispose);
      final arguments = {'member': member};
      final translations = {
        key: '{meaning} ثم {member}',
        'meaning': 'المعنى',
        member: 'This must never replace original member data',
      };
      String resolve(String source, Map<String, String> values) =>
          translations[source]!.replaceAllMapped(
            RegExp(r'\{(\w+)\}'),
            (match) => values[match[1]]!,
          );
      final span = zyraComposeRichCopy(
        key,
        arguments: arguments,
        highlighted: {
          'meaning': ZyraRichCopyPart(
            'meaning',
            style: emphasis,
            recognizer: recognizer,
          ),
        },
        style: const TextStyle(fontSize: 17),
        resolve: resolve,
      );
      expect(span.toPlainText(), 'المعنى ثم $member');
      expect((span.children!.first as TextSpan).style, emphasis);
      expect((span.children!.first as TextSpan).recognizer, same(recognizer));
      expect(span.style!.fontSize, 17);
      expect(arguments, {'member': member});
      expect(
        () => zyraComposeRichCopy(
          key,
          arguments: arguments,
          highlighted: const {'meaning': ZyraRichCopyPart('meaning')},
          resolve: (source, values) => source == 'meaning' ? 'المعنى' : member,
        ),
        throwsStateError,
      );
    },
  );

  test('Circle role projection only accepts the closed RPC source column', () {
    for (final value in [
      'Seeker',
      'Main Guardian',
      'Additional Guardian',
      'Former Guardian',
    ]) {
      expect(zyraCircleSenderRoleCopy(value)?.key, value);
    }
    expect(zyraCircleSenderRoleCopy('Language أحمد'), isNull);
    expect(zyraCircleSenderRoleCopy(null), isNull);
    expect(
      zyraCircleSenderPlaceholderCopy(
        senderId: 'original-id',
        name: 'Former Guardian',
        canonicalRole: 'Former Guardian',
      )?.key,
      'Former Guardian',
    );
    expect(
      zyraCircleSenderPlaceholderCopy(
        senderId: null,
        name: 'Deleted member',
        canonicalRole: null,
      )?.key,
      'Deleted member',
    );
    expect(
      zyraCircleSenderPlaceholderCopy(
        senderId: 'original-id',
        name: 'Former Guardian',
        canonicalRole: 'Seeker',
      ),
      isNull,
    );
    expect(
      zyraCircleSenderPlaceholderCopy(
        senderId: 'original-id',
        name: 'Former Guardian',
        canonicalRole: 'Original unknown role',
      ),
      isNull,
    );
    expect(
      zyraCircleSenderPlaceholderCopy(
        senderId: 'original-id',
        name: 'Deleted member',
        canonicalRole: null,
      ),
      isNull,
    );
    expect(
      zyraCircleSenderPlaceholderCopy(
        senderId: null,
        name: 'Language أحمد',
        canonicalRole: 'Original unknown role',
      ),
      isNull,
    );
  });

  test(
    'structured Circle dates retain source fallback and follow phone region',
    () async {
      await initializeDateFormatting();
      final date = DateTime(2026, 9, 19);
      final full = ZyraDateArgument(date, original: '19 Sep 2026');
      final month = ZyraDateArgument(
        date,
        original: '19 Sep',
        style: ZyraDateArgumentStyle.monthDay,
      );
      final day = ZyraDateArgument(
        date,
        original: '19',
        style: ZyraDateArgumentStyle.day,
      );
      const german = ZyraPhoneRegionFormat(Locale('de', 'DE'));
      const arabic = ZyraPhoneRegionFormat(Locale('ar', 'EG'));
      expect(full.value, same(date));
      expect(full.formatFor(german), german.date(date));
      expect(month.formatFor(german), german.monthDay(9, 19));
      expect(day.formatFor(arabic), arabic.number(19));
      expect(full.formatFor(null), '19 Sep 2026');
      const name = 'Language أحمد';
      final summary = ZyraSourceCopy.capture(
        '{0} & {1} · {2}–{3}',
        arguments: {'0': 'Adam', '1': name, '2': month, '3': full},
      );
      expect(summary.original, 'Adam & Language أحمد · 19 Sep–19 Sep 2026');
      expect(summary.arguments['1'], name);
    },
  );

  test(
    'copy scan ignores comment decoys and preserves Dart string boundaries',
    () {
      final scan = Scan('fixture.dart', r"""
// Text('Comment only');
/* nested /* Text('Another decoy') */ block */
class Page {
  static const caption = 'Source ' 'caption';
  Widget build(BuildContext context) => Column(children: [
    Text('Hello ${name ?? 'original'}'),
    Text(r'Raw $original'),
    Text('''A multiline
caption'''),
    Text('\u0048ello'),
    Text('A ${first}' ' B ${second}'),
    Text('$first$second'),
  ]);
}
""");
      final captions = scan.literals
          .where((r) => r['call'] == 'Text')
          .map((r) => r['template'])
          .toList();
      expect(captions, [
        'Hello {0}',
        r'Raw $original',
        'A multiline\ncaption',
        'Hello',
        'A {0} B {1}',
        '{0}{1}',
      ]);
      expect(scan.literals.last['placeholders'], ['first', 'second']);
      expect(scan.textSinks, hasLength(6));
      final fallback = Scan(
        'fallback.dart',
        "Text(sourceCopy ? zyraAppCopy(context, 'Read by') : 'Read by')",
      );
      final original = fallback.literals.last;
      expect(
        line191LocalizedFallback(original, const {}, const {
          'Read by': 'Read by',
        }),
        isTrue,
      );
      expect(
        line191LocalizedFallback(original, const {}, const {
          'Read by': 'Different',
        }),
        isFalse,
      );
      expect(
        line191TaggedSourceInput(
          "ready ? const ZyraSourceCopy('Ready') : ZyraSourceCopy.capture('Wait {0}', arguments: {'0':name})",
          const {},
        ),
        isTrue,
      );
      expect(
        line191TaggedSourceInput(
          "ready ? const ZyraSourceCopy('Ready') : name",
          const {},
        ),
        isFalse,
      );
      expect(line191TaggedSourceInput('name', const {'name'}), isTrue);
      expect(line191TaggedSourceInput("'Ready'", const {}), isFalse);
      expect(
        line191StaticCopyKeys(
          "kind == 'comparison' ? Copy.label : other ?? 'Fallback'",
          const {'Copy.label': 'Source'},
        ),
        ['Source', 'Fallback'],
      );
      expect(
        () => line191StaticCopyKeys(r"'Hello $name'", const {}),
        throwsFormatException,
      );
    },
  );

  test('literal forwarding through a new private helper stays in the gate', () {
    final raw = Scan(
      'fixture.dart',
      "class Page { Widget _caption(String label) => Text(label); Widget build() => _caption('New visible copy'); }",
    );
    expect(line191DirectHelperLiterals(raw).map((row) => row['template']), [
      'New visible copy',
    ]);
    final typed = Scan(
      'fixture.dart',
      "class Page { Widget _caption(String key) => ZyraAppText(key); Widget build() => _caption('Translated copy'); }",
    );
    expect(line191DirectHelperLiterals(typed), isEmpty);
    final member = Scan(
      'fixture.dart',
      "class Page { Widget _caption(String label) => Text(label); Widget build() => _caption(profile.firstName); }",
    );
    expect(line191DirectHelperLiterals(member), isEmpty);
  });

  test(
    'planned-app untranslated literal scan uses current source and reviewed boundaries',
    () {
      final inventory = line191Inventory(source);
      latestSourceHashes = inventory.hashes;
      expect(inventory.parseErrors, isEmpty);
      final exclusions =
          (jsonDecode(
                    File(
                      'test/support/line191_copy_exclusions.json',
                    ).readAsStringSync(),
                  )
                  as Map<String, dynamic>)['entries']
              as List;
      final missing = <Map<String, Object?>>[];
      final accepted = <Map<String, Object?>>[];
      final dynamicSinks = <Map<String, Object?>>[];
      final copyKeyFailures = <Map<String, Object?>>[];
      final helperFailures = <Map<String, Object?>>[];
      bool excluded(Map<String, Object?> row) => exclusions.any(
        (entry) =>
            entry['file'] == row['file'] &&
            entry['class'] == row['class'] &&
            entry['enclosing'] == row['enclosing'] &&
            entry['expression'] == row['source'],
      );
      bool words(String template) => RegExp(
        r'[A-Za-z\u0600-\u06ff]',
      ).hasMatch(template.replaceAll(RegExp(r'\{\w+\}'), ''));
      for (final entry in inventory.scans.entries) {
        if (line191DeveloperFiles.contains(entry.key)) continue;
        for (final row in [
          ...entry.value.literals,
          ...line191DirectHelperLiterals(entry.value),
        ]) {
          final call = row['call'];
          final named = (row['namedFields'] as List).cast<String>();
          final directText = {
            'Text',
            'SelectableText',
            'TextSpan',
          }.contains(call);
          final directField =
              (call == 'Semantics' &&
                  named.any(
                    {
                      'label',
                      'value',
                      'hint',
                      'increasedValue',
                      'decreasedValue',
                      'onTapHint',
                      'onLongPressHint',
                    }.contains,
                  )) ||
              (call == 'Tooltip' && named.contains('message')) ||
              ({
                    'IconButton',
                    'IconButton.filled',
                    'IconButton.filledTonal',
                    'IconButton.outlined',
                    'BackButton',
                    'CloseButton',
                    'PopupMenuButton',
                  }.contains(call) &&
                  named.contains('tooltip')) ||
              ({
                    'Icon',
                    'Image',
                    'Image.asset',
                    'Image.network',
                    'SemanticsService.announce',
                  }.contains(call) &&
                  named.contains('semanticLabel')) ||
              (call == 'InputDecoration' &&
                  named.any(
                    {
                      'hintText',
                      'labelText',
                      'helperText',
                      'errorText',
                    }.contains,
                  ));
          final helperForwarded =
              row['boundary'] ==
              'Literal forwarded by a private helper directly to Text';
          if (!directText && !directField && !helperForwarded) continue;
          final template = row['template'] as String;
          if (!words(template)) continue;
          if ((entry.key == 'lib/dev/zyra_draft_local_code_page.dart' &&
                  row['class'] == '_CodeBoxesState' &&
                  template == 'ZYRA') ||
              (entry.key == 'lib/dev/zyra_signup_preview.dart' &&
                  row['enclosing'] == 'signIn' &&
                  template == 'G')) {
            accepted.add({...row, 'boundary': 'Original brand artwork'});
            continue;
          }
          if (excluded(row)) {
            accepted.add({
              ...row,
              'boundary': 'Exact reviewed reader exclusion',
            });
            continue;
          }
          if (line191LocalizedFallback(row, inventory.generatedKeys, english)) {
            accepted.add({
              ...row,
              'boundary':
                  'Exact source-copy false fallback; same translated true branch',
            });
            continue;
          }
          missing.add(row);
        }
        for (final sink in entry.value.textSinks) {
          final expression = sink['expression'] as String;
          final key = inventory.generatedKeys[expression];
          if (sink['constructor'] == 'ZyraAppText' &&
              key != null &&
              !english.containsKey(key)) {
            copyKeyFailures.add({...sink, 'resolved_key': key});
          }
          if (sink['constructor'] != 'ZyraAppText' &&
              !expression.contains('zyraAppCopy(') &&
              !expression.contains('zyraAppRichCopy(')) {
            dynamicSinks.add(sink);
          }
        }
        for (final call in entry.value.calls) {
          final name = call['name'];
          final positional = (call['arguments'] as List)
              .cast<Map<String, Object?>>()
              .where((a) => a['name'] == null)
              .toList();
          final sourceProvider =
              entry.key == 'lib/dev/zyra_one_journey_concept_shell.dart' &&
              call['enclosing'] == '_journeyNextStep' &&
              name == 'display';
          final allArguments = (call['arguments'] as List)
              .cast<Map<String, Object?>>();
          final named = {
            for (final arg in allArguments)
              if (arg['name'] != null) arg['name'] as String: arg['expression'],
          };
          // Both role dashboards own localizable app copy. Their data objects
          // are not Text widgets and otherwise escape a literal sink check.
          if (name == 'ZyraFocusDashboard' &&
              entry.key.startsWith('lib/dev/') &&
              named['localizeCopy'] != 'true') {
            missing.add({
              'file': entry.key,
              ...call,
              'source': 'Dashboard must use localized title and shared labels',
            });
          }
          if (entry.key == 'lib/dev/zyra_one_journey_guardian_tabs.dart' &&
              const {'ZyraFocusTile', 'ZyraFocusItem', 'ZyraFocusChip'}
                  .contains(name)) {
            for (final field in const [
              'label', 'title', 'detail', 'status', 'actionLabel', 'secondaryLabel',
            ]) {
              final value = named[field] as String?;
              if (value != null &&
                  !value.contains('zyraAppCopy(') &&
                  !value.contains('ZyraSourceCopy.capture(')) {
                missing.add({
                  'file': entry.key,
                  ...call,
                  'source': value,
                  'field': field,
                });
              }
            }
          }
          final mainHeading =
              entry.key == 'lib/dev/zyra_one_journey_concept_shell.dart' &&
              name == '_mainHeading';
          final guardianTitle =
              entry.key == 'lib/dev/zyra_one_journey_guardian_tabs.dart' &&
              name == '_title';
          final familyNotice =
              entry.key ==
                  'lib/dev/zyra_planned_family_messaging_screens.dart' &&
              name == '_notice';
          final tabTitle =
              name == 'ZyraTabTitle' && named['localizeCopy'] == 'true';
          final index =
              sourceProvider ||
                  mainHeading ||
                  tabTitle ||
                  guardianTitle ||
                  familyNotice
              ? 0
              : {'zyraAppCopy', 'zyraAppRichCopy'}.contains(name)
              ? 1
              : {
                  'ZyraAppText',
                  'ZyraSourceCopy',
                  'ZyraSourceCopy.capture',
                  'ZyraRichCopyPart',
                }.contains(name)
              ? 0
              : -1;
          final keyArguments = <Map<String, Object?>>[
            if (entry.key == 'lib/dev/zyra_circle_discussion_archive.dart' &&
                name == '_milestone' &&
                positional.length > 1)
              positional[1],
            if (entry.key == 'lib/dev/zyra_one_journey_guardian_tabs.dart' &&
                name == '_quiet' &&
                positional.length > 1)
              ...positional.take(2),
            if (index >= 0 && positional.length > index) positional[index],
          ];
          if (entry.key == 'lib/dev/zyra_email_settings_preview.dart') {
            if ({'_sectionLabel', '_switchRow', '_fixedRow'}.contains(name) &&
                positional.isNotEmpty) {
              keyArguments.add(positional.first);
            }
            if (name == '_fixedRow' && positional.length > 1) {
              keyArguments.add(positional[1]);
            }
            if (name == '_switchRow') {
              keyArguments.addAll(
                allArguments.where((arg) => arg['name'] == 'detail'),
              );
            }
          }
          if (entry.key == 'lib/dev/zyra_profile_small_pages_preview.dart') {
            if ({'_Caption', '_Intro', '_SectionLabel'}.contains(name) &&
                positional.isNotEmpty) {
              keyArguments.add(positional.first);
            }
            final field = switch (name) {
              '_Page' => 'title',
              '_ListSection' => 'heading',
              '_Action' when !named.containsKey('labelCopy') => 'label',
              _ => null,
            };
            if (field != null) {
              keyArguments.addAll(
                allArguments.where((arg) => arg['name'] == field),
              );
            }
          }
          final sourceFields = switch (name) {
            'ZyraFieldError' ||
            'ZyraErrorBanner' ||
            'ZyraDisabledHint' => const {'message'},
            'ZyraEmptyState' => const {'title', 'message', 'ctaLabel'},
            'ZyraAddCircle' ||
            'ZyraLoading' ||
            'ZyraLoading.fullScreen' => const {'label'},
            'ZyraReferenceLabel' => const {'prefix'},
            'showZyraConfirm' ||
            'ZyraConfirmSheet' ||
            'ZyraConfirmActions' ||
            '_confirmConceptAction' => const {
              'title',
              'body',
              'primaryLabel',
              'secondaryLabel',
            },
            _ => const <String>{},
          };
          if (named['sourceCopy'] == 'true') {
            keyArguments.addAll(
              allArguments.where((arg) => sourceFields.contains(arg['name'])),
            );
          }
          if ({'_DecisionAction', '_BriefingStep'}.contains(name) &&
              entry.key ==
                  'lib/dev/zyra_one_journey_journey_presentation.dart') {
            keyArguments.addAll(
              allArguments.where((arg) => arg['name'] == 'label'),
            );
          }
          if (name == 'ZyraProfileDetailsPage') {
            // The callee declares locationLabel as a source fact-caption key.
            // Profile city and all other model values remain original data.
            keyArguments.addAll(
              allArguments.where((arg) => arg['name'] == 'locationLabel'),
            );
          }
          // Request history and the sample archive supply both display fields
          // to the same localized empty state, including both conditional arms.
          if (name == 'ZyraRequestActivityEmpty') {
            keyArguments.addAll(
              allArguments.where(
                (arg) => arg['name'] == 'title' || arg['name'] == 'message',
              ),
            );
          }
          if (name == 'ZyraSettingsRow') {
            keyArguments.addAll(
              allArguments.where((arg) => arg['name'] == 'label'),
            );
          }
          for (final argument in keyArguments) {
            final expression = argument['expression'] as String;
            try {
              for (final key in line191StaticCopyKeys(
                expression,
                inventory.generatedKeys,
              )) {
                if (key.isNotEmpty && !english.containsKey(key)) {
                  copyKeyFailures.add({
                    'file': entry.key,
                    ...call,
                    'resolved_key': key,
                  });
                }
              }
            } on FormatException catch (error) {
              copyKeyFailures.add({
                'file': entry.key,
                ...call,
                'expression': expression,
                'reason': error.message,
              });
            }
          }
        }
      }
      const mainSource = 'lib/dev/zyra_one_journey_concept_shell.dart';
      final main = inventory.scans[mainSource]!;
      final originalInputs =
          (jsonDecode(
                    File(
                      'test/support/line191_helper_raw_inputs.json',
                    ).readAsStringSync(),
                  )
                  as Map<String, dynamic>)['entries']
              as List;
      for (final call in main.calls) {
        final name = call['name'];
        if (!{
          '_heading',
          '_eyebrow',
          '_title',
          '_body',
          '_button',
          '_connectionAction',
        }.contains(name)) {
          continue;
        }
        final positional = (call['arguments'] as List)
            .cast<Map<String, Object?>>()
            .where((a) => a['name'] == null)
            .toList();
        final slots = {'_button', '_connectionAction'}.contains(name)
            ? [1]
            : name == '_heading'
            ? [0, 1]
            : [0];
        for (final slot in slots) {
          if (positional.length <= slot) continue;
          final expression = positional[slot]['expression'] as String;
          if (call['enclosing'] == name &&
              RegExp(r'^Object \w+$').hasMatch(expression)) {
            continue;
          }
          final original = <String>{
            for (final input in originalInputs)
              if (input['helper'] == name &&
                  input['enclosing'] == call['enclosing'] &&
                  input['argument'] == slot)
                input['expression'] as String,
          };
          if (!line191TaggedSourceInput(expression, original)) {
            helperFailures.add({
              'file': mainSource,
              ...call,
              'argument': slot,
              'expression': expression,
            });
          }
        }
      }
      const guardianSource = 'lib/dev/zyra_one_journey_guardian_tabs.dart';
      for (final call in inventory.scans[guardianSource]!.calls) {
        final name = call['name'];
        if (!{'_text', '_button'}.contains(name)) continue;
        final args = (call['arguments'] as List).cast<Map<String, Object?>>();
        final positional = args.where((arg) => arg['name'] == null).toList();
        if (positional.isEmpty) continue;
        final expression = positional.first['expression'] as String;
        if (call['enclosing'] == name &&
            RegExp(r'^(Object text|String label)$').hasMatch(expression)) {
          continue;
        }
        if (name == '_text') {
          final forwarding = switch (call['enclosing']) {
            '_tile' => const {
              'title',
              'detail',
            }, // Both parameters are ZyraSourceCopy.
            '_switcher' => const {
              'text',
            }, // Original Seeker name, source prefix removed.
            '_familyField' => const {
              'original',
            }, // Optional-copy fallback preserves original caller data.
            _ => const <String>{},
          };
          if (expression == "'›'" ||
              line191TaggedSourceInput(expression, forwarding)) {
            continue;
          }
        } else {
          final metadata = args
              .where((arg) => arg['name'] == 'copy')
              .firstOrNull;
          if (metadata != null &&
              line191TaggedSourceInput(
                metadata['expression'] as String,
                call['enclosing'] == '_familyAnswerPair'
                    ? const {'declineCopy', 'acceptCopy'}
                    : const {},
              )) {
            continue;
          }
          if (call['enclosing'] == '_familyConnectionCard' &&
              expression == r'demo.$1') {
            continue;
          }
        }
        helperFailures.add({
          'file': guardianSource,
          ...call,
          'expression': expression,
          'boundary':
              'Guardian helper requires explicit source metadata or exact original-data forwarding',
        });
      }
      for (final literal in main.literals.where(
        (l) => {'_stateLabel', '_accountActionLabel'}.contains(l['enclosing']),
      )) {
        final value = literal['value'] as String?;
        if (value != null && value.isNotEmpty && !english.containsKey(value)) {
          copyKeyFailures.add({
            ...literal,
            'resolved_key': value,
            'boundary': 'Closed source enum display provider',
          });
        }
      }
      final out = Directory('build/line191-translation-rtl/source_scan')
        ..createSync(recursive: true);
      void receipt(String name, Object value) =>
          File('${out.path}/$name.json').writeAsStringSync(
            '${const JsonEncoder.withIndent('  ').convert(value)}\n',
          );
      receipt('INVENTORY', {
        'timestamp': DateTime.now().toUtc().toIso8601String(),
        'method':
            'Fresh Dart lexical import closure; no render. Exact shared roots; source hashes; raw text/semantics/input literals and explicit key references.',
        'roots': line191CopyRoots,
        'files': inventory.hashes,
        'raw_literal_failures': missing,
        'copy_key_failures': copyKeyFailures,
        'source_helper_failures': helperFailures,
        'reviewed_exclusions': accepted,
        'dynamic_sink_count': dynamicSinks.length,
        'dynamic_sink_limit':
            'References require the controlled-data/reader tests; an arbitrary expression is never automatically translated.',
      });
      receipt('DYNAMIC_SINKS', dynamicSinks);
      receipt('SOURCE_HELPER_FAILURES', helperFailures);
      receipt('SOURCE_HELPER_CALLS', [
        for (final call
            in inventory
                .scans['lib/dev/zyra_one_journey_concept_shell.dart']!
                .calls)
          if ({
            '_heading',
            '_eyebrow',
            '_title',
            '_body',
            '_button',
            '_connectionAction',
          }.contains(call['name']))
            call,
      ]);
      receipt('SOURCE_HELPER_LITERALS', [
        for (final literal
            in inventory
                .scans['lib/dev/zyra_one_journey_concept_shell.dart']!
                .literals)
          if ({
            '_heading',
            '_eyebrow',
            '_title',
            '_body',
            '_button',
            '_connectionAction',
          }.contains(literal['call']))
            literal,
      ]);
      expect(
        copyKeyFailures,
        isEmpty,
        reason: 'Explicit planned-app copy key absent from English catalog',
      );
      expect(
        missing
            .map(
              (r) =>
                  '${r['file']}:${r['line']} ${r['class']}.${r['enclosing']}: ${r['source']}',
            )
            .toList(),
        isEmpty,
        reason:
            'Untranslated literal; use an explicit app-copy key or prove the exact excluded reader',
      );
      expect(
        helperFailures,
        isEmpty,
        reason:
            'A source helper input needs explicit metadata or an exact original-data reader contract',
      );
    },
  );

  test(
    'current controlled source data has catalog keys without rewriting stored answers',
    () {
      final missing = <String>[];
      final controlledKeys = <Map<String, String>>[];
      void key(String value, String reader) {
        if (value.isNotEmpty) {
          controlledKeys.add({'key': value, 'reader': reader});
        }
        if (value.isNotEmpty && !english.containsKey(value)) {
          missing.add('$reader: $value');
        }
      }

      for (final category in chapter3Categories) {
        // The member's own questions include those with no partner setting
        // (such as ch3_q19). Eligibility for Chapter 4 must not hide their copy.
        if (category.questions.isEmpty) continue;
        key(category.name, 'Chapter 3 category');
        for (final question in category.questions) {
          key(question.prompt, 'Chapter 3 ${question.id}');
          for (final option in question.options) {
            key(option, 'Chapter 3 option ${question.id}');
          }
        }
      }
      final boundedBanks = line191ControlledBanks(source);
      for (final bank in boundedBanks) {
        key(bank['key']!, bank['bank']!);
      }
      for (final level in ZyraHapticLevel.values) {
        key(level.label, 'Haptic level label');
      }
      for (final kind in ['seeker', 'guardian', 'unknown']) {
        for (final main in [false, true]) {
          key(
            ZyraFamilyCircleParticipant(
              userId: 'original-id',
              firstName: 'Language',
              memberRole: kind,
              isMainGuardian: main,
              isCurrentUser: false,
            ).roleLabel,
            'Closed Circle participant role',
          );
        }
      }
      for (final stage in ZyraJourneyStages.previewAll) {
        key(stage.label, 'Journey stage label');
        key(stage.introduction, 'Journey stage introduction');
        if (stage.arrivalTitle case final title?) {
          key(title, 'Journey stage arrival title');
        }
        if (stage.guidingQuestion case final question?) {
          key(question, 'Journey guiding question');
        }
        if (stage.supportingLine case final line?) {
          key(line, 'Journey supporting line');
        }
        key(stage.completionHeading, 'Journey completion heading');
        key(stage.completionLine, 'Journey completion line');
      }
      for (final question in [
        ...JourneyQuestions.waliToSeeker,
        ...JourneyQuestions.phase1,
        ...JourneyQuestions.phase2,
        ...JourneyQuestions.phase3,
      ]) {
        key(question.text, 'Family-stage question');
      }
      key(
        ZyraJourneyStages.familyReviewOverride,
        'Journey family-review ribbon',
      );
      // LOCK 53 displays its own wording for the storage-compatible IDs.
      // Sample answers represent members' writing and stay in their own words.
      for (final stage in [4, 5, 6, 7]) {
        key(ZyraInsideContent.guidingPrompt(stage), 'Journey guiding prompt');
        key(ZyraInsideContent.nextStageName(stage), 'Journey next stage');
      }
      for (final question in [
        for (final stage in [4, 5, 6, 7]) ...ZyraInsideContent.questions(stage),
        ...ZyraInsideContent.familyResponses,
      ]) {
        key(question.topic, 'Journey topic ${question.id}');
        for (final child in ['son', 'daughter', 'son or daughter']) {
          key(question.questionText(child: child), 'Journey ${question.id}');
        }
      }
      for (final area in ZyraCompatibilityArea.values) {
        key(area.label, 'Compatibility sample area');
      }
      for (final band in ZyraCompatibilityBand.values) {
        key(band.label, 'Compatibility sample band');
      }
      for (final kind in ZyraFamilyMessageContextKind.values) {
        key(
          ZyraFamilyMessageContext(
            referenceId: 'original-id',
            firstName: 'Language',
            kind: kind,
          ).stateLabel,
          'Closed Family context state',
        );
      }
      for (final category in zyraHelpCategories) {
        key(category.title, 'Help category');
        for (final entry in category.entries) {
          key(entry.question, 'Help question');
          key(entry.answer, 'Help answer');
        }
      }
      for (final definition in journeyBioFieldDefinitions) {
        key(definition.section, 'Bio section');
        key(definition.label, 'Bio label');
        key(definition.prompt, 'Bio prompt');
        for (final option in definition.options) {
          key(option, 'Bio option');
        }
      }
      for (final page in zyraLegalPreviewPages.values) {
        key(page.title, 'legal title');
        for (final summary in page.summary ?? const <String>[]) {
          key(summary, 'legal summary');
        }
        if (page.lead case final lead?) key(lead, 'legal lead');
        for (final section in page.sections) {
          key(section.chip, 'legal chip');
          key(section.heading, 'legal heading');
          key(section.body, 'legal body');
        }
      }
      for (final kind in ZyraErrorKind.values) {
        key(kind.content.title, 'error title');
        key(kind.content.message, 'error message');
      }
      for (final kind in ZyraPhotoFailureKind.values) {
        key(kind.memberMessage, 'photo failure');
      }
      for (final failure in ZyraPhotoPreparationFailure.values) {
        key(failure.memberMessage, 'photo preparation');
      }
      for (final reason in [
        'has_sound',
        'too_long',
        'not_allowed',
        'not_a_video',
      ]) {
        key(ZyraProfileVideoRefusal(reason).memberMessage, 'video refusal');
      }
      for (final item in zyraCountries) {
        key('country_${item.code}', 'country display ID');
        key('nationality_${item.code}', 'nationality display ID');
      }
      for (final item in zyraEthnicities) {
        key('ethnicity_${item.code}', 'ethnicity display ID');
      }
      for (final item in zyraGuardianRelationships) {
        key('relationship_${item.code}', 'relationship display ID');
      }
      final sourceFiles = <String>{
        ...?latestSourceHashes?.keys,
        for (final row in boundedBanks) row['file']!,
        'lib/data/chapter3_categories.dart',
        'lib/models/journey_bio.dart',
        'lib/dev/zyra_legal_preview_content.dart',
        'lib/data/zyra_journey_stages.dart',
        'lib/data/journey_questions.dart',
        'lib/dev/zyra_one_journey_inside_content.dart',
        'lib/data/help_content.dart',
        'lib/models/zyra_error_state.dart',
        'lib/services/zyra_photo_service.dart',
        'lib/services/zyra_profile_video_service.dart',
        'lib/data/zyra_reference_data.dart',
        'lib/services/zyra_family_messaging_service.dart',
        'lib/models/zyra_compatibility_area.dart',
        'lib/theme/zyra_interaction_style.dart',
      };
      final out = Directory('build/line191-translation-rtl/source_scan')
        ..createSync(recursive: true);
      File('${out.path}/CONTROLLED_BANKS.json').writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert({
          'timestamp': DateTime.now().toUtc().toIso8601String(),
          'english_sha256': sha256.convert(File('lib/dev/l10n/en.json').readAsBytesSync()).toString(),
          'source_sha256': {for (final path in sourceFiles) path: sha256.convert(File(path).readAsBytesSync()).toString()},
          'scope': 'Fresh bounded source banks and live controlled data; original names, answers, IDs, codes, and unknown values never become keys.',
          'readers': controlledKeys.map((row) => row['reader']).toSet().toList(),
          'keys': controlledKeys.map((row) => row['key']).toSet().toList()..sort(),
          'missing_keys': controlledKeys.where((row) => !english.containsKey(row['key'])).map((row) => row['key']).toSet().toList()..sort(),
          'rows': controlledKeys,
        })}\n',
      );
      expect(
        missing.toSet().toList(),
        isEmpty,
        reason:
            'Fresh controlled data changed without all-language catalog coverage',
      );
    },
  );
}
