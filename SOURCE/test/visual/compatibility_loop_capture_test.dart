// Actual local Profiles reveal and both directions of the pager loop.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'baseline_capture_support.dart';

const _evidence = String.fromEnvironment('ZYRA_COMPATIBILITY_LOOP_CAPTURE_DIR');

void main() {
  setUpAll(() => baselineSetUp(evidenceRoot: null));
  tearDownAll(baselineTearDown);
  testWidgets('Compatibility actual reader pages after both wraps', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final h = BaselineHarness(
      tester,
      group: 'compatibility_loop',
      outputRoot: _evidence,
      evidenceRoot: _evidence,
      flatOutput: true,
    );
    await h.mount();
    await h.controls();
    await h.tap('draft_compatibility_unlock_1');
    await h.closeControls();
    // PF-10: use the displayed person's shared card row, retaining its lease.
    await h.tap('profile-detail-compatibility-row');
    h.assertPage('compatibility');
    await h.tap('draft_compatibility_reveal');
    expect(h.key('draft_compatibility_overall_score'), findsOneWidget);
    await h.tap('draft_compatibility_score_previous');
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('Every area'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
    await h.capture(
      'compatibility',
      'compatibility',
      'page_2',
      'Previous arrow from Overall wraps to Every area',
    );
    await tester.drag(
      h.key('draft_compatibility_score_pages'),
      const Offset(-300, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('Overall'), findsOneWidget);
    await h.capture(
      'compatibility',
      'compatibility',
      'page_1',
      'Left swipe from Every area wraps to Overall',
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  }, skip: _evidence.isEmpty);
}
