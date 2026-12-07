import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/data/chapter3_categories.dart';
import 'package:zyra/models/journey_bio.dart';
import 'package:zyra/models/onboarding_question.dart';
import 'package:zyra/dev/zyra_planned_compatibility_editors.dart';
import 'package:zyra/services/zyra_onboarding_answers_service.dart';
import 'package:zyra/theme/zyra_text.dart';

Map<String, dynamic> _retiredAnswers() => {
  for (final id in retiredChapter3QuestionIds)
    id: id == 'ch3_q62'
        ? <String>['First saved value', 'Second saved value']
        : 'Saved $id',
};

void main() {
  setUp(() => ZyraText.useTestFontStubs = true);
  tearDown(() => ZyraText.useTestFontStubs = false);

  test('profile answer groups cover each compatibility category once', () {
    final grouped = <String>[
      ...CompatibilityEditorKind.aboutYou.categoryIds,
      ...CompatibilityEditorKind.lifestyle.categoryIds,
      ...CompatibilityEditorKind.marriagePreferences.categoryIds,
    ];

    expect(grouped.toSet(), hasLength(chapter3Categories.length));
    expect(grouped, hasLength(chapter3Categories.length));
    expect(grouped.toSet(), {
      for (final category in chapter3Categories) category.id,
    });
  });

  for (final gender in ['male', 'female']) {
    test('retired answers survive $gender draft edits without counting', () {
      final retired = _retiredAnswers();
      expect(retired, hasLength(32));
      final draft = ZyraCompatibilityDraft.fromSnapshot(
        gender: gender,
        snapshot: ZyraOnboardingAnswersSnapshot(
          ch3Answers: {...retired, 'ch3_q999': 'Unrelated unknown answer'},
          ch4Preferences: const {},
          ch4HardRequirements: const {},
          journeyBio: const JourneyBio(),
        ),
      );
      final empty = ZyraCompatibilityDraft.fromSnapshot(gender: gender);
      expect(draft.answeredIn(chapter3Categories), 0);
      expect(
        draft.questionsIn(chapter3Categories),
        empty.questionsIn(chapter3Categories),
      );
      expect(
        chapter3Categories.expand(draft.visibleQuestions).map((q) => q.id),
        isNot(anyElement(isIn(retiredChapter3QuestionIds))),
      );
      expect(
        draft.preferenceQuestionBank.map((q) => q.id),
        isNot(anyElement(isIn(retiredChapter3QuestionIds))),
      );
      expect(draft.answers.containsKey('ch3_q999'), isFalse);

      final edited = draft.copy();
      final question = chapter3Categories.expand(edited.visibleQuestions).first;
      edited.setAnswer(question, question.options.first);
      edited.pruneHiddenAnswers();
      final saved = edited.toSnapshot();
      expect(edited.answeredIn(chapter3Categories), 1);
      expect(saved.ch3Answers[question.id], question.options.first);
      for (final entry in retired.entries) {
        expect(saved.ch3Answers[entry.key], entry.value, reason: entry.key);
      }
      expect(saved.ch3Answers.containsKey('ch3_q999'), isFalse);
      expect(
        identical(edited.answers['ch3_q62'], draft.answers['ch3_q62']),
        isFalse,
      );
      (retired['ch3_q62'] as List<String>).add('Later source mutation');
      expect(saved.ch3Answers['ch3_q62'], [
        'First saved value',
        'Second saved value',
      ]);
    });
  }

  testWidgets('about-you answer edits are retained in the complete draft', (
    tester,
  ) async {
    final retired = _retiredAnswers();
    final initial = ZyraCompatibilityDraft.fromSnapshot(
      gender: 'male',
      snapshot: ZyraOnboardingAnswersSnapshot(
        ch3Answers: {...retired, 'ch3_q999': 'Unrelated unknown answer'},
        ch4Preferences: const {},
        ch4HardRequirements: const {},
        journeyBio: const JourneyBio(),
      ),
    );
    ZyraCompatibilityDraft? persisted;
    await tester.pumpWidget(
      MaterialApp(
        home: CompatibilityEditorScreen(
          kind: CompatibilityEditorKind.aboutYou,
          initialDraft: initial,
          onPersist: (draft) async {
            persisted = draft.copy();
            return true;
          },
        ),
      ),
    );

    final category = chapter3Categories.firstWhere(
      (item) => item.id == 'deen_practice',
    );
    final question = category.questions.firstWhere(
      (item) => item.visibleFor('male'),
    );
    await tester.tap(find.byKey(ValueKey('edit-category-${category.id}')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(ValueKey('edit-answer-${question.responseKey}')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(question.options.first));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('question-save')));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('compatibility-save')));
    await tester.pumpAndSettle();

    expect(persisted, isNotNull);
    expect(persisted!.answers[question.responseKey], question.options.first);
    for (final entry in retired.entries) {
      expect(persisted!.answers[entry.key], entry.value, reason: entry.key);
    }
    expect(persisted!.answers.containsKey('ch3_q999'), isFalse);
  });

  testWidgets('traffic-light editor saves every option and hard exclusions', (
    tester,
  ) async {
    final draft = ZyraCompatibilityDraft.fromSnapshot(gender: 'male');
    final category = chapter3Categories.firstWhere(
      (item) => draft.preferenceQuestions(item).isNotEmpty,
    );
    final question = draft.preferenceQuestions(category).first;
    draft.preferences[question.responseKey] = {
      for (final option in question.options) option: TrafficLight.red,
    };
    ZyraCompatibilityDraft? persisted;

    await tester.pumpWidget(
      MaterialApp(
        home: CompatibilityEditorScreen(
          kind: CompatibilityEditorKind.hardRequirements,
          initialDraft: draft,
          onPersist: (value) async {
            persisted = value.copy();
            return true;
          },
        ),
      ),
    );

    final option = question.options.first;
    final hardOption = find.byKey(
      ValueKey('hard-option-${question.responseKey}-$option'),
    );
    await tester.ensureVisible(hardOption);
    await tester.tap(hardOption);
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('compatibility-save')));
    await tester.pumpAndSettle();

    expect(persisted!.hardRequirements[question.responseKey], contains(option));
    expect(
      persisted!.preferences[question.responseKey]![option],
      TrafficLight.red,
    );
  });
}
