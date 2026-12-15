import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' as intl;
import 'package:zyra/dev/zyra_app_language.dart';
import 'package:zyra/dev/zyra_framework_bases.dart';
import 'package:zyra/dev/zyra_framework_delegates.dart';
import 'package:zyra/dev/zyra_language_catalog.dart';
import 'package:zyra/dev/zyra_language_controller.dart';

class _Choice extends ZyraAppLanguageStore {
  @override
  Future<ZyraLanguageChoice> read() async =>
      const ZyraLanguageChoice.choose(ZyraAppLanguage.english);
  @override
  Future<bool> write(ZyraLanguageChoice choice) async => true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ZyraLanguageController controller;
  setUpAll(() async {
    controller = await ZyraLanguageController.load(
      store: _Choice(),
      preferredPhoneLanguages: const [Locale('en', 'GB')],
    );
  });
  tearDownAll(() => controller.dispose());

  test(
    'actual framework controls have localized Hausa Somali and Pashto words',
    () async {
      const examples = [
        (ZyraAppLanguage.hausa, 'Kwafa', 'Kwafa'),
        (ZyraAppLanguage.somali, 'Nuqul ka samee', 'Nuqul ka samee'),
        (ZyraAppLanguage.pashto, 'کاپی', 'کاپي کړئ'),
      ];
      for (final (language, materialCopy, cupertinoCopy) in examples) {
        final catalog = await ZyraLanguageCatalog.load(language);
        const region = ZyraPhoneRegionFormat(Locale('de', 'DE'));
        final material = await ZyraPreviewMaterialDelegate(
          catalog: catalog,
          region: region,
        ).load(Locale(language.code));
        final CupertinoLocalizations cupertino =
            await ZyraPreviewCupertinoDelegate(
              catalog: catalog,
              region: region,
            ).load(Locale(language.code));
        expect(material.copyButtonLabel, materialCopy);
        expect(cupertino.copyButtonLabel, cupertinoCopy);
        expect(material.formatDecimal(12345), '12.345');
        expect(
          material.scrimOnTapHint('Sheet'),
          isNot(contains(r'$modalRouteName')),
        );
        final counter = material.remainingTextFieldCharacterCount(1234);
        expect(counter, contains('1.234'));
        expect(counter, isNot(contains('remaining')));
      }
    },
  );

  test(
    'all24 phone regions support the dates and digits consumed by preview controls',
    () {
      const phones = [
        Locale('en', 'GB'),
        Locale('ar', 'EG'),
        Locale('ur', 'PK'),
        Locale('fa', 'IR'),
        Locale('ps', 'AF'),
        Locale('tr', 'TR'),
        Locale('id', 'ID'),
        Locale('ms', 'MY'),
        Locale('bn', 'BD'),
        Locale('hi', 'IN'),
        Locale('fr', 'FR'),
        Locale('de', 'DE'),
        Locale('es', 'ES'),
        Locale('nl', 'NL'),
        Locale('it', 'IT'),
        Locale('ru', 'RU'),
        Locale('so', 'SO'),
        Locale('sw', 'TZ'),
        Locale('ha', 'NG'),
        Locale('sq', 'AL'),
        Locale('bs', 'BA'),
        Locale('az', 'AZ'),
        Locale('uz', 'UZ'),
        Locale('kk', 'KZ'),
      ];
      final date = DateTime(2026, 12, 6);
      for (final phone in phones) {
        final region = ZyraPhoneRegionFormat(phone);
        final base = zyraFrameworkBases(
          appLocale: const Locale('ar'),
          phoneRegion: phone,
        );
        expect(region.date(date), isNotEmpty, reason: '$phone');
        expect(region.monthDay(12, 6), isNotEmpty, reason: '$phone');
        expect(
          base.materialRegion.formatDecimal(12345),
          region.number(12345),
          reason: '$phone',
        );
        expect(
          base.materialRegion.formatShortDate(date),
          intl.DateFormat.yMMMd(phone.toString()).format(date),
          reason: '$phone',
        );
        expect(
          base.materialRegion.formatCompactDate(date),
          intl.DateFormat.yMd(phone.toString()).format(date),
          reason: '$phone',
        );
      }
      expect(
        const ZyraPhoneRegionFormat(Locale('ha', 'NG')).date(date),
        contains('Dis'),
      );
      expect(
        const ZyraPhoneRegionFormat(Locale('so', 'SO')).date(date),
        contains('Dis'),
      );
    },
  );

  test(
    'delegates reload when a carried live phone region changes but app choice stays fixed',
    () async {
      var phone = const Locale('en', 'GB');
      final region = ZyraPhoneRegionFormat.live(() => phone);
      final catalog = controller.catalog;
      final before = ZyraPreviewMaterialDelegate(
        catalog: catalog,
        region: region,
      );
      final first = await before.load(const Locale('en'));
      expect(first.formatDecimal(12345), '12,345');
      phone = const Locale('de', 'DE');
      final after = ZyraPreviewMaterialDelegate(
        catalog: catalog,
        region: region,
      );
      expect(after.shouldReload(before), isTrue);
      final second = await after.load(const Locale('en'));
      expect(second.formatDecimal(12345), '12.345');
      expect(second.copyButtonLabel, 'Copy');
      expect(controller.language, ZyraAppLanguage.english);
    },
  );
}
