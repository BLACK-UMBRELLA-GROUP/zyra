// LOCK 52: retained route tests operate the same accessible dot buttons as members.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_draft_compatibility_score_designs.dart';
import 'package:zyra/dev/zyra_one_journey_filters_presentation.dart';
import 'package:zyra/widgets/zyra_profiles_components.dart';

ZyraProfilesDots compatibilityPageDots(WidgetTester tester) =>
    tester.widget<ZyraProfilesDots>(
      find.descendant(
        of: find.byType(ZyraCompatibilityScoreReader),
        matching: find.byType(ZyraProfilesDots),
      ),
    );

Future<void> tapCompatibilityOtherPage(
  WidgetTester tester, {
  bool settle = true,
}) async {
  final next = 1 - compatibilityPageDots(tester).index;
  await tester.tap(
    find.byKey(ValueKey('draft_compatibility_score_dot_target_$next')),
  );
  if (settle) await tester.pumpAndSettle();
}

Future<void> tapFilterStep(WidgetTester tester, int direction) async {
  final dots = tester.widget<ZyraProfilesDots>(
    find.descendant(
      of: find.byType(ZyraOneJourneyFiltersPresentation),
      matching: find.byType(ZyraProfilesDots),
    ),
  );
  final next = (dots.index + direction).clamp(0, dots.count - 1);
  await tester.tap(find.byKey(ValueKey('filter_dot_target_$next')));
  await tester.pumpAndSettle();
}
