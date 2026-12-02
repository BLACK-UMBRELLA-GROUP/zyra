import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/screens/browse/browse_screen.dart';
import 'package:zyra/screens/home/home_shell.dart';
import 'package:zyra/theme/zyra_interaction_style.dart';
import 'browse_more_actions_haptics_test.dart' show registerBrowseMoreActionsHapticsSetup;

void main() {
  final calls = registerBrowseMoreActionsHapticsSetup();

  testWidgets('Browse three-dot action emits haptic and opens once', (
    tester,
  ) async {
    var opens = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ZyraBrowseMoreActionsButton(onPressed: () => opens++),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('browse-more-actions')));
    await tester.pump();

    expect(opens, 1);
    expect(
      calls.where(
        (call) =>
            call.method == 'HapticFeedback.vibrate' &&
            call.arguments == 'HapticFeedbackType.lightImpact',
      ),
      hasLength(1),
    );
  });

  testWidgets('Browse three-dot emits haptic on open and overlay close', (
    tester,
  ) async {
    var open = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => Stack(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: ZyraBrowseMoreActionsButton(
                    onPressed: () => setState(() => open = true),
                  ),
                ),
                if (open)
                  Positioned.fill(
                    child: ZyraBrowseActionModeDismissLayer(
                      onDismiss: () => setState(() => open = false),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    final button = find.byKey(const ValueKey('browse-more-actions'));
    await tester.tap(button);
    await tester.pump();
    expect(
      find.byKey(const ValueKey('browse-action-mode-dismiss-layer')),
      findsOneWidget,
    );

    await tester.tapAt(tester.getCenter(button));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('browse-action-mode-dismiss-layer')),
      findsNothing,
    );
    expect(
      calls.where(
        (call) =>
            call.method == 'HapticFeedback.vibrate' &&
            call.arguments == 'HapticFeedbackType.lightImpact',
      ),
      hasLength(2),
    );
  });

  testWidgets('Browse three-dot still opens when member haptics are off', (
    tester,
  ) async {
    ZyraInteractionStyle.selectHapticLevel(ZyraHapticLevel.off);
    var opens = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ZyraBrowseMoreActionsButton(onPressed: () => opens++),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('browse-more-actions')));
    await tester.pump();

    expect(opens, 1);
    expect(
      calls.where((call) => call.method == 'HapticFeedback.vibrate'),
      isEmpty,
    );
  });
}
