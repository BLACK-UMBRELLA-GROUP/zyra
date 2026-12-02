import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_supportive_dashboard_preview.dart';
import 'package:zyra/models/zyra_dashboard_resolution.dart';
import 'package:zyra/models/zyra_supportive_dashboard.dart';
import 'package:zyra/services/zyra_developer_access.dart';
import 'package:zyra/theme/zyra_text.dart';
import 'package:zyra/widgets/zyra_quiet_dashboard.dart';
import 'package:zyra/widgets/zyra_segmented_toggle.dart';

DashboardResolution _resolution() => const DashboardResolver().resolve(
  const DashboardSnapshot(
    role: DashboardRole.seeker,
    onboarding: DashboardSource.available([
      DashboardSignal(
        id: 'setup-owner',
        kind: DashboardSignalKind.blockingGate,
        title: 'Continue your profile setup',
        actionLabel: 'View account setup',
        target: ZyraDashboardTarget.onboarding,
      ),
    ]),
    journeys: DashboardSource.available(
      DashboardJourneyState(
        summary: DashboardJourneySummary(
          id: 'searching',
          kind: DashboardJourneyKind.searching,
          title: 'Ready for introductions',
        ),
      ),
    ),
    updates: DashboardSource.available([]),
    guardianInvitations: DashboardSource.available([]),
    insights: DashboardSource.available([]),
    stableState: DashboardStableState(
      family: DashboardSource.available(
        DashboardFamilyStatus(
          kind: DashboardFamilyKind.connected,
          title: 'Guardian connected',
        ),
      ),
    ),
  ),
);

void main() {
  setUpAll(() => ZyraText.useTestFontStubs = true);
  tearDownAll(() => ZyraText.useTestFontStubs = false);
  setUp(() {
    ZyraDeveloperAccess.setAuthorizedForTesting(false);
    SupportiveDashboardPreview.instance.reset();
  });
  tearDown(() {
    ZyraDeveloperAccess.setAuthorizedForTesting(false);
    SupportiveDashboardPreview.instance.reset();
  });

  testWidgets('current single-page renderer keeps the source owner action', (
    tester,
  ) async {
    final opened = <SupportiveCard>[];
    await tester.pumpWidget(
      MaterialApp(
        home: ZyraQuietDashboard(
          resolution: _resolution(),
          singlePage: true,
          comparisonClock: DateTime.utc(2026, 10, 11),
          onNavigate: opened.add,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('My ZYRA'), findsOneWidget);
    expect(find.text('Continue your profile setup'), findsOneWidget);
    expect(find.byType(PageView), findsNothing);
    expect(find.byType(ZyraSegmentedToggle), findsNothing);
    final route = find.byKey(const ValueKey('my-zyra-route-setup-owner'));
    await tester.ensureVisible(route);
    await tester.tap(route);
    expect(opened.single.id, 'setup-owner');
    expect(opened.single.target, ZyraDashboardTarget.onboarding);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'revocation retracts the retained local fixture and its callback',
    (tester) async {
      ZyraDeveloperAccess.setAuthorizedForTesting(true);
      var opened = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: ZyraQuietDashboard(
            resolution: _resolution(),
            fixtureMode: true,
            singlePage: true,
            onNavigate: (_) => opened++,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final route = find.byKey(const ValueKey('my-zyra-route-setup-owner'));
      final stale = tester.widget<TextButton>(route).onPressed!;
      ZyraDeveloperAccess.setAuthorizedForTesting(false);
      await tester.pump();
      stale();
      expect(opened, 0);
      expect(find.text('Continue your profile setup'), findsNothing);
      expect(
        find.byKey(const ValueKey('quiet-index-fixture-denied')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
