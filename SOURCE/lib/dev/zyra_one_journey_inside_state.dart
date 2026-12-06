// LOCK 53: one detached preview attempt. This state never writes member data.
import 'package:flutter/foundation.dart';

import '../data/journey_questions.dart';
import '../data/zyra_journey_stages.dart';

enum ZyraJourneyInsideRole { seeker, mainGuardian, additionalGuardian }

enum ZyraJourneyQuestionMode {
  intro,
  writing,
  review,
  sealed,
  opened,
  familyReview,
}

enum ZyraJourneyPrivateNote { reassured, discussFurther, concerns }

class _InsideChapter {
  _InsideChapter(int count) : answers = List.filled(count, '');
  _InsideChapter.detached(_InsideChapter other)
    : answers = List.of(other.answers) {
    peerAnswers = List.of(other.peerAnswers);
    guardianDraft = List.of(other.guardianDraft);
    guardianMode = other.guardianMode;
    guardianQuestion = other.guardianQuestion;
    guardianEditing = other.guardianEditing;
    ownMainAnswers = List.of(other.ownMainAnswers);
    peerMainAnswers = List.of(other.peerMainAnswers);
    notes.addAll(other.notes);
    mode = other.mode;
    question = other.question;
    openedQuestion = other.openedQuestion;
    editing = other.editing;
    rereading = other.rereading;
    ownSealed = other.ownSealed;
    peerSealed = other.peerSealed;
    ownMainSealed = other.ownMainSealed;
    peerMainSealed = other.peerMainSealed;
    ownClosed = other.ownClosed;
    peerClosed = other.peerClosed;
    ownReviewed = other.ownReviewed;
    peerReviewed = other.peerReviewed;
    paused = other.paused;
    reviewEnds = other.reviewEnds;
  }
  final List<String> answers;
  List<String> guardianDraft = List.filled(4, '');
  ZyraJourneyQuestionMode guardianMode = ZyraJourneyQuestionMode.intro;
  int guardianQuestion = 0;
  bool guardianEditing = false;
  List<String> peerAnswers = const [];
  List<String> ownMainAnswers = const [];
  List<String> peerMainAnswers = const [];
  final Map<int, ZyraJourneyPrivateNote> notes = {};
  ZyraJourneyQuestionMode mode = ZyraJourneyQuestionMode.intro;
  int question = 0, openedQuestion = 0;
  bool editing = false, rereading = false;
  bool ownSealed = false, peerSealed = false;
  bool ownMainSealed = false, peerMainSealed = false;
  bool ownClosed = false, peerClosed = false;
  bool ownReviewed = false, peerReviewed = false;
  bool paused = false;
  DateTime? reviewEnds;
}

/// Detached local data only. Restoring this never restores a callback, role,
/// Guardian presence or preview permission. The host owns attempt matching.
class ZyraJourneyInsideSnapshot {
  ZyraJourneyInsideSnapshot._(ZyraJourneyInsideState state)
    : peerId = state.peerId,
      peerName = state.peerName,
      stage = state.stage,
      bio = state.bio,
      readOnly = state.readOnly,
      _ownSalam = state._ownSalam,
      _peerSalam = state._peerSalam,
      _ownReveal = state._ownReveal,
      _peerReveal = state._peerReveal,
      _ownBio = state._ownBio,
      _peerBio = state._peerBio,
      _ownBioContinue = state._ownBioContinue,
      _peerBioContinue = state._peerBioContinue,
      _guardianSalam = state._guardianSalam,
      _guardianSalamBack = state._guardianSalamBack,
      _ownFamilySalam = state._ownFamilySalam,
      _peerFamilySalam = state._peerFamilySalam,
      _guardianEnds = state._guardianEnds,
      _chapters = Map.unmodifiable({
        for (final entry in state._chapters.entries)
          entry.key: _InsideChapter.detached(entry.value),
      });
  final String peerId, peerName;
  final int stage;
  final bool bio, readOnly;
  final bool _ownSalam, _peerSalam, _ownReveal, _peerReveal, _ownBio, _peerBio;
  final bool _ownBioContinue, _peerBioContinue;
  final bool _guardianSalam,
      _guardianSalamBack,
      _ownFamilySalam,
      _peerFamilySalam;
  final DateTime? _guardianEnds;
  final Map<int, _InsideChapter> _chapters;
}

/// Explicit fictional Family Review data imported from the existing preview.
/// It hydrates this chapter once; the host keeps only a projection afterwards.
class ZyraJourneyInsideReviewSeed {
  const ZyraJourneyInsideReviewSeed({
    required this.ownAnswers,
    required this.peerAnswers,
    this.ownMainAnswers = const [],
    this.peerMainAnswers = const [],
    this.hoursLeft = 48,
    this.paused = false,
    this.ownReviewed = false,
    this.peerReviewed = false,
  });
  final List<String> ownAnswers, peerAnswers, ownMainAnswers, peerMainAnswers;
  final int hoursLeft;
  final bool paused, ownReviewed, peerReviewed;
}

/// A Journey's local scene state, owned by one preview attempt.
///
/// [canAct] must recheck the same active attempt and preview authority on every
/// call. Main-Guardian presence is read afresh, including retained callbacks.
/// The explicitly named simulation methods also require [canSimulate].
class ZyraJourneyInsideState extends ChangeNotifier {
  ZyraJourneyInsideState({
    required this.peerId,
    required this.peerName,
    required this.canAct,
    required bool Function() hasOwnMainGuardian,
    required bool Function() hasPeerMainGuardian,
    DateTime Function()? clock,
    ZyraJourneyInsideRole Function()? role,
    bool Function()? canSimulate,
    bool Function()? canMutate,
    int initialStage = 1,
    bool initialBio = false,
    bool initialSentSalam = false,
    bool initialPeerSentSalam = false,
    bool initialCompatibilityChosen = false,
    bool initialPeerCompatibilityChosen = false,
    bool initialBioShared = false,
    bool initialPeerBioShared = false,
    bool initialBioContinued = false,
    bool initialPeerBioContinued = false,
    ZyraJourneyInsideReviewSeed? initialReview,
    this.readOnly = false,
  }) : assert(initialStage >= 1 && initialStage <= 8),
       assert(!initialBio || initialStage == 2),
       _hasOwnMain = hasOwnMainGuardian,
       _hasPeerMain = hasPeerMainGuardian,
       _clock = clock ?? DateTime.now,
       _role = role ?? (() => ZyraJourneyInsideRole.seeker),
       _canSimulate = canSimulate ?? (() => false),
       _canMutate = canMutate ?? (() => true),
       _stage = initialStage,
       _bio = initialBio {
    if (initialStage < 1 ||
        initialStage > 8 ||
        initialBio && initialStage != 2) {
      throw ArgumentError('Invalid locked Journey stage.');
    }
    _ownSalam = initialSentSalam;
    _peerSalam = initialPeerSentSalam;
    _ownReveal = initialCompatibilityChosen;
    _peerReveal = initialPeerCompatibilityChosen;
    _ownBio = initialBioShared;
    _peerBio = initialPeerBioShared;
    _ownBioContinue = initialBioContinued;
    _peerBioContinue = initialPeerBioContinued;
    if (_stage == 3) _guardianEnds = _clock().add(reviewDuration);
    if (initialReview != null) {
      bool valid(List<String> values, int count) =>
          values.length == count &&
          values.every(
            (a) => a.trim().isNotEmpty && a.runes.length <= answerLimit,
          );
      if (!isQuestionStage ||
          !valid(initialReview.ownAnswers, questionCount) ||
          !valid(initialReview.peerAnswers, questionCount) ||
          !valid(initialReview.ownMainAnswers, familyQuestions.length) ||
          !valid(initialReview.peerMainAnswers, familyQuestions.length) ||
          initialReview.hoursLeft < 0 ||
          initialReview.hoursLeft > 48) {
        throw ArgumentError('Invalid fictional Family Review seed.');
      }
      _chapter
        ..peerAnswers = List.of(initialReview.peerAnswers)
        ..ownMainAnswers = List.of(initialReview.ownMainAnswers)
        ..peerMainAnswers = List.of(initialReview.peerMainAnswers)
        ..ownSealed = true
        ..peerSealed = true
        ..ownMainSealed = stage == 7
        ..peerMainSealed = stage == 7
        ..ownClosed = true
        ..peerClosed = true
        ..ownReviewed = initialReview.ownReviewed
        ..peerReviewed = initialReview.peerReviewed
        ..paused = initialReview.paused
        ..reviewEnds = _clock().add(Duration(hours: initialReview.hoursLeft))
        ..mode = ZyraJourneyQuestionMode.familyReview;
      _chapter.answers.setAll(0, initialReview.ownAnswers);
      if (stage == 7) {
        _chapter.guardianDraft = List.of(initialReview.ownMainAnswers);
      }
    }
  }

  factory ZyraJourneyInsideState.fromSnapshot({
    required ZyraJourneyInsideSnapshot snapshot,
    required bool Function() canAct,
    required bool Function() hasOwnMainGuardian,
    required bool Function() hasPeerMainGuardian,
    DateTime Function()? clock,
    ZyraJourneyInsideRole Function()? role,
    bool Function()? canSimulate,
    bool Function()? canMutate,
  }) {
    final state = ZyraJourneyInsideState(
      peerId: snapshot.peerId,
      peerName: snapshot.peerName,
      canAct: canAct,
      hasOwnMainGuardian: hasOwnMainGuardian,
      hasPeerMainGuardian: hasPeerMainGuardian,
      clock: clock,
      role: role,
      canSimulate: canSimulate,
      canMutate: canMutate,
      initialStage: snapshot.stage,
      initialBio: snapshot.bio,
      readOnly: snapshot.readOnly,
    );
    state
      .._ownSalam = snapshot._ownSalam
      .._peerSalam = snapshot._peerSalam
      .._ownReveal = snapshot._ownReveal
      .._peerReveal = snapshot._peerReveal
      .._ownBio = snapshot._ownBio
      .._peerBio = snapshot._peerBio
      .._ownBioContinue = snapshot._ownBioContinue
      .._peerBioContinue = snapshot._peerBioContinue
      .._guardianSalam = snapshot._guardianSalam
      .._guardianSalamBack = snapshot._guardianSalamBack
      .._ownFamilySalam = snapshot._ownFamilySalam
      .._peerFamilySalam = snapshot._peerFamilySalam
      .._guardianEnds = snapshot._guardianEnds;
    state._chapters.addAll({
      for (final entry in snapshot._chapters.entries)
        entry.key: _InsideChapter.detached(entry.value),
    });
    return state;
  }

  static const int answerLimit = 400;
  static const Duration reviewDuration = Duration(hours: 48);
  final String peerId, peerName;
  final bool readOnly;
  final bool Function() canAct;
  final bool Function() _hasOwnMain, _hasPeerMain, _canSimulate, _canMutate;
  final DateTime Function() _clock;
  final ZyraJourneyInsideRole Function() _role;
  final Map<int, _InsideChapter> _chapters = {};
  int _stage;
  bool _bio, _disposed = false;
  bool _ownSalam = false, _peerSalam = false;
  bool _ownReveal = false, _peerReveal = false;
  bool _ownBio = false, _peerBio = false;
  bool _ownBioContinue = false, _peerBioContinue = false;
  bool _guardianSalamBack = false;
  bool _guardianSalam = false,
      _ownFamilySalam = false,
      _peerFamilySalam = false;
  DateTime? _guardianEnds;

  int get stage => _stage;
  bool get bio => _bio;
  bool get active => !_disposed && canAct();
  bool get ownMainPresent => _hasOwnMain();
  bool get peerMainPresent => _hasPeerMain();
  bool get hasOwnMainGuardian => ownMainPresent;
  bool get hasPeerMainGuardian => peerMainPresent;
  String get title => bio
      ? 'Journey Bio'
      : stage == 3
      ? 'Meet the Guardians'
      : ZyraJourneyStages.all[stage - 1].label;
  bool get onHold => !ownMainPresent || !peerMainPresent;
  bool get _allowed => active && !readOnly && !onHold && _canMutate();
  bool get _seeker => _allowed && _role() == ZyraJourneyInsideRole.seeker;
  bool get _main => _allowed && _role() == ZyraJourneyInsideRole.mainGuardian;
  bool get _simulation => _allowed && _canSimulate();
  bool get isQuestionStage => stage >= 4 && stage <= 7;
  bool get ownSalamSent => _ownSalam;
  bool get peerSalamSent => _peerSalam;
  bool get ownCompatibilityRevealed => _ownReveal;
  bool get peerCompatibilityRevealed => _peerReveal;
  bool get ownBioShared => _ownBio;
  bool get peerBioShared => _peerBio;
  bool get ownBioContinued => _ownBioContinue;
  bool get peerBioContinued => _peerBioContinue;
  bool get guardianSalamSent => _guardianSalam;
  bool get guardianSalamBackSent => active && _guardianSalamBack;
  DateTime? get guardianSalamBackDeadline => stage == 3 ? _guardianEnds : null;
  bool get ownFamilyReplied => _ownFamilySalam;
  bool get peerFamilyReplied => _peerFamilySalam;
  bool get sentSalam => ownSalamSent;
  bool get peerSentSalam => peerSalamSent;
  bool get compatibilityChosen => ownCompatibilityRevealed;
  bool get peerCompatibilityChosen => peerCompatibilityRevealed;
  bool get bioShared => ownBioShared;
  bool get bioContinued => ownBioContinued;
  bool get guardianWaitComplete => guardianExchangeComplete;

  List<JourneyQuestion> get questions => switch (stage) {
    4 => JourneyQuestions.phase1,
    5 => JourneyQuestions.phase2,
    6 => JourneyQuestions.phase3,
    7 => JourneyQuestions.waliToSeeker,
    _ => const [],
  };
  List<JourneyQuestion> get familyQuestions =>
      stage == 7 ? JourneyQuestions.seekerToWali : const [];
  int get questionCount => questions.length;
  int get openedQuestionCount => questionCount + familyQuestions.length;
  _InsideChapter get _chapter =>
      _chapters.putIfAbsent(stage, () => _InsideChapter(questionCount));
  ZyraJourneyQuestionMode get questionMode =>
      isQuestionStage ? _chapter.mode : ZyraJourneyQuestionMode.intro;
  int get questionIndex => isQuestionStage ? _chapter.question : 0;
  int get openedQuestionIndex => isQuestionStage ? _chapter.openedQuestion : 0;
  bool get editingFromReview => isQuestionStage && _chapter.editing;
  bool get rereading => isQuestionStage && _chapter.rereading;
  bool get editingAnswer => editingFromReview;
  bool get readingAgain => rereading;
  List<String> get answers => isQuestionStage && _seeker
      ? List.unmodifiable(_chapter.answers)
      : const [];
  // The Main Guardian's four stage-7 answers never share the Seeker's draft,
  // writing mode or cursor. Only the current admitted Main may see this draft.
  ZyraJourneyQuestionMode get guardianQuestionMode => !_main || stage != 7
      ? ZyraJourneyQuestionMode.intro
      : familyReviewStarted
      ? ZyraJourneyQuestionMode.familyReview
      : allSealed
      ? ZyraJourneyQuestionMode.opened
      : ownMainSealed
      ? ZyraJourneyQuestionMode.sealed
      : _chapter.guardianMode;
  int get guardianQuestionIndex =>
      _main && stage == 7 ? _chapter.guardianQuestion : 0;
  bool get guardianEditingFromReview =>
      _main && stage == 7 && _chapter.guardianEditing;
  List<String> get guardianAnswers => _main && stage == 7
      ? List.unmodifiable(_chapter.guardianDraft)
      : const [];
  bool get allGuardianAnswered =>
      _main &&
      stage == 7 &&
      _chapter.guardianDraft.every((answer) => answer.trim().isNotEmpty);
  bool get allAnswered =>
      isQuestionStage && _chapter.answers.every((a) => a.trim().isNotEmpty);
  bool get ownSealed => isQuestionStage && _chapter.ownSealed;
  bool get peerSealed => isQuestionStage && _chapter.peerSealed;
  bool get ownMainSealed => isQuestionStage && _chapter.ownMainSealed;
  bool get peerMainSealed => isQuestionStage && _chapter.peerMainSealed;
  bool get allSealed =>
      ownSealed &&
      peerSealed &&
      (stage != 7 || ownMainSealed && peerMainSealed);
  bool get ownChapterClosed => isQuestionStage && _chapter.ownClosed;
  bool get peerChapterClosed => isQuestionStage && _chapter.peerClosed;
  bool get answersOpened => active && !onHold && allSealed;
  // No peer/family answer getter discloses content before the mutual seal.
  List<String> get openedOwnAnswers =>
      answersOpened ? List.unmodifiable(_chapter.answers) : const [];
  List<String> get openedPeerAnswers =>
      answersOpened ? List.unmodifiable(_chapter.peerAnswers) : const [];
  List<String> get openedOwnMainAnswers => answersOpened && stage == 7
      ? List.unmodifiable(_chapter.ownMainAnswers)
      : const [];
  List<String> get openedPeerMainAnswers => answersOpened && stage == 7
      ? List.unmodifiable(_chapter.peerMainAnswers)
      : const [];
  Map<int, ZyraJourneyPrivateNote> get privateNotes =>
      isQuestionStage && _seeker ? Map.unmodifiable(_chapter.notes) : const {};
  bool get familyPaused => isQuestionStage && _chapter.paused;
  bool get ownFamilyReviewed => isQuestionStage && _chapter.ownReviewed;
  bool get peerFamilyReviewed => isQuestionStage && _chapter.peerReviewed;
  bool get familyReviewStarted =>
      isQuestionStage && _chapter.reviewEnds != null;
  bool get reviewTimedOut =>
      familyReviewStarted && !_clock().isBefore(_chapter.reviewEnds!);
  bool get reviewComplete =>
      familyReviewStarted &&
      !familyPaused &&
      (ownFamilyReviewed && peerFamilyReviewed || reviewTimedOut);
  bool get sealed => ownSealed;
  bool get chapterClosed => ownChapterClosed;
  int get openedAnswerIndex => openedQuestionIndex;
  bool get reviewedByBoth => ownFamilyReviewed && peerFamilyReviewed;
  bool get reviewExpired => reviewTimedOut;
  int _hoursUntil(DateTime? end) {
    if (end == null) return 48;
    final remaining = end.difference(_clock()).inMicroseconds;
    return remaining <= 0
        ? 0
        : (remaining / Duration.microsecondsPerHour).ceil();
  }

  int get hoursLeft => stage == 3
      ? _hoursUntil(_guardianEnds)
      : isQuestionStage
      ? _hoursUntil(_chapter.reviewEnds)
      : 0;
  bool get guardianExchangeComplete =>
      stage == 3 && (_ownFamilySalam && _peerFamilySalam || hoursLeft == 0);
  bool get stageReady => switch (stage) {
    1 => _ownSalam && _peerSalam,
    2 when !bio => _ownReveal && _peerReveal,
    2 => _ownBio && _peerBio && _ownBioContinue && _peerBioContinue,
    3 => guardianExchangeComplete,
    >= 4 && <= 7 =>
      questionMode == ZyraJourneyQuestionMode.familyReview && reviewComplete,
    _ => false,
  };

  bool _change(bool permitted, VoidCallback action) {
    if (!permitted) return false;
    action();
    notifyListeners();
    return true;
  }

  bool sendSalam() => _change(_seeker && stage == 1 && !_ownSalam, () {
    _ownSalam = true;
  });
  bool simulatePeerSalam() =>
      _change(_simulation && stage == 1 && !_peerSalam, () {
        _peerSalam = true;
      });
  bool revealCompatibility() =>
      _change(_seeker && stage == 2 && !bio && !_ownReveal, () {
        _ownReveal = true;
      });
  bool simulatePeerReveal() =>
      _change(_simulation && stage == 2 && !bio && !_peerReveal, () {
        _peerReveal = true;
      });
  bool shareBio() => _change(_seeker && stage == 2 && bio && !_ownBio, () {
    _ownBio = true;
  });
  bool simulatePeerBioShare() =>
      _change(_simulation && stage == 2 && bio && !_peerBio, () {
        _peerBio = true;
      });
  bool continueBio() => _change(
    _seeker && stage == 2 && bio && _ownBio && _peerBio && !_ownBioContinue,
    () => _ownBioContinue = true,
  );
  bool simulatePeerBioContinue() => _change(
    _simulation &&
        stage == 2 &&
        bio &&
        _ownBio &&
        _peerBio &&
        !_peerBioContinue,
    () => _peerBioContinue = true,
  );
  bool sendGuardianSalam() =>
      _change(_seeker && stage == 3 && !_guardianSalam, () {
        _guardianSalam = true;
      });
  // This local preview has one Guardian viewer. The host rechecks that
  // viewer's current per-attempt View access through canAct on every call.
  bool sendSalamBack() => _change(
    _allowed &&
        _role() != ZyraJourneyInsideRole.seeker &&
        stage == 3 &&
        hoursLeft > 0 &&
        !_guardianSalamBack,
    () {
      _guardianSalamBack = true;
      _ownFamilySalam = true;
    },
  );
  bool simulateFamilySalam({required bool ownFamily}) => _change(
    _simulation &&
        stage == 3 &&
        (ownFamily ? !_ownFamilySalam : _guardianSalam && !_peerFamilySalam),
    () {
      if (ownFamily) {
        _ownFamilySalam = true;
      } else {
        _peerFamilySalam = true;
      }
    },
  );

  bool continueStage() => _change(_seeker && stageReady, () {
    if (stage == 2 && !bio) {
      _bio = true;
      return;
    }
    _bio = false;
    _stage += 1;
    if (stage == 3) _guardianEnds = _clock().add(reviewDuration);
  });

  bool beginQuestions() => _change(
    _seeker &&
        isQuestionStage &&
        !ownSealed &&
        questionMode == ZyraJourneyQuestionMode.intro,
    () {
      final unanswered = _chapter.answers.indexWhere((a) => a.trim().isEmpty);
      _chapter.question = unanswered < 0 ? 0 : unanswered;
      _chapter.mode = unanswered < 0
          ? ZyraJourneyQuestionMode.review
          : ZyraJourneyQuestionMode.writing;
    },
  );
  bool answerQuestion(String answer) => _change(
    _seeker &&
        isQuestionStage &&
        !ownSealed &&
        questionMode == ZyraJourneyQuestionMode.writing &&
        answer.runes.length <= answerLimit,
    () => _chapter.answers[questionIndex] = answer,
  );
  bool nextQuestion() => _change(
    _seeker &&
        isQuestionStage &&
        !ownSealed &&
        questionMode == ZyraJourneyQuestionMode.writing &&
        _chapter.answers[questionIndex].trim().isNotEmpty,
    () {
      if (_chapter.editing || questionIndex == questionCount - 1) {
        _chapter.editing = false;
        _chapter.mode = ZyraJourneyQuestionMode.review;
      } else {
        _chapter.question += 1;
      }
    },
  );
  bool previousQuestion() => _change(
    _seeker &&
        isQuestionStage &&
        !ownSealed &&
        questionMode == ZyraJourneyQuestionMode.writing,
    () {
      if (_chapter.editing) {
        _chapter.editing = false;
        _chapter.mode = ZyraJourneyQuestionMode.review;
      } else if (questionIndex > 0) {
        _chapter.question -= 1;
      } else {
        _chapter.mode = ZyraJourneyQuestionMode.intro;
      }
    },
  );
  bool goToQuestion(int index) => _change(
    _seeker &&
        isQuestionStage &&
        !ownSealed &&
        questionMode == ZyraJourneyQuestionMode.review &&
        index >= 0 &&
        index < questionCount,
    () {
      _chapter.question = index;
      _chapter.editing = true;
      _chapter.mode = ZyraJourneyQuestionMode.writing;
    },
  );
  void _openIfReady() {
    if (allSealed && !familyReviewStarted) {
      _chapter.mode = ZyraJourneyQuestionMode.opened;
      _chapter.openedQuestion = 0;
    }
  }

  bool sealAnswers() => _change(
    _seeker &&
        isQuestionStage &&
        allAnswered &&
        !ownSealed &&
        questionMode == ZyraJourneyQuestionMode.review,
    () {
      _chapter.ownSealed = true;
      _chapter.mode = ZyraJourneyQuestionMode.sealed;
      _openIfReady();
    },
  );
  bool beginGuardianQuestions() => _change(
    _main &&
        stage == 7 &&
        !ownMainSealed &&
        guardianQuestionMode == ZyraJourneyQuestionMode.intro,
    () {
      final unanswered = _chapter.guardianDraft.indexWhere(
        (answer) => answer.trim().isEmpty,
      );
      _chapter.guardianQuestion = unanswered < 0 ? 0 : unanswered;
      _chapter.guardianMode = unanswered < 0
          ? ZyraJourneyQuestionMode.review
          : ZyraJourneyQuestionMode.writing;
    },
  );
  bool answerGuardianQuestion(String answer) => _change(
    _main &&
        stage == 7 &&
        !ownMainSealed &&
        guardianQuestionMode == ZyraJourneyQuestionMode.writing &&
        answer.runes.length <= answerLimit,
    () => _chapter.guardianDraft[guardianQuestionIndex] = answer,
  );
  bool nextGuardianQuestion() => _change(
    _main &&
        stage == 7 &&
        !ownMainSealed &&
        guardianQuestionMode == ZyraJourneyQuestionMode.writing &&
        _chapter.guardianDraft[guardianQuestionIndex].trim().isNotEmpty,
    () {
      if (_chapter.guardianEditing ||
          guardianQuestionIndex == familyQuestions.length - 1) {
        _chapter.guardianEditing = false;
        _chapter.guardianMode = ZyraJourneyQuestionMode.review;
      } else {
        _chapter.guardianQuestion += 1;
      }
    },
  );
  bool previousGuardianQuestion() => _change(
    _main &&
        stage == 7 &&
        !ownMainSealed &&
        guardianQuestionMode == ZyraJourneyQuestionMode.writing,
    () {
      if (_chapter.guardianEditing) {
        _chapter.guardianEditing = false;
        _chapter.guardianMode = ZyraJourneyQuestionMode.review;
      } else if (guardianQuestionIndex > 0) {
        _chapter.guardianQuestion -= 1;
      } else {
        _chapter.guardianMode = ZyraJourneyQuestionMode.intro;
      }
    },
  );
  bool goToGuardianQuestion(int index) => _change(
    _main &&
        stage == 7 &&
        !ownMainSealed &&
        guardianQuestionMode == ZyraJourneyQuestionMode.review &&
        index >= 0 &&
        index < familyQuestions.length,
    () {
      _chapter.guardianQuestion = index;
      _chapter.guardianEditing = true;
      _chapter.guardianMode = ZyraJourneyQuestionMode.writing;
    },
  );
  bool sealGuardianAnswers() => _change(
    _main &&
        stage == 7 &&
        !ownMainSealed &&
        allGuardianAnswered &&
        guardianQuestionMode == ZyraJourneyQuestionMode.review,
    () {
      _chapter.ownMainAnswers = List.of(_chapter.guardianDraft);
      _chapter.ownMainSealed = true;
      _chapter.guardianMode = ZyraJourneyQuestionMode.sealed;
      _openIfReady();
    },
  );
  bool simulateOwnSeal({required List<String> answers}) => _change(
    _simulation &&
        isQuestionStage &&
        !ownSealed &&
        _validSimulatedAnswers(answers, questionCount),
    () {
      _chapter.answers.setAll(0, answers);
      _chapter.ownSealed = true;
      _chapter.mode = ZyraJourneyQuestionMode.sealed;
      _openIfReady();
    },
  );
  bool _validSimulatedAnswers(List<String>? answers, int count) =>
      answers == null ||
      answers.length == count &&
          answers.every(
            (a) => a.trim().isNotEmpty && a.runes.length <= answerLimit,
          );
  bool simulatePeerSeal({List<String>? answers}) => _change(
    _simulation &&
        isQuestionStage &&
        !peerSealed &&
        _validSimulatedAnswers(answers, questionCount),
    () {
      _chapter.peerSealed = true;
      _chapter.peerAnswers = List.of(answers ?? const []);
      _openIfReady();
    },
  );
  bool _simulateMainSeal(bool ownFamily, List<String>? answers) => _change(
    _simulation &&
        stage == 7 &&
        !(ownFamily ? ownMainSealed : peerMainSealed) &&
        _validSimulatedAnswers(answers, familyQuestions.length),
    () {
      if (ownFamily) {
        _chapter.ownMainSealed = true;
        _chapter.ownMainAnswers = List.of(answers ?? const []);
      } else {
        _chapter.peerMainSealed = true;
        _chapter.peerMainAnswers = List.of(answers ?? const []);
      }
      _openIfReady();
    },
  );
  bool simulateOwnMainSeal({List<String>? answers}) =>
      _simulateMainSeal(true, answers);
  bool simulatePeerMainSeal({List<String>? answers}) =>
      _simulateMainSeal(false, answers);
  bool nextOpenedAnswer() => _change(
    _seeker &&
        questionMode == ZyraJourneyQuestionMode.opened &&
        answersOpened &&
        (!ownChapterClosed || rereading) &&
        openedQuestionIndex < openedQuestionCount - 1,
    () => _chapter.openedQuestion += 1,
  );
  bool previousOpenedAnswer() => _change(
    _seeker &&
        questionMode == ZyraJourneyQuestionMode.opened &&
        answersOpened &&
        openedQuestionIndex > 0,
    () => _chapter.openedQuestion -= 1,
  );
  bool setPrivateNote(ZyraJourneyPrivateNote note) => _change(
    _seeker && questionMode == ZyraJourneyQuestionMode.opened && answersOpened,
    () {
      if (_chapter.notes[openedQuestionIndex] == note) {
        _chapter.notes.remove(openedQuestionIndex);
      } else {
        _chapter.notes[openedQuestionIndex] = note;
      }
    },
  );
  void _beginFamilyReviewIfReady() {
    if (ownChapterClosed && peerChapterClosed && !familyReviewStarted) {
      _chapter.reviewEnds = _clock().add(reviewDuration);
      _chapter.mode = ZyraJourneyQuestionMode.familyReview;
    }
  }

  bool closeChapter() => _change(
    _seeker &&
        questionMode == ZyraJourneyQuestionMode.opened &&
        answersOpened &&
        !rereading &&
        !ownChapterClosed &&
        openedQuestionIndex == openedQuestionCount - 1,
    () {
      _chapter.ownClosed = true;
      _beginFamilyReviewIfReady();
    },
  );
  bool simulateOwnCloseChapter() => _change(
    _simulation && isQuestionStage && answersOpened && !ownChapterClosed,
    () {
      _chapter.ownClosed = true;
      _beginFamilyReviewIfReady();
    },
  );
  bool simulatePeerCloseChapter() => _change(
    _simulation && isQuestionStage && answersOpened && !peerChapterClosed,
    () {
      _chapter.peerClosed = true;
      _beginFamilyReviewIfReady();
    },
  );
  bool _reviewChoice(bool allowed, bool ownFamily, bool pause) => _change(
    allowed && familyReviewStarted && !reviewComplete && !familyPaused,
    () {
      if (pause) {
        _chapter.paused = true;
      } else if (ownFamily) {
        _chapter.ownReviewed = true;
      } else {
        _chapter.peerReviewed = true;
      }
    },
  );
  bool applyFamilyReviewChoice({
    required bool ownFamily,
    required bool pause,
  }) => _reviewChoice(_main && ownFamily, ownFamily, pause);
  bool simulateFamilyReviewChoice({
    required bool ownFamily,
    required bool pause,
  }) => _reviewChoice(_simulation, ownFamily, pause);
  bool _reopenReview(bool allowed) =>
      _change(allowed && familyReviewStarted && familyPaused, () {
        _chapter.paused = false;
        _chapter.ownReviewed = false;
        _chapter.peerReviewed = false;
        _chapter.reviewEnds = _clock().add(reviewDuration);
      });
  bool reopenFamilyReview() => _reopenReview(_main);
  bool simulateReopenFamilyReview() => _reopenReview(_simulation);
  bool readAnswersAgain() => _change(
    _seeker &&
        questionMode == ZyraJourneyQuestionMode.familyReview &&
        answersOpened,
    () {
      _chapter.rereading = true;
      _chapter.openedQuestion = 0;
      _chapter.mode = ZyraJourneyQuestionMode.opened;
    },
  );
  bool backToFamilyReview() => _change(_seeker && rereading, () {
    _chapter.rereading = false;
    _chapter.mode = ZyraJourneyQuestionMode.familyReview;
  });
  bool simulate48HoursPassed() => _change(
    _simulation &&
        (stage == 3 ||
            isQuestionStage &&
                familyReviewStarted &&
                !familyPaused &&
                !reviewComplete),
    () {
      if (stage == 3) {
        _guardianEnds = _clock();
      } else {
        _chapter.reviewEnds = _clock();
      }
    },
  );
  bool tick() => _change(_allowed, () {});

  ZyraJourneyInsideSnapshot snapshot() {
    if (!active) {
      throw StateError('The preview attempt no longer owns this state.');
    }
    return ZyraJourneyInsideSnapshot._(this);
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
