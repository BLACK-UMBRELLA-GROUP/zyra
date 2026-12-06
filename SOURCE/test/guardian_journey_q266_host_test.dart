// Q266: genuine My ZYRA/Journey navigation and device-local first-entry receipts.
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zyra/data/zyra_journey_stages.dart';
import 'package:zyra/dev/zyra_one_journey_guardian_tabs.dart';
import 'package:zyra/dev/zyra_one_journey_inside_page.dart';
import 'package:zyra/dev/zyra_draft_compatibility_score_designs.dart';
import 'package:zyra/dev/dev_discovery_directions.dart';
import 'package:zyra/dev/zyra_circle_topics_presentation.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/services/zyra_account_state.dart';
import 'package:zyra/services/zyra_developer_access.dart';
import 'support/zyra_hidden_dev_controls_driver.dart';
import 'support/lock52_card_navigation_driver.dart';
import 'visual/baseline_capture_support.dart';

const _sara = 'draft-sara', _aisha = 'draft-aisha';
const _hassan = 'draft-guardian-hassan', _otherMain = 'draft-guardian-yusuf';
const _send = 'guardian_salam_back_$_sara';
Finder _key(String id) => find.byKey(ValueKey(id));
ZyraOneJourneyInsidePage _scene(WidgetTester t) =>
    t.widget(find.byType(ZyraOneJourneyInsidePage));

ViewRequestDraftModel _model(int stage, {bool two = false}) {
  final model = ViewRequestDraftModel(
    capacity: 3,
    clock: () => DateTime.utc(2026, 10, 29, 12),
  );
  expect(
    model.replacePreviewJourneys([
      (profileId: _sara, stage: ZyraJourneyStages.all[stage - 1].value),
      if (two)
        (profileId: _aisha, stage: ZyraJourneyStages.all[stage - 1].value),
    ]),
    isTrue,
  );
  return model;
}

ZyraPreviewNavigationCheckpoint _seed(
  ViewRequestDraftModel model, {
  bool main = true,
  bool basic = false,
  int tab = 2,
  List<String> pages = const [],
}) => ZyraPreviewNavigationCheckpoint(
  guardian: true,
  model: model.snapshot(),
  tab: tab,
  pages: pages,
  guardianTabs: const ZyraGuardianTabsSnapshot.quiet(),
  guardianJourneyId: _sara,
  guardianJourneyAttemptRevision: model.attemptRevisionFor(_sara),
  guardianMembership: basic ? 'Guardian Basic' : 'Guardian One',
  mainGuardianId: main ? _hassan : _otherMain,
);

BaselineHarness _host(WidgetTester t) {
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  return BaselineHarness(t, group: 'q266_host', reduceMotion: true);
}

Future<void> _nav(BaselineHarness h, int tab) async {
  if (find.byType(ZyraOneJourneyInsidePage).evaluate().isNotEmpty) {
    await h.tap('inside_leave');
  }
  await expandZyraPreviewTabBarIfIdle(h.tester);
  await h.tester.tapAt(h.tester.getCenter(_key('floating-nav-item-$tab')));
  await h.flush();
  expect(h.latest.tab, tab);
}

Future<void> _open(BaselineHarness h) async {
  await h.tap('guardian_journey');
  h.assertPage('guardian');
  await h.tester.pump(const Duration(seconds: 2));
  await h.flush();
}

Future<void> _protectedFlush(WidgetTester t) async {
  await t.pump(const Duration(milliseconds: 400));
  await t.pumpAndSettle();
  expect(t.takeException(), isNull);
}

Future<void> _protectedTap(WidgetTester t, String key) async {
  expect(_key(key).hitTestable(), findsOneWidget);
  await t.tap(_key(key));
  await _protectedFlush(t);
}

Future<ZyraShellTestFixture> _protected(
  WidgetTester t,
  ViewRequestDraftModel model, {
  bool basic = false,
}) async {
  final ready = Completer<void>();
  final fixture = ZyraShellTestFixture(model: model);
  t.view.physicalSize = const Size(430, 932);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  await t.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          padding: const EdgeInsets.only(top: 59, bottom: 34),
          viewPadding: const EdgeInsets.only(top: 59, bottom: 34),
          disableAnimations: true,
        ),
        child: child!,
      ),
      home: ViewRequestDraftScreen(
        key: UniqueKey(),
        ownerGeneration: ZyraAccountState.generation,
        ownerId: ZyraAccountState.userId,
        fixture: fixture.fixture,
        initialGuardianRole: true,
        initialCheckpoint: _seed(model, tab: 1, basic: basic),
        onPresentationReady: () {
          if (!ready.isCompleted) ready.complete();
        },
        onExit: () => fail('Protected Q266 test must stay in the preview.'),
      ),
    ),
  );
  for (var i = 0; i < 150 && !ready.isCompleted; i++) {
    await t.pump(const Duration(milliseconds: 20));
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
  }
  expect(ready.isCompleted, isTrue);
  await _protectedFlush(t);
  await _protectedTap(t, 'guardian_journey');
  await t.pump(const Duration(seconds: 2));
  await _protectedFlush(t);
  return fixture;
}

void main() {
  setUpAll(() => baselineSetUp(evidenceRoot: null));
  tearDownAll(baselineTearDown);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ZyraDeveloperAccess.setAuthorizedForTesting(true);
  });

  for (final main in [true, false]) {
    for (final basic in [true, false]) {
      testWidgets('${main ? 'Main' : 'Additional'} ${basic ? 'Basic' : 'One'} '
          'My ZYRA sends the same optional Salam as its Journey', (t) async {
        final h = _host(t);
        final model = _model(3);
        expect(
          model.setSampleGuardianMembership(
            _hassan,
            basic ? DraftGuardianMembership.basic : DraftGuardianMembership.one,
          ),
          isTrue,
        );
        expect(
          model.setSampleGuardianJourneyAccess(
            _hassan,
            _sara,
            viewEnabled: true,
          ),
          isTrue,
        );
        await h.mount(
          guardian: true,
          checkpoint: _seed(model, main: main, basic: basic),
        );
        expect(find.text('Sara sent Salam to your family'), findsOneWidget);
        expect(find.text('Adam · Meet the Guardians'), findsOneWidget);
        expect(
          find.text(
            'Adam and Sara have reached Meet the Guardians. You can send Salam back in the next 48 hours, if you wish.',
          ),
          findsOneWidget,
        );
        await h.tap(_send);
        expect(_key(_send), findsNothing);
        expect(find.text('Salam sent to Sara.'), findsOneWidget);
        await _nav(h, 1);
        await _open(h);
        expect(_scene(t).state.guardianSalamBackSent, isTrue);
        expect(_scene(t).state.stage, 3);
        expect(
          t.widget<FilledButton>(_key('inside_primary')).onPressed,
          isNull,
        );
        await _nav(h, 2);
        expect(_key(_send), findsNothing);
        await t.pumpWidget(const SizedBox.shrink());
      });
    }
  }

  testWidgets(
    'Journey send removes My ZYRA item and checkpoint keeps one state',
    (t) async {
      final h = _host(t);
      await h.mount(guardian: true, checkpoint: _seed(_model(3), tab: 1));
      await _open(h);
      expect(_scene(t).state.guardianSalamBackSent, isFalse);
      await h.tap('inside_primary');
      expect(_scene(t).state.guardianSalamBackSent, isTrue);
      await _nav(h, 2);
      expect(_key(_send), findsNothing);
      final saved = h.latest;
      await h.mount(guardian: true, checkpoint: saved);
      expect(_key(_send), findsNothing);
      await _nav(h, 1);
      await _open(h);
      expect(_scene(t).state.guardianSalamBackSent, isTrue);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'not-shared attempt exposes no Salam; revoked stale action cannot send',
    (t) async {
      final h = _host(t);
      final model = _model(3);
      await h.mount(guardian: true, checkpoint: _seed(model, main: false));
      expect(_key(_send), findsNothing);
      expect(find.text('Adam · Meet the Guardians'), findsNothing);
      expect(
        h.shellFixture.model.setSampleGuardianJourneyAccess(
          _hassan,
          _sara,
          viewEnabled: true,
        ),
        isTrue,
      );
      expect(h.shellFixture.refresh(), isTrue);
      await h.flush();
      final stale = t.widget<TextButton>(_key(_send)).onPressed!;
      expect(
        h.shellFixture.model.setSampleGuardianJourneyAccess(
          _hassan,
          _sara,
          viewEnabled: false,
        ),
        isTrue,
      );
      stale();
      await h.flush();
      expect(find.text('Salam sent to Sara.'), findsNothing);
      expect(h.shellFixture.refresh(), isTrue);
      await h.flush();
      expect(_key(_send), findsNothing);
      expect(
        h.shellFixture.model.setSampleGuardianJourneyAccess(
          _hassan,
          _sara,
          viewEnabled: true,
        ),
        isTrue,
      );
      expect(h.shellFixture.refresh(), isTrue);
      await h.flush();
      expect(_key(_send), findsOneWidget);
      await _nav(h, 1);
      await _open(h);
      expect(_scene(t).state.guardianSalamBackSent, isFalse);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('48-hour expiry and ending stage 3 remove item without sending', (
    t,
  ) async {
    final h = _host(t);
    var now = DateTime.utc(2026, 12, 6, 12);
    await h.mount(
      guardian: true,
      checkpoint: _seed(_model(3)),
      previewClock: () => now,
    );
    final stale = t.widget<TextButton>(_key(_send)).onPressed!;
    now = now.add(const Duration(hours: 48));
    await t.pump(const Duration(hours: 48));
    await h.flush();
    expect(_key(_send), findsNothing);
    stale();
    await h.flush();
    expect(find.text('Salam sent to Sara.'), findsNothing);
    await h.mount(
      guardian: true,
      checkpoint: _seed(_model(4)),
      previewClock: () => now,
    );
    expect(_key(_send), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('retained stage7 draft cannot mutate from My ZYRA home', (
    t,
  ) async {
    final h = _host(t);
    await h.mount(guardian: true, checkpoint: _seed(_model(7), tab: 1));
    await _open(h);
    final retained = _scene(t).state;
    expect(retained.beginGuardianQuestions(), isTrue);
    expect(retained.answerGuardianQuestion('Before leaving'), isTrue);
    await _nav(h, 2);
    expect(retained.answerGuardianQuestion('Off-scene stale answer'), isFalse);
    expect(retained.nextGuardianQuestion(), isFalse);
    expect(retained.sealGuardianAnswers(), isFalse);
    await t.pumpWidget(const SizedBox.shrink());
  });

  for (final ended in [false, true]) {
    testWidgets(
      'protected ${ended ? 'ended' : 'active'} Compatibility sheet rejects foreign and closed routes, then opens Basic reader',
      (t) async {
        final fixture = await _protected(t, _model(4), basic: true);
        if (ended) {
          expect(fixture.model.end(_sara, mainGuardianId: _hassan), isTrue);
          expect(fixture.refresh(), isTrue);
          await _protectedFlush(t);
          expect(_scene(t).endedSummary, isNotNull);
        }
        await _protectedTap(t, 'inside_options');
        final stale = t
            .widget<ListTile>(_key('guardian_inside_compatibility'))
            .onTap!;
        final navigator = Navigator.of(
          t.element(find.byType(ViewRequestDraftScreen)),
        );
        unawaited(
          navigator.push(
            MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: Text('Foreign cover')),
            ),
          ),
        );
        await _protectedFlush(t);
        stale();
        await _protectedFlush(t);
        expect(find.text('Foreign cover'), findsOneWidget);
        expect(fixture.latest!.pages, ['guardian']);
        expect(find.byType(ZyraCompatibilityScoreReader), findsNothing);
        navigator.pop();
        await _protectedFlush(t);
        navigator.pop();
        await _protectedFlush(t);
        stale();
        await _protectedFlush(t);
        expect(fixture.latest!.pages, ['guardian']);
        expect(find.byType(ZyraCompatibilityScoreReader), findsNothing);
        await _protectedTap(t, 'inside_options');
        await _protectedTap(t, 'guardian_inside_compatibility');
        expect(fixture.latest!.pages, ['guardian', 'guardian_compatibility']);
        expect(find.byType(ZyraCompatibilityScoreReader), findsOneWidget);
        await tapCompatibilityOtherPage(t);
        expect(find.text('See Guardian One'), findsOneWidget);
        await _protectedTap(t, 'draft_compatibility_area_action');
        expect(fixture.latest!.pages.last, 'guardian_compatibility_upgrade');
        await t.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  for (final ended in [false, true]) {
    testWidgets(
      'protected ${ended ? 'ended' : 'active'} Circle sheet opens its exact Journey topic',
      (t) async {
        final model = _model(4);
        final fixture = await _protected(t, model);
        String? past;
        if (ended) {
          expect(fixture.model.end(_sara, mainGuardianId: _hassan), isTrue);
          past = fixture.model.currentEndedAttemptFor(_sara)!.circleChatId;
          expect(past, isNotNull);
          expect(fixture.refresh(), isTrue);
          await _protectedFlush(t);
          expect(_scene(t).endedSummary, isNotNull);
        }
        await _protectedTap(t, 'inside_options');
        final control = find.widgetWithText(
          ListTile,
          'Talk about it in the Guardian Circle',
        );
        final stale = t.widget<ListTile>(control).onTap!;
        final navigator = Navigator.of(
          t.element(find.byType(ViewRequestDraftScreen)),
        );
        unawaited(
          navigator.push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  const Scaffold(body: Text('Foreign Circle cover')),
            ),
          ),
        );
        await _protectedFlush(t);
        stale();
        await _protectedFlush(t);
        expect(find.text('Foreign Circle cover'), findsOneWidget);
        expect(find.byType(ZyraCircleTopicsPresentation), findsNothing);
        navigator.pop();
        await _protectedFlush(t);
        navigator.pop();
        await _protectedFlush(t);
        stale();
        await _protectedFlush(t);
        expect(find.byType(ZyraCircleTopicsPresentation), findsNothing);
        await _protectedTap(t, 'inside_options');
        await t.tap(
          find.widgetWithText(ListTile, 'Talk about it in the Guardian Circle'),
        );
        await _protectedFlush(t);
        expect(fixture.latest!.pages, ['guardian', 'guardian_circle']);
        final topic = t.widget<ZyraCircleTopicsPresentation>(
          find.byType(ZyraCircleTopicsPresentation),
        );
        expect(topic.pastSelected, ended);
        expect(topic.selected, isNotNull);
        if (ended) {
          expect(topic.selected!.id, past);
          expect(topic.selected!.name, 'Sara');
          expect(topic.selected!.journeyReferenceId, isNull);
        } else {
          expect(topic.selected!.journeyReferenceId, _sara);
        }
        await t.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets(
    'Basic opens the existing guarded reader from the actual options sheet',
    (t) async {
      final h = _host(t);
      final model = _model(4);
      expect(model.compatibilityRevealed(_sara), isTrue);
      await h.mount(
        guardian: true,
        checkpoint: _seed(model, tab: 1, basic: true),
      );
      await _open(h);
      await h.tap('inside_options');
      expect(find.text('Compatibility score'), findsOneWidget);
      await h.tap('guardian_inside_compatibility');
      h.assertPage('guardian_compatibility');
      expect(find.byType(ZyraCompatibilityScoreReader), findsOneWidget);
      await tapCompatibilityOtherPage(t);
      expect(find.text('Locked'), findsWidgets);
      expect(find.text('See Guardian One'), findsOneWidget);
      await h.tap('draft_compatibility_area_action');
      h.assertPage('guardian_compatibility_upgrade');
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'an admitted ended scene opens its exact reader without admitting My ZYRA history',
    (t) async {
      final h = _host(t);
      final model = _model(4);
      await h.mount(guardian: true, checkpoint: _seed(model, tab: 1));
      await _open(h);
      expect(h.shellFixture.model.end(_sara, mainGuardianId: _hassan), isTrue);
      final ended = h.shellFixture.model.currentEndedAttemptFor(_sara)!;
      expect(h.shellFixture.refresh(), isTrue);
      await h.flush();
      expect(_scene(t).endedSummary, isNotNull);
      await h.tap('inside_options');
      await h.tap('guardian_inside_compatibility');
      h.assertPage('guardian_compatibility');
      expect(find.byType(ZyraCompatibilityScoreReader), findsOneWidget);
      expect(h.shellFixture.model.currentEndedAttemptFor(_sara)?.id, ended.id);
      await t.binding.handlePopRoute();
      await h.flush();
      expect(_scene(t).endedSummary, isNotNull);
      await h.tap('inside_leave');
      await _nav(h, 2);
      await h.tap('guardian_ended');
      expect(find.byType(ZyraOneJourneyInsidePage), findsNothing);
      expect(find.byType(ZyraCompatibilityScoreReader), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'first title persists for the same viewer and Journey across roles, '
    'sharing and account lifecycle; another Journey plays once',
    (t) async {
      final h = _host(t);
      final model = _model(4, two: true);
      final seed = _seed(model, tab: 1);
      await h.mount(guardian: true, checkpoint: seed);
      await h.tap('guardian_journey');
      expect(_key('guardian_inside_title'), findsOneWidget);
      await t.pump(const Duration(seconds: 2));
      await h.flush();
      expect(_key('guardian_inside_title'), findsNothing);
      expect(h.latest.guardianJourneyTitleReceipts, hasLength(1));
      await h.tap('guardian_inside_pause');
      expect(_scene(t).state.familyPaused, isTrue);
      expect(_key('guardian_inside_title'), findsNothing);
      await _nav(h, 2);
      await h.tap('guardian_reopen');
      await _nav(h, 1);
      await h.tap('guardian_journey');
      expect(_scene(t).state.familyPaused, isFalse);
      expect(_key('guardian_inside_title'), findsNothing);
      final saved = h.latest;
      final account = ZyraAccountState.userId;
      ZyraAccountState.synchronize('q266-another-account');
      ZyraAccountState.synchronize(account);
      await h.mount(guardian: true, checkpoint: saved);
      expect(_key('guardian_inside_title'), findsNothing);
      await _nav(h, 1);
      await h.tap('guardian_journey');
      expect(_key('guardian_inside_title'), findsNothing);
      expect(h.shellFixture.selectRole(false), isTrue);
      await h.flush();
      expect(h.shellFixture.selectRole(true), isTrue);
      await h.flush();
      await _nav(h, 1);
      await h.tap('guardian_journey');
      expect(_key('guardian_inside_title'), findsNothing);
      // No saved receipt is required: the on-device receipt also suppresses it.
      await h.mount(guardian: true, checkpoint: seed);
      await h.tap('guardian_journey');
      expect(_key('guardian_inside_title'), findsNothing);
      // A denied share and later grant do not turn this same viewer/Journey
      // back into a first entry. The device receipt survives a fresh shell.
      await h.mount(
        guardian: true,
        checkpoint: _seed(model, tab: 1, main: false),
      );
      expect(
        t.widget<FilledButton>(_key('guardian_journey')).onPressed,
        isNull,
      );
      expect(
        h.shellFixture.model.setSampleGuardianJourneyAccess(
          _hassan,
          _sara,
          viewEnabled: true,
        ),
        isTrue,
      );
      expect(h.shellFixture.refresh(), isTrue);
      await h.flush();
      await h.tap('guardian_journey');
      expect(_key('guardian_inside_title'), findsNothing);
      await h.mount(guardian: true, checkpoint: seed);
      await h.tap('guardian_journey');
      expect(_key('guardian_inside_title'), findsNothing);
      await h.tap('inside_leave');
      await h.tap('guardian_journey_dot_target_1');
      await h.tap('guardian_journey');
      expect(h.latest.guardianJourneyId, _aisha);
      expect(_key('guardian_inside_title'), findsOneWidget);
      await t.pump(const Duration(seconds: 2));
      await h.flush();
      await h.tap('inside_leave');
      await h.tap('guardian_journey');
      expect(_key('guardian_inside_title'), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
