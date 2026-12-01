import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/data/zyra_journey_intelligence.dart';
import 'package:zyra/state/app_state.dart';

void main() {
  test(
    'Guardian shell preserves person-specific Dashboard selection intent',
    () {
      final source = File(
        'lib/screens/wali/wali_home_shell.dart',
      ).readAsStringSync();
      final start = source.indexOf('void _openSeeker(String seekerId)');
      final end = source.indexOf('\n  @override', start);
      expect(start, greaterThanOrEqualTo(0));
      expect(end, greaterThan(start));
      final action = source.substring(start, end);
      expect(action, contains('_requestedSeekerId = seekerId;'));
      expect(action, contains('_seekerSelectionRequest++;'));
      expect(
        action,
        contains('_goToPage(WaliPage.seekers, preserveSeekerRequest: true);'),
      );
      expect(source, contains('if (!preserveSeekerRequest &&'));
      expect(source, contains('onOpenSeeker: _openSeeker,'));
      expect(source, contains('requestedSeekerId: _requestedSeekerId,'));
      expect(source, contains('selectionRequest: _seekerSelectionRequest,'));
    },
  );

  test('OA-ZYRA-220 keeps compatibility on every decided Activity card', () {
    final source = File(
      'lib/screens/connections/connections_screen.dart',
    ).readAsStringSync();

    expect(source, isNot(contains('Cannot be used on passed profiles')));
    expect(
      source,
      isNot(contains('Passed cards expand too, but get no Unlock')),
    );

    final actionStart = source.indexOf(
      '// SHOWN ON EVERY CARD, INCLUDING PASSED',
    );
    final actionEnd = source.indexOf('// COLLAPSE', actionStart);
    expect(actionStart, greaterThanOrEqualTo(0));
    expect(actionEnd, greaterThan(actionStart));

    final compatibilityAction = source.substring(actionStart, actionEnd);
    expect(compatibilityAction, contains("? 'View Compatibility'"));
    expect(compatibilityAction, contains(": 'Compatibility Unlock'"));
    expect(
      compatibilityAction,
      isNot(contains('widget.kind != _ActivityKind.passed')),
    );

    expect(compatibilityAction, contains('_ConnectionsActionDeck('));
    expect(compatibilityAction, contains('..._moveActions()'));

    final moveRowStart = source.indexOf(
      'List<_ConnectionsActionItem> _moveActions()',
    );
    final moveRowEnd = source.indexOf('\n  @override', moveRowStart);
    final moveRow = source.substring(moveRowStart, moveRowEnd);
    expect(moveRow, contains('final moves = switch (widget.kind)'));
    expect(
      moveRow,
      contains('_ActivityKind.considered => const [_Move.save, _Move.pass]'),
    );
    expect(
      moveRow,
      contains('_ActivityKind.saved => const [_Move.consider, _Move.pass]'),
    );
    expect(
      moveRow,
      contains('_ActivityKind.passed => const [_Move.consider, _Move.save]'),
    );
  });

  test('Compatibility Unlock cannot regress to the legacy filled pill', () {
    final source = File(
      'lib/screens/subscription/profile_unlock_screen.dart',
    ).readAsStringSync();
    final sectionStart = source.indexOf('class _Section extends');
    final sectionEnd = source.indexOf('class _OverallLocked', sectionStart);

    expect(sectionStart, greaterThanOrEqualTo(0));
    expect(sectionEnd, greaterThan(sectionStart));

    final section = source.substring(sectionStart, sectionEnd);
    expect(section, contains('ZyraGoldActionPill('));
    expect(section, isNot(contains('FilledButton(')));
    expect(source, contains("buttonLabel: 'Unlock Compatibility'"));
    expect(source, isNot(contains("buttonLabel: 'Unlock Compatibility+'")));
    expect(
      source,
      contains("Text('aligned', style: ZyraText.subtext(size: 13))"),
    );
    expect(
      source,
      isNot(contains("Text('overall', style: ZyraText.subtext(size: 13))")),
    );
  });

  test('Journey score insight is score-only and makes no invented claims', () {
    expect(
      ZyraJourneyIntelligence.compatibility(plan: ZyraPlan.basic, score: 78),
      isNull,
    );

    final insight = ZyraJourneyIntelligence.compatibility(
      plan: ZyraPlan.one,
      score: 45,
    );
    expect(insight, isNotNull);
    expect(
      insight!.body,
      'Your score points to more differences to explore. It is a starting '
      'point, not a verdict.',
    );
    expect(insight.body, isNot(contains('strongest')));
    expect(insight.body, isNot(contains('weakest')));
    expect(insight.body, isNot(contains('than most pairs')));
    expect(insight.body, isNot(contains('strong marriages')));
  });

  test(
    'Connections shares one action deck and does not repeat Introductions',
    () {
      final source = File(
        'lib/screens/connections/connections_screen.dart',
      ).readAsStringSync();

      expect(
        RegExp(r'_ConnectionsActionDeck\(').allMatches(source),
        hasLength(4),
      );

      final introductionsStart = source.indexOf(
        'List<Widget> _introductionsChildren()',
      );
      final introductionsEnd = source.indexOf(
        'List<Widget> _activityChildren',
        introductionsStart,
      );
      final introductions = source.substring(
        introductionsStart,
        introductionsEnd,
      );
      expect(introductions, isNot(contains("'INTRODUCTIONS")));
      expect(introductions, isNot(contains('_ConnectionsSectionHeading(')));
    },
  );

  test('Browse swipe feedback keeps Full aura and shared decisions', () {
    final source = File(
      'lib/screens/browse/browse_screen.dart',
    ).readAsStringSync();
    final start = source.indexOf('class _SwipeFeedbackLayer');
    final end = source.indexOf('class _BorderFlash', start);
    expect(start, greaterThanOrEqualTo(0));
    expect(end, greaterThan(start));

    final feedback = source.substring(start, end);
    expect(feedback, contains('ZyraBrowseSwipeFeedbackStyle.fullAura'));
    expect(feedback, isNot(contains('Text(')));
    expect(feedback, isNot(contains('Icons.thumb')));
    expect(source, contains('ZyraBrowseSwipePolicy.previewDecision'));
    expect(source, contains('ZyraBrowseSwipePolicy.committedDecision'));
    expect(source, contains('ZyraBrowseSwipePolicy.flingTarget'));
    expect(source, contains('ZyraBrowseSwipePolicy.cueEdge'));
  });

  test('Seeker pages and nav items keep the Founder-approved order', () {
    final source = File('lib/screens/home/home_shell.dart').readAsStringSync();
    final pagesStart = source.indexOf('final pages = [');
    final pagesEnd = source.indexOf('return Scaffold(', pagesStart);
    final navStart = source.indexOf("label: 'Profiles'");
    expect(pagesStart, greaterThanOrEqualTo(0));
    expect(pagesEnd, greaterThan(pagesStart));
    expect(navStart, greaterThanOrEqualTo(0));
    final pages = source.substring(pagesStart, pagesEnd);
    final navItems = source.substring(navStart);

    void expectInOrder(String text, List<String> tokens) {
      var cursor = -1;
      for (final token in tokens) {
        final next = text.indexOf(token, cursor + 1);
        expect(next, greaterThan(cursor), reason: '$token is out of order');
        cursor = next;
      }
    }

    expectInOrder(pages, const [
      'BrowseScreen(',
      'ConnectionsScreen(',
      'SeekerDashboardScreen(',
      'SeekerWaliTab()',
      'ProfileScreen()',
    ]);
    expectInOrder(navItems, const [
      "label: 'Profiles'",
      "label: 'Connections'",
      "label: 'My ZYRA'",
      "label: 'Guardian'",
      "label: 'Profile'",
    ]);
    expect(navItems, isNot(contains("label: 'Notifications'")));
    expect(source, isNot(contains('NotificationsScreen(')));
  });

  test('Guardian nav makes Dashboard the notification centre', () {
    final source = File(
      'lib/screens/wali/wali_home_shell.dart',
    ).readAsStringSync();
    expect(source, contains("label: 'Dashboard'"));
    expect(source, isNot(contains("label: 'My ZYRA'")));
    expect(source, isNot(contains("label: 'Notifications'")));
    expect(source, isNot(contains('NotificationsScreen(')));
  });
}
