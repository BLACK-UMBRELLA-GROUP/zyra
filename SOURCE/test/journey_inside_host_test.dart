// LOCK 53: actual admitted preview host, fictional attempts and bundled photos.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zyra/config/zyra_internal_founder_policy.dart';
import 'package:zyra/dev/dev_discovery_directions.dart';
import 'package:zyra/dev/zyra_draft_compatibility_access_store.dart';
import 'package:zyra/dev/zyra_draft_compatibility_presentation.dart';
import 'package:zyra/dev/zyra_draft_journey_bio_presentation.dart';
import 'package:zyra/dev/zyra_one_journey_concept_shell.dart';
import 'package:zyra/dev/zyra_one_journey_inside_page.dart';
import 'package:zyra/dev/zyra_one_journey_inside_state.dart';
import 'package:zyra/dev/zyra_one_journey_options.dart';
import 'package:zyra/dev/zyra_one_journey_options_page.dart';
import 'package:zyra/dev/zyra_one_journey_tab.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/services/zyra_account_state.dart';
import 'package:zyra/services/zyra_developer_access.dart';
import 'package:zyra/services/zyra_local_prefs.dart';
import 'package:zyra/state/app_state.dart';
import 'package:zyra/state/zyra_developer_samples.dart';
import 'package:zyra/theme/zyra_app_gold_style.dart';
import 'package:zyra/theme/zyra_interaction_style.dart';
import 'package:zyra/theme/zyra_text.dart';
import 'package:zyra/widgets/zyra_shell_navigation.dart';
import 'package:zyra/widgets/zyra_developer_title.dart';

import 'support/zyra_hidden_dev_controls_driver.dart';

const _sara = 'draft-sara';
const _aisha = 'draft-aisha';
Finder _key(String id) => find.byKey(ValueKey(id));

class _NoNetwork extends HttpOverrides {
  int attempts = 0;
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    attempts++;
    throw StateError('Journey host fixtures remain offline.');
  }
}

ViewRequestDraftModel _active() =>
    ViewRequestDraftModel(capacity: 3)..seedJourneys(3);

ViewRequestDraftModel _preparing() {
  final model = ViewRequestDraftModel(capacity: 3);
  expect(
    model.replacePreviewJourneys([
      (profileId: 'draft-amira', stage: null),
      (profileId: _sara, stage: 'salam_exchange'),
      (profileId: _aisha, stage: null),
    ]),
    isTrue,
  );
  return model;
}

void _compatibility(ViewRequestDraftModel m, [String id = _sara]) {
  expect(m.sendSalam(id), isTrue);
  expect(m.simulatePeerSalam(id), isTrue);
  expect(m.chooseStageContinue(id), isTrue);
  expect(m.simulatePeerStageContinue(id), isTrue);
  expect(m.advanceStage(id), isTrue);
}

void _bio(ViewRequestDraftModel m, [String id = _sara]) {
  _compatibility(m, id);
  expect(m.chooseCompatibilityReveal(id), isTrue);
  expect(m.simulatePeerCompatibilityReveal(id), isTrue);
  expect(m.chooseStageContinue(id), isTrue);
  expect(m.simulatePeerStageContinue(id), isTrue);
  expect(m.beginBioStep(id), isTrue);
}

void _questions(ViewRequestDraftModel m, [String id = _sara]) {
  _bio(m, id);
  expect(m.chooseBioReveal(id), isTrue);
  expect(m.simulatePeerBioReveal(id), isTrue);
  expect(m.chooseBioContinue(id), isTrue);
  expect(m.simulatePeerBioContinue(id), isTrue);
  expect(m.completeBioStep(id), isTrue);
  expect(m.chooseStageContinue(id), isTrue);
  expect(m.simulatePeerStageContinue(id), isTrue);
  expect(m.advanceStage(id), isTrue);
}

ZyraPreviewNavigationCheckpoint _seed(
  ViewRequestDraftModel model, {
  String person = _sara,
  int place = 0,
  List<String> pages = const [],
}) => ZyraPreviewNavigationCheckpoint(
  guardian: false,
  model: model.snapshot(),
  tab: 1,
  pages: pages,
  personId: person,
  journeyPlaceIndex: place,
);

class _Host {
  _Host();
  bool allowed = true;
  int _epoch = 0;
  late ZyraShellTestFixture fixture;
  late final access = ZyraDraftCompatibilityAccessStore(
    canAct: () => allowed,
    balance: 1,
  );
  final checkpoints = <ZyraPreviewNavigationCheckpoint>[];
  ZyraPreviewNavigationCheckpoint get latest => checkpoints.last;
  ViewRequestDraftModel get model =>
      ViewRequestDraftModel.fromSnapshot(latest.model);

  Future<void> mount(
    WidgetTester t,
    ZyraPreviewNavigationCheckpoint checkpoint, {
    bool guardian = false,
    ZyraDeveloperPanelAccess? panelAccess,
    bool protectedOwner = false,
    bool expectInitialCheckpoint = true,
    Future<bool> Function()? confirmSensitiveAction,
  }) async {
    final epoch = ++_epoch;
    final ready = Completer<void>();
    checkpoints.clear();
    fixture = ZyraShellTestFixture(
      model: ViewRequestDraftModel.fromSnapshot(checkpoint.model),
      compatibilityAccess: access,
      confirmSensitiveAction: confirmSensitiveAction,
    );
    t.view.physicalSize = const Size(430, 932);
    t.view.devicePixelRatio = 1;
    void presented() {
      if (!ready.isCompleted) ready.complete();
    }

    final shell = protectedOwner
        ? ViewRequestDraftScreen(
            key: UniqueKey(),
            ownerGeneration: ZyraAccountState.generation,
            ownerId: ZyraAccountState.userId,
            fixture: fixture.fixture,
            initialCheckpoint: checkpoint,
            initialGuardianRole: guardian,
            compatibilityAccess: access,
            onCheckpoint: checkpoints.add,
            onPresentationReady: presented,
            onExit: () => fail('Host test must stay in the admitted preview.'),
          )
        : ZyraOneJourneyConceptShell(
            fixture: fixture.fixture,
            key: UniqueKey(),
            canAct: () => allowed && epoch == _epoch,
            onExit: () => fail('Host test must stay in the admitted preview.'),
            initialCheckpoint: checkpoint,
            initialGuardianRole: guardian,
            compatibilityAccess: access,
            onCheckpoint: checkpoints.add,
            onPresentationReady: presented,
          );
    final app = MaterialApp(
      theme: ThemeData.dark(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          padding: const EdgeInsets.only(top: 59, bottom: 34),
          viewPadding: const EdgeInsets.only(top: 59, bottom: 34),
          disableAnimations: true,
        ),
        child: child!,
      ),
      home: panelAccess == null
          ? shell
          : ZyraDeveloperSeekerScope(preview: true, child: shell),
    );
    await t.pumpWidget(
      panelAccess == null
          ? app
          : ZyraDeveloperPanelHost(access: panelAccess, child: app),
    );
    for (var i = 0; i < 100 && !ready.isCompleted; i++) {
      await t.pump(const Duration(milliseconds: 20));
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
    }
    expect(ready.isCompleted, isTrue, reason: 'Actual bundled photos prepare');
    await _flush(t);
    if (expectInitialCheckpoint) expect(checkpoints, isNotEmpty);
  }

  void close() {
    allowed = false;
    _epoch++;
    access.close();
  }
}

Future<void> _flush(WidgetTester t) async {
  await t.pump(const Duration(milliseconds: 400));
  await t.pumpAndSettle();
  expect(t.takeException(), isNull);
}

Future<void> _tap(WidgetTester t, String id) async {
  final target = _key(id);
  expect(target, findsOneWidget, reason: 'Actual member action $id exists');
  if (find
      .ancestor(of: target, matching: find.byType(Scrollable))
      .evaluate()
      .isNotEmpty) {
    await Scrollable.ensureVisible(t.element(target), alignment: .5);
    await _flush(t);
  }
  expect(target.hitTestable(), findsOneWidget);
  await t.tap(target);
  await _flush(t);
}

Future<void> _nav(WidgetTester t, int index) async {
  for (
    var depth = 0;
    find.byType(ZyraShellNavigation).evaluate().isEmpty && depth < 6;
    depth++
  ) {
    if (find.byType(ZyraOneJourneyInsidePage).evaluate().isNotEmpty) {
      await _tap(t, 'inside_leave');
    } else {
      await returnZyraPreviewPage(t);
      await _flush(t);
    }
  }
  expect(find.byType(ZyraShellNavigation), findsOneWidget);
  await expandZyraPreviewTabBarIfIdle(t);
  await t.tapAt(t.getCenter(_key('floating-nav-item-$index')));
  await _flush(t);
}

ZyraOneJourneyInsidePage _page(WidgetTester t) =>
    t.widget(find.byType(ZyraOneJourneyInsidePage));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late HttpOverrides? previousNetwork;
  late _NoNetwork network;
  late bool previousFontStubs;
  late String? previousReadingFont;
  late ZyraHapticLevel previousHaptics;

  setUpAll(() async {
    final reading = FontLoader('PoppinsInsideHostReader');
    for (final weight in ['ExtraLight', 'Light', 'Regular', 'Medium']) {
      reading.addFont(rootBundle.load('assets/fonts/Poppins-$weight.ttf'));
    }
    await reading.load();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    previousFontStubs = ZyraText.useTestFontStubs;
    previousReadingFont = ZyraText.testReadingFontFamily;
    ZyraText.useTestFontStubs = true;
    ZyraAccountState.resetForTesting();
    ZyraAccountState.clearImagesForTesting = () async {};
    ZyraDeveloperAccess.resetAuthorizationForTesting();
    ZyraDeveloperAccess.setAuthorizedForTesting(true);
    AppState.instance.resetForAccountChange();
    final gold = ZyraAppGoldStyle.instance;
    gold.select(
      false,
      expectedGeneration: ZyraAccountState.generation,
      expectedRevision: gold.revision,
    );
    previousHaptics = ZyraInteractionStyle.hapticLevel;
    ZyraInteractionStyle.selectHapticLevel(ZyraHapticLevel.off);
    previousNetwork = HttpOverrides.current;
    network = _NoNetwork();
    HttpOverrides.global = network;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
  });
  tearDown(() {
    expect(network.attempts, 0);
    HttpOverrides.global = previousNetwork;
    ZyraText.useTestFontStubs = previousFontStubs;
    ZyraText.testReadingFontFamily = previousReadingFont;
    ZyraInteractionStyle.selectHapticLevel(previousHaptics);
    ZyraDeveloperAccess.setAuthorizedForTesting(false);
    ZyraDeveloperAccess.resetAuthorizationForTesting();
    ZyraAccountState.clearImagesForTesting = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  _Host host(WidgetTester t) {
    final h = _Host();
    addTearDown(h.close);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    return h;
  }

  testWidgets(
    'Journey card enters full scene and Leave restores the same Journey',
    (t) async {
      final h = host(t);
      await h.mount(t, _seed(_active(), person: _aisha, place: 1));
      expect(
        t.widget<ZyraOneJourneyTab>(find.byType(ZyraOneJourneyTab)).index,
        1,
      );
      await _tap(t, 'journey_tab_continue');
      expect(_page(t).state.peerId, _aisha);
      expect(_key('inside_journey_scene'), findsOneWidget);
      expect(find.byType(ZyraShellNavigation), findsNothing);
      expect(find.text('Begin with Salam.'), findsOneWidget);
      expect(find.textContaining('Demo:'), findsNothing);
      await _tap(t, 'inside_primary');
      expect(_page(t).state.sentSalam, isTrue);
      expect(h.model.hasSentSalam(_aisha), isTrue);
      expect(h.model.hasSentSalam(_sara), isFalse);
      await _tap(t, 'inside_leave');
      expect(find.byType(ZyraOneJourneyInsidePage), findsNothing);
      final returned = t.widget<ZyraOneJourneyTab>(
        find.byType(ZyraOneJourneyTab),
      );
      expect(returned.journeys[returned.index].id, _aisha);
      expect(h.latest.journeyPlaceIndex, returned.index);
      expect(find.byType(ZyraShellNavigation), findsOneWidget);
      await _tap(t, 'journey_tab_continue');
      expect(_page(t).state.peerId, _aisha);
      expect(_page(t).state.sentSalam, isTrue);
    },
  );

  for (final entry in ['Options Continue', 'restored Journey notification']) {
    testWidgets('preparing $entry returns its addressed card without Begin', (
      t,
    ) async {
      final h = host(t);
      final m = _preparing();
      final progress = m.snapshot().progress;
      await h.mount(
        t,
        _seed(
          m,
          person: _aisha,
          place: 0,
          pages: [entry == 'Options Continue' ? 'journey_options' : 'journey'],
        ),
        protectedOwner: true,
      );
      if (entry == 'Options Continue') {
        expect(find.byType(ZyraOneJourneyOptionsPage), findsOneWidget);
        await _tap(t, 'draft_journey_$_aisha');
      }
      final tab = t.widget<ZyraOneJourneyTab>(find.byType(ZyraOneJourneyTab));
      expect(tab.index, greaterThan(0));
      expect(tab.journeys[tab.index].id, _aisha);
      expect(tab.journeys[tab.index].actionLabel, 'Begin Journey');
      expect(tab.journeys[tab.index].actionEnabled, isTrue);
      expect(h.latest.pages, isEmpty);
      expect(h.latest.tab, 1);
      expect(h.model.stateFor(_aisha), DraftJourneyState.preparing);
      expect(h.model.isReady(_aisha), isFalse);
      expect(h.model.peerIsReady(_aisha), isFalse);
      expect(h.latest.model.progress, progress);
      expect(find.byType(ZyraOneJourneyInsidePage), findsNothing);
      expect(find.text('Choose to begin'), findsNothing);
      expect(_key('draft_ready_$_aisha'), findsNothing);
    });
  }

  testWidgets(
    'waiting preparing card keeps Add Main enabled and opens Guardians',
    (t) async {
      final h = host(t);
      final m = _preparing();
      expect(m.markReady(_aisha), isTrue);
      m.setOwnMainGuardianPresent(false);
      await h.mount(
        t,
        _seed(m, person: _aisha, pages: ['journey']),
        protectedOwner: true,
      );
      final tab = t.widget<ZyraOneJourneyTab>(find.byType(ZyraOneJourneyTab));
      final card = tab.journeys[tab.index];
      expect(card.id, _aisha);
      expect(card.actionLabel, 'Add your Main Guardian');
      expect(card.actionEnabled, isTrue);
      await _tap(t, 'journey_tab_continue');
      expect(h.latest.tab, 3);
      expect(h.latest.pages, isEmpty);
      expect(h.model.ownMainGuardianPresent, isFalse);
      expect(h.model.isReady(_aisha), isTrue);
      expect(h.model.peerIsReady(_aisha), isFalse);
      expect(h.model.stateFor(_aisha), DraftJourneyState.preparing);
      expect(find.byType(ZyraOneJourneyInsidePage), findsNothing);
    },
  );

  for (final bio in [false, true]) {
    testWidgets(
      '${bio ? 'Bio substep' : 'stage 2'} Options opens its real disclosure route while peer content stays private',
      (t) async {
        final h = host(t);
        final m = _active();
        if (bio) {
          _bio(m);
          expect(m.chooseBioReveal(_sara), isTrue);
        } else {
          _compatibility(m);
          expect(m.chooseCompatibilityReveal(_sara), isTrue);
        }
        final progress = m.snapshot().progress;
        await h.mount(t, _seed(m), protectedOwner: true);
        await _tap(t, 'journey_tab_continue');
        await _tap(t, 'inside_options');
        final options = t.widget<ZyraConceptJourneyOptions>(
          find.byType(ZyraConceptJourneyOptions),
        );
        expect(bio ? options.canViewBio : options.canViewCompatibility, isTrue);
        await _tap(t, 'draft_options_${bio ? 'bio' : 'compatibility'}_$_sara');
        expect(h.latest.pages.last, bio ? 'bio' : 'journey_compatibility');
        expect(
          _key('draft_${bio ? 'bio' : 'journey_compatibility'}_locked_$_sara'),
          findsOneWidget,
        );
        expect(find.byType(ZyraDraftCompatibilityPresentation), findsNothing);
        expect(find.byType(ZyraDraftJourneyBioPresentation), findsNothing);
        expect(find.textContaining('%'), findsNothing);
        expect(
          find.textContaining('I value faith, family and a peaceful home.'),
          findsNothing,
        );
        expect(h.latest.model.progress, progress);
        expect(h.model.peerHasChosenCompatibilityReveal(_sara), bio);
        expect(h.model.peerHasChosenBioReveal(_sara), isFalse);
        expect(h.access.resultFor(_sara), isNull);
        expect(h.access.balance, 1);
      },
    );
  }

  for (final missingOwn in [true, false]) {
    testWidgets(
      '${missingOwn ? 'own' : 'peer'} Main hold keeps Options and End working',
      (t) async {
        final h = host(t);
        final m = _active();
        if (missingOwn) {
          m.setOwnMainGuardianPresent(false);
        } else {
          m.setPeerMainGuardianPresent(false, id: _sara);
        }
        await h.mount(t, _seed(m));
        await _tap(t, 'journey_tab_continue');
        expect(_page(t).state.onHold, isTrue);
        expect(find.textContaining('ON HOLD'), findsOneWidget);
        final state = _page(t).state;
        expect(state.sendSalam(), isFalse);
        await _tap(t, 'inside_options');
        expect(find.byType(ZyraOneJourneyOptionsPage), findsOneWidget);
        expect(find.byType(ZyraConceptJourneyOptions), findsOneWidget);
        await _tap(t, 'draft_options_end_$_sara');
        expect(_key('draft_confirm_end_$_sara'), findsOneWidget);
        await _tap(t, 'draft_confirm_end_$_sara');
        expect(h.model.stateFor(_sara), DraftJourneyState.ended);
        expect(state.active, isFalse);
        expect(state.sendSalam(), isFalse);
      },
    );
  }

  for (final authorized in [false, true]) {
    testWidgets(
      'Make Main requires sensitive authorization $authorized and commits once',
      (t) async {
        final h = host(t);
        final m = _active()..setOwnMainGuardianPresent(false);
        var authorizations = 0;
        await h.mount(
          t,
          _seed(m),
          protectedOwner: true,
          confirmSensitiveAction: () async {
            authorizations++;
            return authorized;
          },
        );
        await _tap(t, 'journey_tab_continue');
        final candidate = _page(t).ownGuardians.first.name.split(' ').first;
        expect(_page(t).state.ownMainPresent, isFalse);
        await _tap(t, 'inside_make_main');
        expect(_key('inside_make_main_confirm'), findsOneWidget);
        final confirm = find.widgetWithText(OutlinedButton, 'Make Main');
        expect(confirm, findsOneWidget);
        final retained = t.widget<OutlinedButton>(confirm).onPressed;
        expect(retained, isNotNull);
        await t.tap(confirm);
        await _flush(t);
        expect(authorizations, 1);
        expect(h.model.ownMainGuardianPresent, authorized);
        expect(_page(t).state.ownMainPresent, authorized);
        if (authorized) expect(_page(t).ownMainName, candidate);
        retained!();
        await _flush(t);
        expect(authorizations, 1);
        expect(h.model.ownMainGuardianPresent, authorized);
        expect(h.model.peerMainGuardianPresentFor(_sara), isTrue);
      },
    );
  }

  for (final loss in ['leave', 'role']) {
    testWidgets('Make Main pending authorization refuses after $loss', (
      t,
    ) async {
      final h = host(t);
      final m = _active()..setOwnMainGuardianPresent(false);
      final authorized = Completer<bool>();
      var authorizations = 0;
      await h.mount(
        t,
        _seed(m),
        protectedOwner: true,
        confirmSensitiveAction: () {
          authorizations++;
          return authorized.future;
        },
      );
      await _tap(t, 'journey_tab_continue');
      await _tap(t, 'inside_make_main');
      final confirm = find.widgetWithText(OutlinedButton, 'Make Main');
      expect(confirm, findsOneWidget);
      await t.tap(confirm);
      await _flush(t);
      expect(authorizations, 1);
      expect(h.model.ownMainGuardianPresent, isFalse);
      if (loss == 'leave') {
        await _tap(t, 'inside_leave');
      } else {
        expect(h.fixture.selectRole(true), isTrue);
        await _flush(t);
      }
      authorized.complete(true);
      await _flush(t);
      expect(authorizations, 1);
      expect(h.model.ownMainGuardianPresent, isFalse);
    });
  }

  for (final loss in ['leave', 'role', 'revoke']) {
    testWidgets('captured Send Salam callback cannot act after $loss', (
      t,
    ) async {
      final h = host(t);
      await h.mount(t, _seed(_active()));
      await _tap(t, 'journey_tab_continue');
      final state = _page(t).state;
      final retained = t
          .widget<FilledButton>(_key('inside_primary'))
          .onPressed!;
      if (loss == 'leave') {
        await _tap(t, 'inside_leave');
      } else if (loss == 'role') {
        expect(h.fixture.selectRole(true), isTrue);
        await _flush(t);
      } else {
        h.allowed = false;
        t.element(find.byType(ZyraOneJourneyConceptShell)).markNeedsBuild();
        await _flush(t);
      }
      retained();
      await _flush(t);
      expect(state.sentSalam, isFalse);
      expect(h.model.hasSentSalam(_sara), isFalse);
    });
  }

  testWidgets(
    'protected conversation reader retains its scene and Done returns to it',
    (t) async {
      ZyraText.testReadingFontFamily = 'PoppinsInsideHostReader';
      final h = host(t);
      final m = _active();
      expect(m.setPreviewJourneyStage(_sara, 'conversation'), isTrue);
      await h.mount(t, _seed(m), protectedOwner: true);
      await _tap(t, 'journey_tab_continue');
      final scene = t.element(find.byType(ZyraOneJourneyInsidePage));
      final state = _page(t).state;
      expect(state.stage, 8);
      await t.enterText(
        _key('inside_message'),
        'Must stay private while the reader is open',
      );
      await _flush(t);
      final send = t.widget<IconButton>(_key('inside_send')).onPressed!;
      await _tap(t, 'inside_who_can_read');
      expect(find.text('Who can read this conversation'), findsOneWidget);
      expect(scene.mounted, isTrue);
      expect(t.element(find.byType(ZyraOneJourneyInsidePage)), same(scene));
      expect(_key('inside_journey_scene'), findsOneWidget);
      expect(find.byType(ZyraShellNavigation), findsNothing);
      expect(state.sendSalam(), isFalse);
      send();
      await _flush(t);
      expect(_page(t).messages, isEmpty);
      final done = find.widgetWithText(FilledButton, 'Done');
      expect(done.hitTestable(), findsOneWidget);
      await t.tap(done);
      await _flush(t);
      expect(find.text('Who can read this conversation'), findsNothing);
      expect(t.element(find.byType(ZyraOneJourneyInsidePage)), same(scene));
      expect(_page(t).state, same(state));
      expect(state.active, isTrue);
    },
  );

  for (final loss in ['revocation', 'Guardian replacement']) {
    testWidgets(
      'protected conversation reader closes after $loss and stale Done cannot pop a new route',
      (t) async {
        ZyraText.testReadingFontFamily = 'PoppinsInsideHostReader';
        final h = host(t);
        final m = _active();
        expect(m.setPreviewJourneyStage(_sara, 'conversation'), isTrue);
        final checkpoint = _seed(m);
        await h.mount(t, checkpoint, protectedOwner: true);
        await _tap(t, 'journey_tab_continue');
        final scene = t.element(find.byType(ZyraOneJourneyInsidePage));
        await _tap(t, 'inside_who_can_read');
        final done = find.widgetWithText(FilledButton, 'Done');
        expect(done, findsOneWidget);
        final retained = t.widget<FilledButton>(done).onPressed!;
        if (loss == 'revocation') {
          ZyraDeveloperAccess.setAuthorizedForTesting(false);
          await _flush(t);
          expect(find.text('Preview closed'), findsOneWidget);
        } else {
          await h.mount(
            t,
            ZyraPreviewNavigationCheckpoint(
              guardian: true,
              model: m.snapshot(),
              tab: 1,
              pages: const [],
            ),
            guardian: true,
            protectedOwner: true,
            expectInitialCheckpoint: false,
          );
          await _nav(t, 0);
          expect(h.latest.guardian, isTrue);
        }
        expect(scene.mounted, isFalse);
        expect(find.text('Who can read this conversation'), findsNothing);
        expect(find.widgetWithText(FilledButton, 'Done'), findsNothing);
        final navigator = t.state<NavigatorState>(find.byType(Navigator));
        final foreign = MaterialPageRoute<void>(
          builder: (_) => const Scaffold(
            body: SizedBox(key: ValueKey('foreign_reader_route')),
          ),
        );
        unawaited(navigator.push(foreign));
        await _flush(t);
        retained();
        await _flush(t);
        expect(foreign.isCurrent, isTrue);
        expect(_key('foreign_reader_route'), findsOneWidget);
      },
    );
  }

  testWidgets(
    'earlier private Unlock never counts as either compatibility choice',
    (t) async {
      final h = host(t);
      final m = _active();
      _compatibility(m);
      expect(h.access.unlock(_sara), isTrue);
      final result = h.access.resultFor(_sara);
      await h.mount(t, _seed(m));
      await _tap(t, 'journey_tab_continue');
      expect(_page(t).state.stage, 2);
      expect(_page(t).ownCompatibilityUnlocked, isTrue);
      expect(find.text('You’ve already seen your score.'), findsOneWidget);
      expect(_page(t).state.compatibilityChosen, isFalse);
      expect(_page(t).state.peerCompatibilityChosen, isFalse);
      await _tap(t, 'inside_primary');
      expect(_page(t).state.compatibilityChosen, isTrue);
      expect(_page(t).state.peerCompatibilityChosen, isFalse);
      expect(h.model.hasChosenCompatibilityReveal(_sara), isTrue);
      expect(h.model.peerHasChosenCompatibilityReveal(_sara), isFalse);
      expect(h.access.balance, 0);
      expect(h.access.resultFor(_sara), same(result));
      expect(h.access.resultFor(_aisha), isNull);
      expect(find.text('You’ve chosen to reveal.'), findsOneWidget);
    },
  );

  testWidgets(
    'mutually revealed stage opens the existing Compatibility reader',
    (t) async {
      final h = host(t);
      final m = _active();
      _compatibility(m);
      expect(m.chooseCompatibilityReveal(_sara), isTrue);
      expect(m.simulatePeerCompatibilityReveal(_sara), isTrue);
      await h.mount(t, _seed(m));
      await _tap(t, 'journey_tab_continue');
      expect(_page(t).state.compatibilityChosen, isTrue);
      expect(_page(t).state.peerCompatibilityChosen, isTrue);
      await _tap(t, 'inside_compatibility');
      expect(_key('draft_journey_compatibility_locked_$_sara'), findsNothing);
      expect(h.latest.pages.last, 'journey_compatibility');
      expect(
        find.byType(ZyraDraftCompatibilityPresentation).evaluate().isNotEmpty ||
            find
                .text('Your result is not available yet.')
                .evaluate()
                .isNotEmpty ||
            find
                .text(
                  'You both chose to reveal. Your result is not available yet.',
                )
                .evaluate()
                .isNotEmpty,
        isTrue,
      );
    },
  );

  testWidgets(
    'mutually shared Bio reader opens before either Continue decision',
    (t) async {
      final h = host(t);
      final m = _active();
      _bio(m);
      expect(m.chooseBioReveal(_sara), isTrue);
      expect(m.simulatePeerBioReveal(_sara), isTrue);
      await h.mount(t, _seed(m));
      await _tap(t, 'journey_tab_continue');
      expect(_page(t).state.bio, isTrue);
      expect(_page(t).state.bioShared, isTrue);
      expect(_page(t).state.peerBioShared, isTrue);
      expect(_page(t).state.bioContinued, isFalse);
      expect(_page(t).state.peerBioContinued, isFalse);
      await _tap(t, 'inside_bio');
      expect(_key('draft_bio_locked_$_sara'), findsNothing);
      expect(find.byType(ZyraDraftJourneyBioPresentation), findsOneWidget);
      expect(
        t
            .widget<ZyraDraftJourneyBioPresentation>(
              find.byType(ZyraDraftJourneyBioPresentation),
            )
            .subjectId,
        _sara,
      );
      expect(h.model.hasChosenBioContinue(_sara), isFalse);
      expect(h.model.peerHasChosenBioContinue(_sara), isFalse);
      expect(h.model.hasChosenBioContinue(_aisha), isFalse);
    },
  );

  testWidgets(
    'checkpoint restores only the same Seeker attempt question draft',
    (t) async {
      final h = host(t);
      final m = _active();
      _questions(m);
      await h.mount(t, _seed(m, pages: ['journey']));
      expect(_page(t).state.stage, 4);
      await _tap(t, 'inside_primary');
      await t.enterText(
        _key('inside_answer_4_0'),
        'Fictional draft retained for Sara',
      );
      await _flush(t);
      await _tap(t, 'inside_primary');
      expect(_page(t).state.questionIndex, 1);
      await t.enterText(
        _key('inside_answer_4_1'),
        'A second unfinished fictional answer',
      );
      await _flush(t);
      final saved = h.latest;
      expect(saved.insideJourneys, isNotEmpty);
      final oldState = _page(t).state;
      await h.mount(t, saved);
      final restored = _page(t).state;
      expect(restored, isNot(same(oldState)));
      expect(oldState.active, isFalse);
      expect(restored.peerId, _sara);
      expect(restored.questionMode, ZyraJourneyQuestionMode.writing);
      expect(restored.questionIndex, 1);
      expect(restored.answers[0], 'Fictional draft retained for Sara');
      expect(restored.answers[1], 'A second unfinished fictional answer');

      final otherSubject = ZyraPreviewNavigationCheckpoint(
        guardian: false,
        model: saved.model,
        tab: 1,
        pages: ['journey'],
        personId: _aisha,
        insideJourneys: saved.insideJourneys,
      );
      await h.mount(t, otherSubject);
      expect(_page(t).state.peerId, _aisha);
      expect(_page(t).state.stage, 1);
      expect(_page(t).state.answers, isEmpty);
      expect(find.text('Fictional draft retained for Sara'), findsNothing);

      final newAttempt = ViewRequestDraftModel.fromSnapshot(saved.model);
      expect(newAttempt.seedJourneys(3), isTrue);
      expect(
        newAttempt.attemptRevisionFor(_sara),
        isNot(m.attemptRevisionFor(_sara)),
      );
      await h.mount(
        t,
        ZyraPreviewNavigationCheckpoint(
          guardian: false,
          model: newAttempt.snapshot(),
          tab: 1,
          pages: ['journey'],
          personId: _sara,
          insideJourneys: saved.insideJourneys,
        ),
      );
      expect(_page(t).state.peerId, _sara);
      expect(_page(t).state.stage, 1);
      expect(_page(t).state.answers, isEmpty);

      await h.mount(t, saved, guardian: true);
      expect(find.byType(ZyraOneJourneyInsidePage), findsNothing);
      expect(h.latest.guardian, isTrue);
      expect(h.latest.insideJourneys, isEmpty);
      expect(find.text('Fictional draft retained for Sara'), findsNothing);
    },
  );
  group('actual admitted Developer panel', () {
    const ownerId = ZyraInternalFounderPolicy.approvedFounderUserId;
    const endpoint = ZyraInternalFounderPolicy.approvedSupabaseUrl;
    var refreshes = 0;
    final requests = <String>[];
    Map<String, Object?> session() {
      String part(Object value) =>
          base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
      final metadata = {'zyra_role': 'founder'};
      return {
        'access_token':
            '${part({'alg': 'HS256'})}.${part({'iss': '$endpoint/auth/v1', 'sub': ownerId, 'exp': 4102444800, 'session_id': 'line188-synthetic-session', 'app_metadata': metadata, 'jti': 'line188-fixture-$refreshes'})}.${part([1])}',
        'refresh_token': 'line188-synthetic-refresh',
        'token_type': 'bearer',
        'user': {
          'id': ownerId,
          'aud': 'authenticated',
          'email': 'line188@example.org',
          'created_at': '2026-12-04T00:00:00Z',
          'app_metadata': metadata,
          'user_metadata': {},
        },
      };
    }

    setUpAll(() async {
      SharedPreferences.setMockInitialValues({});
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        const MethodChannel('com.llfbandit.app_links/messages'),
        (_) async => null,
      );
      messenger.setMockMethodCallHandler(
        const MethodChannel('com.llfbandit.app_links/events'),
        (_) async => null,
      );
      await Supabase.initialize(
        url: endpoint,
        publishableKey: 'line188-synthetic-only',
        authOptions: const FlutterAuthClientOptions(
          autoRefreshToken: false,
          detectSessionInUri: false,
          localStorage: EmptyLocalStorage(),
        ),
        httpClient: MockClient((request) async {
          requests.add(request.url.path);
          if (request.url.path == '/auth/v1/token') {
            refreshes++;
            return http.Response(
              jsonEncode(session()),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response(
            '[]',
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
    });
    setUp(() async {
      await ZyraLocalPrefs.init();
      await Supabase.instance.client.auth.setInitialSession(
        jsonEncode(session()),
      );
      await ZyraAccountState.synchronize(ownerId);
      refreshes = 0;
      requests.clear();
    });
    tearDownAll(() => Supabase.instance.dispose());
    testWidgets(
      'panel click reaches covered scene once and stale request cannot replay after clear or new owner',
      (t) async {
        final access = ZyraDeveloperPanelAccess();
        final h = host(t);
        try {
          await h.mount(t, _seed(_active()), panelAccess: access);
          expect(access.verifiedLifetime, isNotNull);
          await _tap(t, 'dev_page_title');
          expect(_key('dev_panel'), findsOneWidget);
          await _tap(t, 'dev_active_2');
          await _tap(t, 'dev_stage_0');
          final control = _key('developer_inside_peerStep');
          expect(control, findsOneWidget);
          final retained = t.widget<OutlinedButton>(control).onPressed!;
          final epoch = ZyraDeveloperSamples.instance.insideSimulationEpoch;
          await _tap(t, 'developer_inside_peerStep');
          expect(
            ZyraDeveloperSamples.instance.insideSimulationEpoch,
            greaterThan(epoch),
          );
          expect(ZyraDeveloperSamples.instance.insideSimulation, isNull);
          await _tap(t, 'dev_done');
          expect(_page(t).state.stage, 1);
          expect(_page(t).state.peerSentSalam, isTrue);
          expect(_page(t).state.sentSalam, isFalse);
          await _tap(t, 'inside_primary');
          expect(_page(t).state.sentSalam, isTrue);
          expect(find.text('Continue to Compatibility'), findsOneWidget);
          await _tap(t, 'inside_leave');
          await _tap(t, 'dev_page_title');
          final currentRetained = t
              .widget<OutlinedButton>(_key('developer_inside_peerStep'))
              .onPressed!;
          await _tap(t, 'dev_clear');
          final clearEpoch =
              ZyraDeveloperSamples.instance.insideSimulationEpoch;
          currentRetained();
          retained();
          await _flush(t);
          expect(ZyraDeveloperSamples.instance.insideSimulation, isNull);
          expect(
            ZyraDeveloperSamples.instance.insideSimulationEpoch,
            clearEpoch,
          );
          await _tap(t, 'dev_done');
          final second = host(t);
          await second.mount(t, _seed(_active()), panelAccess: access);
          currentRetained();
          retained();
          await _flush(t);
          await _tap(t, 'journey_tab_continue');
          expect(_page(t).state.peerSentSalam, isFalse);
          expect(_page(t).state.sentSalam, isFalse);
          expect(refreshes, greaterThan(0));
          expect(requests.every((path) => path == '/auth/v1/token'), isTrue);
        } finally {
          await t.pumpWidget(const SizedBox.shrink());
          await _flush(t);
          access.dispose();
          ZyraDeveloperSamples.instance.resetForAccountChange();
          await t.runAsync(() => ZyraLocalPrefs.bindAccount(null));
        }
      },
    );
    testWidgets(
      'nonzero preparing selection in the actual panel opens only its addressed card',
      (t) async {
        final access = ZyraDeveloperPanelAccess();
        final h = host(t);
        try {
          await h.mount(
            t,
            _seed(ViewRequestDraftModel(capacity: 3)),
            panelAccess: access,
          );
          await _tap(t, 'dev_page_title');
          await _tap(t, 'dev_active_0');
          await _tap(t, 'dev_received_3');
          final incoming = List.of(ZyraDeveloperSamples.instance.receivedRows!);
          for (final row in incoming) {
            expect(ZyraDeveloperSamples.instance.accept(row), isNotNull);
          }
          await _flush(t);
          await _tap(t, 'dev_done');
          await _nav(t, 1);
          final before = t.widget<ZyraOneJourneyTab>(
            find.byType(ZyraOneJourneyTab),
          );
          expect(before.journeys, hasLength(3));
          final subject = before.journeys[1].id;
          final selected = ZyraDeveloperSamples.instance.activeRows!.indexWhere(
            (row) => row.person.id == subject,
          );
          expect(selected, isNonNegative);
          await _tap(t, 'dev_page_title');
          await _tap(t, 'dev_journey_$selected');
          await _tap(t, 'dev_done');
          final after = t.widget<ZyraOneJourneyTab>(
            find.byType(ZyraOneJourneyTab),
          );
          expect(after.index, 1);
          expect(after.journeys[after.index].id, subject);
          expect(after.journeys[after.index].actionLabel, 'Begin Journey');
          expect(h.latest.pages, isEmpty);
          expect(find.byType(ZyraOneJourneyInsidePage), findsNothing);
          expect(find.text('Choose to begin'), findsNothing);
          for (final card in after.journeys) {
            expect(
              h.fixture.model.stateFor(card.id),
              DraftJourneyState.preparing,
            );
            expect(h.fixture.model.isReady(card.id), isFalse);
            expect(h.fixture.model.peerIsReady(card.id), isFalse);
          }
        } finally {
          await t.pumpWidget(const SizedBox.shrink());
          await _flush(t);
          access.dispose();
          ZyraDeveloperSamples.instance.resetForAccountChange();
          await t.runAsync(() => ZyraLocalPrefs.bindAccount(null));
        }
      },
    );
    testWidgets(
      'own Begin first and peer simulation enters the existing Guardian agreement',
      (t) async {
        final access = ZyraDeveloperPanelAccess();
        final h = host(t);
        try {
          await h.mount(
            t,
            _seed(ViewRequestDraftModel(capacity: 3)),
            panelAccess: access,
          );
          await _tap(t, 'dev_page_title');
          await _tap(t, 'dev_active_0');
          await _tap(t, 'dev_received_1');
          final incoming = ZyraDeveloperSamples.instance.receivedRows!.single;
          final subject = incoming.person.id;
          // Establish the accepted fictional request; Begin itself is physical.
          expect(ZyraDeveloperSamples.instance.accept(incoming), isNotNull);
          await _flush(t);
          await _tap(t, 'dev_done');
          await _nav(t, 1);
          final preparingCard = t
              .widget<ZyraOneJourneyTab>(find.byType(ZyraOneJourneyTab))
              .journeys
              .single;
          expect(preparingCard.id, subject);
          expect(preparingCard.actionLabel, 'Begin Journey');
          await _tap(t, 'journey_tab_continue');
          expect(h.model.isReady(subject), isTrue);
          expect(h.model.peerIsReady(subject), isFalse);
          expect(h.model.stateFor(subject), DraftJourneyState.preparing);
          await _tap(t, 'dev_page_title');
          await _tap(t, 'dev_journey_0');
          await _tap(t, 'developer_inside_peerStep');
          await _tap(t, 'dev_done');
          expect(_key('draft_agree_guardian_access_$subject'), findsOneWidget);
          expect(h.model.stateFor(subject), DraftJourneyState.preparing);
          await _tap(t, 'draft_agree_guardian_access_$subject');
          expect(h.model.stateFor(subject), DraftJourneyState.active);
          expect(_page(t).state.peerId, subject);
          expect(_page(t).state.stage, 1);
          expect(_page(t).state.sentSalam, isFalse);
          expect(_page(t).state.peerSentSalam, isFalse);
        } finally {
          await t.pumpWidget(const SizedBox.shrink());
          await _flush(t);
          access.dispose();
          ZyraDeveloperSamples.instance.resetForAccountChange();
          await t.runAsync(() => ZyraLocalPrefs.bindAccount(null));
        }
      },
    );
  });
}
