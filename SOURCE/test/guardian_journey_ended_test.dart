// LOCK53 part2: active ending metadata; history summaries keep their prior disclosure.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/data/zyra_journey_stages.dart';
import 'package:zyra/dev/zyra_one_journey_guardian_tabs.dart';
import 'package:zyra/dev/zyra_one_journey_inside_page.dart';
import 'package:zyra/dev/zyra_one_journey_inside_state.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';

import 'visual/baseline_capture_support.dart';
import 'support/zyra_hidden_dev_controls_driver.dart';

const _sara = 'draft-sara';
const _hassan = 'draft-guardian-hassan';
const _yusuf = 'draft-guardian-yusuf';
final _end = DateTime.utc(2026, 12, 3, 20);

ViewRequestDraftModel _ended({
  DraftJourneyEndReason reason = DraftJourneyEndReason.preferNotToSay,
  bool peerEnded = false,
}) {
  var now = DateTime.utc(2026, 11, 19, 20);
  final model = ViewRequestDraftModel(capacity: 3, clock: () => now);
  expect(
    model.replacePreviewJourneys([
      (profileId: _sara, stage: ZyraJourneyStages.all[4].value),
    ]),
    isTrue,
  );
  now = _end;
  expect(
    model.end(
      _sara,
      mainGuardianId: _hassan,
      reason: reason,
      peerEnded: peerEnded,
    ),
    isTrue,
  );
  return model;
}

ZyraPreviewNavigationCheckpoint _seed(
  ViewRequestDraftModel model, {
  bool main = true,
  bool share = false,
  List<String> pages = const [],
}) => ZyraPreviewNavigationCheckpoint(
  guardian: true,
  model: model.snapshot(),
  tab: 2,
  pages: pages,
  guardianMembership: 'Guardian Basic',
  guardianTabs: const ZyraGuardianTabsSnapshot.quiet(),
  mainGuardianId: main ? _hassan : _yusuf,
  guardianHistory: share ? const {_hassan: true} : const {},
);

void main() {
  setUpAll(() => baselineSetUp(evidenceRoot: null));
  tearDownAll(baselineTearDown);

  test(
    'preview end metadata preserves defaults and snapshot actor/reason; read-only scene cannot change any stage',
    () {
      final ordinary = _ended();
      final original = ordinary.currentEndedAttemptFor(_sara)!;
      expect(original.reason, DraftJourneyEndReason.preferNotToSay);
      expect(original.peerEnded, isFalse);
      expect(original.progress.stageIndex, 4);
      expect(original.startedAt, DateTime.utc(2026, 11, 19, 20));
      expect(original.endedAt, _end);
      final safety = _ended(
        reason: DraftJourneyEndReason.safetyConcern,
        peerEnded: true,
      );
      final restored = ViewRequestDraftModel.fromSnapshot(safety.snapshot());
      final attempt = restored.currentEndedAttemptFor(_sara)!;
      expect(attempt.reason, DraftJourneyEndReason.safetyConcern);
      expect(attempt.peerEnded, isTrue);
      expect(attempt.progress.stageIndex, 4);
      expect(attempt.startedAt, original.startedAt);
      expect(attempt.endedAt, original.endedAt);
      final state = ZyraJourneyInsideState(
        peerId: _sara,
        peerName: 'Sara',
        initialStage: 3,
        readOnly: true,
        canAct: () => true,
        hasOwnMainGuardian: () => true,
        hasPeerMainGuardian: () => true,
        role: () => ZyraJourneyInsideRole.mainGuardian,
        canSimulate: () => true,
      );
      addTearDown(state.dispose);
      expect(state.active, isTrue);
      expect(state.sendSalamBack(), isFalse);
      expect(state.continueStage(), isFalse);
      expect(state.simulateFamilySalam(ownFamily: true), isFalse);
      expect(state.simulate48HoursPassed(), isFalse);
      final detached = ZyraJourneyInsideState.fromSnapshot(
        snapshot: state.snapshot(),
        canAct: () => true,
        hasOwnMainGuardian: () => true,
        hasPeerMainGuardian: () => true,
        role: () => ZyraJourneyInsideRole.seeker,
        canSimulate: () => true,
      );
      addTearDown(detached.dispose);
      expect(detached.readOnly, isTrue);
      expect(detached.sendGuardianSalam(), isFalse);
      expect(detached.continueStage(), isFalse);
      expect(detached.stage, 3);
    },
  );

  testWidgets(
    'only an admitted open active Journey shows its safe ending; history and restored routes stay summary-only',
    (t) async {
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final h = BaselineHarness(
        t,
        group: 'line189_guardian_ended',
        outputRoot: 'build/line189/ended',
        evidenceRoot: 'build/line189/ended',
        devicePixelRatio: 1,
        reduceMotion: true,
      );
      var now = DateTime.utc(2026, 11, 19, 20);
      final model = ViewRequestDraftModel(capacity: 3, clock: () => now);
      expect(
        model.replacePreviewJourneys([
          (profileId: _sara, stage: ZyraJourneyStages.all[4].value),
        ]),
        isTrue,
      );
      await h.mount(
        guardian: true,
        previewClock: () => now,
        checkpoint: ZyraPreviewNavigationCheckpoint(
          guardian: true,
          model: model.snapshot(),
          tab: 1,
          pages: const [],
          guardianMembership: 'Guardian Basic',
        ),
      );
      await h.tap('guardian_journey');
      final previous = t.widget<ZyraOneJourneyInsidePage>(
        find.byType(ZyraOneJourneyInsidePage),
      );
      final oldActiveLeave = previous.onLeave;
      expect(previous.endedSummary, isNull);
      now = _end;
      expect(
        h.shellFixture.changeModel(() {
          expect(
            h.shellFixture.model.end(
              _sara,
              mainGuardianId: _hassan,
              reason: DraftJourneyEndReason.safetyConcern,
              peerEnded: true,
            ),
            isTrue,
          );
        }),
        isTrue,
      );
      await h.flush();
      final page = t.widget<ZyraOneJourneyInsidePage>(
        find.byType(ZyraOneJourneyInsidePage),
      );
      expect(previous.state.active, isFalse);
      expect(page.endedSummary, isNotNull);
      expect(page.endedSummary!.endedBy, 'Sara');
      expect(page.endedSummary!.reason, 'Prefer not to say');
      expect(page.endedSummary!.dates, '19 Nov – 3 Dec 2026');
      expect(page.endedSummary!.stage, 5);
      expect(page.endedSummary!.stageName, 'Building a Life');
      expect(page.state.readOnly, isTrue);
      expect(find.text('STAGE 5 OF 8 · JOURNEY ENDED'), findsOneWidget);
      expect(find.text('Prefer not to say'), findsOneWidget);
      expect(find.textContaining('Safety concern'), findsNothing);
      expect(h.key('inside_message'), findsNothing);
      expect(h.key('guardian_inside_read'), findsNothing);
      oldActiveLeave();
      await h.flush();
      expect(find.byType(ZyraOneJourneyInsidePage), findsOneWidget);
      final oldLeave = page.onLeave;
      final ended = ViewRequestDraftModel.fromSnapshot(h.latest.model);
      final attempt = ended.currentEndedAttemptFor(_sara)!;
      await h.tap('inside_primary');
      expect(h.latest.tab, 1);
      expect(find.byType(ZyraOneJourneyInsidePage), findsNothing);
      await expandZyraPreviewTabBarIfIdle(t);
      await t.tapAt(
        t.getCenter(find.byKey(const ValueKey('floating-nav-item-2'))),
      );
      await h.flush();
      expect(h.latest.tab, 2);
      await h.tap('guardian_focus_adam');
      await h.flush();
      expect(find.byType(ZyraOneJourneyInsidePage), findsNothing);
      expect(find.text('Prefer not to say'), findsNothing);

      final navigator = t.state<NavigatorState>(find.byType(Navigator));
      final foreign = MaterialPageRoute<void>(
        builder: (_) => const Scaffold(
          body: SizedBox(key: ValueKey('ended_foreign_route')),
        ),
      );
      unawaited(navigator.push(foreign));
      await h.flush();
      oldLeave();
      oldActiveLeave();
      await h.flush();
      expect(foreign.isCurrent, isTrue);
      await t.pumpWidget(const SizedBox.shrink());
      await h.flush();
      for (final main in [true, false]) {
        await h.mount(
          guardian: true,
          previewClock: () => now,
          checkpoint: _seed(
            ended,
            main: main,
            share: true,
            pages: ['guardian_ended'],
          ),
        );
        final row = h.key('guardian_ended_${attempt.id}');
        expect(row, findsOneWidget);
        await h.tap('guardian_ended_${attempt.id}');
        expect(h.latest.pages, ['guardian_ended']);
        expect(find.byType(ZyraOneJourneyInsidePage), findsNothing);
        expect(find.text('Prefer not to say'), findsNothing);
        expect(find.text('Building a Life'), findsNothing);
        expect(
          find.descendant(of: row, matching: find.byType(Image)),
          findsNothing,
        );
        await t.pumpWidget(const SizedBox.shrink());
        await h.flush();
      }
      await h.mount(
        guardian: true,
        previewClock: () => now,
        checkpoint: ZyraPreviewNavigationCheckpoint(
          guardian: true,
          model: ended.snapshot(),
          tab: 1,
          pages: ['guardian'],
          guardianJourneyId: _sara,
          guardianJourneyAttemptRevision: ended.attemptRevisionFor(_sara),
        ),
      );
      expect(find.byType(ZyraOneJourneyInsidePage), findsNothing);
      expect(find.text('Prefer not to say'), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
