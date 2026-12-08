// DOC-ZYRA-0607 / DR-ZYRA-466, -471. Local preview data only.
// The caller owns the local transaction and persists the revision with its data.
import '../models/onboarding_question.dart';
import '../services/zyra_onboarding_answers_service.dart';

const existingQuestionAnswerMoveRevision = 1;

/// Pure local conversion; ordinary server snapshots must never call this.
ZyraOnboardingAnswersSnapshot moveExistingQuestionAnswers(
  ZyraOnboardingAnswersSnapshot snapshot, {
  required String gender,
}) {
  _requireGender(gender);
  if (snapshot.localQuestionBankRevision >=
      existingQuestionAnswerMoveRevision) {
    return snapshot;
  }
  final answers = <String, dynamic>{
    for (final entry in snapshot.ch3Answers.entries)
      entry.key: _copyValue(entry.value),
  };
  for (final key in answers.keys.toList()) {
    if (!_movesKey(key, gender: gender, preferences: false)) continue;
    final rule = _answerMoves[_questionId(key)];
    if (rule == null) {
      answers.remove(key);
      continue;
    }
    final value = answers[key];
    if (value is String) {
      final mapped = _targets(rule, value);
      if (mapped.isEmpty) {
        answers.remove(key);
      } else {
        answers[key] = mapped.length == 1 ? mapped.single : mapped.toList();
      }
    } else if (value is List) {
      final mapped = <dynamic>[];
      for (final item in value) {
        final targets = item is String ? _targets(rule, item) : [item];
        for (final target in targets) {
          if (!mapped.contains(target)) mapped.add(_copyValue(target));
        }
      }
      if (mapped.isEmpty) {
        answers.remove(key);
      } else {
        answers[key] = mapped;
      }
    }
  }

  final preferences = <String, Map<String, TrafficLight>>{
    for (final entry in snapshot.ch4Preferences.entries)
      entry.key: Map.of(entry.value),
  };
  final hard = <String, Set<String>>{
    for (final entry in snapshot.ch4HardRequirements.entries)
      entry.key: Set.of(entry.value),
  };
  final confirmed = snapshot.canonicalAmberOptions
      .where(
        (option) =>
            !_movesKey(option.questionId, gender: gender, preferences: true),
      )
      .toSet();
  final yellowConfirmation = <ZyraPreferenceOption, bool>{};
  for (final key in {...preferences.keys, ...hard.keys}) {
    if (!_movesKey(key, gender: gender, preferences: true)) continue;
    final rule = _answerMoves[_questionId(key)];
    if (rule == null) {
      preferences.remove(key);
      hard.remove(key);
      continue;
    }
    final mappedHard = <String>{
      for (final option in hard[key] ?? const <String>{})
        ..._targets(rule, option),
    };
    final mappedLights = <String, TrafficLight>{};
    final sourceYellowConfirmed = <String, bool>{};
    for (final entry
        in (preferences[key] ?? const <String, TrafficLight>{}).entries) {
      for (final target in _targets(rule, entry.key)) {
        final previous = mappedLights[target];
        if (previous == null || entry.value.index > previous.index) {
          mappedLights[target] = entry.value;
        }
        if (entry.value == TrafficLight.yellow) {
          final wasConfirmed = snapshot.canonicalAmberOptions.any(
            (option) =>
                _questionId(option.questionId) == _questionId(key) &&
                option.questionId != 'ch3_q26::female' &&
                option.optionValue == entry.key,
          );
          sourceYellowConfirmed[target] =
              (sourceYellowConfirmed[target] ?? true) && wasConfirmed;
        }
      }
    }
    for (final target in mappedHard) {
      if (mappedLights.containsKey(target)) {
        mappedLights[target] = TrafficLight.red;
      }
    }
    if (preferences.containsKey(key)) preferences[key] = mappedLights;
    if (hard.containsKey(key)) hard[key] = mappedHard;
    for (final entry in mappedLights.entries) {
      if (entry.value != TrafficLight.yellow) continue;
      final option = (questionId: _questionId(key), optionValue: entry.key);
      yellowConfirmation[option] =
          (yellowConfirmation[option] ?? true) &&
          (sourceYellowConfirmed[entry.key] ?? false);
    }
  }
  confirmed.addAll(
    yellowConfirmation.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key),
  );
  return ZyraOnboardingAnswersSnapshot(
    ch3Answers: answers,
    ch4Preferences: preferences,
    ch4HardRequirements: hard,
    canonicalAmberOptions: confirmed,
    journeyBio: snapshot.journeyBio,
    localQuestionBankRevision: existingQuestionAnswerMoveRevision,
  );
}

/// Moves local quick-check identities using the same approved answer relation.
/// The repository calls this only in the transaction whose revision is old.
Set<ZyraPreferenceOption> moveExistingQuestionPreferenceChecks(
  Set<ZyraPreferenceOption> options, {
  required String gender,
}) {
  _requireGender(gender);
  return {
    for (final option in options)
      if (!_movesKey(option.questionId, gender: gender, preferences: true))
        option
      else if (_answerMoves[_questionId(option.questionId)] case final rule?)
        for (final target in _targets(rule, option.optionValue))
          (questionId: _questionId(option.questionId), optionValue: target),
  };
}

void _requireGender(String gender) {
  if (gender != 'male' && gender != 'female') {
    throw ArgumentError.value(
      gender,
      'gender',
      'Expected a known local profile gender',
    );
  }
}

String _questionId(String key) => key.split('::').first;

bool _movesKey(
  String key, {
  required String gender,
  required bool preferences,
}) {
  final id = _questionId(key);
  // q6 already has the approved current wording: preserve every stored value.
  if (id == 'ch3_q6' || !_answerMoves.containsKey(id)) return false;
  if (id == 'ch3_q26') {
    return (key == id || key == '$id::male') &&
        gender == (preferences ? 'female' : 'male');
  }
  return key == id;
}

List<String> _targets(Map<String, List<String>> rule, String value) =>
    rule[value] ?? [value];

dynamic _copyValue(dynamic value) => switch (value) {
  Map value => {
    for (final entry in value.entries) entry.key: _copyValue(entry.value),
  },
  List value => [for (final item in value) _copyValue(item)],
  Set value => {for (final item in value) _copyValue(item)},
  _ => value,
};

// Generated from existing_question_fixes.json, retaining q6 as an explicit no-op.
const _answerMoves = <String, Map<String, List<String>>?>{
  "ch3_q16": null,
  "ch3_q30": null,
  "ch3_q43": null,
  "ch3_q48": null,
  "ch3_q73": null,
  "ch3_q84": null,
  "ch3_q90": null,
  "ch3_q47": {
    "I completely avoid them": ["I completely avoid them"],
    "I avoid them whenever possible": ["I avoid them whenever possible"],
    "I'm currently trying to move away from them": [
      "I'm currently trying to move away from them",
    ],
    "I'm still learning about this topic": [
      "I'm still learning about this topic",
    ],
  },
  "ch3_q1": {
    "Never Married": ["Never married"],
    "Separated": ["Separated"],
    "Divorced": ["Divorced"],
    "Annulled": ["Annulled"],
    "Widowed": ["Widowed"],
    "Currently Married": ["Currently married"],
  },
  "ch3_q26": {
    "I only wish to have one wife": ["I only wish to have one wife"],
    "I'm open to more than one wife in the future": [
      "I'm open to more than one wife in the future",
    ],
    "I already have more than one wife": ["I already have more than one wife"],
    "I'm unsure": ["I'm unsure"],
  },
  "ch3_q3": {
    "Yes": ["Yes"],
    "No": ["No"],
    "If Allah wills": ["I'm open, whatever Allah wills"],
    "Unsure": ["Unsure"],
  },
  "ch3_q28": {
    "Anywhere": ["Yes, anywhere in the world"],
    "Within my country": ["Yes, within my country"],
    "Internationally": ["Yes, anywhere in the world"],
    "Only for the right person": ["It depends"],
    "I'd prefer not to relocate": ["No, I need to stay where I am"],
  },
  "ch3_q52": {
    "I don't smoke or vape": ["No"],
    "I vape only": ["I vape"],
    "I smoke only": ["I smoke"],
    "I both smoke and vape": ["I smoke and vape"],
    "I'm trying to quit": ["I'm trying to quit"],
  },
  "ch3_q53": {
    "I never drink alcohol": ["Never"],
    "I previously drank but no longer do": ["Not any more"],
    "I'm trying to stop drinking": ["I'm trying to stop"],
    "I drink occasionally": ["Occasionally"],
  },
  "ch3_q54": {
    "I only eat Halal food": ["I only eat halal food"],
    "I always avoid pork and alcohol, but Halal is not always available": [
      "I avoid pork and alcohol, and eat other meat when halal isn't available",
    ],
    "I'm improving in this area": ["I'm improving in this area"],
    "I don't strictly follow Halal": ["I don't strictly follow halal"],
  },
  "ch3_q46": {
    "Hanafi": ["Hanafi"],
    "Maliki": ["Maliki"],
    "Shafi'i": ["Shafi'i"],
    "Hanbali": ["Hanbali"],
    "I benefit from all recognised Madhhabs": [
      "I benefit from all recognised madhhabs",
    ],
    "I'm still learning": ["I'm still learning"],
  },
  "ch3_q55": {
    "I completely avoid music": ["I completely avoid music"],
    "I mostly avoid music": ["I mostly avoid music"],
    "I listen occasionally": ["I listen occasionally"],
    "I'm still learning about this topic": [
      "I'm still learning about this topic",
    ],
  },
  "ch3_q35": {
    "None yet": ["None yet"],
    "Juz 'Amma (30th Juz)": ["Juz 'Amma (30th Juz)"],
    "1–5 Juz": ["2–5 Juz"],
    "6–10 Juz": ["6–10 Juz"],
    "11–20 Juz": ["11–20 Juz"],
    "More than 20 Juz": ["More than 20 Juz"],
    "Hafiz / Hafizah": ["Hafiz / Hafizah"],
  },
  "ch3_q37": {
    "None": ["None"],
    "Mondays": ["Mondays"],
    "Thursdays": ["Thursdays"],
    "Mondays & Thursdays": ["Mondays", "Thursdays"],
    "White Days (13th, 14th & 15th)": ["White Days (13th, 14th & 15th)"],
    "Day of Arafah": ["Day of Arafah"],
    "Ashura": ["Ashura"],
    "Six Days of Shawwal": ["Six Days of Shawwal"],
    "During Sha'ban": ["During Sha'ban"],
    "Other Sunnah Fasts": ["Other Sunnah Fasts"],
  },
  "ch3_q64": {
    "Mostly traditional roles": ["Mostly traditional roles"],
    "Shared equally": ["Shared equally"],
    "Based on each person's circumstances": [
      "Depends on our work and circumstances",
    ],
    "Flexible depending on our situation": [
      "Depends on our work and circumstances",
    ],
    "We'll decide together as our marriage develops": ["We'll decide together"],
  },
  "ch3_q70": {
    "Joint discussion before every major decision": [
      "Joint decision every time",
    ],
    "Husband leads after discussion": ["Husband leads after discussion"],
    "Depends on the situation": ["Depends on the decision"],
    "Every decision should be mutual": ["Joint decision every time"],
  },
  "ch3_q75": {
    "I prefer to resolve things immediately": [
      "I like to sort it out straight away",
    ],
    "I like some time to think before talking": ["I need time to think first"],
    "I stay calm and discuss it later": ["I need time to think first"],
    "It depends on the situation": ["It depends on the situation"],
  },
  "ch3_q63": {
    "Family always comes first": ["Family always comes first"],
    "I try to balance family and career equally": ["Family and career equally"],
    "Career is my current priority": ["Career is my priority for now"],
    "It depends on my stage of life": ["It depends on my stage of life"],
  },
  "ch3_q61": {
    "Introvert": ["Introvert"],
    "Ambivert": ["A mix of both"],
    "Extrovert": ["Extrovert"],
  },
  "ch3_q6": {
    "With my parents or in-laws": ["Same home"],
    "Same neighbourhood as family": ["Same neighbourhood"],
    "Same city as family": ["Same city"],
    "Same country": ["Same country"],
    "No preference": ["No preference"],
  },
  "ch3_q38": {
    "Always": ["Always"],
    "Usually": ["Usually"],
    "Sometimes": ["Sometimes"],
    "I'm still learning about Zakat": ["I'm still learning about Zakat"],
    "Zakat is not currently due upon me": [],
  },
};
