import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/screens/browse/browse_screen.dart';
import 'package:zyra/state/app_state.dart';

void main() {
  test('ZYRA One browsing is unlimited and Seeker Basic stops at 25', () {
    for (final viewed in [24, 25, 26, 500]) {
      expect(
        zyraBrowseLimitReached(plan: ZyraPlan.one, viewed: viewed),
        isFalse,
      );
      expect(
        zyraBrowseLimitReached(plan: ZyraPlan.basic, viewed: viewed),
        viewed >= 25,
      );
    }
  });
}
