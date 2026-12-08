import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/data/chapter3_categories.dart';
import 'package:zyra/dev/zyra_existing_question_answer_move.dart';
import 'package:zyra/dev/zyra_planned_compatibility_editors.dart';
import 'package:zyra/dev/zyra_request_account_session.dart';
import 'package:zyra/models/journey_bio.dart';
import 'package:zyra/models/onboarding_question.dart';
import 'package:zyra/services/zyra_onboarding_answers_service.dart';
import 'package:zyra/theme/zyra_colors.dart';
import 'package:zyra/theme/zyra_interaction_style.dart';

ZyraOnboardingAnswersSnapshot _old() => ZyraOnboardingAnswersSnapshot(
  ch3Answers: {
    'ch3_q16': 'Important',
    'ch3_q28': 'Internationally',
    'ch3_q37': ['Mondays & Thursdays', 'Mondays'],
    'ch3_q38': 'Zakat is not currently due upon me',
    'ch3_q6': 'Same home',
    'ch3_q26': "I'm unsure",
    'ch3_q3': 'No',
    'ch3_q24': 'Within 1 year',
    'ch3_q39': 'Unrelated gender-specific saved value',
    'ch3_q999': {
      'opaque': ['keep'],
    },
    for (final id in retiredChapter3QuestionIds) id: ['saved', id],
  },
  ch4Preferences: {
    'ch3_q16': {'Important': TrafficLight.green},
    'ch3_q28': {
      'Anywhere': TrafficLight.green,
      'Internationally': TrafficLight.red,
    },
  },
  ch4HardRequirements: {
    'ch3_q28': {'Internationally'},
  },
  journeyBio: const JourneyBio(),
);

void main() {
  for (final gender in ['male', 'female']) {
    test(
      'local $gender restore, edit, checkpoint and retry retain meaning',
      () async {
        final input = _old();
        final repository = ZyraRequestCompatibilityRepository(
          canAct: () => true,
          readGender: () => gender,
          initialSnapshot: input,
        );
        addTearDown(repository.close);
        final restored = (await repository.load('draft-self'))!;
        expect(
          restored.localQuestionBankRevision,
          existingQuestionAnswerMoveRevision,
        );
        expect(restored.ch3Answers.containsKey('ch3_q16'), isFalse);
        expect(restored.ch3Answers.containsKey('ch3_q38'), isFalse);
        expect(restored.ch3Answers['ch3_q28'], 'Yes, anywhere in the world');
        expect(restored.ch3Answers['ch3_q37'], ['Mondays', 'Thursdays']);
        expect(restored.ch3Answers['ch3_q6'], 'Same home');
        expect(restored.ch4Preferences['ch3_q28'], {
          'Yes, anywhere in the world': TrafficLight.red,
        });
        expect(restored.ch4HardRequirements['ch3_q28'], {
          'Yes, anywhere in the world',
        });
        final draft = ZyraCompatibilityDraft.fromPreviewSnapshot(
          gender: gender,
          snapshot: restored,
        );
        final changed = chapter3Categories
            .expand((c) => c.questions)
            .firstWhere((q) => q.id == 'ch3_q16');
        draft.setAnswer(changed, changed.options.last);
        expect(await repository.save('draft-self', draft), isTrue);
        final checkpoint = (await repository.load('draft-self'))!;
        expect(checkpoint.ch3Answers['ch3_q16'], changed.options.last);
        expect(checkpoint.ch3Answers['ch3_q999'], {
          'opaque': ['keep'],
        });
        expect(checkpoint.ch3Answers['ch3_q24'], 'Within 1 year');
        expect(
          checkpoint.ch3Answers['ch3_q39'],
          'Unrelated gender-specific saved value',
        );
        expect(
          draft
              .visibleQuestions(
                chapter3Categories.firstWhere(
                  (category) =>
                      category.questions.any((q) => q.id == 'ch3_q24'),
                ),
              )
              .map((q) => q.id),
          isNot(contains('ch3_q24')),
        );
        for (final id in retiredChapter3QuestionIds) {
          expect(checkpoint.ch3Answers[id], input.ch3Answers[id]);
        }
        final restarted = ZyraRequestCompatibilityRepository(
          canAct: () => true,
          readGender: () => gender,
          initialSnapshot: checkpoint,
        );
        addTearDown(restarted.close);
        expect(
          (await restarted.load('draft-self'))!.ch3Answers,
          checkpoint.ch3Answers,
        );
        (checkpoint.ch3Answers['ch3_q999'] as Map)['opaque'] = ['mutated'];
        expect((await repository.load('draft-self'))!.ch3Answers['ch3_q999'], {
          'opaque': ['keep'],
        });
        expect(input.ch3Answers['ch3_q16'], 'Important');
        expect(input.localQuestionBankRevision, 0);
      },
    );
  }

  test(
    'ordinary restore retains old words and never acquires preview revision',
    () {
      final ordinary = ZyraCompatibilityDraft.fromSnapshot(
        gender: 'male',
        snapshot: _old(),
      );
      expect(ordinary.answers['ch3_q16'], 'Important');
      expect(ordinary.answers['ch3_q28'], 'Internationally');
      expect(ordinary.localQuestionBankRevision, 0);
      expect(ordinary.toSnapshot().localQuestionBankRevision, 0);
    },
  );

  test('new preview answers are current before their first save', () async {
    final repository = ZyraRequestCompatibilityRepository(canAct: () => true);
    addTearDown(repository.close);
    final initial = await repository.load('draft-self');
    final draft = ZyraCompatibilityDraft.fromPreviewSnapshot(
      gender: 'male',
      snapshot: initial,
    );
    draft.answers['ch3_q16'] = 'A top priority';
    expect(await repository.save('draft-self', draft), isTrue);
    expect(
      (await repository.load('draft-self'))!.ch3Answers['ch3_q16'],
      'A top priority',
    );
  });

  test('revocation during save commits neither answers nor revision', () async {
    var checks = 0;
    final repository = ZyraRequestCompatibilityRepository(
      canAct: () => ++checks == 1,
    );
    final old = ZyraCompatibilityDraft(
      gender: 'male',
      answers: Map.of(_old().ch3Answers),
      preferences: {},
      hardRequirements: {},
    );
    expect(await repository.save('draft-self', old), isFalse);
    expect(old.answers['ch3_q16'], 'Important');
    expect(old.localQuestionBankRevision, 0);
    expect(await repository.load('draft-self'), isNull);
    repository.close();
    final retry = ZyraRequestCompatibilityRepository(
      canAct: () => true,
      initialSnapshot: _old(),
    );
    addTearDown(retry.close);
    expect(
      (await retry.load('draft-self'))!.ch3Answers.containsKey('ch3_q16'),
      isFalse,
    );
  });

  test(
    'signup rollback restores a consistent revised local baseline',
    () async {
      final session = ZyraRequestAccountSession(
        canAct: () => true,
        palette: ZyraColors.currentDefaultPalette,
        hapticLevel: ZyraHapticLevel.subtle,
        goldEnabled: false,
      );
      addTearDown(session.dispose);
      final old = ZyraCompatibilityDraft(
        gender: 'male',
        answers: Map.of(_old().ch3Answers),
        preferences: {},
        hardRequirements: {},
      );
      expect(await session.compatibility.save('draft-self', old), isTrue);
      final baseline = (await session.compatibility.load('draft-self'))!;
      final signup = ZyraCompatibilityDraft.fromPreviewSnapshot(gender: 'male');
      signup.answers['ch3_q16'] = 'Steady work is enough for me';
      expect(
        session.applySignup(
          guardian: false,
          firstName: 'Adam',
          surname: 'Sample',
          age: 30,
          gender: 'male',
          city: 'London',
          nationality: null,
          ethnicities: [],
          photos: const ['data:image/jpeg;base64,YQ=='],
          preferences: signup,
        ),
        isTrue,
      );
      expect(
        (await session.compatibility.load('draft-self'))!.ch3Answers['ch3_q16'],
        'Steady work is enough for me',
      );
      expect(session.clearSignup(), isTrue);
      final rollback = (await session.compatibility.load('draft-self'))!;
      expect(rollback.ch3Answers, baseline.ch3Answers);
      expect(
        rollback.localQuestionBankRevision,
        existingQuestionAnswerMoveRevision,
      );
    },
  );
}
