import '../data/zyra_membership_catalog.dart';
import '../models/zyra_membership_draft.dart';
import 'zyra_app_copy.dart';

/// Closed catalogue projections supplied before display. Payment history,
/// product identity and integer pence remain the source of every price; no
/// rendered price, name or member string is parsed back into app copy.
abstract final class ZyraMembershipCopy {
  static ZyraSourceCopy title(ZyraMembershipProduct product) =>
      ZyraSourceCopy(ZyraMembershipCatalog.title(product));

  static ZyraSourceCopy section(ZyraMembershipSection section) =>
      ZyraSourceCopy(switch (section) {
        ZyraMembershipSection.current => 'Current',
        ZyraMembershipSection.seeker => 'Seeker',
        ZyraMembershipSection.guardian => 'Guardian',
        ZyraMembershipSection.family => 'ZYRA Family',
        ZyraMembershipSection.unlocks => 'Compatibility Unlocks',
      });

  static ZyraSourceCopy amount(int pence) => ZyraSourceCopy.capture(
    '£{0}',
    arguments: {'0': ZyraPoundsArgument(pence)},
  );

  static ZyraSourceCopy price(
    ZyraMembershipProduct product,
    ZyraMembershipPaymentHistory history,
  ) {
    if (ZyraMembershipCatalog.isBasic(product)) {
      return switch (history) {
        ZyraMembershipPaymentHistory.unknown => const ZyraSourceCopy(
          'Joining fee not confirmed',
        ),
        ZyraMembershipPaymentHistory.paidBefore => const ZyraSourceCopy(
          'No joining fee',
        ),
        ZyraMembershipPaymentHistory.neverPaid => ZyraSourceCopy.capture(
          '£{0} once',
          arguments: {
            '0': const ZyraPoundsArgument(
              ZyraMembershipCatalog.basicJoiningPence,
            ),
          },
        ),
      };
    }
    final pence = product == ZyraMembershipProduct.seekerOne
        ? ZyraMembershipCatalog.seekerOneMonthlyPence
        : ZyraMembershipCatalog.guardianOneMonthlyPence;
    return ZyraSourceCopy.capture(
      '£{0} / month',
      arguments: {'0': ZyraPoundsArgument(pence)},
    );
  }

  static List<ZyraSourceCopy> benefits(
    ZyraMembershipProduct product,
    ZyraMembershipPaymentHistory history,
  ) => switch (product) {
    ZyraMembershipProduct.seekerOne => [
      const ZyraSourceCopy('Up to {0} active Journeys', arguments: {'0': 3}),
      const ZyraSourceCopy('One membership for your Seeker role'),
      const ZyraSourceCopy(
        'Basic has no joining fee after a membership payment',
      ),
    ],
    ZyraMembershipProduct.seekerBasic => [
      const ZyraSourceCopy('{0} active Journey', arguments: {'0': 1}),
      const ZyraSourceCopy('No monthly subscription'),
      ZyraSourceCopy(switch (history) {
        ZyraMembershipPaymentHistory.unknown =>
          'The joining fee needs confirmed membership payment history',
        ZyraMembershipPaymentHistory.neverPaid =>
          'A one-time joining fee for your first membership payment',
        ZyraMembershipPaymentHistory.paidBefore =>
          'Your previous membership payment covers the joining fee',
      }),
    ],
    ZyraMembershipProduct.guardianOne => const [
      ZyraSourceCopy('View and Chat in permitted Journeys'),
      ZyraSourceCopy('Journey access follows the linked Seeker’s permissions'),
      ZyraSourceCopy('Membership does not create a Guardian link'),
    ],
    ZyraMembershipProduct.guardianBasic => const [
      ZyraSourceCopy('View when the Seeker permits'),
      ZyraSourceCopy('Chat is not included'),
      ZyraSourceCopy('No monthly subscription'),
    ],
  };

  static ZyraSourceCopy saving(int percent) =>
      ZyraSourceCopy.capture('{0}% saving', arguments: {'0': percent});

  static ZyraSourceCopy places({required bool guardian, required int count}) =>
      ZyraSourceCopy.capture(
        switch ((guardian, count == 1)) {
          (false, true) => '{0} Seeker One place',
          (false, false) => '{0} Seeker One places',
          (true, true) => '{0} Guardian One place',
          (true, false) => '{0} Guardian One places',
        },
        arguments: {'0': count},
      );

  static const basicTerms = ZyraSourceCopy(
    'Seeker Basic and Guardian Basic have no monthly subscription. '
    'The £{0} one-time joining fee applies only if you have never paid '
    'for a ZYRA membership. After a previous confirmed membership payment, '
    'there is no joining fee when choosing Basic. Compatibility Unlock '
    'purchases and unpaid trials do not count as membership payments. '
    'Choosing Basic does not confirm payment or identity verification. '
    'A current or selected plan is not payment history. '
    'Basic does not include a trial.',
    arguments: {
      '0': ZyraPoundsArgument(ZyraMembershipCatalog.basicJoiningPence),
    },
  );
  static const guardianBasicTerms = ZyraSourceCopy(
    ZyraMembershipCatalog.guardianBasicTerms,
  );
  static const trialTerms = ZyraSourceCopy(
    'One {0}-day free trial per verified person may be available on Seeker '
    'One or Guardian One when the App Store product carries that offer. '
    'After the trial, the chosen plan continues as a paid monthly '
    'subscription unless cancelled. A trial starts only after identity '
    'verification and App Store payment authorisation succeed. ZYRA '
    'Family has no trial. The store confirms eligibility, renewal price '
    'and cancellation terms before subscription.',
    arguments: {'0': ZyraMembershipCatalog.trialDays},
  );
  static const availability = ZyraSourceCopy(
    ZyraMembershipCatalog.availability,
  );
  static const ownGuardianTerms = ZyraSourceCopy(
    'Using both experiences does not make you your own Guardian. '
    'Guardian permissions and romantic exclusions still apply.',
  );
  static const retainedAccessTerms = ZyraSourceCopy(
    'Blocking, reporting, privacy and account controls do not require '
    'a subscription. Membership changes do not erase Guardian links '
    'or Journey history.',
  );
}
