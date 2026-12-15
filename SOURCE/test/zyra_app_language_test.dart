import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zyra/dev/zyra_app_language.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'all 24 locked language codes and native names are in fixed-copy order',
    () {
      expect(ZyraAppLanguage.values.map((l) => l.code), [
        'en',
        'ar',
        'ur',
        'fa',
        'ps',
        'tr',
        'id',
        'ms',
        'bn',
        'hi',
        'fr',
        'de',
        'es',
        'nl',
        'it',
        'ru',
        'so',
        'sw',
        'ha',
        'sq',
        'bs',
        'az',
        'uz',
        'kk',
      ]);
      expect(ZyraAppLanguage.values.map((l) => l.nativeName), [
        'English',
        'العربية',
        'اردو',
        'فارسی',
        'پښتو',
        'Türkçe',
        'Bahasa Indonesia',
        'Bahasa Melayu',
        'বাংলা',
        'हिन्दी',
        'Français',
        'Deutsch',
        'Español',
        'Nederlands',
        'Italiano',
        'Русский',
        'Soomaali',
        'Kiswahili',
        'Hausa',
        'Shqip',
        'Bosanski',
        'Azərbaycan',
        'Oʻzbek',
        'Қазақ',
      ]);
    },
  );

  test(
    'phone order skips unsupported languages and uses supported base code',
    () {
      const choice = ZyraLanguageChoice.followPhone();
      expect(
        choice.resolve([const Locale('ja'), const Locale('ur', 'PK')]),
        ZyraAppLanguage.urdu,
      );
      expect(
        choice.resolve([const Locale('fr', 'CA'), const Locale('ar', 'SA')]),
        ZyraAppLanguage.french,
      );
      expect(
        choice.resolve([
          const Locale.fromSubtags(
            languageCode: 'uz',
            scriptCode: 'Latn',
            countryCode: 'UZ',
          ),
        ]),
        ZyraAppLanguage.uzbek,
      );
      expect(choice.resolve([const Locale('ja')]), ZyraAppLanguage.english);
      expect(choice.resolve([]), ZyraAppLanguage.english);
    },
  );

  test(
    'override survives phone changes, and Follow my phone resumes resolution',
    () {
      const chosen = ZyraLanguageChoice.choose(ZyraAppLanguage.turkish);
      expect(chosen.followsPhone, isFalse);
      for (final phone in [
        const Locale('ar', 'SA'),
        const Locale('en', 'GB'),
      ]) {
        expect(chosen.resolve([phone]), ZyraAppLanguage.turkish);
      }
      const follow = ZyraLanguageChoice.followPhone();
      expect(follow.followsPhone, isTrue);
      expect(
        follow.resolve([const Locale('ar', 'SA')]),
        ZyraAppLanguage.arabic,
      );
      expect(
        follow.resolve([const Locale('en', 'GB')]),
        ZyraAppLanguage.english,
      );
    },
  );

  test('region and script do not select another app language', () {
    const follow = ZyraLanguageChoice.followPhone();
    for (final region in ['SA', 'GB', 'PK', 'US']) {
      expect(follow.resolve([Locale('en', region)]), ZyraAppLanguage.english);
      expect(follow.resolve([Locale('ar', region)]), ZyraAppLanguage.arabic);
    }
    expect(
      follow.resolve([
        const Locale.fromSubtags(
          languageCode: 'az',
          scriptCode: 'Arab',
          countryCode: 'IR',
        ),
      ]),
      ZyraAppLanguage.azerbaijani,
    );
  });

  test('only the four locked app languages select right-to-left', () {
    expect(ZyraAppLanguage.values.where((l) => l.rtl).map((l) => l.code), [
      'ar',
      'ur',
      'fa',
      'ps',
    ]);
  });

  test(
    'Translate eligibility is exact for all 576 approved language pairs',
    () {
      const supported = {
        'en',
        'ar',
        'ur',
        'fa',
        'tr',
        'id',
        'ms',
        'bn',
        'hi',
        'fr',
        'de',
        'es',
        'nl',
        'it',
        'ru',
        'sw',
        'sq',
      };
      for (final reader in ZyraAppLanguage.values) {
        for (final source in ZyraAppLanguage.values) {
          expect(
            reader.canTranslateFrom(source.code),
            reader != source &&
                supported.contains(reader.code) &&
                supported.contains(source.code),
            reason: '${source.code} to ${reader.code}',
          );
        }
        for (final unknown in [null, '', 'und', 'ja', 'ar-SA']) {
          expect(reader.canTranslateFrom(unknown), isFalse);
        }
      }
    },
  );

  test('absent, unknown and malformed stored values resume phone policy', () {
    for (final value in [
      null,
      'phone',
      'ja',
      '',
      17,
      true,
      ['ar'],
    ]) {
      final choice = ZyraLanguageChoice.fromStored(value);
      expect(choice.followsPhone, isTrue);
      expect(choice.resolve([const Locale('ps')]), ZyraAppLanguage.pashto);
    }
  });

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'device choice persists across store instances without touching other keys',
    () async {
      SharedPreferences.setMockInitialValues({'unrelated': 'kept'});
      final first = ZyraAppLanguageStore();
      expect((await first.read()).followsPhone, isTrue);
      expect(
        await first.write(
          const ZyraLanguageChoice.choose(ZyraAppLanguage.urdu),
        ),
        isTrue,
      );
      final second = ZyraAppLanguageStore();
      expect(
        (await second.read()).resolve([const Locale('en')]),
        ZyraAppLanguage.urdu,
      );
      expect(
        await second.write(const ZyraLanguageChoice.followPhone()),
        isTrue,
      );
      expect(
        (await first.read()).resolve([const Locale('fa')]),
        ZyraAppLanguage.persian,
      );
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getKeys(), {
        'unrelated',
        ZyraAppLanguageStore.preferenceKey,
      });
      expect(preferences.getString('unrelated'), 'kept');
    },
  );

  test(
    'overlapping changes and read across stores preserve last requested choice',
    () async {
      final a = ZyraAppLanguageStore(), b = ZyraAppLanguageStore();
      final operations = [
        a.write(const ZyraLanguageChoice.choose(ZyraAppLanguage.arabic)),
        b.write(const ZyraLanguageChoice.choose(ZyraAppLanguage.urdu)),
        a.write(const ZyraLanguageChoice.followPhone()),
      ];
      final reading = b.read();
      expect(await Future.wait(operations), everyElement(isTrue));
      expect((await reading).followsPhone, isTrue);
      expect(
        (await a.read()).resolve([const Locale('fr')]),
        ZyraAppLanguage.french,
      );
    },
  );
}
