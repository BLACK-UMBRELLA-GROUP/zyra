import '../support/lock52_card_navigation_driver.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_draft_compatibility_score_designs.dart';
import 'package:zyra/dev/zyra_guardian_history_presentation.dart';
import 'package:zyra/dev/zyra_one_journey_concept_shell.dart';
import 'package:zyra/dev/zyra_one_journey_guardian_tabs.dart';
import 'package:zyra/dev/zyra_one_journey_inside_page.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/models/zyra_compatibility_area.dart';
import 'package:zyra/dev/zyra_planned_zyra_one_upgrade_page.dart';
import 'package:zyra/services/zyra_account_state.dart';
import 'package:zyra/widgets/zyra_compatibility_area_row.dart';
import 'package:zyra/widgets/zyra_shell_navigation.dart';

import 'baseline_capture_support.dart';

const _sara = 'draft-sara';
const _aisha = 'draft-aisha';
const _hassan = 'draft-guardian-hassan';
const _otherGuardian = 'draft-guardian-yusuf';
const _activeRow = 'draft_guardian_compatibility_$_sara';
const _cta = 'draft_compatibility_area_action';
const _captures = String.fromEnvironment(
  'ZYRA_LINE88_COMPATIBILITY_CAPTURE_DIR',
);
DateTime _endedAt() => DateTime.utc(2026, 10, 29, 12);

ViewRequestDraftModel _model({
  int count = 1,
  DateTime? date,
  bool dated = false,
}) {
  final model = ViewRequestDraftModel(
    capacity: 3,
    clock: () => date ?? _endedAt(),
  );
  if (dated) {
    expect(
      model.replacePreviewJourneys([
        for (final profile in draftProfiles.skip(1).take(count))
          (profileId: profile.id, stage: 'salam_exchange'),
      ]),
      isTrue,
    );
  } else {
    expect(model.seedJourneys(count), isTrue);
  }
  return model;
}

void _reveal(
  ViewRequestDraftModel model,
  String subject, {
  bool mutual = true,
}) {
  expect(model.sendSalam(subject), isTrue);
  expect(model.simulatePeerSalam(subject), isTrue);
  expect(model.chooseStageContinue(subject), isTrue);
  expect(model.simulatePeerStageContinue(subject), isTrue);
  expect(model.advanceStage(subject), isTrue);
  expect(model.chooseCompatibilityReveal(subject), isTrue);
  if (mutual) expect(model.simulatePeerCompatibilityReveal(subject), isTrue);
}

ZyraPreviewNavigationCheckpoint _checkpoint(
  ViewRequestDraftModel model, {
  bool guardian = true,
  bool basic = true,
  String? plan,
  bool main = true,
  bool share = false,
  bool linked = true,
  int seeker = 0,
  int tab = 1,
  List<String> pages = const [],
  String? subject,
  int? attempt,
}) => ZyraPreviewNavigationCheckpoint(
  guardian: guardian,
  model: model.snapshot(),
  tab: tab,
  pages: pages,
  guardianJourneyId: subject,
  guardianJourneyAttemptRevision: attempt,
  guardianMembership: plan ?? (basic ? 'Guardian Basic' : 'Guardian One'),
  mainGuardianId: main ? _hassan : _otherGuardian,
  removedGuardians: linked ? const [] : const [_hassan],
  guardianHistory: share ? const {_hassan: true} : const {},
  guardianTabs: ZyraGuardianTabsSnapshot(seeker: seeker),
);

Future<void> _mount(
  BaselineHarness harness,
  ZyraPreviewNavigationCheckpoint checkpoint, {
  DateTime Function()? clock,
}) => harness.mount(
  guardian: checkpoint.guardian,
  checkpoint: checkpoint,
  previewClock: clock ?? _endedAt,
);

Future<void> _back(BaselineHarness harness) async {
  await harness.tester.binding.handlePopRoute();
  await harness.flush();
}

Future<void> _openJourney(
  BaselineHarness harness, {
  bool workspace = false,
}) async {
  if (workspace) {
    await harness.tap('guardian_seeker_0');
    harness.assertPage('guardian_seeker');
  }
  await harness.tap('guardian_journey');
  harness.assertPage('guardian');
  await harness.tester.pump(const Duration(seconds: 2));
  await harness.flush();
  _expectPair(harness, _sara);
}

void _expectPair(BaselineHarness harness, String id) {
  final scene = harness.tester.widget<ZyraOneJourneyInsidePage>(
    find.byType(ZyraOneJourneyInsidePage),
  );
  final person = draftProfiles.firstWhere((person) => person.id == id);
  expect(scene.guardian, isTrue);
  expect(scene.ownName, 'Adam');
  expect(scene.state.peerId, id);
  expect(scene.state.peerName, person.firstName);
  expect(harness.latest.guardianJourneyId, id);
  expect(find.text('Adam'), findsOneWidget);
  expect(find.text(person.firstName), findsOneWidget);
}

Finder get _reader => find.byType(ZyraCompatibilityScoreReader);

String _pastRow(DraftEndedJourneyAttempt attempt) =>
    'draft_guardian_past_compatibility_${attempt.profileId}_${attempt.id}';

String _summaryRow(DraftEndedJourneyAttempt attempt) =>
    'guardian_ended_${attempt.id}';

void _expectReadOnlySummary(
  BaselineHarness harness,
  DraftEndedJourneyAttempt attempt, {
  bool visible = true,
}) {
  final tester = harness.tester;
  final row = harness.key(_summaryRow(attempt));
  expect(row, visible ? findsOneWidget : findsNothing);
  expect(harness.key(_pastRow(attempt)), findsNothing);
  expect(find.text('Compatibility score'), findsNothing);
  expect(_reader, findsNothing);
  expect(find.byType(ZyraOneUpgradePage), findsNothing);
  if (!visible) return;
  final summary = tester.widget<ZyraGuardianEndedHistoryRow>(
    find.ancestor(of: row, matching: find.byType(ZyraGuardianEndedHistoryRow)),
  );
  expect(summary.row.id, attempt.id);
  expect(summary.row.seekerName, 'Adam');
  expect(summary.row.otherFirstName, 'Sara');
  expect(summary.row.startedAt, attempt.startedAt);
  expect(summary.row.endedAt, attempt.endedAt);
  expect(
    tester
        .widgetList<Text>(find.descendant(of: row, matching: find.byType(Text)))
        .map((text) => text.data),
    ['Adam & Sara', summary.row.dates, 'Journey ended'],
  );
  expect(find.descendant(of: row, matching: find.byType(Image)), findsNothing);
  expect(
    find.descendant(
      of: row,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is InkWell ||
            widget is GestureDetector ||
            widget is ButtonStyleButton ||
            widget is IconButton,
      ),
    ),
    findsNothing,
  );
  expect(harness.latest.pages, ['guardian_ended']);
  expect(
    tester
        .widget<ZyraShellNavigation>(find.byType(ZyraShellNavigation))
        .currentIndex,
    2,
  );
}

VoidCallback _rowTap(BaselineHarness harness) {
  // LOCK53 puts this real reader action under STRONGEST AREAS. Keep the
  // captured route callback and all existing owner/attempt assertions.
  final control = harness.key(_activeRow);
  final widget = harness.tester.widget(control);
  return widget is InkWell ? widget.onTap! : (widget as TextButton).onPressed!;
}

Future<void> _selectJourney(BaselineHarness harness, String id) async {
  // The selected Journey now changes on the actual Journeys card carousel.
  await harness.tap('inside_leave');
  final people = draftProfiles
      .where(
        (person) =>
            harness.shellFixture.model.stateFor(person.id) ==
            DraftJourneyState.active,
      )
      .toList();
  final index = people.indexWhere((person) => person.id == id);
  expect(index, isNonNegative);
  await harness.tap('guardian_journey_dot_target_$index');
  await harness.tap('guardian_journey');
  harness.assertPage('guardian');
  expect(harness.latest.guardianJourneyId, id);
}

Future<void> _capture(
  BaselineHarness harness,
  String state,
  String reached,
) async {
  if (_captures.isEmpty && !baselineTextAuditOnly) return;
  await harness.capture(
    'compatibility',
    'guardian_compatibility',
    state,
    reached,
  );
}

void _expectAreas(WidgetTester tester, {required bool locked}) {
  expect(compatibilityPageDots(tester).index, 1);
  expect(find.text('Every area'), findsOneWidget);
  final page = find.byKey(const ValueKey('draft_compatibility_areas'));
  final rows = find.descendant(
    of: page,
    matching: find.byType(ZyraCompatibilityAreaRow),
  );
  expect(
    tester.widgetList<ZyraCompatibilityAreaRow>(rows).map((row) => row.area),
    ZyraCompatibilityArea.values,
  );
  expect(
    find.descendant(of: page, matching: find.textContaining('%')),
    findsNothing,
  );
  final reader = tester.widget<ZyraCompatibilityScoreReader>(_reader);
  if (locked) {
    expect(reader.areaBands, isNull);
    expect(find.text('Locked'), findsNWidgets(12));
    for (final band in ZyraCompatibilityBand.values) {
      expect(find.text(band.label), findsNothing);
    }
    final gate = reader.areaGate;
    expect(gate?.onUnlock, isNull);
    expect(gate?.onBuyMore, isNull);
    expect(gate?.balance, 0);
    expect(find.text('See Guardian One'), findsOneWidget);
    expect(find.textContaining('Unlock'), findsNothing);
  } else {
    expect(reader.areaGate, isNull);
    expect(reader.areaBands?.keys, ZyraCompatibilityArea.values);
    expect(find.text('Locked'), findsNothing);
    expect(find.text('See Guardian One'), findsNothing);
    for (final band in ZyraCompatibilityBand.values) {
      expect(find.text(band.label), findsWidgets);
    }
  }
}

void main() {
  setUpAll(() => baselineSetUp(evidenceRoot: null));
  tearDownAll(baselineTearDown);

  for (final viewport in [
    (const Size(430, 932), const EdgeInsets.only(top: 59, bottom: 34), false),
    (const Size(375, 667), const EdgeInsets.only(top: 20), true),
  ]) {
    final (size, safePadding, workspace) = viewport;
    final dimensions = '${size.width.round()}x${size.height.round()}';
    testWidgets('Guardian Basic locked areas through Journey at $dimensions', (
      tester,
    ) async {
      final harness = BaselineHarness(
        tester,
        group: 'line88_guardian_compatibility_$dimensions',
        outputRoot: _captures,
        evidenceRoot: _captures,
        flatOutput: true,
        logicalSize: size,
        safePadding: safePadding,
        reduceMotion: true,
      );
      final model = _model();
      _reveal(model, _sara, mutual: false);
      await _mount(harness, _checkpoint(model, tab: workspace ? 3 : 1));
      await _openJourney(harness, workspace: workspace);
      expect(harness.key(_activeRow), findsNothing);
      expect(_reader, findsNothing);
      await _capture(
        harness,
        'one_reveal_$dimensions',
        'Guardian Journey after one reveal',
      );

      final fixture = harness.shellFixture;
      final access = fixture.compatibilityAccess!;
      expect(access.unlock(_sara), isTrue);
      expect(fixture.model.simulatePeerCompatibilityReveal(_sara), isTrue);
      expect(fixture.refresh(), isTrue);
      await harness.flush();
      expect(harness.key(_activeRow), findsOneWidget);
      await _capture(
        harness,
        'both_reveals_$dimensions',
        'Guardian Journey after both reveals',
      );
      await harness.tap(_activeRow);
      expect(_reader, findsOneWidget);
      expect(compatibilityPageDots(tester).index, 0);
      expect(harness.key('draft_compatibility_overall_score'), findsOneWidget);
      await _capture(
        harness,
        'journey_basic_overall_$dimensions',
        'Guardian Basic Overall after both reveals',
      );

      await tester.drag(
        harness.key('draft_compatibility_score_pages'),
        const Offset(-240, 0),
      );
      await harness.flush();
      _expectAreas(tester, locked: true);
      await _capture(
        harness,
        'journey_basic_locked_$dimensions',
        'Guardian Basic Journey → Every area',
      );
      await tapCompatibilityOtherPage(tester);
      expect(compatibilityPageDots(tester).index, 0);
      await tapCompatibilityOtherPage(tester);
      final stale = tester.widget<FilledButton>(harness.key(_cta)).onPressed!;
      await harness.tap(_cta);
      expect(find.byType(ZyraOneUpgradePage), findsOneWidget);
      expect(find.text('Guardian One'), findsWidgets);
      await harness.tapText('Not now');
      stale();
      await harness.flush();
      expect(find.byType(ZyraOneUpgradePage), findsNothing);
      expect(_reader, findsOneWidget);
      expect(access.balance, 0);
      expect(access.isUnlocked(_sara), isTrue);
    });

    testWidgets(
      'Guardian One reads both pages for the selected Journey at $dimensions',
      (tester) async {
        final harness = BaselineHarness(
          tester,
          group: 'line91_guardian_one_$dimensions',
          outputRoot: _captures,
          evidenceRoot: _captures,
          flatOutput: true,
          logicalSize: size,
          safePadding: safePadding,
          reduceMotion: true,
        );
        final model = _model(count: 2);
        _reveal(model, _sara);
        await _mount(harness, _checkpoint(model, basic: false, subject: _sara));
        await _openJourney(harness);
        final oldRow = _rowTap(harness);
        await _selectJourney(harness, _aisha);
        _expectPair(harness, _aisha);
        expect(find.text('Compatibility score'), findsNothing);
        oldRow();
        await harness.flush();
        expect(_reader, findsNothing);
        await _selectJourney(harness, _sara);
        await harness.tap(_activeRow);
        expect(compatibilityPageDots(tester).index, 0);
        await _capture(
          harness,
          'journey_one_overall_$dimensions',
          'Guardian One Journey → Compatibility score',
        );
        await tapCompatibilityOtherPage(tester);
        _expectAreas(tester, locked: false);
        await _capture(
          harness,
          'journey_one_areas_$dimensions',
          'Guardian One Journey → Every area',
        );
      },
    );

    for (final basic in [true, false]) {
      final plan = basic ? 'basic' : 'one';
      testWidgets('Guardian $plan read-only Past summary at $dimensions', (
        tester,
      ) async {
        final harness = BaselineHarness(
          tester,
          group: 'line91_guardian_past_${plan}_$dimensions',
          outputRoot: _captures,
          evidenceRoot: _captures,
          flatOutput: true,
          logicalSize: size,
          safePadding: safePadding,
          reduceMotion: true,
        );
        final model = _model(dated: true);
        _reveal(model, _sara);
        expect(model.end(_sara, mainGuardianId: _hassan), isTrue);
        final attempt = model.currentEndedAttemptFor(_sara)!;
        expect(attempt.guardiansWithView, contains(_hassan));
        expect(attempt.progress.compatibilityConsent, isTrue);
        expect(attempt.progress.peerCompatibilityConsent, isTrue);
        await _mount(
          harness,
          _checkpoint(model, share: true, basic: basic, tab: 2),
        );
        await harness.tap('guardian_ended');
        _expectReadOnlySummary(harness, attempt);
        expect(
          harness.latest.guardianMembership,
          basic ? 'Guardian Basic' : 'Guardian One',
        );
        await _capture(
          harness,
          'past_${plan}_overall_$dimensions',
          'Guardian $plan My ZYRA Ended first-name/date-only summary; no rich reader',
        );
        await harness.tap(_summaryRow(attempt));
        _expectReadOnlySummary(harness, attempt);
        expect(
          harness.shellFixture.model.currentEndedAttemptFor(_sara)?.id,
          attempt.id,
        );
        expect(
          harness.shellFixture.model
              .currentEndedAttemptFor(_sara)
              ?.guardiansWithView,
          attempt.guardiansWithView,
        );
        await _capture(
          harness,
          'past_${plan}_areas_$dimensions',
          'Tapping Guardian $plan read-only summary opens no compatibility page or areas',
        );
      });
    }
  }

  testWidgets('Additional Guardian View must be current and attempt scoped', (
    tester,
  ) async {
    final harness = BaselineHarness(tester, group: 'line88_attempt_view');
    final model = _model(count: 2);
    _reveal(model, _sara);
    _reveal(model, _aisha);
    expect(
      model.setSampleGuardianJourneyAccess(_hassan, _aisha, viewEnabled: true),
      isTrue,
    );
    await _mount(harness, _checkpoint(model, main: false, subject: _sara));
    expect(
      tester.widget<FilledButton>(harness.key('guardian_journey')).onPressed,
      isNull,
    );
    expect(find.byType(ZyraOneJourneyInsidePage), findsNothing);
    expect(harness.key(_activeRow), findsNothing);
    final fixture = harness.shellFixture;
    expect(
      fixture.model.setSampleGuardianJourneyAccess(
        _hassan,
        _sara,
        viewEnabled: true,
      ),
      isTrue,
    );
    expect(fixture.refresh(), isTrue);
    await harness.flush();
    await _openJourney(harness);
    final oldRow = _rowTap(harness);
    expect(
      fixture.model.setSampleGuardianJourneyAccess(
        _hassan,
        _sara,
        viewEnabled: false,
      ),
      isTrue,
    );
    oldRow();
    await harness.flush();
    expect(_reader, findsNothing);
    expect(fixture.refresh(), isTrue);
    await harness.flush();
    expect(harness.key(_activeRow), findsNothing);
  });

  testWidgets(
    'Reader CTA expires on plan, role, account and linked Seeker changes',
    (tester) async {
      final harness = BaselineHarness(
        tester,
        group: 'line88_reader_ownership',
        reduceMotion: true,
      );
      final model = _model();
      _reveal(model, _sara);
      await _mount(harness, _checkpoint(model));
      await _openJourney(harness);
      final oldRow = _rowTap(harness);
      await harness.tap(_activeRow);
      await tapCompatibilityOtherPage(tester);
      final oldCta = tester.widget<FilledButton>(harness.key(_cta)).onPressed!;
      final fixture = harness.shellFixture;
      expect(fixture.setGuardianBasic(_hassan, false), isTrue);
      oldCta();
      await harness.flush();
      expect(find.byType(ZyraOneUpgradePage), findsNothing);
      expect(find.text('See Guardian One'), findsNothing);

      await _back(harness);
      await _back(harness);
      await harness.tap('guardian_seeker');
      oldRow();
      await harness.flush();
      expect(_reader, findsNothing);
      expect(find.text('Yusuf'), findsOneWidget);
      expect(harness.key('guardian_journey'), findsNothing);
      await harness.tap('guardian_seeker');
      await _openJourney(harness);
      final accountRow = _rowTap(harness);
      final account = ZyraAccountState.userId;
      ZyraAccountState.synchronize('line88-other-fixture-owner');
      ZyraAccountState.synchronize(account);
      accountRow();
      await harness.flush();
      expect(_reader, findsNothing);

      await _mount(harness, _checkpoint(model));
      await _openJourney(harness);
      final roleRow = _rowTap(harness);
      expect(harness.shellFixture.selectRole(false), isTrue);
      roleRow();
      await harness.flush();
      expect(_reader, findsNothing);
    },
  );

  testWidgets('Unrecognized Guardian plans do not admit a result', (
    tester,
  ) async {
    final harness = BaselineHarness(tester, group: 'line88_unknown_plan');
    final model = _model();
    _reveal(model, _sara);

    await _mount(harness, _checkpoint(model, plan: 'Seeker One'));
    await harness.tap('guardian_journey');
    expect(find.byType(ZyraOneJourneyInsidePage), findsNothing);
    expect(harness.key(_activeRow), findsNothing);

    await _mount(harness, _checkpoint(model, basic: false));
    await _openJourney(harness);
    await harness.tap(_activeRow);
    expect(_reader, findsOneWidget);
    expect(
      harness.shellFixture.refresh(
        state: const ZyraOneJourneyShellFixtureState(
          guardianMembership: 'Inactive',
        ),
      ),
      isTrue,
    );
    await harness.flush();
    expect(_reader, findsNothing);
    expect(find.byType(ZyraOneUpgradePage), findsNothing);
    await _back(harness);
    expect(harness.key(_activeRow), findsNothing);
  });

  testWidgets(
    'Restoration cannot revive a reader or substitute a newer attempt',
    (tester) async {
      final harness = BaselineHarness(tester, group: 'line88_restore');
      final model = _model();
      _reveal(model, _sara);
      await _mount(harness, _checkpoint(model));
      await _openJourney(harness);
      await harness.tap(_activeRow);
      final saved = harness.latest;
      await _mount(harness, saved);
      expect(_reader, findsNothing);

      final previous = model.attemptRevisionFor(_sara);
      expect(model.seedJourneys(1), isTrue);
      _reveal(model, _sara);
      expect(model.attemptRevisionFor(_sara), isNot(previous));
      await _mount(
        harness,
        _checkpoint(
          model,
          pages: const ['guardian'],
          subject: _sara,
          attempt: previous,
        ),
      );
      expect(harness.key(_activeRow), findsNothing);
      expect(_reader, findsNothing);
    },
  );

  testWidgets('A linked Seeker Circle opens its exact current Journey', (
    tester,
  ) async {
    final harness = BaselineHarness(tester, group: 'line88_circle_journey');
    final model = _model(count: 2);
    _reveal(model, _sara);
    await _mount(harness, _checkpoint(model, tab: 3));
    await harness.tap('guardian_seekers_chat');
    await harness.tap('circle_topics_topic_$_sara');
    await harness.tap('circle_topics_view_journey');
    expect(harness.latest.pages, ['guardian_circle', 'guardian']);
    expect(harness.latest.guardianJourneyId, _sara);
    _expectPair(harness, _sara);
    await harness.tap(_activeRow);
    expect(_reader, findsOneWidget);
    expect(compatibilityPageDots(tester).index, 0);
  });

  for (final denied in [
    'share',
    'archive View',
    'mutual reveal',
    'safety',
    'link',
  ]) {
    testWidgets(
      'Past summary never admits rich compatibility when missing $denied',
      (tester) async {
        final harness = BaselineHarness(tester, group: 'line88_past_denied');
        final model = _model(dated: true);
        _reveal(model, _sara, mutual: denied != 'mutual reveal');
        expect(
          model.end(
            _sara,
            mainGuardianId: denied == 'archive View' ? _otherGuardian : _hassan,
          ),
          isTrue,
        );
        final attempt = model.currentEndedAttemptFor(_sara)!;
        expect(
          attempt.guardiansWithView.contains(_hassan),
          denied != 'archive View',
        );
        expect(attempt.progress.compatibilityConsent, isTrue);
        expect(
          attempt.progress.peerCompatibilityConsent,
          denied != 'mutual reveal',
        );
        if (denied == 'safety') expect(model.block(_sara), isTrue);
        expect(model.canSeeEndedAttempt(attempt), denied != 'safety');
        await _mount(
          harness,
          _checkpoint(
            model,
            share: denied != 'share',
            linked: denied != 'link',
            tab: 2,
          ),
        );
        if (denied != 'link') await harness.tap('guardian_ended');
        // Main sees permitted summaries even with sharing off, no archived View,
        // or no mutual reveal. None of those rows grants the richer reader.
        _expectReadOnlySummary(
          harness,
          attempt,
          visible: denied != 'link' && denied != 'safety',
        );
        expect(
          harness.shellFixture.model.currentEndedAttemptFor(_sara)?.id,
          attempt.id,
        );
        expect(
          harness.shellFixture.model
              .currentEndedAttemptFor(_sara)
              ?.guardiansWithView,
          attempt.guardiansWithView,
        );
        if (denied == 'safety') {
          expect(harness.shellFixture.model.isBlocked(_sara), isTrue);
          expect(find.text('No ended Journeys to show.'), findsOneWidget);
        }
      },
    );
  }

  testWidgets(
    'Past summaries preserve each archived attempt without granting rich compatibility',
    (tester) async {
      final harness = BaselineHarness(tester, group: 'line88_archive_attempt');
      final earlier = _model(date: DateTime.utc(2026, 10, 10), dated: true);
      _reveal(earlier, _sara);
      expect(
        earlier.setSampleGuardianJourneyAccess(
          _hassan,
          _sara,
          viewEnabled: true,
        ),
        isTrue,
      );
      expect(earlier.end(_sara, mainGuardianId: _otherGuardian), isTrue);
      final olderAttempt = earlier.currentEndedAttemptFor(_sara)!;
      final newer = _model(dated: true);
      _reveal(newer, _sara);
      expect(newer.end(_sara, mainGuardianId: _otherGuardian), isTrue);
      final latestAttempt = newer.currentEndedAttemptFor(_sara)!;
      final pair = ViewRequestDraftModel.fromSnapshot(
        newer.snapshot(),
        earlierAttempts: [olderAttempt],
      );
      // Summary access does not retroactively change either archived grant.
      expect(olderAttempt.guardiansWithView, contains(_hassan));
      expect(latestAttempt.guardiansWithView, isNot(contains(_hassan)));
      expect(olderAttempt.progress.compatibilityConsent, isTrue);
      expect(olderAttempt.progress.peerCompatibilityConsent, isTrue);
      expect(latestAttempt.progress.compatibilityConsent, isTrue);
      expect(latestAttempt.progress.peerCompatibilityConsent, isTrue);
      await _mount(harness, _checkpoint(pair, share: true, tab: 2));
      await harness.tap('guardian_ended');
      _expectReadOnlySummary(harness, latestAttempt);
      _expectReadOnlySummary(harness, olderAttempt);
      expect(
        tester
            .widgetList<ZyraGuardianEndedHistoryRow>(
              find.byType(ZyraGuardianEndedHistoryRow),
            )
            .map((row) => row.row.id),
        [latestAttempt.id, olderAttempt.id],
      );
      await harness.tap(_summaryRow(olderAttempt));
      expect(_reader, findsNothing);

      // Time alone keeps the exact summaries and original grants intact.
      final later = olderAttempt.endedAt!.add(const Duration(days: 365));
      await _mount(
        harness,
        _checkpoint(pair, share: true, tab: 2),
        clock: () => later,
      );
      await harness.tap('guardian_ended');
      _expectReadOnlySummary(harness, latestAttempt);
      _expectReadOnlySummary(harness, olderAttempt);
      await harness.tap(_summaryRow(olderAttempt));
      expect(_reader, findsNothing);
      final retained = harness.shellFixture.model.endedAttemptsFor(_sara);
      expect(retained, hasLength(2));
      expect(
        retained
            .singleWhere((attempt) => attempt.id == olderAttempt.id)
            .guardiansWithView,
        olderAttempt.guardiansWithView,
      );
      expect(
        retained
            .singleWhere((attempt) => attempt.id == latestAttempt.id)
            .guardiansWithView,
        latestAttempt.guardiansWithView,
      );
      expect(
        harness.shellFixture.model.currentEndedAttemptFor(_sara)?.id,
        latestAttempt.id,
      );
    },
  );

  for (final openReader in [false, true]) {
    testWidgets(
      'Past ${openReader ? 'tapped summary' : 'summary row'} stays read-only beyond the previous deadline',
      (tester) async {
        final harness = BaselineHarness(
          tester,
          group: 'line88_guardian_past',
          outputRoot: _captures,
          evidenceRoot: _captures,
          flatOutput: true,
          reduceMotion: true,
        );
        final model = _model(dated: true);
        _reveal(model, _sara);
        expect(model.end(_sara, mainGuardianId: _hassan), isTrue);
        final attempt = model.currentEndedAttemptFor(_sara)!;
        final rowKey = _summaryRow(attempt);
        final deadline = DateTime.utc(2027, 1, 29, 12);
        var now = deadline.subtract(const Duration(seconds: 30));
        await _mount(
          harness,
          _checkpoint(model, share: true, tab: 2),
          clock: () => now,
        );
        await harness.tap('guardian_ended');
        _expectReadOnlySummary(harness, attempt);
        if (openReader) {
          await harness.tap(rowKey);
          _expectReadOnlySummary(harness, attempt);
          await _capture(
            harness,
            'past_basic_locked_430x932',
            'Guardian Basic summary remains read-only after tap before previous cutoff',
          );
        } else {
          await _capture(
            harness,
            'past_row_430x932',
            'Guardian My ZYRA Ended first-name/date-only summary without compatibility action',
          );
        }

        now = deadline;
        await tester.pump(const Duration(seconds: 30));
        await harness.flush();
        _expectReadOnlySummary(harness, attempt);
        if (!openReader) {
          await harness.tap(rowKey);
          _expectReadOnlySummary(harness, attempt);
        }
        expect(
          harness.shellFixture.model.currentEndedAttemptFor(_sara)?.id,
          attempt.id,
        );
        expect(
          harness.shellFixture.model.endedAttemptsFor(_sara),
          hasLength(1),
        );
        expect(
          harness.shellFixture.model
              .currentEndedAttemptFor(_sara)
              ?.guardiansWithView,
          attempt.guardiansWithView,
        );
        expect(
          harness.shellFixture.model
              .currentEndedAttemptFor(_sara)
              ?.progress
              .compatibilityConsent,
          isTrue,
        );
        expect(
          harness.shellFixture.model
              .currentEndedAttemptFor(_sara)
              ?.progress
              .peerCompatibilityConsent,
          isTrue,
        );
        await _capture(
          harness,
          'past_${openReader ? 'reader' : 'row'}_retained_430x932',
          'Guardian Past summary remains read-only without richer access after previous cutoff',
        );
      },
    );
  }
}
