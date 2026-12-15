import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/data/zyra_reference_data.dart';
import 'package:zyra/dev/zyra_app_language.dart';
import 'package:zyra/dev/zyra_language_controller.dart';
import 'package:zyra/dev/zyra_reference_copy.dart';
import 'package:zyra/models/seeker_profile.dart';
import 'package:zyra/theme/zyra_text.dart';
import 'package:zyra/widgets/zyra_profile_details_page.dart';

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
  for (final language in [ZyraAppLanguage.arabic, ZyraAppLanguage.urdu]) {
    testWidgets(
      '${language.code} controlled public facts and Guardian byline project without changing model',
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
        const person = SeekerProfile(
          id: 'controlled-public-facts',
          firstName: 'Language',
          surnameLine: 'Settings',
          age: 27,
          city: 'Remove',
          gender: 'woman',
          photos: [],
          publicNationality: 'British',
          publicEthnicity: 'Pakistani, Indian',
          mainGuardianRelationship: 'Father',
        );
        await t.pumpWidget(
          MaterialApp(
            home: ZyraLanguageHost(
              controller: c,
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
        final values = t
            .widgetList<Text>(find.byType(Text))
            .map(
              (w) => (w.data ?? w.textSpan?.toPlainText() ?? '').replaceAll(
                '\n',
                ' ',
              ),
            )
            .toList();
        expect(values, contains(c.text('nationality_GB')));
        expect(
          values,
          contains(
            '${c.text('ethnicity_pakistani')}, ${c.text('ethnicity_indian')}',
          ),
        );
        expect(
          values.any((v) => v.contains(c.text('relationship_father'))),
          isTrue,
        );
        expect(values, contains('Remove'));
        expect(values.any((v) => v == 'Language Settings'), isTrue);
        expect(person.publicNationality, 'British');
        expect(person.publicEthnicity, 'Pakistani, Indian');
        expect(person.mainGuardianRelationship, 'Father');
        expect(t.takeException(), isNull);
      },
    );

    testWidgets(
      '${language.code} exact display aliases and mixed/free values have separate boundaries',
      (t) async {
        final c = (await t.runAsync(
          () => ZyraLanguageController.load(
            store: _Store(ZyraLanguageChoice.choose(language)),
            preferredPhoneLanguages: const [Locale('en', 'GB')],
          ),
        ))!;
        addTearDown(c.dispose);
        late BuildContext sourceContext;
        await t.pumpWidget(
          MaterialApp(
            home: ZyraLanguageHost(
              controller: c,
              child: Builder(
                builder: (context) {
                  sourceContext = context;
                  return const SizedBox();
                },
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(
          zyraEthnicities.every((item) => !item.name.contains(',')),
          isTrue,
        );
        expect(
          zyraReferenceEthnicitiesCopy(sourceContext, 'British, Nigerian'),
          '${c.text('ethnicity_sample_british')}, ${c.text('ethnicity_sample_nigerian')}',
        );
        for (final original in [
          'Keep',
          'Follow my phone',
          'Pakistani, Keep',
          'British, Follow my phone',
          'Pakistani,Indian',
          'A free, personal description',
        ]) {
          expect(
            zyraReferenceEthnicitiesCopy(sourceContext, original),
            original,
          );
        }
        expect(
          zyraReferenceCopy(
            sourceContext,
            ZyraReferenceCopyKind.nationality,
            'Follow my phone',
          ),
          'Follow my phone',
        );
        expect(
          zyraReferenceCopy(
            sourceContext,
            ZyraReferenceCopyKind.relationship,
            'Keep',
          ),
          'Keep',
        );
        expect(t.takeException(), isNull);
      },
    );
  }
}
