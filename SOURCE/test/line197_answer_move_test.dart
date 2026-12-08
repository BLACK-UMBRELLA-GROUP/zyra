import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_existing_question_answer_move.dart';
import 'package:zyra/models/journey_bio.dart';
import 'package:zyra/models/onboarding_question.dart';
import 'package:zyra/services/zyra_onboarding_answers_service.dart';

ZyraOnboardingAnswersSnapshot _snapshot({
  Map<String, dynamic> answers = const {},
  Map<String, Map<String, TrafficLight>> preferences = const {},
  Map<String, Set<String>> hard = const {},
  Set<ZyraPreferenceOption> confirmed = const {},
  int revision = 0,
}) => ZyraOnboardingAnswersSnapshot(
  ch3Answers: answers,
  ch4Preferences: preferences,
  ch4HardRequirements: hard,
  canonicalAmberOptions: confirmed,
  journeyBio: const JourneyBio(aboutMe: 'Kept original biography'),
  localQuestionBankRevision: revision,
);

void main() {
  final fixture =
      jsonDecode(
            File(
              '../PRODUCT/APPROVED/QUESTION_BANK/DATA/existing_question_fixes.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
  final rows = (fixture['fixes'] as List).cast<Map<String, dynamic>>();
  test(
    'frozen fixture has all 26 approved moves and seven clear questions',
    () {
      expect(rows, hasLength(26));
      expect(
        rows.where((row) => row['saved_answer_move'] == 'clear'),
        hasLength(7),
      );
    },
  );
  for (final row in rows) {
    final id = row['question_id'] as String;
    final old = (row['old_options'] as List).cast<String>();
    final current = (row['new_options'] as List).cast<String>();
    final move = row['saved_answer_move'];
    for (var index = 0; index < old.length; index++) {
      final oldWord = old[index];
      final target = move == 'clear' ? null : (move as List)[index];
      final expected = id == 'ch3_q6'
          ? [oldWord]
          : target == null
          ? <String>[]
          : target is List
          ? [for (final i in target) current[i as int]]
          : [current[target as int]];
      for (final gender in ['male', 'female']) {
        test(
          '$id old option $index $gender scalar/list/settings/check identities',
          () {
            final ownUnmoved =
                id == 'ch3_q6' || (id == 'ch3_q26' && gender == 'female');
            final partnerUnmoved =
                id == 'ch3_q6' || (id == 'ch3_q26' && gender == 'male');
            final ownExpected = ownUnmoved ? [oldWord] : expected;
            final partnerExpected = partnerUnmoved ? [oldWord] : expected;
            final source = _snapshot(
              answers: {id: oldWord},
              preferences: {
                id: {oldWord: TrafficLight.yellow},
              },
              hard: {
                id: {oldWord},
              },
              confirmed: {(questionId: id, optionValue: oldWord)},
            );
            final converted = moveExistingQuestionAnswers(
              source,
              gender: gender,
            );
            expect(
              converted.ch3Answers.containsKey(id),
              ownExpected.isNotEmpty,
            );
            if (ownExpected.isNotEmpty) {
              expect(
                converted.ch3Answers[id],
                ownExpected.length == 1 ? ownExpected.single : ownExpected,
              );
            }
            expect(converted.ch4Preferences[id] ?? const {}, {
              for (final word in partnerExpected)
                word: partnerUnmoved ? TrafficLight.yellow : TrafficLight.red,
            });
            expect(
              converted.ch4HardRequirements[id] ?? const {},
              partnerExpected.toSet(),
            );
            expect(
              converted.localQuestionBankRevision,
              existingQuestionAnswerMoveRevision,
            );
            expect(source.ch3Answers, {id: oldWord});
            expect(source.ch4Preferences, {
              id: {oldWord: TrafficLight.yellow},
            });
            expect(source.ch4HardRequirements, {
              id: {oldWord},
            });
            final listConverted = moveExistingQuestionAnswers(
              _snapshot(
                answers: {
                  id: [oldWord, oldWord],
                },
              ),
              gender: gender,
            );
            expect(
              listConverted.ch3Answers.containsKey(id),
              ownExpected.isNotEmpty,
            );
            if (ownExpected.isNotEmpty) {
              expect(
                listConverted.ch3Answers[id],
                ownUnmoved ? [oldWord, oldWord] : ownExpected,
              );
            }
            expect(
              moveExistingQuestionAnswers(converted, gender: gender),
              same(converted),
            );
            expect(
              moveExistingQuestionPreferenceChecks({
                (questionId: id, optionValue: oldWord),
              }, gender: gender),
              {
                for (final word in partnerExpected)
                  (questionId: id, optionValue: word),
              },
            );
          },
        );
      }
    }
    if (move is! List || id == 'ch3_q6') continue;
    final sources = <int, List<int>>{};
    for (var i = 0; i < move.length; i++) {
      final targets = move[i] is List ? move[i] as List : [move[i]];
      for (final target in targets) {
        if (target != null) (sources[target as int] ??= []).add(i);
      }
    }
    for (final entry in sources.entries.where(
      (entry) => entry.value.length > 1,
    )) {
      for (final first in TrafficLight.values) {
        for (final second in TrafficLight.values) {
          for (final hardIndex in [-1, 0, 1]) {
            for (final reverse in [false, true]) {
              test(
                '$id collision ${entry.key} $first $second hard$hardIndex reverse$reverse',
                () {
                  final a = old[entry.value[0]], b = old[entry.value[1]];
                  final values = reverse
                      ? {b: second, a: first}
                      : {a: first, b: second};
                  final converted = moveExistingQuestionAnswers(
                    _snapshot(
                      preferences: {id: values},
                      hard: {
                        id: {if (hardIndex == 0) a, if (hardIndex == 1) b},
                      },
                      confirmed: {
                        (questionId: id, optionValue: a),
                        (questionId: id, optionValue: b),
                      },
                    ),
                    gender: 'female',
                  );
                  final winner = hardIndex >= 0
                      ? TrafficLight.red
                      : first.index >= second.index
                      ? first
                      : second;
                  final word = current[entry.key];
                  expect(converted.ch4Preferences[id]![word], winner);
                  expect(
                    converted.ch4HardRequirements[id]!.contains(word),
                    hardIndex >= 0,
                  );
                  expect(
                    converted.canonicalAmberOptions.contains((
                      questionId: id,
                      optionValue: word,
                    )),
                    winner == TrafficLight.yellow,
                  );
                },
              );
            }
          }
        }
      }
    }
  }
  test('q37 scalar split and overlapping list dedupe', () {
    expect(
      moveExistingQuestionAnswers(
        _snapshot(answers: {'ch3_q37': 'Mondays & Thursdays'}),
        gender: 'male',
      ).ch3Answers['ch3_q37'],
      ['Mondays', 'Thursdays'],
    );
    final result = moveExistingQuestionAnswers(
      _snapshot(
        answers: {
          'ch3_q37': ['Mondays', 'Mondays & Thursdays', 'Thursdays'],
        },
        preferences: {
          'ch3_q37': {
            'Mondays & Thursdays': TrafficLight.yellow,
            'Mondays': TrafficLight.red,
          },
        },
        hard: {
          'ch3_q37': {'Thursdays'},
        },
        confirmed: {
          (questionId: 'ch3_q37', optionValue: 'Mondays & Thursdays'),
        },
      ),
      gender: 'male',
    );
    expect(result.ch3Answers['ch3_q37'], ['Mondays', 'Thursdays']);
    expect(result.ch4Preferences['ch3_q37'], {
      'Mondays': TrafficLight.red,
      'Thursdays': TrafficLight.red,
    });
    expect(result.ch4HardRequirements['ch3_q37'], {'Thursdays'});
    expect(result.canonicalAmberOptions, isEmpty);
  });
  test(
    'yellow merge is confirmed only when all winning yellow sources were confirmed',
    () {
      for (final confirmed in [
        <String>{},
        {'Anywhere'},
        {'Internationally'},
        {'Anywhere', 'Internationally'},
      ]) {
        final result = moveExistingQuestionAnswers(
          _snapshot(
            preferences: {
              'ch3_q28': {
                'Anywhere': TrafficLight.yellow,
                'Internationally': TrafficLight.yellow,
              },
            },
            confirmed: {
              for (final word in confirmed)
                (questionId: 'ch3_q28', optionValue: word),
            },
          ),
          gender: 'female',
        );
        expect(
          result.canonicalAmberOptions.contains((
            questionId: 'ch3_q28',
            optionValue: 'Yes, anywhere in the world',
          )),
          confirmed.length == 2,
        );
      }
      final result = moveExistingQuestionAnswers(
        _snapshot(
          preferences: {
            'ch3_q28': {
              'Anywhere': TrafficLight.green,
              'Internationally': TrafficLight.yellow,
            },
          },
          confirmed: {(questionId: 'ch3_q28', optionValue: 'Internationally')},
        ),
        gender: 'female',
      );
      expect(result.canonicalAmberOptions, {
        (questionId: 'ch3_q28', optionValue: 'Yes, anywhere in the world'),
      });
    },
  );
  test(
    'q26 preserves female variant and recognizes canonical markers with male response key',
    () {
      for (final gender in ['male', 'female']) {
        final source = _snapshot(
          answers: {
            'ch3_q26': "I'm unsure",
            'ch3_q26::male': "I'm unsure",
            'ch3_q26::female': "I'm unsure",
          },
          preferences: {
            'ch3_q26::male': {"I'm unsure": TrafficLight.yellow},
            'ch3_q26::female': {"I'm unsure": TrafficLight.green},
          },
          confirmed: {(questionId: 'ch3_q26', optionValue: "I'm unsure")},
        );
        final result = moveExistingQuestionAnswers(source, gender: gender);
        expect(result.ch3Answers, source.ch3Answers);
        expect(
          result.ch4Preferences['ch3_q26::female'],
          source.ch4Preferences['ch3_q26::female'],
        );
        expect(result.canonicalAmberOptions, source.canonicalAmberOptions);
      }
    },
  );
  test(
    'new options remain unset, unrelated/retired values deep copy without mutation',
    () {
      final original = _snapshot(
        answers: {
          'ch3_q10': {
            'nested': ['retired'],
          },
          'unrelated': ['keep'],
          'ch3_q6': ['Same home'],
        },
        preferences: {
          'unrelated': {'keep': TrafficLight.yellow},
          'ch3_q47': {'I completely avoid them': TrafficLight.green},
        },
        hard: {
          'unrelated': {'keep'},
        },
        confirmed: {(questionId: 'unrelated', optionValue: 'keep')},
      );
      final result = moveExistingQuestionAnswers(original, gender: 'male');
      expect(result.ch3Answers, original.ch3Answers);
      expect(result.ch4Preferences, original.ch4Preferences);
      expect(result.ch4HardRequirements, original.ch4HardRequirements);
      expect(result.canonicalAmberOptions, original.canonicalAmberOptions);
      expect(result.journeyBio, same(original.journeyBio));
      expect(
        result.ch4Preferences['ch3_q47'],
        isNot(contains('I use them when I need to')),
      );
      (result.ch3Answers['ch3_q10']['nested'] as List).add('local');
      (result.ch3Answers['unrelated'] as List).add('local');
      result.ch4Preferences['unrelated']!['keep'] = TrafficLight.red;
      result.ch4HardRequirements['unrelated']!.clear();
      expect(original.ch3Answers['ch3_q10'], {
        'nested': ['retired'],
      });
      expect(original.ch3Answers['unrelated'], ['keep']);
      expect(original.ch4Preferences['unrelated'], {
        'keep': TrafficLight.yellow,
      });
      expect(original.ch4HardRequirements['unrelated'], {'keep'});
    },
  );
  test('current or later revision preserves current answers exactly', () {
    for (final revision in [1, 2]) {
      final current = _snapshot(
        answers: {'ch3_q16': 'A top priority'},
        revision: revision,
      );
      expect(
        moveExistingQuestionAnswers(current, gender: 'male'),
        same(current),
      );
    }
  });
  test('unknown gender cannot convert or mark data', () {
    final original = _snapshot(answers: {'ch3_q1': 'Never Married'});
    for (final gender in ['', 'unknown', 'Male']) {
      expect(
        () => moveExistingQuestionAnswers(original, gender: gender),
        throwsArgumentError,
      );
      expect(
        () => moveExistingQuestionPreferenceChecks({}, gender: gender),
        throwsArgumentError,
      );
    }
    expect(original.localQuestionBankRevision, 0);
  });
}
