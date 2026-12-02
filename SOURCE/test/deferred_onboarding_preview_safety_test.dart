import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/screens/onboarding/article9_consent_screen.dart';
import 'package:zyra/dev/zyra_planned_bio_onboarding_flow.dart';
import 'package:zyra/screens/onboarding/chapter2_flow.dart';
import 'package:zyra/screens/onboarding/onboarding_stage_intro_screen.dart';
import 'package:zyra/screens/onboarding/profile_ready_screen.dart';
import 'package:zyra/screens/onboarding/values_preferences_flow.dart';
import 'package:zyra/services/zyra_developer_access.dart';
import 'package:zyra/theme/zyra_text.dart';
import 'support/queue44_signup_flow_driver.dart';

void registerDeferredOnboardingPreviewSafetySetup() {
  setUp(() {
    ZyraDeveloperAccess.resetAuthorizationForTesting();
    ZyraDeveloperAccess.setAuthorizedForTesting(true);
    ZyraDeveloperAccess.setMainAppFounderPreviewForTesting(true);
    ZyraText.useTestFontStubs = true;
  });

  tearDown(() {
    ZyraDeveloperAccess.setAuthorizedForTesting(false);
    ZyraDeveloperAccess.resetAuthorizationForTesting();
    ZyraText.useTestFontStubs = false;
  });

}

void main() {
  registerDeferredOnboardingPreviewSafetySetup();

  test('deferred Seeker routes default to ordinary member mode', () {
    expect(const Chapter2Flow(gender: 'male').devPreview, isFalse);
    expect(const BioOnboardingFlow(gender: 'male').devPreview, isFalse);
    expect(const ValuesPreferencesFlow(gender: 'male').devPreview, isFalse);
    expect(const ProfileReadyScreen().devPreview, isFalse);
    expect(Article9ConsentScreen(onDecision: (_) {}).devPreview, isFalse);
  });

  for (final (screen, deniedKey) in <(Widget, String)>[
    (
      const Chapter2Flow(gender: 'male', devPreview: true),
      'chapter2_preview_denied',
    ),
    (
      const BioOnboardingFlow(gender: 'male', devPreview: true),
      'bio_preview_denied',
    ),
    (
      const ValuesPreferencesFlow(gender: 'male', devPreview: true),
      'values_preview_denied',
    ),
    (
      const ProfileReadyScreen(devPreview: true),
      'profile_ready_preview_denied',
    ),
    (
      Article9ConsentScreen(devPreview: true, onDecision: (_) {}),
      'article9_preview_denied',
    ),
  ]) {
    testWidgets('$deniedKey closes on developer authorization revocation', (
      tester,
    ) async {
      await tester.pumpWidget(MaterialApp(home: screen));
      expect(find.byKey(ValueKey(deniedKey)), findsNothing);
      ZyraDeveloperAccess.setAuthorizedForTesting(false);
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey(deniedKey)), findsOneWidget);
      expect(find.byKey(const ValueKey('onboarding_dev_skip')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }




  testWidgets(
    'code-selected real Continue callbacks traverse deferred Seeker pages to the safe end',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(home: Chapter2Flow(gender: 'male', devPreview: true)),
      );

      var profileSteps = 0;
      while (find
              .byType(Chapter2Flow, skipOffstage: false)
              .evaluate()
              .isNotEmpty &&
          profileSteps < 25) {
        deferredOnboardingContinueFixtureCallback(tester)();
        await tester.pumpAndSettle();
        profileSteps++;
      }
      expect(profileSteps, greaterThan(15));
      expect(find.byType(OnboardingStageIntroScreen), findsOneWidget);
      expect(
        find.byKey(const ValueKey('onboarding_stage_dev_skip')),
        findsNothing,
      );
      deferredOnboardingContinueFixtureCallback(tester)();
      await tester.pumpAndSettle();
      expect(find.byType(BioOnboardingFlow), findsOneWidget);

      var bioSteps = 0;
      while (find.byType(BioOnboardingFlow).evaluate().isNotEmpty &&
          bioSteps < 7) {
        deferredOnboardingContinueFixtureCallback(tester)();
        await tester.pumpAndSettle();
        bioSteps++;
      }
      expect(bioSteps, 5);
      expect(find.byType(OnboardingStageIntroScreen), findsOneWidget);
      expect(
        find.byKey(const ValueKey('onboarding_stage_dev_skip')),
        findsNothing,
      );
      deferredOnboardingContinueFixtureCallback(tester)();
      await tester.pumpAndSettle();
      expect(find.byType(ValuesPreferencesFlow), findsOneWidget);

      var compatibilitySteps = 0;
      while (find.byType(ValuesPreferencesFlow).evaluate().isNotEmpty &&
          compatibilitySteps < 300) {
        deferredOnboardingContinueFixtureCallback(tester)();
        await tester.pumpAndSettle();
        compatibilitySteps++;
      }
      expect(compatibilitySteps, greaterThan(100));
      expect(find.byType(OnboardingStageIntroScreen), findsOneWidget);
      expect(
        find.byKey(const ValueKey('onboarding_stage_dev_skip')),
        findsNothing,
      );
      deferredOnboardingContinueFixtureCallback(tester)();
      await tester.pumpAndSettle();
      expect(find.byType(ProfileReadyScreen), findsOneWidget);
      expect(
        find.byKey(const ValueKey('profile_ready_dev_skip')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );


}
