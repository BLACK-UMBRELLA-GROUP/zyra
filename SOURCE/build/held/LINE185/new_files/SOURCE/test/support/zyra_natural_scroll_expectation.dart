import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Verifies that all laid-out content contributes to the reading extent.
/// Shared text and padding jobs may change that extent without clipping it.
double expectZyraNaturalScrollExtent(WidgetTester tester, Finder scrollable) {
  expect(scrollable, findsOneWidget);
  final state = tester.state<ScrollableState>(scrollable);
  expect(state.position.axis, Axis.vertical);
  final readerFinder = find
      .ancestor(
        of: scrollable,
        matching: find.byWidgetPredicate(
          (widget) => widget is SingleChildScrollView,
        ),
      )
      .first;
  final reader = tester.widget<SingleChildScrollView>(readerFinder);
  expect(reader.child, isNotNull);
  final content = find.byWidget(reader.child!);
  expect(content, findsOneWidget);
  final padding = (reader.padding ?? EdgeInsets.zero).resolve(
    Directionality.of(tester.element(readerFinder)),
  );
  final expected = math.max(
    0.0,
    tester.getSize(content).height +
        padding.vertical -
        state.position.viewportDimension,
  );
  expect(state.position.maxScrollExtent, closeTo(expected, .01));
  return expected;
}

/// Every laid-out text run retains its last line in the existing reader.
Future<void> expectZyraReadingTextReachable(
  WidgetTester tester,
  Finder root,
  Finder scrollable,
) async {
  final position = tester.state<ScrollableState>(scrollable).position;
  final originalOffset = position.pixels;
  final texts = find
      .descendant(of: root, matching: find.byType(Text))
      .evaluate()
      .toList();
  for (final element in texts) {
    final text = element.widget as Text;
    final copy = (text.data ?? text.textSpan?.toPlainText() ?? '').trimRight();
    if (copy.isEmpty) continue;
    final target = find.byElementPredicate((candidate) => candidate == element);
    final richText = find.descendant(
      of: target,
      matching: find.byType(RichText),
    );
    if (richText.evaluate().isEmpty) continue;
    final paragraph = tester.renderObject<RenderParagraph>(richText.first);
    expect(paragraph.didExceedMaxLines, isFalse, reason: copy);
    await Scrollable.ensureVisible(element, alignment: 1);
    await tester.pumpAndSettle();
    // Selection boxes include the font's untrimmed ascent/descent. A title's
    // explicit line height can make those boxes extend above its laid-out
    // paragraph even when every painted letter is visible. Use the actual
    // line layout metrics to verify the last reading line instead.
    final painter =
        TextPainter(
          text: paragraph.text,
          textAlign: paragraph.textAlign,
          textDirection: paragraph.textDirection,
          textScaler: paragraph.textScaler,
          maxLines: paragraph.maxLines,
          ellipsis: paragraph.overflow == TextOverflow.ellipsis
              ? '\u2026'
              : null,
          locale: paragraph.locale,
          strutStyle: paragraph.strutStyle,
          textWidthBasis: paragraph.textWidthBasis,
          textHeightBehavior: paragraph.textHeightBehavior,
        )..layout(
          minWidth: paragraph.constraints.minWidth,
          maxWidth:
              paragraph.softWrap || paragraph.overflow == TextOverflow.ellipsis
              ? paragraph.constraints.maxWidth
              : double.infinity,
        );
    final lines = painter.computeLineMetrics();
    expect(lines, isNotEmpty, reason: copy);
    final lastLine = lines.last;
    final viewport = tester.getRect(scrollable);
    final bounds = MatrixUtils.transformRect(
      paragraph.getTransformTo(null),
      Rect.fromLTRB(
        0,
        lastLine.baseline - lastLine.ascent,
        paragraph.size.width,
        lastLine.baseline + lastLine.descent,
      ),
    );
    painter.dispose();
    expect(bounds.top, greaterThanOrEqualTo(viewport.top - .01), reason: copy);
    expect(
      bounds.bottom,
      lessThanOrEqualTo(viewport.bottom + .01),
      reason: copy,
    );
  }
  position.jumpTo(originalOffset);
  await tester.pumpAndSettle();
}
