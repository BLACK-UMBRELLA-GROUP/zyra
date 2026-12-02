import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/data/chapter3_categories.dart';
import 'package:zyra/data/onboarding_category_guidance.dart';

void main() {
  group('Founder-approved onboarding structure', () {
    test('provides one transition message for every question section', () {
      expect(onboardingCategoryGuidance, hasLength(chapter3Categories.length));
      expect(
        onboardingCategoryGuidance.map((guidance) => guidance.categoryId),
        orderedEquals(chapter3Categories.map((category) => category.id)),
      );
      for (final guidance in onboardingCategoryGuidance) {
        expect(guidance.description, isNotEmpty);
      }
    });
  });
}
