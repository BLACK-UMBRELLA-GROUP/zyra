import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_app_language.dart';
import 'package:zyra/dev/zyra_compound_number_copy.dart';
import 'package:zyra/dev/zyra_fixed_number_copy.dart';
import 'package:zyra/dev/zyra_language_catalog.dart';

class _Changed extends CachingAssetBundle {
  _Changed(this.messages);
  final Map<String, String> messages;
  @override
  Future<ByteData> load(String key) => throw UnsupportedError('String fixture');
  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      jsonEncode(messages);
}

double _left(String text, String token, TextPainter painter) {
  final start = text.indexOf(token);
  expect(start, greaterThanOrEqualTo(0));
  final boxes = painter.getBoxesForSelection(
    TextSelection(baseOffset: start, extentOffset: start + token.length),
  );
  expect(boxes, isNotEmpty);
  return boxes.map((b) => b.left).reduce((a, b) => a < b ? a : b);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const keys = ['Preferences {0}/{1}', '{0} / {1}'];
  for (final language in [
    ZyraAppLanguage.arabic,
    ZyraAppLanguage.urdu,
    ZyraAppLanguage.persian,
    ZyraAppLanguage.pashto,
  ]) {
    test(
      '${language.code} both numeric ratios keep numerator physically left of denominator',
      () async {
        final catalog = await ZyraLanguageCatalog.load(language);
        for (final key in keys) {
          final originalAsset = catalog.messages[key]!;
          final arguments = {'0': '0', '1': '320'};
          final shown = catalog.text(key, arguments: arguments);
          final painter = TextPainter(
            text: TextSpan(text: shown, style: const TextStyle(fontSize: 14)),
            textDirection: TextDirection.rtl,
          )..layout(maxWidth: 375);
          expect(
            _left(shown, '0', painter),
            lessThan(_left(shown, '320', painter)),
            reason: 'The visible compound must read0/320, never320/0',
          );
          painter.dispose();
          // Positive regression control: the prior individual-only isolation
          // actually reverses these two groups in an RTL paragraph.
          final legacy = originalAsset.replaceAllMapped(
            RegExp(r'\{(\w+)\}'),
            (m) => '\u2068${arguments[m[1]]}\u2069',
          );
          final before = TextPainter(
            text: TextSpan(text: legacy, style: const TextStyle(fontSize: 14)),
            textDirection: TextDirection.rtl,
          )..layout(maxWidth: 375);
          expect(
            _left(legacy, '0', before),
            greaterThan(_left(legacy, '320', before)),
          );
          before.dispose();
          expect(catalog.messages[key], originalAsset);
          expect(arguments, {'0': '0', '1': '320'});
        }
      },
    );
  }
  test(
    'nonratio member strings keep their original slash and digit content',
    () async {
      final catalog = await ZyraLanguageCatalog.load(ZyraAppLanguage.arabic);
      const member = 'Language أحمد 320/0';
      final shown = catalog.text(
        'Your Guardian · {0}',
        arguments: {'0': member},
      );
      expect(shown, contains(member));
      expect(shown, isNot(contains('\u2066')));
      expect(member, 'Language أحمد 320/0');
    },
  );
  test('compound spans are disjoint from immutable fixed-number spans', () {
    for (final locale in zyraCompoundNumberSpans.entries) {
      for (final entry in locale.value.entries) {
        for (final compound in entry.value.spans) {
          for (final fixed
              in zyraFixedNumberSpans[locale.key]?[entry.key]?.spans ??
                  const <ZyraFixedNumberSpan>[]) {
            expect(
              compound.start < fixed.end && fixed.start < compound.end,
              isFalse,
            );
          }
        }
      }
    }
  });
  test(
    'stale compound locale values reject their frozen direction metadata',
    () async {
      final messages =
          (jsonDecode(File('lib/dev/l10n/ar.json').readAsStringSync())
                  as Map<String, dynamic>)
              .cast<String, String>();
      messages['Preferences {0}/{1}'] = '${messages['Preferences {0}/{1}']} ';
      await expectLater(
        ZyraLanguageCatalog.load(
          ZyraAppLanguage.arabic,
          bundle: _Changed(messages),
        ),
        throwsFormatException,
      );
    },
  );
}
