import 'dart:convert';
import 'package:crypto/crypto.dart' as crypto;

import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show Bidi;

import 'zyra_app_language.dart';
import 'zyra_fixed_number_copy.dart';
import 'zyra_compound_number_copy.dart';

/// LOCK 54 preview copy. Missing keys fail explicitly so a language change
/// cannot silently fall back to English.
class ZyraLanguageCatalog {
  ZyraLanguageCatalog._(this.language, Map<String, String> messages)
    : messages = Map.unmodifiable(messages);

  final ZyraAppLanguage language;
  final Map<String, String> messages;

  String text(
    String key, {
    Map<String, String> arguments = const {},
    String Function(num, {int? decimalPlaces})? formatNumber,
  }) {
    final value = messages[key];
    if (value == null) throw StateError('Uncatalogued app copy: $key');
    var display = value;
    final replacements = <({int start, int end, String text})>[];
    if (formatNumber != null) {
      // Original fixed-number spans and compound spans share immutable asset
      // offsets. Their disjointness is validated before any display formatting.
      final spans =
          zyraFixedNumberSpans[language.code]?[key]?.spans ?? const [];
      for (final span in spans) {
        replacements.add((
          start: span.start,
          end: span.end,
          text: formatNumber(span.value, decimalPlaces: span.decimalPlaces),
        ));
      }
    }
    for (final span
        in zyraCompoundNumberSpans[language.code]?[key]?.spans ??
            const <ZyraCompoundNumberSpan>[]) {
      // The whole numerator/separator/denominator is one LTR unit. Isolating
      // each argument alone leaves the slash between two RTL paragraph runs.
      replacements.add((
        start: span.start,
        end: span.end,
        text: '\u2066${value.substring(span.start, span.end)}\u2069',
      ));
    }
    replacements.sort((a, b) => b.start.compareTo(a.start));
    for (final replacement in replacements) {
      display = display.replaceRange(
        replacement.start,
        replacement.end,
        replacement.text,
      );
    }
    return display.replaceAllMapped(RegExp(r'\{(\w+)\}'), (match) {
      final argument = arguments[match[1]];
      if (argument == null) throw ArgumentError('Missing copy argument');
      // Isolate display substitutions only: a Latin name, digit or code must
      // not pull surrounding punctuation into its run on an RTL page. The
      // caller's model value and the original/reporting text are untouched.
      return language.rtl || Bidi.hasAnyRtl(argument)
          ? '\u2068$argument\u2069'
          : argument;
    });
  }

  static Future<ZyraLanguageCatalog> load(
    ZyraAppLanguage language, {
    AssetBundle? bundle,
  }) async {
    final decoded = jsonDecode(
      await (bundle ?? rootBundle).loadString(
        'lib/dev/l10n/${language.code}.json',
        cache: false,
      ),
    );
    if (decoded is! Map<String, dynamic> ||
        decoded.values.any((value) => value is! String || value.isEmpty)) {
      throw const FormatException('Invalid language catalog');
    }
    final messages = decoded.cast<String, String>();
    // Hash-check compound direction metadata before fixed-number spans. No
    // translated catalogue value or placeholder matrix is changed by this.
    for (final entry
        in (zyraCompoundNumberSpans[language.code] ??
                const <String, ZyraCompoundNumberProjection>{})
            .entries) {
      final value = messages[entry.key];
      if (value == null ||
          crypto.sha256.convert(utf8.encode(value)).toString() !=
              entry.value.sha256) {
        throw const FormatException('Stale compound-number copy metadata');
      }
      var end = 0;
      for (final span in entry.value.spans) {
        if (span.start < end ||
            span.start < 0 ||
            span.end > value.length ||
            span.end <= span.start ||
            value.substring(span.start, span.end) != span.token) {
          throw const FormatException('Invalid compound-number copy span');
        }
        for (final fixed
            in zyraFixedNumberSpans[language.code]?[entry.key]?.spans ??
                const <ZyraFixedNumberSpan>[]) {
          if (span.start < fixed.end && fixed.start < span.end) {
            throw const FormatException(
              'Overlapping compound and fixed-number spans',
            );
          }
        }
        end = span.end;
      }
    }
    // Bind even decisions that preserve spelled-out number words to the exact
    // immutable translation. A changed asset requires regenerated metadata.
    for (final entry
        in (zyraFixedNumberSpans[language.code] ?? const {}).entries) {
      final value = messages[entry.key];
      if (value == null ||
          crypto.sha256.convert(utf8.encode(value)).toString() !=
              entry.value.sha256) {
        throw const FormatException('Stale fixed-number copy metadata');
      }
      var end = 0;
      for (final span in entry.value.spans) {
        if (span.start < end ||
            span.start < 0 ||
            span.end > value.length ||
            span.end <= span.start ||
            value.substring(span.start, span.end) != span.token ||
            !span.value.isFinite) {
          throw const FormatException('Invalid fixed-number copy span');
        }
        end = span.end;
      }
    }
    return ZyraLanguageCatalog._(language, messages);
  }
}

// Stable call-site names; English lookup keys live together with the catalog.
abstract final class ZyraLanguageCopy {
  static const settings = 'Settings';
  static const section = 'LANGUAGE';
  static const title = 'Language';
  static const explanation =
      'ZYRA follows your phone’s language, not where you are.';
  static const follow = 'Follow my phone';
  static const choose = 'CHOOSE A LANGUAGE';
  static const note =
      'Travelling never changes it. What members write stays in their words, with a Translate button. Translating happens on your phone: the first time for each language, ZYRA downloads it once (about {0} MB).';
  static const downloaded = 'Downloaded:';
  static const downloadedSection = 'DOWNLOADED FOR TRANSLATE';
  static const size = 'About {0} MB';
  static const remove = 'Remove';
  static const keep = 'Keep';
  static const downloadFailed = 'The download stopped. Try again.';
  static const translationFailed = 'Couldn’t translate this. Try again.';
  static const retry = 'Try again';
  static const translate = 'Translate';
  static const original = 'Show original';
  static const ready =
      'Getting {language} ready on your phone · one time, about {0} MB';
  static const attribution =
      'Translated from {language} by Google · Show original';
  static const removeTitle = 'Remove {language}?';
  static const removeBody =
      'This frees about {0} MB on your phone. ZYRA downloads it again the next time you translate {language}.';
  static const removed = '{language} removed. About {0} MB freed.';
  static const offline =
      'You’re offline. Connect once to get {language} ready.';
  static const wifi = 'Connect to Wi-Fi to get {language} ready';
}
