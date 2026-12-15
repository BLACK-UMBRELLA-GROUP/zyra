import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/theme/zyra_text.dart';
import 'package:zyra/widgets/floating_nav_bar.dart';
import 'package:zyra/widgets/zyra_swipe_track.dart';

void main() {
  setUp(() => ZyraText.useTestFontStubs = true);
  tearDown(() => ZyraText.useTestFontStubs = false);
  for (final locked in [false, true]) {
    testWidgets(
      'RTL ${locked ? 'locked' : 'legacy'} nav hits the displayed logical destination',
      (t) async {
        final taps = <int>[];
        var direction = TextDirection.rtl;
        late StateSetter change;
        await t.pumpWidget(
          MaterialApp(
            home: StatefulBuilder(
              builder: (context, setState) {
                change = setState;
                return Directionality(
                  textDirection: direction,
                  child: Scaffold(
                    body: Stack(
                      children: [
                        FloatingNavBar(
                          currentIndex: 1,
                          lockedTabBar: locked,
                          commitOnRelease: !locked,
                          onTap: taps.add,
                          items: const [
                            FloatingNavItem(icon: Icons.search, label: 'First'),
                            FloatingNavItem(icon: Icons.home, label: 'Middle'),
                            FloatingNavItem(icon: Icons.person, label: 'Last'),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
        await t.pumpAndSettle();
        final first = find.byKey(const ValueKey('floating-nav-item-0'));
        final last = find.byKey(const ValueKey('floating-nav-item-2'));
        expect(t.getCenter(first).dx, greaterThan(t.getCenter(last).dx));
        await t.tap(last);
        await t.pumpAndSettle();
        expect(taps, [2]);
        taps.clear();
        final pointer = await t.startGesture(t.getCenter(first));
        await t.pump(const Duration(milliseconds: 100));
        change(() => direction = TextDirection.ltr);
        await t.pump();
        await pointer.up();
        await t.pumpAndSettle();
        expect(
          taps,
          isEmpty,
          reason: 'A retained pointer cannot choose under a changed direction',
        );
      },
    );
  }
  for (final direction in [TextDirection.ltr, TextDirection.rtl]) {
    testWidgets(
      '$direction swipe and explicit navigation reach the same logical next page',
      (t) async {
        var index = 0;
        final settled = <int>[];
        final controller = ZyraSwipeController();
        await t.pumpWidget(
          MaterialApp(
            home: Directionality(
              textDirection: direction,
              child: StatefulBuilder(
                builder: (context, setState) => Center(
                  child: SizedBox(
                    width: 300,
                    height: 240,
                    child: ZyraSwipeTrack(
                      controller: controller,
                      index: index,
                      itemCount: 3,
                      onSettled: (next) {
                        settled.add(next);
                        setState(() => index = next);
                      },
                      itemBuilder: (_, page) => ColoredBox(
                        key: ValueKey('page_$page'),
                        color: Colors.white,
                        child: Text('$page'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        final next = direction == TextDirection.rtl
            ? const Offset(180, 0)
            : const Offset(-180, 0);
        await t.drag(find.byType(ZyraSwipeTrack), next);
        await t.pumpAndSettle();
        expect(settled, [1]);
        controller.animateTo(2);
        await t.pumpAndSettle();
        expect(settled, [1, 2]);
      },
    );
  }
  testWidgets('direction change cancels a pending swipe settlement', (t) async {
    var direction = TextDirection.rtl;
    late StateSetter change;
    final settled = <int>[];
    final controller = ZyraSwipeController();
    await t.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (_, setState) {
            change = setState;
            return Directionality(
              textDirection: direction,
              child: Center(
                child: SizedBox(
                  width: 300,
                  height: 240,
                  child: ZyraSwipeTrack(
                    controller: controller,
                    index: 0,
                    itemCount: 2,
                    onSettled: settled.add,
                    itemBuilder: (_, page) => Text('$page'),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    controller.animateTo(1);
    await t.pump(const Duration(milliseconds: 40));
    change(() => direction = TextDirection.ltr);
    await t.pumpAndSettle();
    expect(settled, isEmpty);
    expect(controller.isMoving, false);
  });
}
