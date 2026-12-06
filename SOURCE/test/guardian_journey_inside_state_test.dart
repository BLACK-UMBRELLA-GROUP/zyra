import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_one_journey_inside_state.dart';

class _GuardianOwner {
  bool active = true, ownMain = true, peerMain = true, simulation = true;
  ZyraJourneyInsideRole role = ZyraJourneyInsideRole.mainGuardian;
  DateTime now = DateTime.utc(2026, 12, 4, 20);

  ZyraJourneyInsideState create({
    int stage = 7,
    ZyraJourneyInsideReviewSeed? review,
  }) => ZyraJourneyInsideState(
    peerId: 'draft-sara',
    peerName: 'Sara',
    initialStage: stage,
    initialReview: review,
    canAct: () => active,
    hasOwnMainGuardian: () => ownMain,
    hasPeerMainGuardian: () => peerMain,
    canSimulate: () => simulation,
    role: () => role,
    clock: () => now,
  );

  ZyraJourneyInsideState restore(ZyraJourneyInsideSnapshot snapshot) =>
      ZyraJourneyInsideState.fromSnapshot(
        snapshot: snapshot,
        canAct: () => active,
        hasOwnMainGuardian: () => ownMain,
        hasPeerMainGuardian: () => peerMain,
        canSimulate: () => simulation,
        role: () => role,
        clock: () => now,
      );
}

void _fillGuardian(ZyraJourneyInsideState state) {
  expect(state.beginGuardianQuestions(), isTrue);
  for (var i = 0; i < 4; i++) {
    expect(state.answerGuardianQuestion('Fictional Main answer $i'), isTrue);
    expect(state.nextGuardianQuestion(), isTrue);
  }
  expect(state.guardianQuestionMode, ZyraJourneyQuestionMode.review);
}

ZyraJourneyInsideReviewSeed _review({bool paused = false}) =>
    ZyraJourneyInsideReviewSeed(
      ownAnswers: List.filled(8, 'Fictional Adam answer'),
      peerAnswers: List.filled(8, 'Fictional Sara answer'),
      hoursLeft: 41,
      paused: paused,
    );

void main() {
  test(
    'admitted Guardians reply optionally within 48 hours and never advance Seekers',
    () {
      for (final role in [
        ZyraJourneyInsideRole.mainGuardian,
        ZyraJourneyInsideRole.additionalGuardian,
      ]) {
        final owner = _GuardianOwner()..role = role;
        final state = owner.create(stage: 3);
        addTearDown(state.dispose);
        expect(state.sendGuardianSalam(), isFalse);
        expect(state.continueStage(), isFalse);
        expect(state.sendSalamBack(), isTrue);
        expect(state.guardianSalamBackSent, isTrue);
        expect(state.ownFamilyReplied, isTrue);
        expect(state.sendSalamBack(), isFalse);
        expect(state.continueStage(), isFalse);
        expect(state.stage, 3);
      }
      final owner = _GuardianOwner();
      final state = owner.create(stage: 3);
      addTearDown(state.dispose);
      owner.now = owner.now.add(const Duration(hours: 48));
      expect(state.sendSalamBack(), isFalse);
      expect(state.guardianSalamBackSent, isFalse);
      owner.role = ZyraJourneyInsideRole.seeker;
      expect(state.sendSalamBack(), isFalse);
    },
  );

  test(
    'stage7 Main draft is separate and four seals guard every shared answer',
    () {
      final owner = _GuardianOwner();
      final state = owner.create();
      addTearDown(state.dispose);
      expect(
        state.simulateOwnSeal(answers: List.filled(4, 'Adam sealed')),
        isTrue,
      );
      expect(
        state.simulatePeerSeal(answers: List.filled(4, 'Sara sealed')),
        isTrue,
      );
      _fillGuardian(state);
      expect(state.questionIndex, 0);
      expect(state.answers, isEmpty);
      expect(state.openedOwnAnswers, isEmpty);
      expect(state.openedPeerAnswers, isEmpty);
      expect(state.openedOwnMainAnswers, isEmpty);
      expect(state.openedPeerMainAnswers, isEmpty);
      expect(state.sealGuardianAnswers(), isTrue);
      expect(state.guardianQuestionMode, ZyraJourneyQuestionMode.sealed);
      expect(state.answersOpened, isFalse);
      expect(state.answerGuardianQuestion('Cannot change sealed'), isFalse);
      expect(state.beginQuestions(), isFalse);
      expect(state.nextOpenedAnswer(), isFalse);
      expect(
        state.simulatePeerMainSeal(
          answers: List.filled(4, 'Sara family sealed'),
        ),
        isTrue,
      );
      expect(state.answersOpened, isTrue);
      expect(state.guardianQuestionMode, ZyraJourneyQuestionMode.opened);
      expect(state.openedOwnAnswers, List.filled(4, 'Adam sealed'));
      expect(state.openedOwnMainAnswers.first, 'Fictional Main answer 0');
      expect(state.privateNotes, isEmpty);
      expect(state.setPrivateNote(ZyraJourneyPrivateNote.concerns), isFalse);
      owner.role = ZyraJourneyInsideRole.additionalGuardian;
      expect(state.guardianAnswers, isEmpty);
      expect(state.openedOwnAnswers, List.filled(4, 'Adam sealed'));
      expect(state.beginGuardianQuestions(), isFalse);
    },
  );

  test('Main can edit four answers with the existing 400 rune boundary', () {
    final owner = _GuardianOwner();
    final state = owner.create();
    addTearDown(state.dispose);
    expect(state.beginGuardianQuestions(), isTrue);
    expect(state.nextGuardianQuestion(), isFalse);
    expect(state.answerGuardianQuestion(' '), isTrue);
    expect(state.nextGuardianQuestion(), isFalse);
    expect(state.answerGuardianQuestion('😀' * 401), isFalse);
    expect(state.answerGuardianQuestion('😀' * 400), isTrue);
    expect(state.nextGuardianQuestion(), isTrue);
    for (var i = 1; i < 4; i++) {
      expect(state.answerGuardianQuestion('Fictional answer $i'), isTrue);
      expect(state.nextGuardianQuestion(), isTrue);
    }
    expect(state.goToGuardianQuestion(0), isTrue);
    expect(state.guardianEditingFromReview, isTrue);
    expect(state.answerGuardianQuestion('Edited fictional answer'), isTrue);
    expect(state.nextGuardianQuestion(), isTrue);
    expect(state.guardianQuestionMode, ZyraJourneyQuestionMode.review);
    expect(state.guardianAnswers.first, 'Edited fictional answer');
    expect(state.sealGuardianAnswers(), isTrue);
    expect(state.goToGuardianQuestion(0), isFalse);
    expect(state.answerGuardianQuestion('Stale edit'), isFalse);
  });

  test(
    'role and View revocation hide the draft and stop retained Main operations',
    () {
      final owner = _GuardianOwner();
      final state = owner.create();
      addTearDown(state.dispose);
      _fillGuardian(state);
      final retainedSeal = state.sealGuardianAnswers;
      owner.role = ZyraJourneyInsideRole.additionalGuardian;
      expect(state.guardianAnswers, isEmpty);
      expect(retainedSeal(), isFalse);
      expect(state.goToGuardianQuestion(0), isFalse);
      owner.role = ZyraJourneyInsideRole.mainGuardian;
      expect(state.guardianAnswers, hasLength(4));
      owner.active = false;
      expect(state.guardianAnswers, isEmpty);
      expect(retainedSeal(), isFalse);
      expect(
        state.simulateOwnSeal(answers: List.filled(4, 'No authority')),
        isFalse,
      );
      expect(state.snapshot, throwsStateError);
      owner.active = true;
      owner.peerMain = false;
      expect(state.guardianAnswers, isEmpty);
      expect(retainedSeal(), isFalse);
    },
  );

  test(
    'the one seeded review is read-only for Additional and reopened by current Main',
    () {
      final owner = _GuardianOwner();
      final state = owner.create(stage: 4, review: _review());
      addTearDown(state.dispose);
      expect(state.hoursLeft, 41);
      expect(state.answersOpened, isTrue);
      expect(state.openedOwnAnswers, List.filled(8, 'Fictional Adam answer'));
      owner.role = ZyraJourneyInsideRole.additionalGuardian;
      expect(
        state.applyFamilyReviewChoice(ownFamily: true, pause: false),
        isFalse,
      );
      expect(
        state.applyFamilyReviewChoice(ownFamily: true, pause: true),
        isFalse,
      );
      expect(state.reopenFamilyReview(), isFalse);
      owner.role = ZyraJourneyInsideRole.mainGuardian;
      expect(
        state.applyFamilyReviewChoice(ownFamily: true, pause: false),
        isTrue,
      );
      expect(state.ownFamilyReviewed, isTrue);
      expect(
        state.simulateFamilyReviewChoice(ownFamily: false, pause: true),
        isTrue,
      );
      expect(state.familyPaused, isTrue);
      owner.now = owner.now.add(const Duration(hours: 50));
      expect(state.reviewComplete, isFalse);
      expect(state.reopenFamilyReview(), isTrue);
      expect(state.hoursLeft, 48);
      expect(state.ownFamilyReviewed, isFalse);
      expect(state.peerFamilyReviewed, isFalse);
      expect(state.continueStage(), isFalse);
      expect(state.stage, 4);
    },
  );

  test(
    'snapshot deep-copies Main draft and restores no role or View authority',
    () {
      final owner = _GuardianOwner();
      final state = owner.create();
      addTearDown(state.dispose);
      _fillGuardian(state);
      final snapshot = state.snapshot();
      final restored = owner.restore(snapshot);
      addTearDown(restored.dispose);
      expect(restored.goToGuardianQuestion(0), isTrue);
      expect(
        restored.answerGuardianQuestion('Changed only in restored draft'),
        isTrue,
      );
      expect(state.guardianAnswers.first, 'Fictional Main answer 0');
      owner.role = ZyraJourneyInsideRole.additionalGuardian;
      final additional = owner.restore(snapshot);
      addTearDown(additional.dispose);
      expect(additional.guardianAnswers, isEmpty);
      expect(additional.sealGuardianAnswers(), isFalse);
      owner.active = false;
      expect(restored.guardianAnswers, isEmpty);
      expect(restored.nextGuardianQuestion(), isFalse);
    },
  );

  test(
    'review seed rejects incompatible stages and incomplete answer sets',
    () {
      final owner = _GuardianOwner();
      expect(
        () => owner.create(stage: 3, review: _review()),
        throwsArgumentError,
      );
      expect(
        () => owner.create(stage: 7, review: _review()),
        throwsArgumentError,
      );
      expect(
        () => owner.create(
          stage: 4,
          review: const ZyraJourneyInsideReviewSeed(
            ownAnswers: [],
            peerAnswers: [],
          ),
        ),
        throwsArgumentError,
      );
      final state = owner.create();
      addTearDown(state.dispose);
      owner.simulation = false;
      expect(
        state.simulateOwnSeal(answers: List.filled(4, 'Not admitted')),
        isFalse,
      );
      expect(state.simulateOwnCloseChapter(), isFalse);
    },
  );
}
