import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('TestFlight developer surfaces use capability, not build mode', () {
    const capabilityGatedScreens = <String>[
      'lib/screens/wali/wali_network_screen.dart',
      'lib/screens/wali/wali_dashboard_screen.dart',
      'lib/screens/wali/wali_seekers_screen.dart',
      'lib/screens/wali/wali_journey_detail_screen.dart',
      'lib/screens/connections/connections_screen.dart',
      'lib/screens/settings/settings_screen.dart',
    ];
    for (final path in capabilityGatedScreens) {
      final source = File(path).readAsStringSync();
      expect(source, isNot(contains('kReleaseMode')), reason: path);
    }
  });

  test(
    'legacy live-account Journey jump controls and client helpers are absent',
    () {
      final source = File(
        'lib/screens/journey/journey_flow_screen.dart',
      ).readAsStringSync();
      expect(source, isNot(contains('_isDevAccount')));
      expect(source, isNot(contains('_devJumpStage')));
      expect(source, isNot(contains('devSetStage(')));
      expect(source, isNot(contains("endsWith('@zyra.test')")));
    },
  );

  test('Guardian shell removes its developer listener after claim loss', () {
    final source = File(
      'lib/screens/wali/wali_home_shell.dart',
    ).readAsStringSync();
    final start = source.indexOf('void dispose()');
    var cursor = source.indexOf('{', start) + 1;
    var depth = 1;
    for (; cursor < source.length && depth > 0; cursor++) {
      if (source[cursor] == '{') depth++;
      if (source[cursor] == '}') depth--;
    }
    expect(start, greaterThanOrEqualTo(0));
    expect(depth, 0);
    final dispose = source.substring(start, cursor);
    expect(
      dispose,
      contains('ZyraDevScenario.instance.removeListener(_onScenarioChange)'),
    );
    expect(
      dispose,
      isNot(contains('ZyraDeveloperAccess.canUseDeveloperTools')),
    );
  });
}
