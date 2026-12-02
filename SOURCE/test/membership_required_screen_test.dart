import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/data/zyra_release_gates.dart';

void main() {
  test('paid-only boundary remains held until receipt authority deploys', () {
    expect(ZyraReleaseGates.paidOnlyMembershipEnforced, isFalse);
  });
}
