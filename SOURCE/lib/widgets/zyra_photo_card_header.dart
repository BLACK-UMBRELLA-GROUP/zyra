import '../dev/zyra_app_copy.dart';
// PF-22–24 compact-card rule. Presentation only; callers own photos and actions.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/zyra_text.dart';

double zyraCardOneHeight(BuildContext context) =>
    8 +
    zyraCardTextHeight(
      context,
      'ONE',
      ZyraText.body(size: 11).copyWith(letterSpacing: 1, height: 1),
      100,
    );

TextPainter _painter(
  BuildContext context,
  TextStyle style,
  String text, {
  TextDirection? textDirection,
}) {
  final inherited = DefaultTextStyle.of(context);
  var effective = inherited.style.merge(
    zyraAppReadingStyle(context, style, text: text),
  );
  if (MediaQuery.boldTextOf(context)) {
    effective = effective.merge(const TextStyle(fontWeight: FontWeight.bold));
  }
  return TextPainter(
    text: TextSpan(text: text, style: effective),
    textDirection: textDirection ?? Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    textHeightBehavior: inherited.textHeightBehavior,
    textWidthBasis: inherited.textWidthBasis,
  );
}

String _words(
  BuildContext context,
  String text,
  TextStyle style,
  double width, {
  TextDirection? textDirection,
  bool preserveWholeWords = false,
}) {
  final painter = _painter(context, style, text, textDirection: textDirection);
  try {
    painter.layout(maxWidth: math.max(1, width - 2));
    final split = RegExp(r'\S+').allMatches(text).any((word) {
      final boxes = painter.getBoxesForSelection(
        TextSelection(baseOffset: word.start, extentOffset: word.end),
      );
      return boxes.isNotEmpty &&
          boxes.any((box) => (box.top - boxes.first.top).abs() > .01);
    });
    if (!preserveWholeWords && !split) return text;
    final lines = <String>[];
    for (final paragraph in text.split('\n')) {
      var line = '';
      for (final word in paragraph.split(RegExp(r'\s+'))) {
        if (word.isEmpty) continue;
        final candidate = line.isEmpty ? word : '$line $word';
        painter.text = TextSpan(text: candidate, style: painter.text!.style);
        painter.layout();
        if (line.isNotEmpty && painter.width > math.max(1, width - 2)) {
          lines.add(line);
          line = word;
        } else {
          line = candidate;
        }
      }
      lines.add(line);
    }
    return lines.join('\n');
  } finally {
    painter.dispose();
  }
}

double zyraCardTextHeight(
  BuildContext context,
  String text,
  TextStyle style,
  double width, {
  TextDirection? textDirection,
  bool preserveWholeWords = false,
}) {
  final painter = _painter(
    context,
    style,
    _words(
      context,
      text,
      style,
      width,
      textDirection: textDirection,
      preserveWholeWords: preserveWholeWords,
    ),
    textDirection: textDirection,
  );
  try {
    painter.layout(maxWidth: math.max(1, width));
    return painter.height;
  } finally {
    painter.dispose();
  }
}

Text zyraCardWords(
  BuildContext context,
  String text,
  TextStyle style,
  double width, {
  TextAlign align = TextAlign.start,
  Key? key,
  TextDirection? textDirection,
  bool preserveWholeWords = false,
  String? semanticsLabel,
}) {
  final rendered = _words(
    context,
    text,
    style,
    width,
    textDirection: textDirection,
    preserveWholeWords: preserveWholeWords,
  );
  final explicitLines = rendered != text;
  return Text(
    rendered,
    key: key,
    textDirection: textDirection,
    semanticsLabel: semanticsLabel ?? text,
    softWrap: preserveWholeWords ? false : !explicitLines,
    overflow: preserveWholeWords || explicitLines ? TextOverflow.visible : null,
    textAlign: align,
    style: zyraAppReadingStyle(context, style, text: text),
  );
}

/// The switch depends on the measured text and the height left after the
/// card's facts/actions, including the member's text scaler. Screen model and
/// screen width do not select the compact state.
class ZyraPhotoCardHeader extends StatelessWidget {
  const ZyraPhotoCardHeader({
    super.key,
    required this.identity,
    required this.availableHeight,
    required this.width,
    required this.portraitSize,
    required this.largeTextHeight,
    required this.portraitBuilder,
    required this.textBuilder,
  });
  final String identity;
  final double availableHeight, width, portraitSize, largeTextHeight;
  final Widget Function(double size) portraitBuilder;
  final Widget Function(double width, bool compact) textBuilder;

  bool get compact => availableHeight < portraitSize + 12 + largeTextHeight;

  @override
  Widget build(BuildContext context) => compact
      ? Row(
          key: ValueKey('compact_photo_header_$identity'),
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            portraitBuilder(64),
            const SizedBox(width: 14),
            Expanded(child: textBuilder(math.max(1, width - 78), true)),
          ],
        )
      : Column(
          key: ValueKey('stacked_photo_header_$identity'),
          mainAxisSize: MainAxisSize.min,
          children: [
            portraitBuilder(portraitSize),
            const SizedBox(height: 12),
            textBuilder(width, false),
          ],
        );
}
