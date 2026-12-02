import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/theme/zyra_colors.dart';
import 'package:zyra/theme/zyra_text.dart';
import 'package:zyra/widgets/zyra_glass_dialog.dart';
import 'package:zyra/widgets/zyra_confirm_sheet.dart';

void main() {
  setUp(() {
    ZyraText.useTestFontStubs = true;
    ZyraColors.restoreAppPalette(null);
  });
  tearDown(() => ZyraText.useTestFontStubs = false);

  test('centred app popups use the shared ZYRA modal API', () {
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final source = entity.readAsStringSync();
      if (source.contains('AlertDialog(') || source.contains('SimpleDialog(')) {
        offenders.add(entity.path);
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'Use showZyraGlassChoice/showZyraGlassNotice so centred popups do '
          'not regress to an unrelated platform dialog.',
    );
  });

  testWidgets('centred modal cards use the shared ivory surface', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ZyraGlassCard(
            child: Text('A shared notice', style: ZyraText.body()),
          ),
        ),
      ),
    );
    final surface = tester.widget<DecoratedBox>(
      find.byKey(const ValueKey('zyra_modal_surface')),
    );
    final decoration = surface.decoration as BoxDecoration;
    expect(decoration.color, ZyraColors.cardSurface);
    expect((decoration.border! as Border).top.color, ZyraColors.surfaceBorder);
    expect(
      find.ancestor(
        of: find.byKey(const ValueKey('zyra_modal_surface')),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).boxShadow ==
                  ZyraColors.cardShadows,
        ),
      ),
      findsOneWidget,
    );
    expect(find.byType(BackdropFilter), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final primary in [true, false]) {
    testWidgets('choice returns $primary without changing its action meaning', (
      tester,
    ) async {
      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await showZyraConfirm(
                    context: context,
                    icon: Icons.visibility_outlined,
                    title: 'Keep your choice',
                    body: 'The same confirmation, in the current app style.',
                    primaryLabel: 'Confirm',
                    secondaryLabel: 'Cancel',
                    primaryKey: const ValueKey('modal_confirm'),
                    secondaryKey: const ValueKey('modal_cancel'),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(ValueKey(primary ? 'modal_confirm' : 'modal_cancel')),
      );
      await tester.pumpAndSettle();
      expect(result, primary);
      expect(find.byKey(const ValueKey('zyra-confirm-sheet')), findsNothing);
    });
  }

  for (final keyboard in [false, true]) {
    testWidgets('long modal stays readable and actionable at 320px 2x text '
        '${keyboard ? 'with keyboard' : ''}', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.only(top: 24, bottom: 34),
              viewInsets: EdgeInsets.only(bottom: keyboard ? 200 : 0),
              textScaler: ZyraText.limitScaler(TextScaler.linear(2)),
            ),
            child: child!,
          ),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await showZyraConfirm(
                    context: context,
                    icon: Icons.delete_outline,
                    title: 'A long confirmation title',
                    body: List.filled(
                      5,
                      'Read the information before deciding. Your current '
                      'choice remains unchanged until you confirm.',
                    ).join(' '),
                    primaryLabel: 'Confirm',
                    secondaryLabel: 'Keep current choice',
                    primaryKey: const ValueKey('modal_confirm'),
                    secondaryKey: const ValueKey('modal_cancel'),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final scroll = find.descendant(
        of: find.byKey(const ValueKey('zyra-confirm-sheet')),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('modal_cancel')),
        180,
        scrollable: scroll,
      );
      await tester.tap(find.byKey(const ValueKey('modal_cancel')));
      await tester.pumpAndSettle();
      expect(result, false);
      expect(tester.takeException(), isNull);
    });
  }

  for (final dismissal in ['scrim', 'escape', 'swipe', 'slow async swipe']) {
    testWidgets('LOCK 28 hugs its content and treats $dismissal as Keep', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(375, 667);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var writes = 0;
      final results = <bool?>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  results.add(
                    await showZyraConfirm(
                      context: context,
                      title: 'Cancel Omar’s invitation?',
                      body:
                          'Omar won’t be able to accept it. You can invite him again at any time.',
                      primaryLabel: 'Cancel invitation',
                      secondaryLabel: 'Keep invitation',
                      personName: 'Omar',
                      onCommit: dismissal == 'slow async swipe'
                          ? () async {
                              writes++;
                              return null;
                            }
                          : null,
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final sheet = find.byKey(const ValueKey('zyra-confirm-sheet'));
      expect(tester.getRect(sheet).bottom, 667);
      expect(tester.getSize(sheet).height, inInclusiveRange(260, 450));
      expect(
        tester.getSize(find.byKey(const ValueKey('zyra-confirm-handle'))),
        const Size(40, 4),
      );
      expect(
        tester
            .getSize(find.widgetWithText(OutlinedButton, 'Cancel invitation'))
            .height,
        52,
      );
      expect(
        tester
            .getSize(find.widgetWithText(TextButton, 'Keep invitation'))
            .height,
        greaterThanOrEqualTo(44),
      );
      final barrier = tester.widget<AnimatedModalBarrier>(
        find.byType(AnimatedModalBarrier),
      );
      expect(barrier.color.value, const Color(0x611E1610));
      switch (dismissal) {
        case 'scrim':
          await tester.tapAt(const Offset(80, 70));
        case 'escape':
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        case 'swipe':
        case 'slow async swipe':
          final gesture = await tester.startGesture(
            tester.getCenter(find.text('Cancel Omar’s invitation?')),
          );
          await gesture.moveBy(const Offset(0, 28));
          await tester.pump(const Duration(milliseconds: 80));
          await gesture.moveBy(Offset(0, dismissal == 'swipe' ? 220 : 100));
          await tester.pump(const Duration(milliseconds: 200));
          await gesture.up();
      }
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
      expect(results, hasLength(1));
      expect(results.single, isNot(true));
      expect(writes, 0);
    });
  }

  for (final scale in [1.0, 2.0]) {
    for (final hasWrite in [false, true]) {
      testWidgets(
        'LOCK 28 grab handle keeps at 320px ${scale}x text, write $hasWrite',
        (tester) async {
          tester.view.physicalSize = const Size(320, 480);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final results = <bool?>[];
          var writes = 0;
          await tester.pumpWidget(
            MaterialApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: ZyraText.limitScaler(TextScaler.linear(scale)),
                  disableAnimations: true,
                ),
                child: child!,
              ),
              home: Builder(
                builder: (context) => Scaffold(
                  body: TextButton(
                    onPressed: () async => results.add(
                      await showZyraConfirm(
                        context: context,
                        title: 'Cancel Omar’s invitation?',
                        body:
                            'Omar won’t be able to accept it. You can invite him again at any time.',
                        primaryLabel: 'Cancel invitation',
                        secondaryLabel: 'Keep invitation',
                        personName: 'Omar',
                        onCommit: hasWrite
                            ? () async {
                                writes++;
                                return null;
                              }
                            : null,
                      ),
                    ),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          );
          await tester.tap(find.text('Open'));
          await tester.pumpAndSettle();
          await tester.drag(
            find.byKey(const ValueKey('zyra-confirm-handle')),
            const Offset(0, 160),
          );
          await tester.pumpAndSettle();
          expect(find.byType(ZyraConfirmSheet), findsNothing);
          expect(results, [false]);
          expect(writes, 0);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'asynchronous confirmation stays open during a write and can retry',
    (tester) async {
      final firstWrite = Completer<String?>();
      var writes = 0;
      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await showZyraConfirm(
                    context: context,
                    title: 'End with Sara?',
                    body: 'Your Timeline stays.',
                    primaryLabel: 'End Journey',
                    secondaryLabel: 'Keep Journey',
                    busyLabel: 'Ending…',
                    onCommit: () async =>
                        ++writes == 1 ? firstWrite.future : null,
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('End Journey'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(40, 40));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Ending…'), findsOneWidget);
      expect(result, isNull);
      firstWrite.complete('Try again.');
      await tester.pumpAndSettle();
      expect(find.text('Try again.'), findsOneWidget);
      await tester.tap(find.text('End Journey'));
      await tester.pumpAndSettle();
      expect(writes, 2);
      expect(result, isTrue);
    },
  );
}
