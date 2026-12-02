import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/services/zyra_wali_journey_service.dart';

void main() {
  test('summary parser keeps three-state dates and rejects malformed rows', () {
    final parsed = GuardianAttemptSummary.fromRow({
      'attempt_id': 'a-1',
      'started_at': null,
      'ended_at': null,
      'ended': true,
    });
    expect(parsed, isNotNull);
    expect(parsed!.startedAt, isNull);
    expect(parsed.endedAt, isNull);
    expect(parsed.ended, isTrue);

    expect(
      GuardianAttemptSummary.fromRow({
        'attempt_id': 'a-2',
        'started_at': 'not-a-date',
        'ended_at': null,
        'ended': false,
      }),
      isNull,
    );
    expect(
      GuardianAttemptSummary.fromRow({
        'attempt_id': 'a-3',
        'started_at': null,
        'ended_at': null,
        'ended': 'false',
      }),
      isNull,
    );
  });
}
