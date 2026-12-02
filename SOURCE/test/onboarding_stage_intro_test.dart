import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/screens/onboarding/onboarding_flow.dart';
import 'package:zyra/services/zyra_initial_signup_draft_service.dart';

import 'initial_signup_draft_test.dart' show FakeSignupStore;

void main() {
  testWidgets('account handoff precedes essentials without premature roadmap', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // This is an ordinary signed-in setup, not a developer bypass. The intro
    // now saves a protected checkpoint before advancing, so supply its
    // account-bound device-store boundary in this isolated widget test.
    final repository = ZyraSignupDraftRepository(
      store: FakeSignupStore(),
      backend: 'https://example.invalid',
      currentUserId: () => 'intro-test-account',
      isPreview: () => false,
    );
    ZyraInitialSignupDraftService.setRepositoryForTesting(repository);
    addTearDown(
      () => ZyraInitialSignupDraftService.setRepositoryForTesting(null),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: OnboardingFlow(
          welcomeName: 'Shakeel Ahmad',
          signupUserId: 'intro-test-account',
        ),
      ),
    );

    expect(find.text('First, your account.'), findsOneWidget);
    expect(find.text('ACCOUNT ESSENTIALS'), findsOneWidget);
    expect(find.text('Together, we’ll build four things.'), findsNothing);
    expect(find.text('SEEKER SETUP · OVERVIEW'), findsNothing);
    expect(
      find.byKey(const ValueKey('onboarding-stage-progress-segment-0')),
      findsNothing,
    );
    expect(find.text("What's your name?"), findsNothing);

    expect(
      find.byKey(const ValueKey('onboarding_stage_account_essentials')),
      findsOneWidget,
    );
    expect(find.text('STAGE 1 OF 4'), findsNothing);
    expect(find.text('Let’s begin with your profile.'), findsNothing);
    expect(
      find.byKey(const ValueKey('onboarding-stage-progress-segment-0')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('onboarding_stage_scroll_up')),
      findsNothing,
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('onboarding_stage_continue')),
      180,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('onboarding_stage_scrollable')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('onboarding_stage_continue')));
    await tester.pumpAndSettle();

    expect(find.text("What's your name?"), findsOneWidget);
    expect(
      find.text('Both names will appear on your public profile.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('onboarding_first_name')),
          )
          .controller
          ?.text,
      'Shakeel',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('onboarding_last_name')))
          .controller
          ?.text,
      isEmpty,
    );
    final checkpoint = await repository.read('intro-test-account');
    expect(checkpoint?.step, 0);
    expect(checkpoint?.showIntroduction, isFalse);
    expect(checkpoint?.firstName, 'Shakeel');
    expect(checkpoint?.lastName, isNull);
  });
}
