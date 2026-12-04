import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_one_journey_inside_state.dart';

class _Owner {
  bool allowed = true, ownMain = true, peerMain = true, simulation = true;
  ZyraJourneyInsideRole role = ZyraJourneyInsideRole.seeker;
  DateTime now = DateTime.utc(2026, 12, 4, 12);

  ZyraJourneyInsideState create({int stage = 1, bool bio = false}) =>
      ZyraJourneyInsideState(
        peerId: 'fictional-aisha',
        peerName: 'Aisha',
        canAct: () => allowed,
        hasOwnMainGuardian: () => ownMain,
        hasPeerMainGuardian: () => peerMain,
        canSimulate: () => simulation,
        role: () => role,
        clock: () => now,
        initialStage: stage,
        initialBio: bio,
      );

  ZyraJourneyInsideState restore(ZyraJourneyInsideSnapshot snapshot) =>
      ZyraJourneyInsideState.fromSnapshot(
        snapshot: snapshot,
        canAct: () => allowed,
        hasOwnMainGuardian: () => ownMain,
        hasPeerMainGuardian: () => peerMain,
        canSimulate: () => simulation,
        role: () => role,
        clock: () => now,
      );
}

void _writeAll(ZyraJourneyInsideState s) {
  expect(s.beginQuestions(), isTrue);
  for (var i = 0; i < s.questionCount; i++) {
    expect(s.questionIndex, i);
    expect(s.answerQuestion('Fictional answer ${i + 1}'), isTrue);
    expect(s.nextQuestion(), isTrue);
  }
  expect(s.questionMode, ZyraJourneyQuestionMode.review);
}

void _open(ZyraJourneyInsideState s) {
  _writeAll(s);
  expect(s.sealAnswers(), isTrue);
  expect(
    s.simulatePeerSeal(
      answers: List.filled(s.questionCount, 'Fictional peer answer'),
    ),
    isTrue,
  );
  if (s.stage == 7) {
    expect(
      s.simulateOwnMainSeal(answers: List.filled(4, 'Fictional own family')),
      isTrue,
    );
    expect(
      s.simulatePeerMainSeal(answers: List.filled(4, 'Fictional peer family')),
      isTrue,
    );
  }
  expect(s.questionMode, ZyraJourneyQuestionMode.opened);
}

void _review(ZyraJourneyInsideState s) {
  _open(s);
  expect(s.closeChapter(), isFalse);
  for (var i = 1; i < s.openedQuestionCount; i++) {
    expect(s.nextOpenedAnswer(), isTrue);
  }
  expect(s.closeChapter(), isTrue);
  expect(s.familyReviewStarted, isFalse);
  expect(s.simulatePeerCloseChapter(), isTrue);
  expect(s.questionMode, ZyraJourneyQuestionMode.familyReview);
}

void main() {
  test('Salam and Compatibility each require both deliberate choices', () {
    final o = _Owner();
    final s = o.create();
    addTearDown(s.dispose);
    expect(s.continueStage(), isFalse);
    expect(s.revealCompatibility(), isFalse);
    expect(s.sendSalam(), isTrue);
    expect(s.sendSalam(), isFalse);
    expect(s.continueStage(), isFalse);
    expect(s.simulatePeerSalam(), isTrue);
    expect(s.stage, 1);
    expect(s.continueStage(), isTrue);
    expect(s.stage, 2);
    expect(s.compatibilityChosen, isFalse);
    expect(s.continueStage(), isFalse);
    expect(s.revealCompatibility(), isTrue);
    expect(s.continueStage(), isFalse);
    expect(s.simulatePeerReveal(), isTrue);
    expect(s.continueStage(), isTrue);
    expect(s.stage, 2);
    expect(s.bio, isTrue);
  });

  test('Bio requires both shares and both separate Continue decisions', () {
    final s = _Owner().create(stage: 2, bio: true);
    addTearDown(s.dispose);
    expect(s.continueBio(), isFalse);
    expect(s.simulatePeerBioContinue(), isFalse);
    expect(s.shareBio(), isTrue);
    expect(s.continueBio(), isFalse);
    expect(s.simulatePeerBioShare(), isTrue);
    expect(s.continueBio(), isTrue);
    expect(s.bioContinued, isTrue);
    expect(s.continueStage(), isFalse);
    expect(s.simulatePeerBioContinue(), isTrue);
    expect(s.continueStage(), isTrue);
    expect(s.stage, 3);
    expect(s.bio, isFalse);
    expect(s.hoursLeft, 48);
  });

  test('Guardian Salam needs both family replies or the full 48 hours', () {
    final o = _Owner();
    final s = o.create(stage: 3);
    addTearDown(s.dispose);
    expect(s.simulateFamilySalam(ownFamily: false), isFalse);
    expect(s.sendGuardianSalam(), isTrue);
    expect(s.simulateFamilySalam(ownFamily: false), isTrue);
    expect(s.guardianWaitComplete, isFalse);
    expect(s.continueStage(), isFalse);
    expect(s.simulateFamilySalam(ownFamily: true), isTrue);
    expect(s.guardianWaitComplete, isTrue);
    expect(s.continueStage(), isTrue);
    expect(s.stage, 4);

    final timed = o.create(stage: 3);
    addTearDown(timed.dispose);
    o.now = o.now.add(
      const Duration(hours: 48) - const Duration(microseconds: 1),
    );
    expect(timed.hoursLeft, 1);
    expect(timed.continueStage(), isFalse);
    o.now = o.now.add(const Duration(microseconds: 1));
    expect(timed.hoursLeft, 0);
    expect(timed.stage, 3);
    expect(timed.continueStage(), isTrue);
    expect(timed.stage, 4);
  });

  for (final stage in [4, 5, 6, 7]) {
    test(
      'stage $stage fixed questions, 400 characters, edit and immutable seal',
      () {
        final s = _Owner().create(stage: stage);
        addTearDown(s.dispose);
        final count = switch (stage) {
          4 => 8,
          7 => 4,
          _ => 7,
        };
        expect(s.questionCount, count);
        expect(s.questions.map((q) => q.id).toSet().length, count);
        expect(s.beginQuestions(), isTrue);
        expect(s.nextQuestion(), isFalse);
        expect(s.answerQuestion(' '), isTrue);
        expect(s.nextQuestion(), isFalse);
        expect(s.answerQuestion('a' * 401), isFalse);
        expect(s.answerQuestion('😀' * 400), isTrue);
        expect(s.answers.first.runes.length, 400);
        expect(s.answerQuestion('😀' * 401), isFalse);
        expect(s.nextQuestion(), isTrue);
        expect(s.previousQuestion(), isTrue);
        expect(s.questionIndex, 0);
        expect(s.previousQuestion(), isTrue);
        expect(s.questionMode, ZyraJourneyQuestionMode.intro);
        expect(s.beginQuestions(), isTrue);
        expect(s.questionIndex, 1);
        for (var i = 1; i < count; i++) {
          expect(s.answerQuestion('Fictional answer $i'), isTrue);
          expect(s.nextQuestion(), isTrue);
        }
        expect(s.questionMode, ZyraJourneyQuestionMode.review);
        expect(s.goToQuestion(-1), isFalse);
        expect(s.goToQuestion(count), isFalse);
        expect(s.goToQuestion(0), isTrue);
        expect(s.editingFromReview, isTrue);
        expect(s.answerQuestion('Edited fictional answer'), isTrue);
        expect(s.nextQuestion(), isTrue);
        expect(s.questionMode, ZyraJourneyQuestionMode.review);
        expect(s.answers.first, 'Edited fictional answer');
        expect(s.sealAnswers(), isTrue);
        expect(s.questionMode, ZyraJourneyQuestionMode.sealed);
        expect(s.answerQuestion('Retained edit'), isFalse);
        expect(s.goToQuestion(0), isFalse);
        expect(s.beginQuestions(), isFalse);
        expect(s.continueStage(), isFalse);
      },
    );
  }

  test('peer sealing first reveals nothing until the local seal', () {
    final s = _Owner().create(stage: 4);
    addTearDown(s.dispose);
    expect(s.simulatePeerSeal(answers: ['incomplete']), isFalse);
    final peer = List.filled(8, 'Fictional peer answer');
    expect(s.simulatePeerSeal(answers: peer), isTrue);
    peer[0] = 'Mutated caller input';
    expect(s.openedPeerAnswers, isEmpty);
    expect(s.answersOpened, isFalse);
    _writeAll(s);
    expect(s.sealAnswers(), isTrue);
    expect(s.answersOpened, isTrue);
    expect(s.openedPeerAnswers.first, 'Fictional peer answer');
    expect(() => s.openedPeerAnswers[0] = 'write', throwsUnsupportedError);
    expect(() => s.answers[0] = 'write', throwsUnsupportedError);
  });

  test('Family Compatibility opens only after each of the four seals', () {
    for (final last in ['you', 'peer', 'ownMain', 'peerMain']) {
      final s = _Owner().create(stage: 7);
      addTearDown(s.dispose);
      _writeAll(s);
      final actions = <String, bool Function()>{
        'you': s.sealAnswers,
        'peer': () => s.simulatePeerSeal(answers: List.filled(4, 'Peer')),
        'ownMain': () =>
            s.simulateOwnMainSeal(answers: List.filled(4, 'Own family')),
        'peerMain': () =>
            s.simulatePeerMainSeal(answers: List.filled(4, 'Peer family')),
      };
      for (final key in actions.keys.where((key) => key != last)) {
        expect(actions[key]!(), isTrue);
        expect(s.answersOpened, isFalse, reason: '$last is still writing');
        expect(s.openedPeerAnswers, isEmpty);
        expect(s.openedOwnMainAnswers, isEmpty);
        expect(s.openedPeerMainAnswers, isEmpty);
      }
      expect(actions[last]!(), isTrue);
      expect(s.answersOpened, isTrue);
      expect(s.openedQuestionCount, 8);
      expect(s.openedOwnMainAnswers, hasLength(4));
      expect(s.openedPeerMainAnswers, hasLength(4));
    }
  });

  test('notes are local to each attempt and never available to Guardians', () {
    final o = _Owner();
    final s = o.create(stage: 7);
    final second = o.create(stage: 7);
    addTearDown(s.dispose);
    addTearDown(second.dispose);
    _open(s);
    expect(s.setPrivateNote(ZyraJourneyPrivateNote.reassured), isTrue);
    expect(s.privateNotes[0], ZyraJourneyPrivateNote.reassured);
    expect(second.privateNotes, isEmpty);
    expect(s.setPrivateNote(ZyraJourneyPrivateNote.reassured), isTrue);
    expect(s.privateNotes, isEmpty);
    expect(s.setPrivateNote(ZyraJourneyPrivateNote.concerns), isTrue);
    o.role = ZyraJourneyInsideRole.mainGuardian;
    expect(s.privateNotes, isEmpty);
    expect(s.answers, isEmpty);
    expect(s.setPrivateNote(ZyraJourneyPrivateNote.discussFurther), isFalse);
    expect(
      s.answerQuestion('A Guardian cannot write a Seeker answer'),
      isFalse,
    );
    o.role = ZyraJourneyInsideRole.seeker;
    expect(s.privateNotes[0], ZyraJourneyPrivateNote.concerns);
  });

  for (final stage in [4, 5, 6, 7]) {
    test(
      'stage $stage both close, silence expires at48h, next chapter resets',
      () {
        final o = _Owner();
        final s = o.create(stage: stage);
        addTearDown(s.dispose);
        _review(s);
        expect(s.hoursLeft, 48);
        expect(s.reviewComplete, isFalse);
        expect(s.continueStage(), isFalse);
        o.now = o.now.add(
          const Duration(hours: 48) - const Duration(seconds: 1),
        );
        expect(s.reviewExpired, isFalse);
        expect(s.hoursLeft, 1);
        o.now = o.now.add(const Duration(seconds: 1));
        expect(s.reviewExpired, isTrue);
        expect(s.reviewComplete, isTrue);
        expect(s.stage, stage);
        expect(s.continueStage(), isTrue);
        expect(s.stage, stage + 1);
        if (stage < 7) {
          expect(s.questionMode, ZyraJourneyQuestionMode.intro);
          expect(s.answers.every((a) => a.isEmpty), isTrue);
          expect(s.privateNotes, isEmpty);
          expect(s.sealed, isFalse);
        } else {
          expect(s.isQuestionStage, isFalse);
          expect(s.continueStage(), isFalse);
        }
      },
    );
  }

  test('only own Main can choose; both Continue completes before deadline', () {
    final o = _Owner();
    final s = o.create(stage: 4);
    addTearDown(s.dispose);
    _review(s);
    for (final role in [
      ZyraJourneyInsideRole.seeker,
      ZyraJourneyInsideRole.additionalGuardian,
    ]) {
      o.role = role;
      expect(s.applyFamilyReviewChoice(ownFamily: true, pause: false), isFalse);
      expect(s.applyFamilyReviewChoice(ownFamily: true, pause: true), isFalse);
    }
    o.role = ZyraJourneyInsideRole.mainGuardian;
    expect(s.applyFamilyReviewChoice(ownFamily: false, pause: false), isFalse);
    expect(s.applyFamilyReviewChoice(ownFamily: true, pause: false), isTrue);
    expect(s.reviewedByBoth, isFalse);
    expect(s.reviewComplete, isFalse);
    expect(
      s.simulateFamilyReviewChoice(ownFamily: false, pause: false),
      isTrue,
    );
    expect(s.reviewedByBoth, isTrue);
    expect(s.reviewComplete, isTrue);
    expect(s.reviewExpired, isFalse);
    expect(s.applyFamilyReviewChoice(ownFamily: true, pause: true), isFalse);
    expect(s.continueStage(), isFalse, reason: 'Guardians cannot move stages');
    o.role = ZyraJourneyInsideRole.seeker;
    expect(s.continueStage(), isTrue);
  });

  test('paused review never times out; Main reopening starts a fresh48h', () {
    final o = _Owner();
    final s = o.create(stage: 4);
    addTearDown(s.dispose);
    _review(s);
    expect(s.simulateFamilyReviewChoice(ownFamily: true, pause: false), isTrue);
    expect(s.simulateFamilyReviewChoice(ownFamily: false, pause: true), isTrue);
    o.now = o.now.add(const Duration(days: 8));
    expect(s.familyPaused, isTrue);
    expect(s.reviewComplete, isFalse);
    expect(s.continueStage(), isFalse);
    expect(s.reopenFamilyReview(), isFalse);
    o.role = ZyraJourneyInsideRole.additionalGuardian;
    expect(s.reopenFamilyReview(), isFalse);
    o.role = ZyraJourneyInsideRole.mainGuardian;
    expect(s.reopenFamilyReview(), isTrue);
    expect(s.hoursLeft, 48);
    expect(s.reviewExpired, isFalse);
    expect(s.reviewedByBoth, isFalse);
    expect(s.ownFamilyReviewed, isFalse);
    o.now = o.now.add(const Duration(hours: 47));
    expect(s.reviewComplete, isFalse);
  });

  test(
    'reading again keeps the same review, closed state and private notes',
    () {
      final s = _Owner().create(stage: 7);
      addTearDown(s.dispose);
      _review(s);
      expect(s.readAnswersAgain(), isTrue);
      expect(s.openedAnswerIndex, 0);
      expect(s.setPrivateNote(ZyraJourneyPrivateNote.discussFurther), isTrue);
      for (var i = 1; i < 8; i++) {
        expect(s.nextOpenedAnswer(), isTrue);
      }
      expect(s.closeChapter(), isFalse);
      expect(s.backToFamilyReview(), isTrue);
      expect(s.hoursLeft, 48);
      expect(s.chapterClosed, isTrue);
      expect(s.privateNotes[0], ZyraJourneyPrivateNote.discussFurther);
    },
  );

  test(
    'both Main holds reject every retained mutator and every simulation',
    () {
      for (final ownMissing in [true, false]) {
        for (final stage in [1, 2, 3, 4, 5, 6, 7, 8]) {
          final o = _Owner();
          final s = o.create(stage: stage);
          addTearDown(s.dispose);
          if (ownMissing) {
            o.ownMain = false;
          } else {
            o.peerMain = false;
          }
          final actions = <bool Function()>[
            s.sendSalam,
            s.simulatePeerSalam,
            s.revealCompatibility,
            s.simulatePeerReveal,
            s.shareBio,
            s.simulatePeerBioShare,
            s.continueBio,
            s.simulatePeerBioContinue,
            s.sendGuardianSalam,
            () => s.simulateFamilySalam(ownFamily: true),
            () => s.simulateFamilySalam(ownFamily: false),
            s.continueStage,
            s.beginQuestions,
            () => s.answerQuestion('Retained'),
            s.nextQuestion,
            s.previousQuestion,
            () => s.goToQuestion(0),
            s.sealAnswers,
            s.simulatePeerSeal,
            s.simulateOwnMainSeal,
            s.simulatePeerMainSeal,
            s.nextOpenedAnswer,
            s.previousOpenedAnswer,
            () => s.setPrivateNote(ZyraJourneyPrivateNote.reassured),
            s.closeChapter,
            s.simulatePeerCloseChapter,
            () => s.applyFamilyReviewChoice(ownFamily: true, pause: true),
            () => s.simulateFamilyReviewChoice(ownFamily: false, pause: false),
            s.reopenFamilyReview,
            s.simulateReopenFamilyReview,
            s.readAnswersAgain,
            s.backToFamilyReview,
            s.simulate48HoursPassed,
            s.tick,
          ];
          for (var i = 0; i < actions.length; i++) {
            expect(actions[i](), isFalse, reason: '$stage hold action$i');
          }
          expect(s.stage, stage);
        }
      }
    },
  );

  test(
    'expired review cannot advance held or after attempt authority loss',
    () {
      final o = _Owner();
      final s = o.create(stage: 4);
      addTearDown(s.dispose);
      _review(s);
      o.now = o.now.add(const Duration(hours: 49));
      o.ownMain = false;
      expect(s.tick(), isFalse);
      expect(s.continueStage(), isFalse);
      expect(s.stage, 4);
      expect(s.openedPeerAnswers, isEmpty);
      o.ownMain = true;
      o.allowed = false;
      expect(s.tick(), isFalse);
      expect(s.continueStage(), isFalse);
      expect(s.privateNotes, isEmpty);
      expect(s.openedPeerAnswers, isEmpty);
      expect(s.answers, isEmpty);
      expect(s.stage, 4);
    },
  );

  test(
    'simulation is explicit and additional Guardians cannot act as Seekers',
    () {
      final o = _Owner()..simulation = false;
      final s = o.create();
      addTearDown(s.dispose);
      expect(s.simulatePeerSalam(), isFalse);
      o.role = ZyraJourneyInsideRole.additionalGuardian;
      expect(s.sendSalam(), isFalse);
      expect(s.continueStage(), isFalse);
      o.role = ZyraJourneyInsideRole.seeker;
      expect(s.sendSalam(), isTrue);
    },
  );

  test('disposed attempt rejects captured callbacks without notifications', () {
    final s = _Owner().create();
    final retained = s.sendSalam;
    s.dispose();
    expect(retained(), isFalse);
    expect(s.simulatePeerSalam(), isFalse);
    expect(s.tick(), isFalse);
  });

  test(
    'one attempt traverses every locked stage without carrying chapter gates',
    () {
      final s = _Owner().create();
      addTearDown(s.dispose);
      expect(s.sendSalam(), isTrue);
      expect(s.simulatePeerSalam(), isTrue);
      expect(s.continueStage(), isTrue);
      expect(s.revealCompatibility(), isTrue);
      expect(s.simulatePeerReveal(), isTrue);
      expect(s.continueStage(), isTrue);
      expect(s.bio, isTrue);
      expect(s.shareBio(), isTrue);
      expect(s.simulatePeerBioShare(), isTrue);
      expect(s.continueBio(), isTrue);
      expect(s.simulatePeerBioContinue(), isTrue);
      expect(s.continueStage(), isTrue);
      expect(s.stage, 3);
      expect(s.sendGuardianSalam(), isTrue);
      expect(s.simulateFamilySalam(ownFamily: true), isTrue);
      expect(s.simulateFamilySalam(ownFamily: false), isTrue);
      expect(s.continueStage(), isTrue);
      for (final stage in [4, 5, 6, 7]) {
        expect(s.stage, stage);
        expect(s.sealed, isFalse);
        expect(s.familyReviewStarted, isFalse);
        _review(s);
        expect(
          s.simulateFamilyReviewChoice(ownFamily: true, pause: false),
          isTrue,
        );
        expect(s.continueStage(), isFalse);
        expect(
          s.simulateFamilyReviewChoice(ownFamily: false, pause: false),
          isTrue,
        );
        expect(s.continueStage(), isTrue);
      }
      expect(s.stage, 8);
      expect(s.title, 'Open Conversation');
      expect(s.beginQuestions(), isFalse);
      expect(s.continueStage(), isFalse);
    },
  );

  test(
    'detached snapshots preserve the cursor and never share draft storage',
    () {
      final first = _Owner();
      final s = first.create(stage: 5);
      addTearDown(s.dispose);
      expect(s.beginQuestions(), isTrue);
      expect(s.answerQuestion('Saved fictional draft'), isTrue);
      expect(s.nextQuestion(), isTrue);
      final snapshot = s.snapshot();
      expect(s.answerQuestion('Written after the snapshot'), isTrue);
      final second = _Owner();
      final a = second.restore(snapshot);
      final b = second.restore(snapshot);
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      expect(a.peerId, s.peerId);
      expect(a.peerName, s.peerName);
      expect(a.stage, 5);
      expect(a.questionMode, ZyraJourneyQuestionMode.writing);
      expect(a.questionIndex, 1);
      expect(a.answers[0], 'Saved fictional draft');
      expect(a.answers[1], isEmpty);
      expect(a.answerQuestion('Written only in restored a'), isTrue);
      expect(b.answers[1], isEmpty);
      expect(s.answers[1], 'Written after the snapshot');
    },
  );

  test(
    'review snapshot keeps notes, seals and original deadline; guards are fresh',
    () {
      final first = _Owner();
      final s = first.create(stage: 7);
      addTearDown(s.dispose);
      _review(s);
      expect(s.readAnswersAgain(), isTrue);
      expect(s.setPrivateNote(ZyraJourneyPrivateNote.reassured), isTrue);
      expect(s.backToFamilyReview(), isTrue);
      final snapshot = s.snapshot();
      final second = _Owner()
        ..now = first.now.add(const Duration(hours: 41))
        ..ownMain = false
        ..simulation = false;
      final held = second.restore(snapshot);
      addTearDown(held.dispose);
      expect(held.onHold, isTrue);
      expect(held.continueStage(), isFalse);
      expect(held.privateNotes, isEmpty);
      second.ownMain = true;
      expect(held.hoursLeft, 7);
      expect(held.chapterClosed, isTrue);
      expect(held.peerChapterClosed, isTrue);
      expect(held.ownMainSealed, isTrue);
      expect(held.peerMainSealed, isTrue);
      expect(held.privateNotes[0], ZyraJourneyPrivateNote.reassured);
      expect(
        held.simulateFamilyReviewChoice(ownFamily: true, pause: true),
        isFalse,
      );
      second.role = ZyraJourneyInsideRole.additionalGuardian;
      expect(held.privateNotes, isEmpty);
      expect(
        held.applyFamilyReviewChoice(ownFamily: true, pause: true),
        isFalse,
      );
      second.allowed = false;
      expect(held.snapshot, throwsStateError);
      expect(held.answersOpened, isFalse);
    },
  );

  test(
    'threshold snapshots retain mutual choices and the original family wait',
    () {
      final first = _Owner();
      final s = first.create(stage: 2, bio: true);
      addTearDown(s.dispose);
      expect(s.shareBio(), isTrue);
      expect(s.simulatePeerBioShare(), isTrue);
      expect(s.continueBio(), isTrue);
      final other = _Owner();
      final restored = other.restore(s.snapshot());
      addTearDown(restored.dispose);
      expect(restored.bio, isTrue);
      expect(restored.bioShared, isTrue);
      expect(restored.peerBioShared, isTrue);
      expect(restored.bioContinued, isTrue);
      expect(restored.peerBioContinued, isFalse);
      expect(restored.continueStage(), isFalse);
      expect(restored.simulatePeerBioContinue(), isTrue);
      expect(restored.continueStage(), isTrue);
      final waiting = restored.snapshot();
      other.now = other.now.add(const Duration(hours: 12));
      final later = other.restore(waiting);
      addTearDown(later.dispose);
      expect(later.hoursLeft, 36);
      expect(later.stage, 3);
    },
  );

  test(
    'simulation expires only the current eligible wait and never advances',
    () {
      final o = _Owner();
      final s = o.create(stage: 3);
      addTearDown(s.dispose);
      o.simulation = false;
      expect(s.simulate48HoursPassed(), isFalse);
      expect(s.hoursLeft, 48);
      o.simulation = true;
      expect(s.simulate48HoursPassed(), isTrue);
      expect(s.hoursLeft, 0);
      expect(s.stage, 3);
      expect(s.continueStage(), isTrue);
      expect(s.simulate48HoursPassed(), isFalse, reason: 'No review has begun');
      _review(s);
      expect(
        s.simulateFamilyReviewChoice(ownFamily: true, pause: true),
        isTrue,
      );
      expect(s.simulate48HoursPassed(), isFalse);
      expect(s.familyPaused, isTrue);
      expect(s.reviewComplete, isFalse);
      expect(s.simulateReopenFamilyReview(), isTrue);
      expect(s.hoursLeft, 48);
      o.peerMain = false;
      expect(s.simulate48HoursPassed(), isFalse);
      expect(s.hoursLeft, 48);
      o.peerMain = true;
      expect(s.simulate48HoursPassed(), isTrue);
      expect(s.reviewComplete, isTrue);
      expect(s.reviewExpired, isTrue);
      expect(s.stage, 4);
      expect(s.continueStage(), isTrue);
      expect(s.reviewComplete, isFalse);
    },
  );

  test(
    'canonical threshold seed flags survive without implying extra choices',
    () {
      final s = ZyraJourneyInsideState(
        peerId: 'fictional-aisha',
        peerName: 'Aisha',
        canAct: () => true,
        hasOwnMainGuardian: () => true,
        hasPeerMainGuardian: () => true,
        initialStage: 2,
        initialBio: true,
        initialSentSalam: true,
        initialPeerSentSalam: true,
        initialCompatibilityChosen: true,
        initialPeerCompatibilityChosen: true,
        initialBioShared: true,
        initialPeerBioShared: true,
        initialBioContinued: true,
      );
      addTearDown(s.dispose);
      expect(s.sentSalam, isTrue);
      expect(s.peerSentSalam, isTrue);
      expect(s.compatibilityChosen, isTrue);
      expect(s.peerCompatibilityChosen, isTrue);
      expect(s.bioShared, isTrue);
      expect(s.peerBioShared, isTrue);
      expect(s.bioContinued, isTrue);
      expect(s.peerBioContinued, isFalse);
      expect(s.continueStage(), isFalse);
      expect(
        s.simulatePeerBioContinue(),
        isFalse,
        reason: 'Seed grants no simulation',
      );
    },
  );
}
