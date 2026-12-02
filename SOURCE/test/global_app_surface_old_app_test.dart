import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'legacy Journey action and current-position chip use shared halo tokens',
    () {
      final flow = File(
        'lib/screens/journey/journey_flow_screen.dart',
      ).readAsStringSync();
      final start = flow.indexOf('class _FrostPill ');
      final end = flow.indexOf('class _JourneyRoundAction ', start);
      expect(start, greaterThanOrEqualTo(0));
      expect(end, greaterThan(start));
      final pill = flow.substring(start, end);
      expect(pill, contains('color: ZyraColors.surfaceEmphasisFill'));
      expect(pill, contains('color: ZyraColors.surfaceEmphasisBorder'));
      expect(pill, contains('Opacity(opacity: 0.45'));
      expect(pill, contains('onTap: onTap'));
      final timeline = File(
        'lib/screens/matches/journey_timeline_screen.dart',
      ).readAsStringSync();
      expect(timeline, isNot(contains('0x99CEA2D1')));
      expect(timeline, contains('YOU ARE HERE'));
      expect(
        RegExp(
          r'color:\s*ZyraColors\s*\.surfaceEmphasisBorder',
        ).hasMatch(timeline),
        isTrue,
        reason:
            'Timeline current-position capsule must use the shared gold edge',
      );
    },
  );
}
