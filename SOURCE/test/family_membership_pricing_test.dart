import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/data/help_content.dart';
import 'package:zyra/dev/zyra_email_templates.dart';
import 'package:zyra/data/zyra_membership_catalog.dart';

void main() {
  test('Family formula checks every independent role combination', () {
    const steps = [0, 0, 5, 10, 15, 20, 25, 30, 35, 40, 40];
    var combinations = 0;
    var rejected = 0;
    for (var seekers = 0; seekers <= 10; seekers++) {
      for (var guardians = 0; guardians <= 10; guardians++) {
        final members = seekers + guardians;
        if (members > 10) {
          expect(
            () => ZyraMembershipCatalog.familyQuote(seekers, guardians),
            throwsRangeError,
          );
          rejected++;
          continue;
        }
        final quote = ZyraMembershipCatalog.familyQuote(seekers, guardians);
        final discount = steps[members];
        final gross = seekers * 1999 + guardians * 999;
        final monthly = (gross * (100 - discount) / 100).round();
        expect(quote.members, members);
        expect(quote.hasMembers, members > 0);
        expect(quote.discountPercent, discount);
        expect(quote.individualMonthlyPence, gross);
        expect(quote.formulaMonthlyPence, monthly);
        expect(quote.savingPence, gross - monthly);
        expect(quote.introFirstMonthPence, members * 499);
        combinations++;
      }
    }
    expect(combinations, 66);
    expect(rejected, 55);
    expect(ZyraMembershipCatalog.familyQuote(1, 1).introFirstMonthPence, 998);
    expect(ZyraMembershipCatalog.familyQuote(2, 1).introFirstMonthPence, 1497);
    expect(ZyraMembershipCatalog.familyQuote(6, 4).introFirstMonthPence, 4990);
    for (final (seekers, guardians, expectedPence) in [
      (0, 0, 0),
      (1, 0, 1999),
      (0, 1, 999),
      (1, 1, 2848),
      (1, 2, 3597),
      (2, 2, 5097),
      (2, 3, 5596),
      (1, 9, 6594),
      (1, 3, 4247),
      (6, 4, 9594),
      (5, 5, 8994),
      (5, 0, 7996),
      (0, 5, 3996),
    ]) {
      expect(
        ZyraMembershipCatalog.familyQuote(
          seekers,
          guardians,
        ).formulaMonthlyPence,
        expectedPence,
      );
    }
    expect(() => ZyraMembershipCatalog.familyQuote(5, 6), throwsRangeError);
    expect(() => ZyraMembershipCatalog.familyQuote(1, -1), throwsRangeError);
    expect(() => ZyraMembershipCatalog.familyQuote(11, 0), throwsRangeError);
    expect(() => ZyraMembershipCatalog.familyQuote(-1, 1), throwsRangeError);
    expect(() => ZyraMembershipCatalog.familyQuote(1, 11), throwsRangeError);
  });

  test('LOCK43 Help gives the approved plan prices', () {
    final answer = zyraHelpCategories
        .expand((category) => category.entries)
        .singleWhere((entry) => entry.question == 'What does ZYRA cost?')
        .answer;
    expect(answer, contains('Prices are in Membership.'));
    expect(answer, isNot(contains('£29.99')));
    expect(
      answer,
      contains('Seeker One is £19.99 a month after a 14-day free trial.'),
    );
    expect(
      answer,
      contains('Guardian One is £9.99 a month after a 14-day free trial.'),
    );
    expect(answer, isNot(contains('£99.99')));
    expect(answer, contains('Seeker Basic is a one-off £4.99'));
    expect(answer, isNot(contains('no free membership')));
  });

  test('Preview trial and renewal emails use the current Seeker One price', () {
    for (final id in ['subscribed', 'trialend', 'renew']) {
      final copy = zyraPreviewEmailTemplate(id)!.paragraphs.join(' ');
      expect(copy, contains('£19.99'));
      expect(copy, isNot(contains('£29.99')));
    }
  });
}
