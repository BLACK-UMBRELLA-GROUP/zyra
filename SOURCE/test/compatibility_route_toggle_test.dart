import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zyra/data/zyra_membership_catalog.dart';
import 'package:zyra/dev/zyra_compatibility_demo.dart';
import 'package:zyra/models/seeker_profile.dart';
import 'package:zyra/models/zyra_compatibility_area.dart';
import 'package:zyra/screens/subscription/profile_unlock_screen.dart';
import 'package:zyra/screens/subscription/upgrade_screen.dart';
import 'package:zyra/services/zyra_account_state.dart';
import 'package:zyra/services/zyra_developer_access.dart';
import 'package:zyra/services/zyra_internal_preview_client.dart';
import 'package:zyra/services/zyra_product_telemetry.dart';
import 'package:zyra/services/zyra_unlock_service.dart';
import 'package:zyra/state/app_state.dart';
import 'package:zyra/theme/zyra_text.dart';
import 'package:zyra/widgets/zyra_gold_action_pill.dart';
import 'package:zyra/widgets/zyra_account_session_host.dart';
import 'support/zyra_rendered_text.dart';

const _profile = SeekerProfile(
  id: 'dev-compatibility-route-noor',
  firstName: 'Noor',
  surnameLine: 'Mahmood',
  age: 30,
  city: 'Glasgow',
  photos: <String>[],
  gender: 'female',
);
const _otherProfile = SeekerProfile(
  id: 'dev-compatibility-route-layla',
  firstName: 'Layla',
  surnameLine: 'Hussain',
  age: 29,
  city: 'Manchester',
  photos: <String>[],
  gender: 'female',
);
const _realProfile = SeekerProfile(
  id: '22222222-2222-4222-8222-222222222222',
  firstName: 'Real route sentinel',
  surnameLine: 'Member',
  age: 31,
  city: 'London',
  photos: <String>[],
  gender: 'female',
);
const _browserKey = ValueKey('compatibility-browser-host');
const _openKey = ValueKey('compatibility-browser-open');
const _coverKey = ValueKey('compatibility-covered-route');
const _plusActionKey = ValueKey('compatibility-unlock-Unlock Compatibility');
Finder _areaRow(ZyraCompatibilityArea area) =>
    find.byKey(ValueKey('compatibility-area-row-${area.name}'));

final _fixtures = <ZyraCompatibilityFixture>[];
ZyraCompatibilityFixture? get _activeFixture {
  for (final fixture in _fixtures.reversed) {
    if (fixture.isCurrent()) return fixture;
  }
  return null;
}

ProfileUnlockScreen _sample(SeekerProfile profile) {
  final fixture = ZyraCompatibilityFixture();
  _fixtures.add(fixture);
  return ProfileUnlockScreen(profile: profile, fixture: fixture);
}

class _Harness {
  _Harness(this.navigator, this.openedPages);
  final GlobalKey<NavigatorState> navigator;
  final List<String> openedPages;
}

void _expectNoCreditControls() {
  expect(
    find.byWidgetPredicate(
      (widget) =>
          widget.key is ValueKey<String> &&
          ((widget.key! as ValueKey<String>).value.startsWith(
                'dev_controls_',
              ) ||
              (widget.key! as ValueKey<String>).value.startsWith(
                'dev_page_options_',
              )),
    ),
    findsNothing,
  );
}

Future<_Harness> _mountBrowser(
  WidgetTester tester, {
  Size viewport = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = viewport;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final navigator = GlobalKey<NavigatorState>();
  final routes = ZyraPreviewRouteObserver();
  final openedPages = <String>[];
  addTearDown(() async {
    final state = navigator.currentState;
    if (state != null && state.mounted) {
      while (state.canPop()) {
        state.pop();
      }
      await tester.pumpAndSettle();
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
  await tester.pumpWidget(
    MaterialApp(
      navigatorKey: navigator,
      navigatorObservers: [routes],
      theme: ThemeData.dark(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          padding: const EdgeInsets.only(top: 24, bottom: 24),
          viewPadding: const EdgeInsets.only(top: 24, bottom: 24),
        ),
        child: ZyraAccountSessionHost(
          navigatorKey: navigator,
          authStateChangesOverride: const Stream<AuthState>.empty(),
          authorityLossDestinationBuilder: (_) =>
              const Scaffold(body: Text('Denied operator route')),
          child: child!,
        ),
      ),
      home: Scaffold(
        key: _browserKey,
        body: Builder(
          builder: (context) => Column(
            children: [
              const Text('Browse root'),
              TextButton(
                key: _openKey,
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(builder: (_) => _sample(_profile)),
                ),
                child: const Text('Open this profile’s Compatibility'),
              ),
              TextButton(
                key: const ValueKey('member-profile-open'),
                onPressed: () {
                  openedPages.add('profile');
                  Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) =>
                          const Scaffold(body: Text('Member Profile')),
                    ),
                  );
                },
                child: const Text('Open member Profile'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return _Harness(navigator, openedPages);
}

Future<ZyraCompatibilityFixture> _openCompatibility(WidgetTester tester) async {
  await tester.tap(find.byKey(_openKey));
  await tester.pumpAndSettle();
  final fixture = _activeFixture;
  expect(fixture, isNotNull);
  expect(fixture!.profileId, _profile.id);
  expect(fixture.isCurrent(), isTrue);
  expect(fixture.balance(false), 0);
  expect(fixture.balance(true), 1);
  expect(find.text('1 left'), findsOneWidget);
  return fixture;
}

Future<void> _holdWithoutControls(WidgetTester tester) async {
  final hold = await tester.startGesture(
    Offset(
      tester.view.physicalSize.width - 8,
      tester.view.physicalSize.height / 2,
    ),
  );
  await tester.pump(const Duration(seconds: 3));
  await hold.up();
  await tester.pumpAndSettle();
  _expectNoCreditControls();
}

Future<void> _assertFixtureAvailable(WidgetTester tester) async {
  expect(_activeFixture, isNotNull);
  _expectNoCreditControls();
}

Future<void> _chooseBalance(
  WidgetTester tester, {
  required bool plus,
  required int count,
}) async {
  final fixture = _activeFixture;
  expect(fixture, isNotNull);
  await fixture!.captureBalance(plus, count)();
  await tester.pumpAndSettle();
  _expectNoCreditControls();
}

Future<void> _settleFixtureSelection(WidgetTester tester) async {
  await tester.pumpAndSettle();
  _expectNoCreditControls();
}

Future<void> _expectDemoResult(WidgetTester tester) async {
  final notice = find.byKey(const ValueKey('compatibility-demo-notice'));
  await tester.ensureVisible(notice);
  await tester.pumpAndSettle();
  expect(notice.hitTestable(), findsOneWidget);
  expect(
    find.descendant(of: notice, matching: find.text('Developer demo')),
    findsOneWidget,
  );
  expect(
    find.descendant(
      of: notice,
      matching: find.textContaining('not calculated from answers'),
    ),
    findsOneWidget,
  );
  expect(
    find.descendant(
      of: notice,
      matching: find.textContaining('No real unlocks are used.'),
    ),
    findsOneWidget,
  );
  expect(
    find.byKey(const ValueKey('compatibility-demo-result')),
    findsOneWidget,
  );
  expect(find.text('__%'), findsNothing);
  expect(find.textContaining(RegExp(r'^\d+%$')), findsOneWidget);
  final bands = ZyraCompatibilityDemo.bandsFor(_activeFixture!.profileId!);
  for (final area in ZyraCompatibilityArea.values) {
    final row = _areaRow(area);
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    expect(row.hitTestable(), findsOneWidget);
    expect(
      find.descendant(of: row, matching: find.text(area.label)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row, matching: find.text(bands[area]!.label)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row, matching: find.text('Locked')),
      findsNothing,
    );
    expect(
      find.descendant(of: row, matching: find.textContaining('%')),
      findsNothing,
    );
  }
  final guardian = find.byKey(const ValueKey('compatibility-demo-guardian'));
  expect(guardian, findsOneWidget);
  final guardianDetail = find.descendant(
    of: guardian,
    matching: find.text('Main Guardian · Fictional example'),
  );
  expect(guardianDetail, findsOneWidget);
  // This legacy result is one natural reader, not the two-page score reader.
  // Its Guardian key is on Padding, whose center can fall in a blank gap.
  // Reveal the actual final text and retain the ancestor hit check there.
  await tester.ensureVisible(guardianDetail);
  await tester.pumpAndSettle();
  final guardianBounds = tester.getRect(guardian);
  final detailBounds = tester.getRect(guardianDetail);
  final viewport = find.ancestor(
    of: guardianDetail,
    matching: find.byType(Scrollable),
  );
  expect(viewport, findsOneWidget);
  final viewportBounds = tester.getRect(viewport);
  expect(detailBounds.top, greaterThanOrEqualTo(viewportBounds.top));
  expect(detailBounds.bottom, lessThanOrEqualTo(viewportBounds.bottom));
  expect(guardianDetail.hitTestable(), findsOneWidget);
  expect(
    guardian.hitTestable(
      at: Alignment(
        (detailBounds.center.dx - guardianBounds.left) *
                2 /
                guardianBounds.width -
            1,
        (detailBounds.center.dy - guardianBounds.top) *
                2 /
                guardianBounds.height -
            1,
      ),
    ),
    findsOneWidget,
  );
  expect(
    find.descendant(
      of: guardian,
      matching: find.text('Main Guardian · Fictional example'),
    ),
    findsOneWidget,
  );
}

void _expectNoBackend() {
  // Deliberately never initialise Supabase in this suite. A local sample
  // cannot hide an attempted live transport behind a successful mock server.
  expect(() => Supabase.instance.client, throwsAssertionError);
  expect(ZyraProductTelemetry.instance.snapshot.remoteAcceptedCount, 0);
  expect(ZyraProductTelemetry.instance.snapshot.remoteFailureCount, 0);
}

void main() {
  setUp(() {
    ZyraAccountState.resetForTesting();
    ZyraDeveloperAccess.resetAuthorizationForTesting();
    ZyraDeveloperAccess.setAuthorizedForTesting(true);
    ZyraDeveloperAccess.setMainAppFounderPreviewForTesting(true);
    ZyraInternalPreviewClient.finishSignOut();
    _fixtures.clear();
    ZyraUnlockService.clearForSignOut();
    ZyraProductTelemetry.instance.resetForTest();
    ZyraText.useTestFontStubs = true;
  });
  tearDown(() {
    _fixtures.clear();
    ZyraUnlockService.clearForSignOut();
    ZyraDeveloperAccess.setAuthorizedForTesting(false);
    ZyraDeveloperAccess.resetAuthorizationForTesting();
    ZyraInternalPreviewClient.finishSignOut();
    ZyraProductTelemetry.instance.resetForTest();
    ZyraText.useTestFontStubs = false;
  });

  for (final viewport in const [
    (size: Size(390, 844), scale: 1.0),
    (size: Size(320, 568), scale: 1.3),
  ]) {
    testWidgets(
      'code-only sample balances render without developer selectors at ${viewport.size.width}/${viewport.scale}',
      (tester) async {
        await _mountBrowser(
          tester,
          viewport: viewport.size,
          textScale: viewport.scale,
        );
        final controls = await _openCompatibility(tester);
        for (final count in [0, 1, 5]) {
          await _chooseBalance(tester, plus: true, count: count);
          expect(controls.balance(true), count);
          expect(controls.balance(false), 0);
          final action = find.byKey(_plusActionKey);
          await tester.ensureVisible(action);
          await tester.pumpAndSettle();
          expect(action.hitTestable(), findsOneWidget);
          expect(
            tester.widget<ZyraGoldActionPill>(action).onPressed,
            count == 0 ? isNull : isNotNull,
          );
          expect(tester.getSize(action).height, greaterThanOrEqualTo(44));
          _expectNoCreditControls();
        }
        _expectNoBackend();
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'five unified credits are exact and idempotent without a legacy balance',
    (tester) async {
      final initialPlan = AppState.instance.plan;
      final initialGender = AppState.instance.gender;
      await _mountBrowser(tester);
      final controls = await _openCompatibility(tester);
      await _assertFixtureAvailable(tester);
      expect(controls.balance(false), 0);
      await _chooseBalance(tester, plus: true, count: 5);
      expect(controls.balance(false), 0);
      expect(controls.balance(true), 5);
      for (final plus in const [true]) {
        await _chooseBalance(tester, plus: plus, count: 5);
      }
      expect(controls.balance(false), 0);
      expect(controls.balance(true), 5);
      expect(find.text('5 left'), findsOneWidget);
      expect(AppState.instance.plan, initialPlan);
      expect(AppState.instance.gender, initialGender);
      expect(find.byType(UpgradeScreen), findsNothing);
      _expectNoBackend();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('zero, one, and five assign only the unified route balance', (
    tester,
  ) async {
    await _mountBrowser(tester);
    final controls = await _openCompatibility(tester);
    await _assertFixtureAvailable(tester);
    for (final plus in const [true]) {
      final other = controls.balance(!plus);
      for (final count in const [0, 1, 5]) {
        await _chooseBalance(tester, plus: plus, count: count);
        expect(controls.balance(plus), count);
        expect(controls.balance(!plus), other);
      }
    }
    controls.setBalance(false, 5);
    expect(controls.balance(false), 0);
    expect(controls.balance(true), 5);
    await _chooseBalance(tester, plus: true, count: 0);
    final unlock = tester.widget<ZyraGoldActionPill>(
      find.byKey(const ValueKey('compatibility-unlock-Unlock Compatibility')),
    );
    expect(unlock.onPressed, isNull);
    expect(find.text('none left'), findsOneWidget);
    _expectNoBackend();
    expect(tester.takeException(), isNull);
  });

  testWidgets('one successful sample unlock reveals every section only once', (
    tester,
  ) async {
    await _mountBrowser(tester);
    final controls = await _openCompatibility(tester);
    await _assertFixtureAvailable(tester);
    await _chooseBalance(tester, plus: true, count: 5);
    await _settleFixtureSelection(tester);
    final action = find.byKey(
      const ValueKey('compatibility-unlock-Unlock Compatibility'),
    );
    await tester.ensureVisible(action);
    await tester.pumpAndSettle();
    final repeated = tester.widget<ZyraGoldActionPill>(action).onPressed!;
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(controls.balance(false), 0);
    expect(controls.balance(true), 4);
    expect(
      ZyraUnlockService.isUnlocked(_profile.id, UnlockTier.standard),
      isFalse,
    );
    expect(ZyraUnlockService.isUnlocked(_profile.id, UnlockTier.plus), isFalse);
    expect(find.text('Use an Unlock+ instead?'), findsNothing);
    repeated();
    await tester.pumpAndSettle();
    expect(controls.balance(false), 0);
    expect(controls.balance(true), 4);
    await _expectDemoResult(tester);
    _expectNoBackend();
    expect(tester.takeException(), isNull);
  });

  testWidgets('unified demo stock does not open the live category-spend fuse', (
    tester,
  ) async {
    await _mountBrowser(tester);
    final controls = await _openCompatibility(tester);
    await _assertFixtureAvailable(tester);
    await _chooseBalance(tester, plus: true, count: 5);
    expect(controls.balance(false), 0);
    expect(controls.balance(true), 5);
    await _settleFixtureSelection(tester);
    expect(ZyraUnlockService.categoryBreakdownAvailable, isFalse);
    expect(ZyraUnlockService.isTierAvailable(UnlockTier.plus), isFalse);
    expect(
      await ZyraUnlockService.unlock(_profile.id, UnlockTier.plus),
      UnlockOutcome.unavailable,
    );
    expect(controls.balance(true), 5);
    expect(ZyraUnlockService.isUnlocked(_profile.id, UnlockTier.plus), isFalse);
    expect(find.text('Unlock Compatibility'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('compatibility-detail-unavailable')),
      findsOneWidget,
    );
    // Choosing demo stock is not revealing demo results. Only the explicit
    // local full-reveal action may replace these locked placeholders.
    expect(find.text('__%'), findsOneWidget);
    expect(find.textContaining(RegExp(r'\d+\s*%')), findsNothing);
    for (final area in ZyraCompatibilityArea.values) {
      final row = _areaRow(area);
      expect(row, findsOneWidget);
      expect(
        find.descendant(of: row, matching: find.text('Locked')),
        findsOneWidget,
      );
      for (final band in ZyraCompatibilityBand.values) {
        expect(
          find.descendant(of: row, matching: find.text(band.label)),
          findsNothing,
        );
      }
    }
    _expectNoBackend();
    expect(tester.takeException(), isNull);
  });

  for (final viewport in const [Size(430, 932), Size(375, 667)]) {
    testWidgets(
      'local unlock reveals each area at ${viewport.width} × ${viewport.height}',
      (tester) async {
        final initialPlan = AppState.instance.plan;
        await _mountBrowser(tester, viewport: viewport);
        final controls = await _openCompatibility(tester);
        final action = find.byKey(_plusActionKey);
        await tester.ensureVisible(action);
        await tester.pumpAndSettle();
        expect(action.hitTestable(), findsOneWidget);
        expect(tester.widget<ZyraGoldActionPill>(action).onPressed, isNotNull);
        expect(
          find.byKey(const ValueKey('compatibility-demo-notice')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('compatibility-demo-result')),
          findsNothing,
        );
        await tester.tap(action);
        await tester.pumpAndSettle();
        expect(controls.balance(false), 0);
        expect(controls.balance(true), 0);
        expect(find.byKey(_plusActionKey), findsNothing);
        await _expectDemoResult(tester);
        expect(ZyraUnlockService.categoryBreakdownAvailable, isFalse);
        expect(
          ZyraUnlockService.isUnlocked(_profile.id, UnlockTier.standard),
          isFalse,
        );
        expect(
          ZyraUnlockService.isUnlocked(_profile.id, UnlockTier.plus),
          isFalse,
        );
        expect(AppState.instance.plan, initialPlan);
        expect(find.byType(CompatibilityUnlockStoreScreen), findsNothing);
        _expectNoBackend();
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'five-credit demo double tap and saved callback spend one unified credit',
    (tester) async {
      await _mountBrowser(tester);
      final controls = await _openCompatibility(tester);
      await _assertFixtureAvailable(tester);
      await _chooseBalance(tester, plus: true, count: 5);
      await _settleFixtureSelection(tester);
      final action = find.byKey(_plusActionKey);
      await tester.ensureVisible(action);
      await tester.pumpAndSettle();
      final repeated = tester.widget<ZyraGoldActionPill>(action).onPressed!;
      await tester.tap(action);
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(controls.balance(false), 0);
      expect(controls.balance(true), 4);
      repeated();
      repeated();
      await tester.pumpAndSettle();
      expect(controls.balance(false), 0);
      expect(controls.balance(true), 4);
      await _expectDemoResult(tester);
      expect(
        ZyraUnlockService.isUnlocked(_profile.id, UnlockTier.standard),
        isFalse,
      );
      expect(
        ZyraUnlockService.isUnlocked(_profile.id, UnlockTier.plus),
        isFalse,
      );
      _expectNoBackend();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'zero unified credits disables demo and rejects its enabled callback',
    (tester) async {
      await _mountBrowser(tester);
      final controls = await _openCompatibility(tester);
      final stalePlus = tester
          .widget<ZyraGoldActionPill>(find.byKey(_plusActionKey))
          .onPressed!;
      await _assertFixtureAvailable(tester);
      await _chooseBalance(tester, plus: true, count: 0);
      await _settleFixtureSelection(tester);
      expect(
        tester.widget<ZyraGoldActionPill>(find.byKey(_plusActionKey)).onPressed,
        isNull,
      );
      stalePlus();
      await tester.pumpAndSettle();
      expect(controls.balance(false), 0);
      expect(controls.balance(true), 0);
      expect(
        find.byKey(const ValueKey('compatibility-demo-result')),
        findsNothing,
      );
      expect(find.text('__%'), findsOneWidget);
      expect(find.textContaining(RegExp(r'^\d+%$')), findsNothing);
      expect(
        ZyraUnlockService.isUnlocked(_profile.id, UnlockTier.plus),
        isFalse,
      );
      _expectNoBackend();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'reopening a unified demo route resets its result and local balance',
    (tester) async {
      final harness = await _mountBrowser(tester);
      final first = await _openCompatibility(tester);
      final action = find.byKey(_plusActionKey);
      await tester.ensureVisible(action);
      await tester.pumpAndSettle();
      final stalePlus = tester.widget<ZyraGoldActionPill>(action).onPressed!;
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(first.balance(true), 0);
      expect(
        find.byKey(const ValueKey('compatibility-demo-result')),
        findsOneWidget,
      );
      harness.navigator.currentState!.pop();
      await tester.pumpAndSettle();
      final second = await _openCompatibility(tester);
      stalePlus();
      await tester.pumpAndSettle();
      expect(second, isNot(same(first)));
      expect(second.balance(false), 0);
      expect(second.balance(true), 1);
      expect(first.balance(true), 0);
      expect(
        find.byKey(const ValueKey('compatibility-demo-result')),
        findsNothing,
      );
      expect(find.text('__%'), findsOneWidget);
      expect(find.textContaining(RegExp(r'^\d+%$')), findsNothing);
      expect(
        ZyraUnlockService.isUnlocked(_profile.id, UnlockTier.standard),
        isFalse,
      );
      expect(
        ZyraUnlockService.isUnlocked(_profile.id, UnlockTier.plus),
        isFalse,
      );
      _expectNoBackend();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('authority revocation clears an already revealed full demo', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: _sample(_profile)));
    await tester.pumpAndSettle();
    final controls = _activeFixture!;
    final action = find.byKey(_plusActionKey);
    await tester.ensureVisible(action);
    await tester.pumpAndSettle();
    final stalePlus = tester.widget<ZyraGoldActionPill>(action).onPressed!;
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('compatibility-demo-result')),
      findsOneWidget,
    );
    expect(controls.balance(true), 0);
    ZyraDeveloperAccess.setAuthorizedForTesting(false);
    await tester.pumpAndSettle();
    stalePlus();
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('compatibility-preview-denied')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('compatibility-demo-result')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('compatibility-demo-notice')),
      findsNothing,
    );
    expect(find.textContaining(RegExp(r'^\d+%$')), findsNothing);
    expect(controls.balance(true), 0);
    ZyraDeveloperAccess.setAuthorizedForTesting(true);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('compatibility-demo-result')),
      findsNothing,
    );
    expect(find.text('__%'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^\d+%$')), findsNothing);
    expect(controls.balance(false), 0);
    expect(controls.balance(true), 0);
    expect(ZyraUnlockService.isUnlocked(_profile.id, UnlockTier.plus), isFalse);
    _expectNoBackend();
    expect(tester.takeException(), isNull);
  });

  testWidgets('covered route rejects its old option and direct setter', (
    tester,
  ) async {
    final harness = await _mountBrowser(tester);
    final first = await _openCompatibility(tester);
    await _assertFixtureAvailable(tester);
    final oldOption = _activeFixture!.captureBalance(true, 5);
    final stalePlus = tester
        .widget<ZyraGoldActionPill>(find.byKey(_plusActionKey))
        .onPressed!;
    harness.navigator.currentState!.push<void>(
      MaterialPageRoute(
        builder: (_) =>
            const Scaffold(key: _coverKey, body: Text('Cover route')),
      ),
    );
    await tester.pumpAndSettle();
    expect(_activeFixture, isNull);
    expect(first.isCurrent(), isFalse);
    first.setBalance(false, 5);
    first.setBalance(true, 5);
    await oldOption();
    stalePlus();
    await tester.pumpAndSettle();
    expect(first.balance(false), 0);
    expect(first.balance(true), 1);
    harness.navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(_activeFixture, same(first));
    expect(first.isCurrent(), isTrue);
    expect(find.text('__%'), findsOneWidget);
    expect(find.textContaining(RegExp(r'\d+\s*%')), findsNothing);
    expect(ZyraUnlockService.isUnlocked(_profile.id, UnlockTier.plus), isFalse);
    _expectNoBackend();
    expect(tester.takeException(), isNull);
  });

  testWidgets('another sample starts independently and rejects the old owner', (
    tester,
  ) async {
    final harness = await _mountBrowser(tester);
    final first = await _openCompatibility(tester);
    await _assertFixtureAvailable(tester);
    final oldOption = _activeFixture!.captureBalance(true, 5);
    final stalePlus = tester
        .widget<ZyraGoldActionPill>(find.byKey(_plusActionKey))
        .onPressed!;
    harness.navigator.currentState!.push<void>(
      MaterialPageRoute(builder: (_) => _sample(_otherProfile)),
    );
    await tester.pumpAndSettle();
    final second = _activeFixture!;
    expect(second.profileId, _otherProfile.id);
    expect(second.balance(false), 0);
    expect(second.balance(true), 1);
    expect(first.isCurrent(), isFalse);
    first.setBalance(false, 5);
    first.setBalance(true, 5);
    await oldOption();
    stalePlus();
    await tester.pumpAndSettle();
    expect(first.balance(false), 0);
    expect(first.balance(true), 1);
    expect(second.balance(false), 0);
    expect(second.balance(true), 1);
    expect(find.text('__%'), findsOneWidget);
    expect(find.textContaining(RegExp(r'\d+\s*%')), findsNothing);
    harness.navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(_activeFixture, same(first));
    _expectNoBackend();
    expect(tester.takeException(), isNull);
  });

  testWidgets('closing returns Browse and rejects disposed callbacks', (
    tester,
  ) async {
    final harness = await _mountBrowser(tester);
    final controls = await _openCompatibility(tester);
    await _assertFixtureAvailable(tester);
    await _chooseBalance(tester, plus: true, count: 5);
    final oldOption = _activeFixture!.captureBalance(true, 5);
    final stalePlus = tester
        .widget<ZyraGoldActionPill>(find.byKey(_plusActionKey))
        .onPressed!;
    await _settleFixtureSelection(tester);
    await tester.tap(find.byTooltip('Back').hitTestable());
    await tester.pumpAndSettle();
    expect(find.byKey(_browserKey), findsOneWidget);
    expect(harness.navigator.currentState!.canPop(), isFalse);
    expect(_activeFixture, isNull);
    controls.setBalance(false, 0);
    controls.setBalance(true, 5);
    await oldOption();
    stalePlus();
    await tester.pumpAndSettle();
    expect(controls.balance(false), 0);
    expect(controls.balance(true), 5);
    await _holdWithoutControls(tester);
    expect(find.text('Browse root'), findsOneWidget);
    _expectNoCreditControls();
    await tester.tap(find.byKey(const ValueKey('member-profile-open')));
    await tester.pumpAndSettle();
    expect(harness.openedPages, ['profile']);
    _expectNoBackend();
    expect(tester.takeException(), isNull);
  });

  testWidgets('reopening the same sample resets route-only balance overrides', (
    tester,
  ) async {
    final harness = await _mountBrowser(tester);
    final first = await _openCompatibility(tester);
    first.setBalance(false, 5);
    first.setBalance(true, 5);
    await tester.pumpAndSettle();
    harness.navigator.currentState!.pop();
    await tester.pumpAndSettle();
    final second = await _openCompatibility(tester);
    expect(second, isNot(same(first)));
    expect(second.balance(false), 0);
    expect(second.balance(true), 1);
    expect(first.balance(false), 0);
    expect(first.balance(true), 5);
    _expectNoBackend();
    expect(tester.takeException(), isNull);
  });

  testWidgets('revoked raw sample denies without a live balance fallback', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: _sample(_profile)));
    await tester.pumpAndSettle();
    final controls = _activeFixture!;
    final staleUnlock = tester
        .widget<ZyraGoldActionPill>(
          find.byKey(
            const ValueKey('compatibility-unlock-Unlock Compatibility'),
          ),
        )
        .onPressed!;
    final stalePlus = tester
        .widget<ZyraGoldActionPill>(find.byKey(_plusActionKey))
        .onPressed!;
    expect(ZyraInternalPreviewClient.isActive, isFalse);
    ZyraDeveloperAccess.setAuthorizedForTesting(false);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('compatibility-preview-denied')),
      findsOneWidget,
    );
    expect(_activeFixture, isNull);
    controls.setBalance(false, 5);
    controls.setBalance(true, 5);
    staleUnlock();
    stalePlus();
    await tester.pumpAndSettle();
    expect(controls.balance(false), 0);
    expect(controls.balance(true), 1);
    expect(
      ZyraUnlockService.isUnlocked(_profile.id, UnlockTier.standard),
      isFalse,
    );
    expect(find.text('Unlock Compatibility'), findsNothing);
    expect(find.byKey(_plusActionKey), findsNothing);
    expect(find.textContaining(RegExp(r'\d+\s*%')), findsNothing);
    expect(ZyraUnlockService.isUnlocked(_profile.id, UnlockTier.plus), isFalse);
    _expectNoBackend();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'unauthorized sample cannot gain preview mode after construction',
    (tester) async {
      ZyraDeveloperAccess.setAuthorizedForTesting(false);
      await tester.pumpWidget(MaterialApp(home: _sample(_profile)));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('compatibility-preview-denied')),
        findsOneWidget,
      );
      expect(_activeFixture, isNull);
      ZyraDeveloperAccess.setAuthorizedForTesting(true);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('compatibility-preview-denied')),
        findsOneWidget,
      );
      expect(_activeFixture, isNull);
      expect(find.text('1 left'), findsNothing);
      _expectNoBackend();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('real UUID route never attaches local sample credit controls', (
    tester,
  ) async {
    final harness = await _mountBrowser(tester);
    final first = await _openCompatibility(tester);
    harness.navigator.currentState!.push<void>(
      MaterialPageRoute(builder: (_) => _sample(_realProfile)),
    );
    await tester.pumpAndSettle();
    expect(ZyraUnlockService.isSampleProfile(_realProfile.id), isFalse);
    expect(ZyraUnlockService.developerPreviewScore(_realProfile.id), isNull);
    expect(_activeFixture, isNull);
    first.setBalance(false, 5);
    expect(first.balance(false), 0);
    expect(find.text('1 left'), findsNothing);
    expect(find.byKey(_plusActionKey), findsNothing);
    expect(find.text('Developer demo'), findsNothing);
    await _holdWithoutControls(tester);
    _expectNoCreditControls();
    _expectNoBackend();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'route balance choices never purchase or change catalogue selection',
    (tester) async {
      final initialPlan = AppState.instance.plan;
      final harness = await _mountBrowser(tester);
      harness.navigator.currentState!.push<void>(
        MaterialPageRoute(
          builder: (_) => const CompatibilityUnlockStoreScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('draft_compatibility_store_use_unlocks')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('draft_compatibility_store_use_guidance')),
        findsNothing,
      );
      for (final offer in const ['unlock_single', 'unlock_three']) {
        final add = find.byKey(ValueKey('draft_compatibility_store_$offer'));
        await tester.ensureVisible(add);
        await tester.pumpAndSettle();
        await tester.tap(add);
        await tester.pumpAndSettle();
      }
      final selected = find.byKey(
        const ValueKey('draft_compatibility_store_unlock_three_selection'),
      );
      expect(tester.widget<Semantics>(selected).properties.selected, isTrue);
      harness.navigator.currentState!.push<void>(
        MaterialPageRoute(builder: (_) => _sample(_profile)),
      );
      await tester.pumpAndSettle();
      final controls = _activeFixture!;
      await _assertFixtureAvailable(tester);
      await _chooseBalance(tester, plus: true, count: 5);
      expect(controls.balance(false), 0);
      expect(controls.balance(true), 5);
      await _settleFixtureSelection(tester);
      await tester.tap(find.byTooltip('Back').hitTestable());
      await tester.pumpAndSettle();
      expect(find.byType(CompatibilityUnlockStoreScreen), findsOneWidget);
      expect(tester.widget<Semantics>(selected).properties.selected, isTrue);
      expect(find.byKey(const ValueKey('compatibility-basket')), findsNothing);
      final continueButton = tester.widget<FilledButton>(
        find.byKey(const ValueKey('draft_compatibility_store_continue')),
      );
      expect(continueButton.onPressed, isNull);
      // Q41 / LOCK 22 V1 x02: the selected pack shows its unit price.
      const price = ZyraMembershipCatalog.compatibilityThreePence;
      expect(
        find.textContaining(ZyraMembershipCatalog.pounds(price)),
        findsWidgets,
      );
      final unitPrice = ZyraMembershipCatalog.pounds((price / 3).round());
      expect(
        find.descendant(of: selected, matching: find.text('$unitPrice each')),
        findsOneWidget,
      );
      expect(find.text('Purchase terms'), findsOneWidget);
      final unavailable = find.byKey(
        const ValueKey('draft_compatibility_store_unavailable'),
      );
      expect(
        renderedText(tester, unavailable).data,
        contains('Purchasing isn’t available yet'),
      );

      expect(AppState.instance.plan, initialPlan);
      _expectNoBackend();
      expect(tester.takeException(), isNull);
    },
  );
}
