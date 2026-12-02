import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_dev_scenario.dart';
import 'package:zyra/data/zyra_release_gates.dart';
import 'package:zyra/screens/connections/connections_screen.dart';
import 'package:zyra/screens/journey/journey_flow_screen.dart';
import 'package:zyra/services/zyra_journey_service.dart';
import 'package:zyra/services/zyra_unlock_service.dart';

void registerConnectionsDesignDefaultsSetup() {
  setUp(() {
    ZyraDevScenario.instance.reset();
    ZyraUnlockService.clearForSignOut();
  });

}

  Future<void> pumpJourneyCard(
    WidgetTester tester,
    ZyraConnectionsJourneyCardTestState state, {
    double width = 330,
    double textScale = 1,
    bool expand = true,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MediaQuery(
            data: MediaQueryData(
              size: const Size(390, 844),
              textScaler: TextScaler.linear(textScale),
            ),
            child: SingleChildScrollView(
              child: Center(
                child: SizedBox(
                  width: width,
                  child: buildZyraConnectionsJourneyCardTestSurface(state),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (expand) {
      await tester.tap(find.text('Maryam, 27'));
      await tester.pumpAndSettle();
    }
  }

  Future<void> pumpActivityCard(
    WidgetTester tester,
    ZyraConnectionsActivityCardTestState state, {
    double width = 330,
    double textScale = 1,
    bool expand = false,
    bool localTestProfile = false,
    bool movedIntroduction = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MediaQuery(
            data: MediaQueryData(
              size: const Size(390, 844),
              textScaler: TextScaler.linear(textScale),
            ),
            child: SingleChildScrollView(
              child: Center(
                child: SizedBox(
                  width: width,
                  child: buildZyraConnectionsActivityCardTestSurface(
                    state,
                    localTestProfile: localTestProfile,
                    movedIntroduction: movedIntroduction,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (expand) {
      await tester.tap(find.text('Maryam, 27'));
      await tester.pumpAndSettle();
    }
  }

  void expectJourneyReferenceMatchesProfilePill(
    WidgetTester tester,
    Finder references,
    String label,
    IconData icon,
  ) {
    final action = find.descendant(
      of: references,
      matching: find.byKey(ValueKey<String>('connections-action-$label')),
    );
    expect(action, findsOneWidget);

    final profile = find.byKey(
      const ValueKey('connections-action-View Profile'),
    );
    expect(profile, findsOneWidget);
    expect(
      tester.widget<Material>(action).color,
      tester.widget<Material>(profile).color,
    );

    final ink = find.descendant(of: action, matching: find.byType(Ink));
    final profileInk = find.descendant(of: profile, matching: find.byType(Ink));
    expect(ink, findsOneWidget);
    expect(profileInk, findsOneWidget);
    final decoration = tester.widget<Ink>(ink).decoration! as BoxDecoration;
    final profileDecoration =
        tester.widget<Ink>(profileInk).decoration! as BoxDecoration;
    expect(decoration.border, isNotNull);
    expect(decoration.borderRadius, profileDecoration.borderRadius);
    expect(
      find.descendant(of: action, matching: find.byIcon(icon)),
      findsOneWidget,
    );

    final tapTarget = find.descendant(
      of: action,
      matching: find.byType(InkWell),
    );
    expect(tapTarget, findsOneWidget);
    expect(tester.widget<InkWell>(tapTarget).onTap, isNotNull);
  }

void main() {
  registerConnectionsDesignDefaultsSetup();

  testWidgets(
    'Founder TestFlight hold removes every Request New Journey control',
    (tester) async {
      expect(ZyraReleaseGates.requestNewJourneyEnabled, isFalse);

      await pumpJourneyCard(tester, ZyraConnectionsJourneyCardTestState.ended);

      expect(find.text('Request New Journey'), findsNothing);
      expect(find.text('Send request'), findsNothing);
      expect(find.text('Timeline'), findsOneWidget);
      expect(find.text('View Compatibility'), findsOneWidget);
    },
  );

  test(
    'Founder TestFlight hold short-circuits Journey request RPC wrappers',
    () async {
      expect(await ZyraJourneyService.fetchMayRequestNewJourneyIds(), isEmpty);
      expect(
        await ZyraJourneyService.requestNewJourney('not-a-live-match'),
        ZyraReleaseGates.requestNewJourneyUnavailable,
      );
      expect(
        await ZyraJourneyService.respondToJourneyRequest(
          'not-a-live-request',
          'accept',
        ),
        ZyraReleaseGates.requestNewJourneyUnavailable,
      );
    },
  );

  testWidgets(
    'end and ended surfaces do not promise the held 60-day request path',
    (tester) async {
      Future<void> expectHeldCopy(Widget surface) async {
        await tester.pumpWidget(MaterialApp(home: surface));
        await tester.pump();
        expect(
          find.textContaining(ZyraReleaseGates.requestNewJourneyUnavailable),
          findsOneWidget,
        );
        expect(find.textContaining('60 days'), findsNothing);
      }

      await expectHeldCopy(buildZyraEndConfirmationTestSurface());
      await expectHeldCopy(buildZyraJourneyEndedCompleteTestSurface());
      await expectHeldCopy(Scaffold(body: buildZyraEndedJourneyTestSurface()));
    },
  );
}
