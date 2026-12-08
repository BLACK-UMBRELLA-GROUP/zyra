import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:zyra/data/chapter3_categories.dart';
import 'package:zyra/data/onboarding_bank_contract.dart';
import 'package:zyra/models/onboarding_question.dart';

void main() {
  final data =
      jsonDecode(
            File(
              '../PRODUCT/APPROVED/QUESTION_BANK/DATA/existing_question_fixes.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
  final fixes = (data['fixes'] as List).cast<Map<String, dynamic>>();
  final questions = chapter3Categories
      .expand((category) => category.questions)
      .toList();

  test('all 26 approved fixes equal the current offered bank', () {
    expect(fixes, hasLength(26));
    expect(fixes.map((fix) => fix['question_id']).toSet(), hasLength(26));
    for (final fix in fixes) {
      final id = fix['question_id'] as String;
      final question = questions.singleWhere(
        (question) =>
            question.id == id &&
            question.genderVisibility != GenderVisibility.womenOnly,
      );
      expect(question.prompt, fix['new_prompt'], reason: id);
      expect(question.options, fix['new_options'], reason: id);
      expect(retiredChapter3QuestionIds, isNot(contains(id)), reason: id);
    }
  });

  test('q26 sisters keep their own vocabulary and response identity', () {
    final sisters = questions.singleWhere(
      (question) =>
          question.id == 'ch3_q26' &&
          question.genderVisibility == GenderVisibility.womenOnly,
    );
    expect(
      sisters.prompt,
      'Which statement best reflects your view on polygamy?',
    );
    expect(sisters.options, [
      'I would only marry as the only wife',
      'I would consider being a first wife in a future polygamous marriage',
      'I would consider being an additional wife',
      "I'm unsure",
    ]);
    expect(sisters.responseKey, 'ch3_q26::female');
    expect(sisters.visibleFor('female'), isTrue);
    expect(sisters.visibleFor('male'), isFalse);
    final brothers = questions.singleWhere(
      (question) =>
          question.id == 'ch3_q26' &&
          question.genderVisibility == GenderVisibility.menOnly,
    );
    expect(brothers.responseKey, 'ch3_q26::male');
    expect(brothers.visibleFor('male'), isTrue);
    expect(brothers.visibleFor('female'), isFalse);
  });

  test('q6 current vocabulary stays and q37 remains pick all', () {
    final q6 = questions.singleWhere((question) => question.id == 'ch3_q6');
    expect(q6.options, [
      'Same home',
      'Same neighbourhood',
      'Same city',
      'Same country',
      'No preference',
    ]);
    final q37 = questions.singleWhere((question) => question.id == 'ch3_q37');
    expect(q37.selectionType, QuestionSelectionType.multi);
    expect(q37.options, isNot(contains('Mondays & Thursdays')));
    expect(q37.options, containsAll(['Mondays', 'Thursdays']));
    final q38 = questions.singleWhere((question) => question.id == 'ch3_q38');
    expect(q38.options, isNot(contains('Zakat is not currently due upon me')));
  });

  test('wording-only changes retain the existing SQL bank contract', () {
    final sql = File(
      'supabase/tests/zyra_onboarding_bank_suite.sql',
    ).readAsStringSync();
    const startMarker = '-- BEGIN DART-GENERATED BANK';
    const endMarker = '-- END DART-GENERATED BANK';
    final start = sql.indexOf(startMarker);
    final end = sql.indexOf(endMarker);
    expect(start, greaterThanOrEqualTo(0));
    expect(end, greaterThan(start));
    final actual = sql
        .substring(start + startMarker.length, end)
        .replaceFirst(RegExp(r'^\r?\n'), '')
        .trimRight();
    expect(actual, onboardingBankExpectedSqlValues());
    final timing = questions.singleWhere(
      (question) => question.id == 'ch3_q24',
    );
    expect(timing.showIf?.questionId, 'ch3_q3');
    expect(timing.showIf?.notAnyOf, ['No']);
  });
}
