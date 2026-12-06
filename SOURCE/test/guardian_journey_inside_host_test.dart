// LOCK53 part2: actual fictional Guardian host, guarded actions and readers.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/data/zyra_journey_stages.dart';
import 'package:zyra/dev/dev_discovery_directions.dart';
import 'package:zyra/dev/zyra_one_journey_guardian_tabs.dart';
import 'package:zyra/dev/zyra_one_journey_inside_page.dart';
import 'package:zyra/dev/zyra_one_journey_inside_state.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/services/zyra_account_state.dart';
import 'package:zyra/services/zyra_developer_access.dart';
import 'package:zyra/widgets/zyra_shell_navigation.dart';

import 'support/zyra_hidden_dev_controls_driver.dart';
import 'visual/baseline_capture_support.dart';

const _sara = 'draft-sara';
const _aisha = 'draft-aisha';
const _hassan = 'draft-guardian-hassan';
const _otherMain = 'draft-guardian-yusuf';
const _firstMessage =
    'Assalaamu alaikum, Sara. I am really glad our families feel good about this.';
Finder _key(String id) => find.byKey(ValueKey(id));
ZyraOneJourneyInsidePage _page(WidgetTester t) =>
    t.widget(find.byType(ZyraOneJourneyInsidePage));

ViewRequestDraftModel _model(int stage, {bool two = false}) {
  final model = ViewRequestDraftModel(capacity: 3);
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

void _grant(
  ViewRequestDraftModel model, {
  required bool basic,
  required bool view,
  required bool chat,
}) {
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
      viewEnabled: view,
      chatEnabled: basic ? false : chat,
    ),
    isTrue,
  );
}

ZyraPreviewNavigationCheckpoint _seed(
  ViewRequestDraftModel model, {
  bool main = true,
  bool basic = false,
  int tab = 1,
  String subject = _sara,
  List<String> pages = const [],
}) => ZyraPreviewNavigationCheckpoint(
  guardian: true,
  model: model.snapshot(),
  tab: tab,
  pages: pages,
  guardianTabs: const ZyraGuardianTabsSnapshot(),
  guardianJourneyId: subject,
  guardianJourneyAttemptRevision: model.attemptRevisionFor(subject),
  guardianMembership: basic ? 'Guardian Basic' : 'Guardian One',
  mainGuardianId: main ? _hassan : _otherMain,
);

BaselineHarness _host(WidgetTester t) {
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  return BaselineHarness(
    t,
    group: 'line189_guardian_host',
    outputRoot: 'build/line189/host',
    evidenceRoot: 'build/line189/host',
    reduceMotion: true,
    devicePixelRatio: 1,
  );
}

Future<void> _mount(BaselineHarness h, ZyraPreviewNavigationCheckpoint seed) =>
    h.mount(
      guardian: true,
      checkpoint: seed,
      previewClock: () => DateTime.utc(2026, 12, 4, 20),
    );

Future<void> _open(BaselineHarness h) async {
  await h.tap('guardian_journey');
  h.assertPage('guardian');
  expect(find.byType(ZyraOneJourneyInsidePage), findsOneWidget);
  expect(_page(h.tester).guardian, isTrue);
  expect(find.byType(ZyraShellNavigation), findsNothing);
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

Future<void> _flush(WidgetTester t) async {
  await t.pump(const Duration(milliseconds: 400));
  await t.pumpAndSettle();
  expect(t.takeException(), isNull);
}

Future<void> _tap(WidgetTester t, String key) async {
  final target = _key(key);
  expect(target, findsOneWidget);
  expect(target.hitTestable(), findsOneWidget);
  await t.tap(target);
  await _flush(t);
}

// Same admitted owner boundary as journey_inside_host_test, with the real
// protected screen. This is deliberately separate from unprotected captures.
Future<ZyraShellTestFixture> _mountProtected(
  WidgetTester t,
  ZyraPreviewNavigationCheckpoint seed, {
  ViewRequestDraftModel? fixtureModel,
}) async {
  final ready = Completer<void>();
  final fixture = ZyraShellTestFixture(model: fixtureModel);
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
        initialCheckpoint: seed,
        onPresentationReady: () {
          if (!ready.isCompleted) ready.complete();
        },
        onExit: () =>
            fail('Protected Guardian fixture must stay in the preview.'),
      ),
    ),
  );
  for (var i = 0; i < 150 && !ready.isCompleted; i++) {
    await t.pump(const Duration(milliseconds: 20));
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
  }
  expect(ready.isCompleted, isTrue, reason: 'Real bundled photos prepared');
  await _flush(t);
  return fixture;
}

void main() {
  setUpAll(() => baselineSetUp(evidenceRoot: null));
  tearDownAll(baselineTearDown);
  setUp(() => ZyraDeveloperAccess.setAuthorizedForTesting(true));
  tearDown(() => ZyraDeveloperAccess.setAuthorizedForTesting(true));

  for (final access in [
    (main: true, basic: false, chat: false, write: true),
    (main: true, basic: true, chat: false, write: false),
    (main: false, basic: false, chat: true, write: true),
    (main: false, basic: false, chat: false, write: false),
    (main: false, basic: true, chat: false, write: false),
  ]) {
    testWidgets(
      'Guardian Stage8 ${access.main ? 'Main' : 'Additional'} ${access.basic ? 'Basic' : 'One'} Chat=${access.chat}: View reads and actual writing=${access.write}',
      (t) async {
        final h = _host(t);
        final model = _model(8);
        _grant(model, basic: access.basic, view: true, chat: access.chat);
        await _mount(h, _seed(model, main: access.main, basic: access.basic));
        await _open(h);
        final page = _page(t);
        expect(page.state.stage, 8);
        expect(page.guardianMain, access.main);
        expect(page.guardianBasic, access.basic);
        expect(page.messages, hasLength(3));
        expect(find.text(_firstMessage), findsOneWidget);
        expect(
          _key('inside_message'),
          access.write ? findsOneWidget : findsNothing,
        );
        expect(
          _key('inside_send'),
          access.write ? findsOneWidget : findsNothing,
        );
        if (access.write) {
          await t.enterText(
            _key('inside_message'),
            'Fictional admitted Guardian message',
          );
          await h.tap('inside_send');
          expect(_page(t).messages, hasLength(4));
          expect(_page(t).messages.last.author, 'Hassan');
          expect(_page(t).messages.last.mine, isTrue);
          expect(
            _page(t).messages.last.text,
            'Fictional admitted Guardian message',
          );
        } else {
          expect(
            find.text(
              access.basic
                  ? 'You can read this conversation. Writing comes with Guardian One.'
                  : 'You can read this conversation. Adam has not switched Chat on for you.',
            ),
            findsOneWidget,
          );
          page.onSend('Rejected direct stale sender');
          await h.flush();
          expect(_page(t).messages, hasLength(3));
        }
        await h.tap('inside_who_can_read');
        expect(find.text('Who can see this Journey'), findsWidgets);
        final done = find.widgetWithText(FilledButton, 'Done');
        expect(done.hitTestable(), findsOneWidget);
        await t.tap(done);
        await h.flush();
        expect(_page(t).state, same(page.state));
        expect(page.state.continueStage(), isFalse);
        await t.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets(
    'not-shared Additional Guardian has a disabled card and cannot restore a protected Journey',
    (t) async {
      final h = _host(t);
      final model = _model(8);
      _grant(model, basic: false, view: false, chat: false);
      await _mount(h, _seed(model, main: false));
      final button = t.widget<FilledButton>(_key('guardian_journey'));
      expect(button.onPressed, isNull);
      expect(find.text('Not shared with you'), findsOneWidget);
      expect(find.byType(ZyraOneJourneyInsidePage), findsNothing);
      expect(find.text(_firstMessage), findsNothing);
      await _mount(h, _seed(model, main: false, pages: ['guardian']));
      expect(find.byType(ZyraOneJourneyInsidePage), findsNothing);
      expect(find.text(_firstMessage), findsNothing);
      expect(_key('inside_message'), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  for (final main in [true, false]) {
    testWidgets(
      'Family Review actual controls follow ${main ? 'Main Basic' : 'Additional One'} authority and reader never changes Seeker cursor',
      (t) async {
        final h = _host(t);
        final model = _model(4);
        _grant(model, basic: main, view: true, chat: false);
        await _mount(h, _seed(model, main: main, basic: main));
        await _open(h);
        final state = _page(t).state;
        expect(state.familyReviewStarted, isTrue);
        expect(state.hoursLeft, 41);
        expect(
          _key('guardian_inside_pause'),
          main ? findsOneWidget : findsNothing,
        );
        expect(
          t.widget<FilledButton>(_key('inside_primary')).onPressed,
          main ? isNotNull : isNull,
        );
        await h.tap('guardian_inside_read');
        expect(_key('guardian_inside_reader_back'), findsOneWidget);
        expect(find.text('ADAM'), findsOneWidget);
        expect(find.text('SARA'), findsOneWidget);
        expect(find.text('Reassured me'), findsNothing);
        expect(find.text('Discuss further'), findsNothing);
        expect(find.text('Concerns me'), findsNothing);
        final seekerCursor = state.openedQuestionIndex;
        await h.tap('inside_primary');
        expect(state.openedQuestionIndex, seekerCursor);
        expect(state.privateNotes, isEmpty);
        await h.tap('guardian_inside_reader_back');
        await h.tap('guardian_inside_reader_back');
        expect(_key('guardian_inside_reader_back'), findsNothing);
        expect(state.questionMode, ZyraJourneyQuestionMode.familyReview);
        if (!main) {
          expect(
            state.applyFamilyReviewChoice(ownFamily: true, pause: true),
            isFalse,
          );
          expect(state.reopenFamilyReview(), isFalse);
        }
        await t.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets(
    'Stage4 Journey Pause and actual My ZYRA Reopen share one review and fresh 48 hours',
    (t) async {
      final h = _host(t);
      await _mount(h, _seed(_model(4)));
      await _open(h);
      final state = _page(t).state;
      await h.tap('guardian_inside_pause');
      expect(state.familyPaused, isTrue);
      expect(h.latest.guardianTabs.review, ZyraGuardianReview.paused);
      await _nav(h, 2);
      expect(_key('guardian_reopen'), findsOneWidget);
      await h.tap('guardian_reopen');
      expect(h.latest.guardianTabs.review, ZyraGuardianReview.open);
      expect(h.latest.guardianTabs.hours, 48);
      await _nav(h, 1);
      await _open(h);
      expect(_page(t).state, same(state));
      expect(state.familyPaused, isFalse);
      expect(state.hoursLeft, 48);
      await h.tap('inside_primary');
      expect(state.ownFamilyReviewed, isTrue);
      await _nav(h, 2);
      expect(h.latest.guardianTabs.review, ZyraGuardianReview.continued);
      expect(_key('guardian_continue'), findsNothing);
      expect(_key('guardian_pause'), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Main Basic answers stage7 actual four questions and seals without revealing the other three parties',
    (t) async {
      final h = _host(t);
      final model = _model(7);
      _grant(model, basic: true, view: true, chat: false);
      await _mount(h, _seed(model, basic: true));
      await _open(h);
      final state = _page(t).state;
      await h.tap('inside_primary');
      for (var i = 0; i < 4; i++) {
        final input = _key('guardian_inside_answer_$i');
        expect(input, findsOneWidget);
        await t.enterText(input, 'Fictional Guardian answer ${i + 1}');
        await h.flush();
        await h.tap('inside_primary');
      }
      expect(state.guardianQuestionMode, ZyraJourneyQuestionMode.review);
      await h.tap('inside_primary');
      expect(state.ownMainSealed, isTrue);
      expect(state.guardianQuestionMode, ZyraJourneyQuestionMode.sealed);
      expect(state.answersOpened, isFalse);
      expect(state.openedOwnAnswers, isEmpty);
      expect(state.openedPeerAnswers, isEmpty);
      expect(state.openedPeerMainAnswers, isEmpty);
      expect(_key('guardian_inside_read'), findsNothing);
      expect(_key('guardian_inside_answer_0'), findsNothing);
      expect(state.continueStage(), isFalse);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'stale Sara send closures cannot write into the selected Aisha Journey',
    (t) async {
      final h = _host(t);
      await _mount(h, _seed(_model(8, two: true)));
      await _open(h);
      expect(_page(t).state.peerId, _sara);
      await t.enterText(_key('inside_message'), 'Stale Sara draft');
      final oldButton = t.widget<IconButton>(_key('inside_send')).onPressed!;
      final oldSender = _page(t).onSend;
      await h.tap('inside_leave');
      await h.tap('guardian_journey_dot_target_1');
      await _open(h);
      expect(_page(t).state.peerId, _aisha);
      oldButton();
      oldSender('Stale Sara direct sender');
      await h.flush();
      expect(_page(t).messages, hasLength(3));
      expect(find.text('Stale Sara draft'), findsNothing);
      expect(find.text('Stale Sara direct sender'), findsNothing);
      await h.tap('inside_leave');
      await h.tap('guardian_journey_dot_target_0');
      await _open(h);
      expect(_page(t).state.peerId, _sara);
      expect(_page(t).messages, hasLength(3));
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'revoked per-attempt View hides the current Additional Guardian conversation and rejects retained send',
    (t) async {
      final h = _host(t);
      final model = _model(8);
      _grant(model, basic: false, view: true, chat: true);
      await _mount(h, _seed(model, main: false));
      await _open(h);
      expect(find.text(_firstMessage), findsOneWidget);
      await t.enterText(_key('inside_message'), 'Revoked View draft');
      final old = _page(t);
      final retained = t.widget<IconButton>(_key('inside_send')).onPressed!;
      expect(
        h.shellFixture.changeModel(() {
          expect(
            h.shellFixture.model.setSampleGuardianJourneyAccess(
              _hassan,
              _sara,
              viewEnabled: false,
              chatEnabled: false,
            ),
            isTrue,
          );
        }),
        isTrue,
      );
      await h.flush();
      expect(old.state.active, isFalse);
      expect(find.byType(ZyraOneJourneyInsidePage), findsNothing);
      expect(find.text(_firstMessage), findsNothing);
      expect(_key('inside_message'), findsNothing);
      retained();
      old.onSend('Revoked View direct sender');
      await h.flush();
      expect(find.text('Revoked View draft'), findsNothing);
      expect(find.text('Revoked View direct sender'), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'replaced attempt invalidates retained send and original scene state',
    (t) async {
      final h = _host(t);
      await _mount(h, _seed(_model(8)));
      await _open(h);
      final oldPage = _page(t);
      final oldAttempt = h.shellFixture.model.attemptRevisionFor(_sara);
      await t.enterText(_key('inside_message'), 'Old attempt draft');
      final retained = t.widget<IconButton>(_key('inside_send')).onPressed!;
      expect(
        h.shellFixture.changeModel(() {
          expect(
            h.shellFixture.model.setPreviewJourneyStage(
              _sara,
              ZyraJourneyStages.all[7].value,
            ),
            isTrue,
          );
        }),
        isTrue,
      );
      await h.flush();
      expect(h.shellFixture.model.attemptRevisionFor(_sara), isNot(oldAttempt));
      expect(oldPage.state.active, isFalse);
      retained();
      oldPage.onSend('Old attempt direct sender');
      await h.flush();
      expect(find.text('Old attempt draft'), findsNothing);
      expect(find.text('Old attempt direct sender'), findsNothing);
      await returnZyraPreviewPage(t);
      await h.flush();
      await _open(h);
      expect(_page(t).state, isNot(same(oldPage.state)));
      expect(_page(t).messages, hasLength(3));
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'conversation keeps its writers through real role switches and checkpoint restore',
    (t) async {
      final h = _host(t);
      await _mount(h, _seed(_model(8)));
      await _open(h);
      await t.enterText(_key('inside_message'), 'A reply from Hassan');
      await h.tap('inside_send');
      expect(_page(t).messages.last.mine, isTrue);
      expect(_page(t).messages.last.author, 'Hassan');
      await _nav(h, 4);
      await h.tap('switch-account-button');
      await h.tap('small_pages_switch_role');
      expect(h.latest.guardian, isFalse);
      await _nav(h, 1);
      await h.tap('journey_tab_continue');
      expect(_page(t).guardian, isFalse);
      expect(_page(t).messages.last.text, 'A reply from Hassan');
      expect(_page(t).messages.last.mine, isFalse);
      await t.enterText(_key('inside_message'), 'A reply from Adam');
      await h.tap('inside_send');
      expect(_page(t).messages.last.mine, isTrue);
      expect(_page(t).messages.last.author, 'Adam');
      await _nav(h, 4);
      await h.tap('switch-account-button');
      await h.tap('small_pages_switch_role');
      expect(h.latest.guardian, isTrue);
      await _nav(h, 1);
      await _open(h);
      expect(_page(t).messages.last.author, 'Adam');
      expect(_page(t).messages.last.mine, isFalse);
      expect(_page(t).messages[_page(t).messages.length - 2].author, 'Hassan');
      expect(_page(t).messages[_page(t).messages.length - 2].mine, isTrue);
      await h.tap('inside_leave');
      final saved = h.latest;
      await t.pumpWidget(const SizedBox.shrink());
      await h.flush();
      await _mount(h, saved);
      await _open(h);
      expect(_page(t).messages, hasLength(5));
      expect(_page(t).messages.map((m) => m.author), [
        'Adam',
        'Sara',
        'Adam',
        'Hassan',
        'Adam',
      ]);
      expect(_page(t).messages.map((m) => m.mine), [
        false,
        false,
        false,
        true,
        false,
      ]);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'a Seeker checkpoint cannot manufacture a Guardian Family Review or disclose its private draft',
    (t) async {
      final model = _model(4);
      final seeker = ZyraJourneyInsideState(
        peerId: _sara,
        peerName: 'Sara',
        initialStage: 4,
        canAct: () => true,
        hasOwnMainGuardian: () => true,
        hasPeerMainGuardian: () => true,
      );
      addTearDown(seeker.dispose);
      expect(seeker.beginQuestions(), isTrue);
      expect(
        seeker.answerQuestion('A private unfinished Seeker answer'),
        isTrue,
      );
      final fixture = await _mountProtected(
        t,
        ZyraPreviewNavigationCheckpoint(
          guardian: false,
          model: model.snapshot(),
          tab: 1,
          pages: const [],
          personId: _sara,
          insideJourneys: {
            '$_sara:${model.attemptRevisionFor(_sara)}': seeker.snapshot(),
          },
        ),
        fixtureModel: model,
      );
      expect(fixture.latest!.insideJourneys, isEmpty);
      await expandZyraPreviewTabBarIfIdle(t);
      await t.tapAt(t.getCenter(_key('floating-nav-item-1')));
      await _flush(t);
      expect(fixture.latest!.insideJourneys, isEmpty);
      await _tap(t, 'guardian_journey');
      final state = _page(t).state;
      expect(state.familyReviewStarted, isFalse);
      expect(state.allSealed, isFalse);
      expect(state.answersOpened, isFalse);
      expect(state.openedOwnAnswers, isEmpty);
      expect(state.answers, isEmpty);
      expect(find.text('A private unfinished Seeker answer'), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'actual protected Guardian reader remains usable while covered; revocation closes it and stale Done cannot pop foreign route',
    (t) async {
      await _mountProtected(t, _seed(_model(8)));
      await _tap(t, 'guardian_journey');
      expect(find.byType(ZyraOneJourneyInsidePage), findsOneWidget);
      final original = _page(t);
      await t.enterText(
        _key('inside_message'),
        'Must not send while reader covers',
      );
      final retainedSend = t.widget<IconButton>(_key('inside_send')).onPressed!;
      await _tap(t, 'inside_who_can_read');
      expect(find.text('Who can see this Journey'), findsWidgets);
      final done = find.widgetWithText(FilledButton, 'Done');
      expect(done.hitTestable(), findsOneWidget);
      final oldDone = t.widget<FilledButton>(done).onPressed!;
      retainedSend();
      await _flush(t);
      expect(find.text('Who can see this Journey'), findsWidgets);
      expect(original.messages, hasLength(3));
      // Prove a valid owned sheet can close before testing revocation.
      await t.tap(done);
      await _flush(t);
      expect(_page(t).state, same(original.state));
      expect(_page(t).messages, hasLength(3));
      expect(
        _page(
          t,
        ).messages.where((m) => m.text == 'Must not send while reader covers'),
        isEmpty,
      );
      expect(
        t.widget<TextField>(_key('inside_message')).controller!.text,
        'Must not send while reader covers',
      );
      await _tap(t, 'inside_who_can_read');
      expect(find.widgetWithText(FilledButton, 'Done'), findsOneWidget);
      final revokedDone = t
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Done'))
          .onPressed!;
      ZyraDeveloperAccess.setAuthorizedForTesting(false);
      await _flush(t);
      expect(find.text('Preview closed'), findsOneWidget);
      expect(find.text('Who can see this Journey'), findsNothing);
      expect(find.byType(ZyraOneJourneyInsidePage), findsNothing);
      expect(find.text(_firstMessage), findsNothing);
      final navigator = t.state<NavigatorState>(find.byType(Navigator));
      final foreign = MaterialPageRoute<void>(
        builder: (_) => const Scaffold(
          body: SizedBox(key: ValueKey('guardian_foreign_reader_route')),
        ),
      );
      unawaited(navigator.push(foreign));
      await _flush(t);
      oldDone();
      revokedDone();
      retainedSend();
      original.onSend('Stale revoked host send');
      await _flush(t);
      expect(foreign.isCurrent, isTrue);
      expect(_key('guardian_foreign_reader_route'), findsOneWidget);
      expect(find.text('Stale revoked host send'), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
