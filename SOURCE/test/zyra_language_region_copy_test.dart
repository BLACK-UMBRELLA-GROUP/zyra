import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_app_language.dart';
import 'package:zyra/dev/zyra_language_catalog.dart';
import 'package:zyra/dev/zyra_language_controller.dart';

class _Choice extends ZyraAppLanguageStore {
  @override
  Future<ZyraLanguageChoice> read() async =>
      const ZyraLanguageChoice.choose(ZyraAppLanguage.english);
  @override
  Future<bool> write(ZyraLanguageChoice choice) async => true;
}

class _ChangedCatalog extends CachingAssetBundle {
  _ChangedCatalog(this.messages);
  final Map<String, String> messages;
  @override
  Future<ByteData> load(String key) => throw UnsupportedError('String fixture');
  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      jsonEncode(messages);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const source = 'We look at every report within 24 hours';

  test(
    'fixed source digits follow phone region independently of app words',
    () async {
      final controller = await ZyraLanguageController.load(
        store: _Choice(),
        preferredPhoneLanguages: const [Locale('ar', 'EG')],
      );
      addTearDown(controller.dispose);
      const arabicRegion = ZyraPhoneRegionFormat(Locale('ar', 'EG'));
      const britishRegion = ZyraPhoneRegionFormat(Locale('en', 'GB'));
      expect(controller.language, ZyraAppLanguage.english);
      expect(
        controller.text(source),
        'We look at every report within ${arabicRegion.number(24)} hours',
      );
      expect(controller.catalog.messages[source], source);
      await controller.choose(
        const ZyraLanguageChoice.choose(ZyraAppLanguage.arabic),
      );
      expect(controller.text(source, region: britishRegion), contains('24'));
      expect(controller.language, ZyraAppLanguage.arabic);
    },
  );

  test(
    'currency copy retains decimal scale and original English model',
    () async {
      final controller = await ZyraLanguageController.load(
        store: _Choice(),
        preferredPhoneLanguages: const [Locale('en', 'GB')],
      );
      addTearDown(controller.dispose);
      const germanRegion = ZyraPhoneRegionFormat(Locale('de', 'DE'));
      final key = controller.catalog.messages.keys.singleWhere(
        (key) => key.contains('Compatibility Unlocks: £2.99'),
      );
      final shown = controller.text(key, region: germanRegion);
      for (final amount in ['£2,99', '£6,99', '£9,99']) {
        expect(shown, contains(amount));
      }
      expect(controller.catalog.messages[key], key);
      expect(germanRegion.number(4, decimalPlaces: 2), '4,00');
    },
  );

  test(
    'member arguments are inserted after fixed numeric formatting',
    () async {
      final controller = await ZyraLanguageController.load(
        store: _Choice(),
        preferredPhoneLanguages: const [Locale('ar', 'EG')],
      );
      addTearDown(controller.dispose);
      await controller.choose(
        const ZyraLanguageChoice.choose(ZyraAppLanguage.arabic),
      );
      const original = '24 Language أحمد';
      final shown = controller.text(
        'Your Guardian · {0}',
        arguments: {'0': original},
      );
      expect(shown, contains(original));
      expect(original, '24 Language أحمد');
    },
  );

  test(
    'changed numeric translations reject stale immutable span metadata',
    () async {
      final messages =
          (jsonDecode(File('lib/dev/l10n/en.json').readAsStringSync())
                  as Map<String, dynamic>)
              .cast<String, String>();
      messages[source] = '${messages[source]} ';
      await expectLater(
        ZyraLanguageCatalog.load(
          ZyraAppLanguage.english,
          bundle: _ChangedCatalog(messages),
        ),
        throwsFormatException,
      );
    },
  );
}
