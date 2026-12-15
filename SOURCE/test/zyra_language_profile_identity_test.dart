import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_app_language.dart';
import 'package:zyra/dev/zyra_language_controller.dart';
import 'package:zyra/models/seeker_profile.dart';
import 'package:zyra/theme/zyra_text.dart';
import 'package:zyra/widgets/zyra_profile_details_page.dart';
import 'package:zyra/widgets/zyra_profile_name_block.dart';

class _Store extends ZyraAppLanguageStore {
  _Store(this.choice);
  final ZyraLanguageChoice choice;
  @override
  Future<ZyraLanguageChoice> read() async => choice;
  @override
  Future<bool> write(ZyraLanguageChoice value) async => true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => ZyraText.useTestFontStubs = true);
  tearDown(() => ZyraText.useTestFontStubs = false);
  const person = SeekerProfile(
    id: 'catalog-collision-fixture',
    firstName: 'Language',
    surnameLine: 'Settings',
    age: 27,
    city: 'Remove',
    publicNationality: 'Follow my phone',
    publicEthnicity: 'Keep',
    photos: [],
    gender: 'woman',
  );
  for (final language in [ZyraAppLanguage.arabic, ZyraAppLanguage.urdu]) {
    testWidgets(
      '${language.code} real Profiles card keeps key-shaped names and public properties original',
      (t) async {
        final c = (await t.runAsync(
          () => ZyraLanguageController.load(
            store: _Store(ZyraLanguageChoice.choose(language)),
            preferredPhoneLanguages: const [Locale('en', 'GB')],
          ),
        ))!;
        addTearDown(c.dispose);
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = const Size(430, 932);
        addTearDown(t.view.resetDevicePixelRatio);
        addTearDown(t.view.resetPhysicalSize);
        await t.pumpWidget(
          MaterialApp(
            home: ZyraLanguageHost(
              controller: c,
              region: const ZyraPhoneRegionFormat(Locale('en', 'GB')),
              canAct: () => true,
              child: const Scaffold(
                body: ZyraProfileDetailsPage(
                  profile: person,
                  showCompatibility: false,
                ),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        final data = t
            .widgetList<Text>(find.byType(Text))
            .map((w) => w.data ?? w.textSpan?.toPlainText() ?? '')
            .toList();
        expect(
          data.any((v) => v.replaceAll('\n', ' ') == 'Language Settings'),
          isTrue,
        );
        for (final original in ['Remove', 'Follow my phone', 'Keep']) {
          expect(data, contains(original));
        }
        for (final sourceLabel in [
          'AGE',
          'LOCATION',
          'NATIONALITY',
          'ETHNICITY',
        ]) {
          expect(data, contains(c.text(sourceLabel)));
        }
        expect(person.firstName, 'Language');
        expect(person.surnameLine, 'Settings');
        expect(person.city, 'Remove');
        expect(person.publicNationality, 'Follow my phone');
        expect(person.publicEthnicity, 'Keep');
        expect(t.takeException(), isNull);
      },
    );
    testWidgets(
      '${language.code} shared photo name block never looks up member identity as app copy',
      (t) async {
        final c = (await t.runAsync(
          () => ZyraLanguageController.load(
            store: _Store(ZyraLanguageChoice.choose(language)),
            preferredPhoneLanguages: const [Locale('en', 'GB')],
          ),
        ))!;
        addTearDown(c.dispose);
        await t.pumpWidget(
          MaterialApp(
            home: ZyraLanguageHost(
              controller: c,
              child: const Scaffold(
                body: SizedBox(
                  width: 375,
                  child: ZyraProfileNameBlock(profile: person),
                ),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(find.text('Language'), findsOneWidget);
        expect(find.text('Settings'), findsOneWidget);
        expect(find.text('27 · Remove'), findsOneWidget);
        expect(t.takeException(), isNull);
      },
    );
  }
}
