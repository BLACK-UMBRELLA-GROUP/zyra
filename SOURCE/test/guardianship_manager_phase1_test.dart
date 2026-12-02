import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('new comparison family is present and corrected hint is pinned', () {
    final designs = File(
      'lib/screens/wali/seeker_guardian_designs.dart',
    ).readAsStringSync();
    expect(designs, contains('class SeekerGuardianPage'));
    expect(designs, isNot(contains('guardianPulseCarousel')));
    final source = File(
      'lib/services/zyra_wali_link_service.dart',
    ).readAsStringSync();
    expect(source, contains('e.hint?.trim().isNotEmpty'));
    expect(
      source,
      contains('An active or paused Journey requires you to keep a Guardian.'),
    );
    expect(source, isNot(contains('or end or pause the Journey.')));
  });
}
