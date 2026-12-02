import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_supportive_dashboard_preview.dart';

const _retiredSources = <String>[
  'lib/dev/zyra_my_zyra_designs.dart',
  'lib/dev/zyra_my_zyra_editorial_designs.dart',
  'lib/dev/zyra_my_zyra_spatial_designs.dart',
  'lib/dev/zyra_my_zyra_design_kit.dart',
  'lib/widgets/zyra_supportive_dashboard.dart',
  'lib/widgets/zyra_resolved_dashboard.dart',
  'lib/widgets/zyra_dashboard_experience.dart',
  'lib/dev/zyra_dashboard_dev_adapter.dart',
];

void main() {
  test(
    'retired renderers and design-only fixtures are outside active source',
    () {
      for (final path in [
        ..._retiredSources,
        'test/zyra_my_zyra_designs_test.dart',
        'test/visual/zyra_my_zyra_designs_visual_test.dart',
        'test/visual/zyra_supportive_dashboard_visual_test.dart',
      ]) {
        expect(File(path).existsSync(), isFalse, reason: path);
      }
    },
  );

  test('live dashboard consumers have no retired selector or import', () {
    expect(
      File('lib/dev/zyra_dashboard_lab_controls.dart').existsSync(),
      isFalse,
    );
    for (final path in [
      'lib/screens/home/seeker_dashboard_screen.dart',
      'lib/dev/zyra_supportive_dashboard_preview.dart',
    ]) {
      final source = File(path).readAsStringSync();
      for (final retired in [
        'MyZyraDesign',
        'selectDesign',
        'SupportiveDashboardControls',
        'ZyraMyZyraDesignDashboard',
        'zyra_my_zyra_designs.dart',
        'Personal Briefing',
        'Focus + Timeline',
        'Compact Bento',
      ]) {
        expect(source, isNot(contains(retired)), reason: '$path: $retired');
      }
    }
  });

  test(
    'LOCK15 Focus and ordinary member dashboards retain their current renderers',
    () {
      final shell = File(
        'lib/dev/zyra_one_journey_concept_shell.dart',
      ).readAsStringSync();
      final ordinary = File(
        'lib/screens/home/seeker_dashboard_screen.dart',
      ).readAsStringSync();
      // LOCK 15 V3 §§1,5; MY_ZYRA/MASTERS/m01_needs_you_1_of_2.png.
      expect(shell, contains('return ZyraFocusDashboard('));
      expect(shell, isNot(contains('return ZyraQuietDashboard(')));
      expect(ordinary, contains('child: ZyraQuietDashboard('));
      for (final path in [
        'lib/widgets/zyra_quiet_dashboard.dart',
        'lib/widgets/zyra_my_zyra_design_kit.dart',
        'lib/models/zyra_supportive_dashboard.dart',
        'lib/models/zyra_dashboard_resolution.dart',
        'lib/services/zyra_dashboard_adapter.dart',
        'lib/services/zyra_dashboard_updates_service.dart',
      ]) {
        expect(File(path).existsSync(), isTrue, reason: path);
      }
    },
  );

  test(
    'retirement does not delete ordinary auth or role-owned home routes',
    () {
      final auth = File('lib/screens/auth_gate.dart').readAsStringSync();
      final router = File(
        'lib/services/zyra_session_router.dart',
      ).readAsStringSync();
      expect(auth, contains('ZyraSessionRouter.resolveHome()'));
      expect(
        router,
        contains("if (role == 'wali') return const WaliHomeShell();"),
      );
      expect(
        router,
        matches(
          RegExp(
            r'return HomeShell\(\s*initialTab: 2,\s*'
            r'initialOnboardingProgress: onboarding,\s*'
            r"developerPanelSeeker: role == 'seeker',",
          ),
        ),
      );
      expect(router, contains('authorization.founderAuthorized'));
      expect(router, contains('return ZyraFounderLaunchScreen('));
      expect(
        File('lib/services/zyra_journey_service.dart').existsSync(),
        isTrue,
      );
    },
  );

  test(
    'retained scenario admission still denies release and unauthorized use',
    () {
      for (final release in [true, false]) {
        for (final authorized in [true, false]) {
          expect(
            supportivePreviewAllowed(
              isRelease: release,
              developerAuthorized: authorized,
            ),
            !release && authorized,
          );
        }
      }
    },
  );
}
