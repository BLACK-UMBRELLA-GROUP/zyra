import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:zyra/main.dart';
import 'package:zyra/services/zyra_journey_service.dart';
import 'package:zyra/theme/zyra_colors.dart';
import 'package:zyra/theme/zyra_text.dart';
import 'package:zyra/screens/welcome_screen.dart';
import 'support/queue44_removed_controls_fixture.dart';

void main() {
  testWidgets(
    'OA-ZYRA-212 keeps Scaffolds transparent over the live app layer',
    (tester) async {
      await tester.pumpWidget(const ZyraApp());

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.theme?.scaffoldBackgroundColor, Colors.transparent);

      final liveLayers = tester.widgetList<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      expect(
        liveLayers.any(
          (layer) =>
              layer.duration == const Duration(milliseconds: 260) &&
              layer.decoration is BoxDecoration &&
              (layer.decoration! as BoxDecoration).gradient != null,
        ),
        isTrue,
      );
    },
  );

  testWidgets('ordinary filled actions use the shared opaque ivory theme', (
    tester,
  ) async {
    await tester.pumpWidget(const ZyraApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    final style = app.theme!.filledButtonTheme.style!;

    expect(
      style.backgroundColor!.resolve(<WidgetState>{}),
      ZyraColors.ivoryTop,
    );
    expect(
      style.foregroundColor!.resolve(<WidgetState>{}),
      ZyraColors.foreground,
    );
    expect(style.minimumSize!.resolve(<WidgetState>{})!.height, 48);
    expect(style.shape!.resolve(<WidgetState>{}), isA<StadiumBorder>());
  });

  test('Compatibility areas show no live bands and cannot spend Plus', () {
    final source = File(
      'lib/screens/subscription/profile_unlock_screen.dart',
    ).readAsStringSync();
    final service = File(
      'lib/services/zyra_unlock_service.dart',
    ).readAsStringSync();
    final sectionStart = source.indexOf('class _Section extends');
    final sectionEnd = source.indexOf('class _OverallLocked', sectionStart);
    expect(sectionStart, greaterThanOrEqualTo(0));
    expect(sectionEnd, greaterThan(sectionStart));
    final section = source.substring(sectionStart, sectionEnd);

    final unlockStart = source.indexOf('Future<void> _unlock() async {');
    final unlockEnd = source.indexOf(
      '/// Recover a lost acknowledgement',
      unlockStart,
    );
    expect(unlockStart, greaterThanOrEqualTo(0));
    expect(unlockEnd, greaterThan(unlockStart));
    final unlock = source.substring(unlockStart, unlockEnd);

    expect(source, contains('ZyraCompatibilityAreaRow('));
    expect(source, contains('ZyraCompatibilityBand.notEnoughAnswers'));
    expect(
      source,
      contains(
        RegExp(r'demoBands: demoUnlocked\s*\? ZyraCompatibilityDemo\.bandsFor'),
      ),
    );
    expect(source, isNot(contains('class _ThreePartRailBreakdown')));
    expect(source, isNot(contains('class _Sample')));
    expect(source, contains("'Detailed compatibility isn’t available yet.'"));
    expect(service, contains('categoryBreakdownAvailable = false;'));
    expect(service, contains('if (!isTierAvailable(tier))'));
    expect(service, contains('return UnlockOutcome.unavailable;'));
    expect(service, contains('static const currentTier = UnlockTier.plus;'));
    expect(unlock, contains('const tier = ZyraUnlockService.currentTier;'));
    expect(unlock, contains('!(_route?.isCurrent ?? false)'));
    expect(unlock, contains('!ZyraUnlockService.isTierAvailable(tier)'));
    expect(unlock, isNot(contains('UnlockTier.standard')));
    expect(source, isNot(contains('_tierToSpend')));
    expect(source, isNot(contains('onUnlock: () => _unlock(UnlockTier.plus)')));
    expect(source, isNot(contains('aligned: 74')));
    expect(source, isNot(contains('discuss: 18')));
    expect(source, isNot(contains('opposed: 8')));
    expect(source, isNot(contains("label: 'Green'")));
    expect(source, isNot(contains("label: 'Amber'")));
    expect(source, isNot(contains("label: 'Red'")));
    expect(section, isNot(contains("Text('Unlocked'")));
    expect(section, isNot(contains('Icons.lock_open_outlined')));

    expect(source, isNot(contains('class _SampleMarker')));
    expect(source, isNot(contains('This breakdown is an example')));
  });

  test('Journey Reveal exposes only a real caller-owned overall score', () {
    final service = File(
      'lib/services/zyra_journey_service.dart',
    ).readAsStringSync();
    final screen = File(
      'lib/screens/journey/journey_flow_screen.dart',
    ).readAsStringSync();
    final intelligence = File(
      'lib/data/zyra_journey_intelligence.dart',
    ).readAsStringSync();

    expect(service, contains("'zyra_journey_compatibility_state'"));
    expect(service, contains("'zyra_reveal_journey_compatibility'"));
    expect(service, isNot(contains(".from('journey_compatibility')")));
    expect(service, isNot(contains("'score_candidates'")));
    expect(
      service,
      isNot(contains('seeker_a_categories, seeker_b_categories')),
    );
    expect(service, isNot(contains("'Deen': score")));
    expect(service, isNot(contains('myCatsColumn')));
    expect(screen, contains("'Detailed compatibility isn’t available yet.'"));
    expect(screen, isNot(contains('class _CompatibilitySectionRow')));
    expect(screen, isNot(contains('categoryScores')));
    expect(intelligence, isNot(contains('Your strongest alignment')));
    expect(intelligence, isNot(contains('than most pairs')));
    expect(intelligence, isNot(contains('strong marriages')));
  });

  test('Journey compatibility RPC mapping is caller-relative', () {
    final rpcRow = <String, dynamic>{
      'mine_revealed': true,
      'counterpart_revealed': false,
      'my_score': 72,
      // These keys are deliberately ignored even if a malformed mock adds
      // them. The real RPC row type does not expose them.
      'counterpart_score': 91,
      'seeker_a_categories': {'Deen': 72},
      'seeker_b_categories': {'Deen': 91},
    };
    expect(ZyraJourneyService.compatibilityResultFromRpcRow(rpcRow), (
      mine: true,
      theirs: false,
      overallScore: 72.0,
    ));
    expect(
      ZyraJourneyService.compatibilityResultFromRpcRow({
        'mine_revealed': false,
        'counterpart_revealed': true,
        'my_score': null,
      }),
      (mine: false, theirs: true, overallScore: null),
    );
  });

  test('OA-ZYRA-283 migration closes direct compatibility-table access', () {
    final migration = File(
      'supabase/migrations/'
      '20260910184252_oa283_journey_compatibility_rpc_boundary.sql',
    ).readAsStringSync();

    expect(
      migration,
      contains('public.zyra_journey_compatibility_state(\n  p_match_id uuid'),
    );
    expect(
      migration,
      contains('public.zyra_reveal_journey_compatibility(\n  p_match_id uuid'),
    );
    expect(migration, contains("set search_path = ''"));
    expect(migration, contains('v_caller uuid := (select auth.uid())'));
    expect(
      migration,
      contains('revoke all privileges on table public.journey_compatibility'),
    );
    expect(
      migration,
      contains('drop policy if exists journey_compatibility_read'),
    );
    expect(
      migration,
      contains('drop policy if exists journey_compatibility_insert'),
    );
    expect(
      migration,
      contains('drop policy if exists journey_compatibility_update'),
    );
    expect(migration, contains("v_match.status is distinct from 'active'"));
    expect(
      migration,
      contains("v_match.journey_stage is distinct from 'compatibility_reveal'"),
    );
    expect(migration, contains('compatibility_attempt_mismatch'));
    expect(migration, isNot(contains('p_other_id')));
    expect(migration, isNot(contains('p_score')));
    expect(migration, isNot(contains('p_revealed')));
  });

  testWidgets('member entry has no developer page options or rail', (
    tester,
  ) async {
    final previous = ZyraText.useTestFontStubs;
    ZyraText.useTestFontStubs = true;
    addTearDown(() => ZyraText.useTestFontStubs = previous);
    await tester.pumpWidget(const Queue44MemberFrame(child: WelcomeScreen()));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('welcome_google')), findsOneWidget);
    expect(find.byKey(const ValueKey('welcome_apple')), findsOneWidget);
    expectQueue44ControlsAbsent();
    expect(File('lib/dev/dev_scenario_panel_v2.dart').existsSync(), isFalse);
    expect(File('lib/dev/zyra_dev_page_options.dart').existsSync(), isFalse);
  });
}
