import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_app_language.dart';
import 'package:zyra/dev/zyra_language_catalog.dart';

Future<({ZyraAppLanguage language, Map<String, String> messages})>
acceptedControls(ZyraAppLanguage language) async {
  final catalog = await ZyraLanguageCatalog.load(language);
  final expected =
      (jsonDecode(
                File(
                  'test/fixtures/line191_language_controls_48.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>)[language.code]
          as Map<String, dynamic>;
  for (final entry in expected.entries) {
    expect(
      catalog.messages[entry.key],
      entry.value,
      reason:
          'Previously accepted control changed: ${language.code}/${entry.key}',
    );
  }
  return (
    language: language,
    messages: {for (final key in expected.keys) key: catalog.messages[key]!},
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'all24 bundled catalogs load offline with the same fixed phrase keys',
    () async {
      final english = await acceptedControls(ZyraAppLanguage.english);
      expect(english.messages, hasLength(48));
      final slots = RegExp(r'\{(?:\d+|language)\}');
      for (final language in ZyraAppLanguage.values) {
        final catalog = await acceptedControls(language);
        expect(catalog.language, language);
        expect(catalog.messages.keys.toSet(), english.messages.keys.toSet());
        for (final entry in catalog.messages.entries) {
          expect(
            entry.value.trim(),
            isNotEmpty,
            reason: '${language.code}/${entry.key}',
          );
          expect(
            slots.allMatches(entry.value).map((m) => m[0]).toList()..sort(),
            slots.allMatches(entry.key).map((m) => m[0]).toList()..sort(),
            reason: '${language.code}/${entry.key}',
          );
        }
        expect(
          catalog.messages.keys
              .where((key) => key != 'Arabic')
              .any((key) => key.contains('Arabic')),
          isFalse,
        );
      }
    },
  );

  test(
    'locked English failures and V521 Arabic/Urdu terminology are retained',
    () async {
      final en = await ZyraLanguageCatalog.load(ZyraAppLanguage.english);
      for (final text in [
        'The download stopped. Try again.',
        'Couldn’t translate this. Try again.',
        'Try again',
        'DOWNLOADED FOR TRANSLATE',
      ]) {
        expect(en.messages[text], text);
      }
      final ar = await ZyraLanguageCatalog.load(ZyraAppLanguage.arabic);
      final ur = await ZyraLanguageCatalog.load(ZyraAppLanguage.urdu);
      expect(ar.messages['Language'], 'اللغة');
      expect(ur.messages['Language'], 'زبان');
      expect(() => ar.messages['Language'] = 'changed', throwsUnsupportedError);
    },
  );

  test(
    'full catalog matrix has matching keys and exact placeholder multiplicities',
    () async {
      final english = await ZyraLanguageCatalog.load(ZyraAppLanguage.english);
      expect(english.messages.length, greaterThan(48));
      final slots = RegExp(r'\{\w+\}');
      for (final language in ZyraAppLanguage.values) {
        final catalog = await ZyraLanguageCatalog.load(language);
        expect(catalog.messages.keys.toSet(), english.messages.keys.toSet());
        for (final entry in english.messages.entries) {
          final translated = catalog.messages[entry.key]!;
          expect(
            translated.trim(),
            isNotEmpty,
            reason: '${language.code}/${entry.key}',
          );
          expect(
            slots.allMatches(translated).map((m) => m[0]).toList()..sort(),
            slots.allMatches(entry.value).map((m) => m[0]).toList()..sort(),
            reason: '${language.code}/${entry.key}',
          );
        }
      }
    },
  );
}
