import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_app_copy.dart';
import 'package:zyra/dev/zyra_app_language.dart';
import 'package:zyra/dev/zyra_language_catalog.dart';
import 'package:zyra/dev/zyra_language_controller.dart';
import 'package:zyra/dev/zyra_one_journey_account_presentation.dart';
import 'package:zyra/dev/zyra_translatable_text.dart';
import 'package:zyra/dev/zyra_translation_service.dart';
import 'package:zyra/theme/zyra_text.dart';
import 'package:zyra/widgets/zyra_message_receipt.dart';

// LOCK54 source-copy/original-content and shared RTL regression fixtures.
// This fixture has no native channel; every model/translation action fails.
class _NoModelFixture implements ZyraTranslationService {
  final detectedOriginals = <String>[];
  @override
  bool get supported => true;
  @override
  Future<String?> detect(String text) async {
    detectedOriginals.add(text);
    return 'en';
  }

  @override
  Future<Set<ZyraAppLanguage>> downloaded() async => {};
  @override
  Future<void> prepare(ZyraAppLanguage language) async =>
      throw StateError('No model access permitted in fixture');
  @override
  Future<String> translate(
    String text,
    ZyraAppLanguage source,
    ZyraAppLanguage target,
  ) async => throw StateError('No translation permitted in fixture');
  @override
  Future<bool> remove(ZyraAppLanguage language) async =>
      throw StateError('No model removal permitted in fixture');
}

class _ChoiceStore extends ZyraAppLanguageStore {
  _ChoiceStore(this.value);
  ZyraLanguageChoice value;
  @override
  Future<ZyraLanguageChoice> read() async => value;
  @override
  Future<bool> write(ZyraLanguageChoice choice) async {
    value = choice;
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => ZyraText.useTestFontStubs = true);
  tearDown(() => ZyraText.useTestFontStubs = false);

  Future<ZyraLanguageController> selected(ZyraAppLanguage language) =>
      ZyraLanguageController.load(
        store: _ChoiceStore(ZyraLanguageChoice.choose(language)),
        preferredPhoneLanguages: const [Locale('en', 'GB')],
      );
  Widget host(
    ZyraLanguageController c,
    Widget child, {
    _NoModelFixture? engine,
  }) => MaterialApp(
    home: ZyraLanguageHost(
      controller: c,
      translation: engine,
      region: const ZyraPhoneRegionFormat(Locale('en', 'GB')),
      canAct: () => true,
      child: Scaffold(body: child),
    ),
  );

  for (final language in [
    ZyraAppLanguage.arabic,
    ZyraAppLanguage.urdu,
    ZyraAppLanguage.persian,
    ZyraAppLanguage.pashto,
  ]) {
    testWidgets(
      '${language.code}: catalog collisions never translate original member text or identity',
      (t) async {
        final c = (await t.runAsync(() => selected(language)))!;
        addTearDown(c.dispose);
        final fixture = _NoModelFixture();
        const originals = ['Language', 'Remove {language}?', 'Sara أحمد 27'];
        await t.pumpWidget(
          host(
            c,
            Column(
              children: [
                const ZyraAppText(
                  ZyraLanguageCopy.title,
                  key: ValueKey('app_caption'),
                ),
                for (final original in originals)
                  ZyraMemberText(
                    original: original,
                    textKey: ValueKey(original),
                    style: const TextStyle(fontSize: 14),
                    identity: original,
                    canTranslate: () => true,
                  ),
              ],
            ),
            engine: fixture,
          ),
        );
        await t.pumpAndSettle();
        expect(find.text(c.text(ZyraLanguageCopy.title)), findsOneWidget);
        for (final original in originals) {
          final visible = t.widget<Text>(find.byKey(ValueKey(original)));
          expect(visible.data, original);
          expect(visible.data, isNot(contains('\u2068')));
        }
        expect(fixture.detectedOriginals, unorderedEquals(originals));
        expect(c.language, language);
        expect(c.phoneLanguage, ZyraAppLanguage.english);
        expect(t.takeException(), isNull);
      },
    );
  }

  test(
    'RTL dynamic display substitution isolates mixed names/digits without mutating the input',
    () async {
      final c = await selected(ZyraAppLanguage.arabic);
      addTearDown(c.dispose);
      const name = 'Sara أحمد 27';
      final input = <String, String>{'language': name, '0': '30'};
      final shown = c.text(ZyraLanguageCopy.removeBody, arguments: input);
      expect(shown, contains('\u2068$name\u2069'));
      expect(shown, contains('\u206830\u2069'));
      expect(input, {'language': name, '0': '30'});
    },
  );

  for (final language in [
    ZyraAppLanguage.arabic,
    ZyraAppLanguage.urdu,
    ZyraAppLanguage.persian,
    ZyraAppLanguage.pashto,
  ]) {
    for (final scale in [1.0, 23 / 17]) {
      testWidgets(
        '${language.code} settings label/value/arrow follows persisted choice at375 scale$scale',
        (t) async {
          final c = (await t.runAsync(() => selected(language)))!;
          addTearDown(c.dispose);
          t.view.devicePixelRatio = 1;
          t.view.physicalSize = const Size(375, 667);
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          final label = c.text(ZyraLanguageCopy.title);
          await t.pumpWidget(
            host(
              c,
              MediaQuery(
                data: MediaQueryData(
                  size: const Size(375, 667),
                  textScaler: TextScaler.linear(scale),
                ),
                child: Center(
                  child: ZyraSettingsRow(
                    label: ZyraLanguageCopy.title,
                    value: 'Sara 27',
                    smooth: false,
                    wrapValue: true,
                    onTap: () {},
                  ),
                ),
              ),
            ),
          );
          await t.pumpAndSettle();
          final labelX = t.getCenter(find.text(label)).dx;
          final valueX = t.getCenter(find.text('Sara 27')).dx;
          final arrow = find.byIcon(Icons.chevron_right);
          expect(labelX, greaterThan(valueX));
          expect(valueX, greaterThan(t.getCenter(arrow).dx));
          final flips = t
              .widgetList<Transform>(
                find.descendant(of: arrow, matching: find.byType(Transform)),
              )
              .toList();
          expect(flips, hasLength(1));
          expect(flips.single.transform.entry(0, 0), -1);
          expect(t.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'RTL directional arrow flips exactly once; check remains unmirrored',
    (t) async {
      await t.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Row(
              children: [Icon(Icons.chevron_right), Icon(Icons.check)],
            ),
          ),
        ),
      );
      final arrow = find.byIcon(Icons.chevron_right);
      final check = find.byIcon(Icons.check);
      final arrowFlips = t
          .widgetList<Transform>(
            find.descendant(of: arrow, matching: find.byType(Transform)),
          )
          .toList();
      expect(arrowFlips, hasLength(1));
      expect(arrowFlips.single.transform.entry(0, 0), -1);
      expect(
        find.descendant(of: check, matching: find.byType(Transform)),
        findsNothing,
      );
    },
  );

  for (final preview in [false, true]) {
    for (final direction in [TextDirection.ltr, TextDirection.rtl]) {
      testWidgets(
        'receipt preview$preview $direction preserves existing defaults',
        (t) async {
          const originalName = 'Sara أحمد 27';
          const reader = ZyraMessageReader(
            userId: 'reader-id',
            firstName: originalName,
          );
          await t.pumpWidget(
            MaterialApp(
              home: Directionality(
                textDirection: direction,
                child: Scaffold(
                  body: Center(
                    child: SizedBox(
                      key: const ValueKey('receipt_host'),
                      width: 300,
                      height: 80,
                      child: preview
                          ? const ZyraMessageReceipt(
                              readBy: [reader],
                              recipientCount: 2,
                              alignment: AlignmentDirectional.centerEnd,
                              contentPadding: EdgeInsetsDirectional.fromSTEB(
                                8,
                                4,
                                3,
                                4,
                              ),
                            )
                          : const ZyraMessageReceipt(
                              readBy: [reader],
                              recipientCount: 2,
                            ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await t.pumpAndSettle();
          final hostX = t
              .getCenter(find.byKey(const ValueKey('receipt_host')))
              .dx;
          final receiptX = t
              .getCenter(find.byKey(const ValueKey('message-read-receipt')))
              .dx;
          expect(
            receiptX,
            preview && direction == TextDirection.rtl
                ? lessThan(hostX)
                : greaterThan(hostX),
          );
          expect(find.text('Seen by $originalName'), findsOneWidget);
          expect(reader.firstName, originalName);
          expect(
            t
                .widget<Icon>(find.byIcon(Icons.done_all_rounded))
                .icon!
                .matchTextDirection,
            isFalse,
          );
          expect(t.takeException(), isNull);
        },
      );
    }
  }
}
