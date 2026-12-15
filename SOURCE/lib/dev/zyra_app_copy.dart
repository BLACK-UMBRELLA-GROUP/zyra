import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'zyra_language_controller.dart';

/// The source call site supplies the actual value, before display formatting.
/// App language never determines a phone-region number or date.
String zyraAppArgument(BuildContext context, Object? value) {
  // An app-owned fragment needs its own catalog lookup. A plain member
  // string remains literal even when its value also happens to be a key.
  if (value is ZyraSourceCopy) return value.display(context);
  final region = ZyraLanguageScope.previewOf(context)?.region;
  if (value is ZyraDateArgument) return value.formatFor(region);
  if (value is ZyraPoundsArgument) {
    return region?.number(value.pence / 100, decimalPlaces: 2) ??
        value.toString();
  }
  if (region != null) {
    if (value is num) return region.number(value);
    if (value is DateTime) return region.date(value);
  }
  return '$value';
}

/// The caller supplies a date and the exact retained source fallback. Formatting
/// follows the phone region; compact range parts retain their original role.
enum ZyraDateArgumentStyle { date, monthDay, day }

@immutable
class ZyraDateArgument {
  const ZyraDateArgument(
    this.value, {
    required this.original,
    this.style = ZyraDateArgumentStyle.date,
  });
  final DateTime value;
  final String original;
  final ZyraDateArgumentStyle style;
  String formatFor(ZyraPhoneRegionFormat? region) => region == null
      ? original
      : switch (style) {
          ZyraDateArgumentStyle.date => region.date(value),
          ZyraDateArgumentStyle.monthDay => region.monthDay(
            value.month,
            value.day,
          ),
          ZyraDateArgumentStyle.day => region.number(value.day),
        };
  @override
  String toString() => original;
}

/// Typed GBP amount supplied as integer pence by the source call site. The £
/// symbol belongs to the sentence template, so translated word order is kept.
@immutable
class ZyraPoundsArgument {
  const ZyraPoundsArgument(this.pence) : assert(pence >= 0);
  final int pence;
  @override
  String toString() =>
      '${pence ~/ 100}.${(pence % 100).toString().padLeft(2, '0')}';
}

/// Presentation only: model strings and point sizes remain unchanged. The
/// actual shown script decides whether the selected Urdu face needs its full
/// line metrics. Latin names, English language names and brand ink keep theirs.
TextStyle zyraAppReadingStyle(
  BuildContext context,
  TextStyle style, {
  required String text,
}) {
  final controller = ZyraLanguageScope.maybeOf(context);
  return controller == null
      ? style
      : zyraLanguageReadingStyle(style, controller.language, text: text);
}

/// Only for source-owned planned-app copy. Member text, names, codes
/// and external product/identity values keep their original presentation.
/// Without the admitted preview language scope shared widgets retain English.
String zyraAppCopy(
  BuildContext context,
  String key, {
  Map<String, String> arguments = const {},
}) {
  final controller = ZyraLanguageScope.maybeOf(context);
  if (controller == null) {
    return key.replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) {
      final value = arguments[m[1]];
      if (value == null) throw ArgumentError('Missing app-copy argument');
      return value;
    });
  }
  return controller.text(
    key,
    arguments: arguments,
    region: ZyraLanguageScope.previewOf(context)?.region,
  );
}

/// Explicit source-owned key and original substitution values. This never
/// guesses a key from rendered text. The original English projection remains
/// separate from locale/region formatting and RTL display isolation.
@immutable
class ZyraSourceCopy {
  const ZyraSourceCopy(this.key, {this.arguments = const {}});
  ZyraSourceCopy.capture(this.key, {Map<String, Object?> arguments = const {}})
    : arguments = Map.unmodifiable(arguments);

  final String key;
  final Map<String, Object?> arguments;

  String get original => key.replaceAllMapped(RegExp(r'\{(\w+)\}'), (match) {
    if (!arguments.containsKey(match[1])) {
      throw ArgumentError('Missing original app-copy argument');
    }
    final value = arguments[match[1]];
    return value is ZyraSourceCopy ? value.original : '$value';
  });

  String display(BuildContext context) => key.isEmpty
      ? ''
      : zyraAppCopy(
          context,
          key,
          arguments: arguments.map(
            (name, value) => MapEntry(
              name,
              value is ZyraSourceCopy
                  ? value.display(context)
                  : zyraAppArgument(context, value),
            ),
          ),
        );
}

/// A const-compatible display sink for explicitly classified app copy. This
/// takes a catalog key, never guesses templates from rendered member values.
class ZyraAppText extends StatelessWidget {
  const ZyraAppText(
    this.copyKey, {
    super.key,
    this.arguments = const {},
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.semanticsIdentifier,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
  });

  final String copyKey;
  final Map<String, String> arguments;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final TextScaler? textScaler;
  final int? maxLines;
  final String? semanticsLabel, semanticsIdentifier;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;

  @override
  Widget build(BuildContext context) {
    final controller = ZyraLanguageScope.maybeOf(context);
    final shown = zyraAppCopy(context, copyKey, arguments: arguments);
    final readingStyle = controller == null
        ? style
        : zyraLanguageReadingStyle(
            style ?? const TextStyle(),
            controller.language,
            text: shown,
          );
    return Text(
      shown,
      style: readingStyle,
      strutStyle: strutStyle,
      textAlign: switch (textAlign) {
        TextAlign.left when controller != null => TextAlign.start,
        TextAlign.right when controller != null => TextAlign.end,
        _ => textAlign,
      },
      textDirection: textDirection,
      locale: locale,
      softWrap: controller == null ? softWrap : true,
      overflow: controller == null ? overflow : TextOverflow.visible,
      textScaler: textScaler,
      maxLines: controller == null ? maxLines : null,
      semanticsLabel: semanticsLabel == null
          ? null
          : zyraAppCopy(context, semanticsLabel!, arguments: arguments),
      semanticsIdentifier: semanticsIdentifier,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
    );
  }
}

/// One explicitly source-owned emphasized phrase. Its source key and original
/// arguments remain separate from the full sentence and from member input.
@immutable
class ZyraRichCopyPart {
  const ZyraRichCopyPart(
    this.key, {
    this.arguments = const {},
    this.style,
    this.recognizer,
  });
  final String key;
  final Map<String, String> arguments;
  final TextStyle? style;
  final GestureRecognizer? recognizer;
}

/// Compose styled source placeholders in the order declared by the catalog.
/// Marker tokens represent caller-declared spans, never rendered-word matches.
TextSpan zyraComposeRichCopy(
  String key, {
  Map<String, String> arguments = const {},
  required Map<String, ZyraRichCopyPart> highlighted,
  required String Function(String key, Map<String, String> arguments) resolve,
  TextStyle? style,
  TextStyle Function(TextStyle style, String text)? readingStyle,
}) {
  if (highlighted.keys.any(arguments.containsKey)) {
    throw ArgumentError(
      'An inline source slot cannot also be an original argument',
    );
  }
  if (highlighted.isEmpty) {
    final shown = resolve(key, arguments);
    return TextSpan(
      text: shown,
      style: style == null || readingStyle == null
          ? style
          : readingStyle(style, shown),
    );
  }
  final text = {
    for (final entry in highlighted.entries)
      entry.key: resolve(entry.value.key, entry.value.arguments),
  };
  var prefix = '\uFFF0source';
  while ([
    key,
    ...arguments.values,
    ...text.values,
  ].any((value) => value.contains(prefix))) {
    prefix += 'x';
  }
  final markers = <String, String>{};
  for (final name in highlighted.keys) {
    markers[name] = '$prefix${markers.length}\uFFF1';
  }
  final shown = resolve(key, {...arguments, ...markers});
  final actual = shown.replaceAllMapped(
    RegExp(markers.values.map(RegExp.escape).join('|')),
    (match) =>
        text[markers.entries.singleWhere((e) => e.value == match[0]).key]!,
  );
  final base = style == null || readingStyle == null
      ? style
      : readingStyle(style, actual);
  final children = <InlineSpan>[];
  var offset = 0;
  final used = <String>{};
  while (offset < shown.length) {
    String? name;
    var next = shown.length;
    for (final marker in markers.entries) {
      final at = shown.indexOf(marker.value, offset);
      if (at >= 0 && at < next) {
        next = at;
        name = marker.key;
      }
    }
    if (next > offset) {
      children.add(TextSpan(text: shown.substring(offset, next)));
    }
    if (name == null) break;
    final phrase = text[name]!;
    final originalStyle = highlighted[name]!.style;
    children.add(
      TextSpan(
        text: phrase,
        recognizer: highlighted[name]!.recognizer,
        style: originalStyle == null || readingStyle == null
            ? originalStyle
            : readingStyle(originalStyle, phrase),
      ),
    );
    used.add(name);
    offset = next + markers[name]!.length;
  }
  if (used.length != highlighted.length) {
    throw StateError('A translated inline source placeholder is missing');
  }
  return TextSpan(style: base, children: children);
}

TextSpan zyraAppRichCopy(
  BuildContext context,
  String key, {
  Map<String, String> arguments = const {},
  required Map<String, ZyraRichCopyPart> highlighted,
  TextStyle? style,
}) => zyraComposeRichCopy(
  key,
  arguments: arguments,
  highlighted: highlighted,
  resolve: (key, arguments) => zyraAppCopy(context, key, arguments: arguments),
  style: style,
  readingStyle: (style, text) =>
      zyraAppReadingStyle(context, style, text: text),
);
