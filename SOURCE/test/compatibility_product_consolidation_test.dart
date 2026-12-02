import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/data/zyra_membership_catalog.dart';
import 'package:zyra/services/zyra_unlock_service.dart';

void main() {
  test(
    'one current product uses full-detail authority, not earlier overall',
    () {
      expect(ZyraUnlockService.currentTier, UnlockTier.plus);
      expect(ZyraUnlockService.currentTier.dbValue, 'paid_plus_single');
      expect(UnlockTier.standard.dbValue, 'paid_single');
      expect(
        UnlockTier.values,
        hasLength(2),
        reason: 'Preserve ledger history.',
      );
    },
  );

  test(
    'merging the product does not activate the full-detail spending fuse',
    () {
      expect(ZyraUnlockService.categoryBreakdownAvailable, isFalse);
      expect(
        ZyraUnlockService.isTierAvailable(ZyraUnlockService.currentTier),
        isFalse,
      );
    },
  );

  test('single, three and five-packs share one approved current catalogue', () {
    expect(ZyraMembershipCatalog.compatibilitySinglePence, 299);
    expect(ZyraMembershipCatalog.compatibilityThreePence, 699);
    expect(ZyraMembershipCatalog.compatibilityFivePence, 999);
    expect(
      ZyraMembershipCatalog.compatibilityPrices,
      'Compatibility Unlocks: £2.99 for one, £6.99 for three or £9.99 for five.',
    );
    expect(
      ZyraMembershipCatalog.compatibilityTerms,
      contains('optional purchase'),
    );
    expect(ZyraMembershipCatalog.checkoutAvailable, isFalse);
  });



}
