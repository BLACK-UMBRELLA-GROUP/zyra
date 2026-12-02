import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('OA-ZYRA-204 keeps the honest busy-card copy in Activity', () {
    final source = File(
      'lib/screens/connections/connections_screen.dart',
    ).readAsStringSync();

    expect(source, contains("? 'In another Journey right now'"));
    expect(source, contains('is in a Journey with someone else'));
  });
}
