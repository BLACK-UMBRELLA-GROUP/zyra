import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/services/zyra_unlock_service.dart';

void main() {
  test('unified full reveal uses the held Plus entitlement', () {
    expect(ZyraUnlockService.currentTier, UnlockTier.plus);
    expect(ZyraUnlockService.currentTier.dbValue, 'paid_plus_single');
    expect(ZyraUnlockService.isTierAvailable(UnlockTier.standard), isTrue);
    expect(
      ZyraUnlockService.isTierAvailable(ZyraUnlockService.currentTier),
      isFalse,
    );
  });
}
