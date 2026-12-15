import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Inspect the Text rendered by a keyed shared copy widget without assuming
// the key belongs to Text itself. A missing or ambiguous descendant fails.
Text renderedText(WidgetTester tester, Finder target) {
  final widget = tester.widget(target);
  if (widget is Text) return widget;
  return tester.widget<Text>(
    find.descendant(of: target, matching: find.byType(Text)),
  );
}
