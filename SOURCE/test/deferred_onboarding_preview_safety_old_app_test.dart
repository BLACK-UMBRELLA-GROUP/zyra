import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/screens/onboarding/article9_consent_screen.dart';
import 'package:zyra/screens/onboarding/chapter2_flow.dart';
import 'package:zyra/screens/onboarding/profile_ready_screen.dart';
import 'package:zyra/screens/onboarding/values_preferences_flow.dart';
import 'package:zyra/widgets/onboarding_scaffold.dart';
import 'support/queue44_signup_flow_driver.dart';

import 'package:zyra/services/zyra_developer_access.dart';
import 'deferred_onboarding_preview_safety_test.dart' show registerDeferredOnboardingPreviewSafetySetup;

void main() {
  registerDeferredOnboardingPreviewSafetySetup();

  testWidgets('stale Chapter2 Continue cannot advance after revocation', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Chapter2Flow(gender: 'male', devPreview: true)),
    );
    final callback = tester
        .widget<OnboardingScaffold>(find.byType(OnboardingScaffold))
        .onContinue!;
    ZyraDeveloperAccess.setAuthorizedForTesting(false);
    await tester.pumpAndSettle();
    callback();
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('chapter2_preview_denied')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Article9 preview decisions never require a persistence client', (
    tester,
  ) async {
    final decisions = <bool>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Article9ConsentScreen(
          devPreview: true,
          onDecision: decisions.add,
        ),
      ),
    );
    final accept = tester.widget<FilledButton>(find.byType(FilledButton));
    await tester.tap(find.text('I agree — use these answers to match me'));
    await tester.pump();
    expect(decisions, [true]);
    await tester.tap(find.text('Skip these questions'));
    await tester.pump();
    expect(decisions, [true, false]);

    ZyraDeveloperAccess.setAuthorizedForTesting(false);
    await tester.pumpAndSettle();
    accept.onPressed!();
    await tester.pump();
    expect(decisions, [true, false]);
    expect(
      find.byKey(const ValueKey('article9_preview_denied')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Values non-question Continue rejects a stale revoked callback', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ValuesPreferencesFlow(gender: 'male', devPreview: true),
      ),
    );
    expect(
      find.byKey(const ValueKey('deferred_onboarding_dev_skip')),
      findsNothing,
    );
    final stale = deferredOnboardingContinueFixtureCallback(tester);
    stale();
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScaffold), findsOneWidget);
    expect(find.byKey(const ValueKey('onboarding_dev_skip')), findsNothing);
    ZyraDeveloperAccess.setAuthorizedForTesting(false);
    await tester.pumpAndSettle();
    stale();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('values_preview_denied')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'deferred member content remains usable on compact large text without Skip',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Widget scaled(Widget child) => MaterialApp(
        builder: (context, routed) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.4)),
          child: routed!,
        ),
        home: child,
      );

      await tester.pumpWidget(
        scaled(const ValuesPreferencesFlow(gender: 'male', devPreview: true)),
      );
      expect(
        find
            .byKey(const ValueKey('deferred_onboarding_dev_skip'))
            .hitTestable(),
        findsNothing,
      );
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        scaled(const ProfileReadyScreen(devPreview: true)),
      );
      expect(
        find.byKey(const ValueKey('profile_ready_dev_skip')).hitTestable(),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('profile_review_screen')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
