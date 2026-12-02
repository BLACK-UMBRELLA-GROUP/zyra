import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_guardian_history_presentation.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/theme/zyra_text.dart';
import 'package:zyra/widgets/zyra_focus_dashboard.dart';
import 'package:zyra/widgets/zyra_shell_navigation.dart';

import '../support/received_request_fixture.dart';
import 'baseline_capture_support.dart';
import 'line156_text_audit.dart';

const _capture = bool.fromEnvironment('ZYRA_LINE186_CAPTURE');
const _output = 'build/line186/root';
Finder _key(String id) => find.byKey(ValueKey(id));

Future<void> _shot(BaselineHarness h, String name) async {
  if (!_capture) return;
  final previous = debugDisableShadows;
  try {
    debugDisableShadows = false;
    await h.prepareRasterFrame();
    void repaint(RenderObject node) {
      node.markNeedsPaint();
      node.visitChildren(repaint);
    }

    repaint(h.tester.renderObject(_key('zyra-founder-baseline-boundary')));
    await h.tester.pump(const Duration(milliseconds: 2600));
    await h.capture(
      'line186',
      name,
      name,
      'Actual guarded preview route',
      fileName: '$name.png',
    );
  } finally {
    debugDisableShadows = previous;
  }
}

void main() {
  setUpAll(() => baselineSetUp(evidenceRoot: '$_output/environment'));
  tearDownAll(baselineTearDown);
  for (final size in [const Size(430, 932), const Size(375, 667)]) {
    for (final scale in [1.0, 23 / 17]) {
      testWidgets('LINE186 Focus and empty Journey ${size.width} @$scale', (
        t,
      ) async {
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        final suffix = size.width == 430 && scale == 1
            ? ''
            : '_${size.width.toInt()}_${scale == 1 ? 'normal' : 'cap'}';
        final h = BaselineHarness(
          t,
          group: 'line186_root$suffix',
          logicalSize: size,
          devicePixelRatio: 3,
          textScale: scale,
          safePadding: size.width == 375
              ? const EdgeInsets.only(top: 20)
              : const EdgeInsets.only(top: 59, bottom: 34),
          reduceMotion: true,
          flatOutput: true,
          outputRoot: '$_output/screens',
          evidenceRoot: '$_output/environment',
        );
        for (final basic in [false, true]) {
          final model = ReceivedRequestFixture(capacity: basic ? 1 : 3);
          expect(model.seedJourneys(1), isTrue);
          await h.mount(
            tab: 2,
            model: model,
            initialSeekerBasic: basic,
            seekerMembership: basic ? 'Seeker Basic' : 'Seeker One',
          );
          final dashboard = t.widget<ZyraFocusDashboard>(
            find.byType(ZyraFocusDashboard),
          );
          expect(dashboard.greeting, 'Assalamu alaikum, Adam.');
          expect(dashboard.tileColumns, 2);
          expect(
            dashboard.items.any((item) => item.id == 'preference-quick-check'),
            isFalse,
          );
          final first = t.getRect(_key('concept-my-requests'));
          final second = t.getRect(_key('concept-my-introductions'));
          final third = t.getRect(_key('concept-my-ended'));
          expect(first.top, closeTo(second.top, .01));
          expect(first.width, closeTo(second.width, .01));
          expect(third.top, greaterThan(first.bottom));
          await _shot(
            h,
            '${basic ? 'dr20_my_zyra__seeker_basic' : 'dr19_my_zyra__seeker_one'}$suffix',
          );
          await t.ensureVisible(_key('focus-notifications'));
          await h.flush();
          await line156Audit(
            h,
            'my_zyra_${basic ? 'basic' : 'one'}$suffix',
            outputRoot: '$_output/audit',
          );
          await h.tap('concept-my-ended');
          expect(
            t
                .widget<ZyraShellNavigation>(find.byType(ZyraShellNavigation))
                .currentIndex,
            2,
          );
        }
        await h.mount(
          tab: 1,
          receivedRequest: false,
          model: ViewRequestDraftModel(capacity: 3),
        );
        expect(_key('journey_tab_empty_surface'), findsOneWidget);
        expect(find.text('No Journey yet'), findsOneWidget);
        await _shot(h, 'dr26_journey__no_journey$suffix');
        await line156Audit(
          h,
          'no_journey$suffix',
          outputRoot: '$_output/audit',
        );
        await h.tap('journey_tab_browse');
        expect(
          t
              .widget<ZyraShellNavigation>(find.byType(ZyraShellNavigation))
              .currentIndex,
          0,
        );
        expect(t.takeException(), isNull);
      });
      testWidgets(
        'LINE186 Guardian history retains nav ${size.width} @$scale',
        (t) async {
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          final suffix = size.width == 430 && scale == 1
              ? ''
              : '_${size.width.toInt()}_${scale == 1 ? 'normal' : 'cap'}';
          final h = BaselineHarness(
            t,
            group: 'line186_history$suffix',
            logicalSize: size,
            devicePixelRatio: 3,
            textScale: scale,
            reduceMotion: true,
            flatOutput: true,
            safePadding: size.width == 375
                ? const EdgeInsets.only(top: 20)
                : const EdgeInsets.only(top: 59, bottom: 34),
            outputRoot: '$_output/screens',
            evidenceRoot: '$_output/environment',
          );
          final model = ViewRequestDraftModel(
            clock: () => DateTime.utc(2026, 12, 1),
          );
          expect(
            model.replacePreviewJourneys([
              (profileId: 'draft-sara', stage: 'salam_exchange'),
            ]),
            isTrue,
          );
          expect(
            model.end('draft-sara', mainGuardianId: 'draft-guardian-hassan'),
            isTrue,
          );
          await h.mount(
            guardian: true,
            tab: 2,
            model: model,
            previewClock: () => DateTime.utc(2026, 12, 1),
          );
          await h.tap('guardian_ended');
          expect(
            t
                .widget<ZyraShellNavigation>(find.byType(ZyraShellNavigation))
                .currentIndex,
            2,
          );
          final nav = _key('compact-nav-surface');
          expect(nav.hitTestable(), findsOneWidget);
          final navRect = t.getRect(nav);
          expect(navRect.top, greaterThan(0));
          expect(navRect.bottom, lessThanOrEqualTo(size.height));
          expect(find.text('Adam & Sara'), findsOneWidget);
          final rows = find.byType(ZyraGuardianEndedHistoryRow);
          expect(rows, findsOneWidget);
          expect(
            find.descendant(of: rows, matching: find.byType(Image)),
            findsNothing,
          );
          expect(find.text('View profile'), findsNothing);
          await _shot(h, 'dr25_guardian__ended_journeys$suffix');
          await line156Audit(
            h,
            'guardian_ended$suffix',
            outputRoot: '$_output/audit',
          );
          expect(t.takeException(), isNull);
        },
      );
    }
  }
  test('LOCK52 normal text cap remains 23/17', () {
    expect(ZyraText.limitScaler(TextScaler.linear(3)).scale(17), 23);
    if (_capture) Directory('$_output/screens').createSync(recursive: true);
  });
}
