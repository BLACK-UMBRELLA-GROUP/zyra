part of 'zyra_one_journey_inside_page.dart';

// LOCK53 part2: the Guardian projection of the same attempt and shared scene.
// Reader cursors belong to this presentation; they never move Seeker answers.
extension _GuardianInsidePresentation on _InsidePageState {
  Widget _guardianTitleCard(BuildContext context) {
    final card = IgnorePointer(
      key: const ValueKey('guardian_inside_title'),
      child: ColoredBox(
        color: const Color(0xFFF8F1E4),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                text('$_gOwn’s Journey with $name', ZyraText.title()),
                help(
                  _gMain
                      ? 'You are with $_gOwn as his Main Guardian.'
                      : '$_gOwn has shared this Journey with you.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (MediaQuery.disableAnimationsOf(context)) return card;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: const Duration(milliseconds: 1800),
      curve: const Interval(.75, 1, curve: Curves.easeOut),
      builder: (context, value, child) => Opacity(opacity: value, child: child),
      child: card,
    );
  }

  bool get _gMain => widget.guardianMain;
  bool get _gWrite => !widget.guardianBasic && widget.guardianChat;
  String get _gOwn => widget.ownName;
  String get _gFoot => _gMain
      ? 'You are $_gOwn’s Main Guardian${widget.guardianBasic ? ' · view only' : ''}.'
      : '$_gOwn shared this Journey with you · ${_gWrite ? 'view and chat' : 'view only'}.';
  bool get _gWriting =>
      s.stage == 7 &&
      _gMain &&
      !s.ownMainSealed &&
      s.guardianQuestionMode == ZyraJourneyQuestionMode.writing;
  bool get _gReviewing =>
      s.stage == 7 &&
      _gMain &&
      !s.ownMainSealed &&
      s.guardianQuestionMode == ZyraJourneyQuestionMode.review;

  Widget guardianScene(BuildContext context) {
    final ended = widget.endedSummary;
    final reading = _guardianReading != null && s.answersOpened;
    final noPair = reading || _gWriting || _gReviewing;
    return DecoratedBox(
      key: const ValueKey('inside_journey_scene'),
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topCenter,
          radius: 1.2,
          colors: [Color(0xFFFFFBF3), Color(0xFFF8F1E4), Color(0xFFF1E7D6)],
          stops: [0, .46, 1],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          math.max(54, MediaQuery.paddingOf(context).top),
          20,
          math.max(26, MediaQuery.paddingOf(context).bottom),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 40,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  circle(
                    Icons.close,
                    widget.onLeave,
                    'Leave Journey',
                    key: 'inside_leave',
                  ),
                  circle(
                    Icons.more_horiz,
                    () {
                      _guardianOptions = true;
                      readers();
                    },
                    'Journey options',
                    key: 'inside_options',
                  ),
                ],
              ),
            ),
            if (s.stage == 8 && ended == null && !s.onHold)
              Expanded(child: _gConversation())
            else ...[
              if (!noPair || s.onHold) pair(),
              stageLine(),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: noPair ? 18 : 14),
                  child: _gWriting && !s.onHold
                      ? _gQuestionWriting()
                      : _gReviewing && !s.onHold
                      ? _gQuestionReview()
                      : LayoutBuilder(
                          builder: (context, box) => SingleChildScrollView(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: box.maxHeight,
                              ),
                              child: Column(
                                mainAxisAlignment: reading
                                    ? MainAxisAlignment.start
                                    : MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: ended != null
                                    ? _gEndedBody()
                                    : s.onHold
                                    ? _gHold()
                                    : reading
                                    ? _gReader()
                                    : _gBody(),
                              ),
                            ),
                          ),
                        ),
                ),
              ),
              _gButton(),
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      size: 14,
                      color: _InsidePageState.gold,
                    ),
                    const SizedBox(width: 7),
                    Flexible(
                      child: text(
                        ended != null
                            ? 'Main Guardians always see ended Journeys, in My ZYRA.'
                            : reading
                            ? 'You read these as $_gOwn’s Guardian. Only $_gOwn and $name add private notes.'
                            : _gFoot,
                        ZyraText.detail(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _gHold() => [
    heading('Waiting for ${s.ownMainPresent ? name : _gOwn}’s Main Guardian.'),
    help(
      'This Journey is on hold until ${s.ownMainPresent ? name : _gOwn} has a Main Guardian.',
    ),
    const SizedBox(height: 20),
    panel([
      cap(
        '${(s.ownMainPresent ? name : _gOwn).toUpperCase()}’S GUARDIANS',
        align: TextAlign.left,
      ),
      row('No Main Guardian', divider: false),
    ]),
  ];
  List<Widget> _gEndedBody() {
    final end = widget.endedSummary!;
    return [
      heading('$_gOwn’s Journey with $name has ended.'),
      help('It is now read-only. $_gOwn’s Journey place is free again.'),
      const SizedBox(height: 20),
      panel([
        cap('HOW IT ENDED', align: TextAlign.left),
        row(
          'Ended by',
          status: end.endedBy,
          icon: Icons.person_outline,
          divider: false,
        ),
        row('Reason', status: end.reason, icon: Icons.help_outline),
        row('Journey', status: end.dates, icon: Icons.history),
        row(
          'Reached',
          status: 'Stage ${end.stage} · ${end.stageName}',
          icon: Icons.flag_outlined,
        ),
      ]),
    ];
  }

  List<Widget> _gBody() {
    if (s.stage == 1) {
      return [
        heading(
          s.stageReady
              ? '$_gOwn and $name have exchanged Salam.'
              : s.sentSalam
              ? '$_gOwn has sent Salam.'
              : '$_gOwn and $name begin with Salam.',
        ),
        help(
          s.stageReady
              ? 'Compatibility is next.'
              : s.sentSalam
              ? 'When $name sends hers, they move on to Compatibility.'
              : 'Each sends a greeting. When both have, the Journey moves on to Compatibility.',
        ),
        const SizedBox(height: 22),
        if (s.sentSalam) ...[greeting(false, sent: true)],
        if (s.peerSentSalam) ...[
          const SizedBox(height: 8),
          greeting(true, sent: true),
        ],
      ];
    }
    if (s.stage == 2 && !s.bio) {
      final both = widget.guardianScoreAvailable;
      return [
        heading(
          both
              ? '$_gOwn and $name'
              : s.compatibilityChosen
              ? '$_gOwn has chosen to reveal.'
              : 'Compatibility reveal.',
        ),
        if (both) ...[
          const SizedBox(height: 6),
          cap('OVERALL COMPATIBILITY'),
          const SizedBox(height: 20),
          strongestAreasPanel(),
          if (widget.guardianScoreAvailable)
            TextButton(
              key: widget.guardianCompatibilityActionKey == null
                  ? null
                  : ValueKey(widget.guardianCompatibilityActionKey!),
              onPressed: canInteract ? widget.onCompatibility : null,
              child: const Text('See every area ›'),
            ),
        ] else
          help(
            s.compatibilityChosen
                ? 'The score appears for everyone when $name chooses too.'
                : '$_gOwn and $name each choose to reveal. You see the score once both have.',
          ),
      ];
    }
    if (s.stage == 2) {
      final both = s.bioShared && s.peerBioShared;
      return [
        heading(
          both
              ? 'Their Journey Bios are open.'
              : s.bioShared
              ? '$_gOwn has shared his Journey Bio.'
              : '$_gOwn and $name share their Journey Bios.',
        ),
        help(
          both
              ? 'Meet the Guardians is next. That is where you come in.'
              : s.bioShared
              ? 'When $name shares hers, they read each other’s.'
              : 'Each chooses to share. They read each other’s only when both have.',
        ),
        SizedBox(height: both ? 6 : 22),
        if (both) ...[
          cap('${name.toUpperCase()}’S JOURNEY BIO'),
          const SizedBox(height: 12),
          text(
            '“I value faith, family and a peaceful home. I am looking for a marriage built on kindness, honesty and teamwork.”',
            ZyraText.smallTitle().copyWith(height: 1.5),
          ),
        ] else
          panel([
            cap('WHAT’S IN A JOURNEY BIO', align: TextAlign.left),
            row('Work and education', icon: Icons.subject, divider: false),
            row('Family and marriage', icon: Icons.diversity_3),
            row('Practical life', icon: Icons.home_outlined),
            row('Photos and video', icon: Icons.photo_camera_outlined),
          ]),
      ];
    }
    if (s.stage == 3) {
      return [
        heading(
          s.guardianExchangeComplete
              ? 'Both families have exchanged Salam.'
              : s.guardianSalamBackSent
              ? 'Your Salam is with $name.'
              : '$name sent Salam to your family.',
        ),
        help(
          s.guardianExchangeComplete
              ? 'Faith & Values is next.'
              : s.guardianSalamBackSent
              ? 'The Journey moves on when both families have replied, or when the 48 hours end.'
              : 'You can send Salam back in the next 48 hours, if you wish. The Journey moves on either way.',
          top: 6,
        ),
        const SizedBox(height: 12),
        guardianPanel(
          '${_gOwn.toUpperCase()}’S GUARDIANS',
          widget.ownGuardians,
          replied: s.guardianSalamBackSent,
          note: '$name sent Salam',
        ),
        const SizedBox(height: 8),
        guardianPanel(
          '${name.toUpperCase()}’S GUARDIANS',
          widget.peerGuardians,
          replied: s.peerFamilyReplied,
          note: '$_gOwn sent Salam',
        ),
      ];
    }
    if (s.familyReviewStarted) return _gFamilyReview();
    final family = s.stage == 7;
    if (s.answersOpened) {
      return [
        heading(
          family ? 'All the answers are open.' : 'Their answers are open.',
        ),
        help(
          family
              ? '$_gOwn, $name and both families read both exchanges together. Then your families review.'
              : '$_gOwn and $name are reading them together. When they close the chapter, the Family Review begins.',
        ),
      ];
    }
    if (family && s.ownMainSealed) {
      return [
        heading(
          _gMain
              ? 'Your answers are sealed.'
              : '${widget.ownMainName}’s answers are sealed.',
        ),
        help(
          'Everyone opens them together once all four have finished. There is no clock on this.',
        ),
        const SizedBox(height: 20),
        panel([
          cap('WHO HAS FINISHED', align: TextAlign.left),
          row(
            _gMain ? 'You' : '${widget.ownMainName} · $_gOwn’s Main Guardian',
            status: 'Sealed',
            divider: false,
          ),
          row(
            _gOwn,
            status: s.ownSealed ? 'Sealed' : 'Still writing',
            icon: Icons.person_outline,
          ),
          row(
            name,
            status: s.peerSealed ? 'Sealed' : 'Still writing',
            icon: Icons.person_outline,
          ),
          row(
            '${widget.peerMainName} · $name’s Main Guardian',
            status: s.peerMainSealed ? 'Sealed' : 'Still writing',
          ),
        ]),
      ];
    }
    if (!family && s.ownSealed) {
      return [
        heading('$_gOwn has sealed his answers.'),
        help(
          '$name is still writing. They open them together when she finishes. There is no clock on this.',
        ),
      ];
    }
    return [
      heading('$stageTitle.'),
      help(
        '“${ZyraInsideContent.guidingPrompt(s.stage)}” ${family ? '$_gOwn and $name answer four questions from each other’s family. You answer four from $name.' : '$_gOwn and $name answer ${s.questionCount == 8 ? 'eight' : 'seven'} questions each, privately.'}',
      ),
      const SizedBox(height: 20),
      panel([
        cap('HOW THIS STAGE WORKS', align: TextAlign.left),
        if (family) ...[
          row(
            '${_gMain ? 'You answer' : '${widget.ownMainName} answers'} 4 questions from $name',
            icon: Icons.subject,
            divider: false,
          ),
          row(
            '$_gOwn answers 4 from $name’s family',
            icon: Icons.send_outlined,
          ),
          row('$name and her family do the same', icon: Icons.diversity_3),
        ] else
          row(
            '$_gOwn and $name answer privately',
            icon: Icons.subject,
            divider: false,
          ),
        row(
          'Answers stay sealed until ${family ? 'all four have' : 'both have'} finished',
          icon: Icons.lock_outline,
        ),
        row('Then you can read them', icon: Icons.format_list_bulleted),
        row(
          'Then ${_gMain ? 'you have' : 'the Main Guardians have'} 48 hours to review',
          icon: Icons.shield_outlined,
        ),
      ]),
    ];
  }

  List<Widget> _gFamilyReview() => [
    heading(
      s.reviewComplete
          ? 'Your families have reviewed.'
          : s.familyPaused
          ? _gMain
                ? 'You paused the Family Review.'
                : 'The families are taking more time.'
          : 'Family Review.',
    ),
    help(
      s.reviewComplete
          ? '${ZyraInsideContent.nextStageName(s.stage)} is next.'
          : s.familyPaused
          ? '$_gOwn and $name stay on $stageTitle. They are told their families are taking more time.${_gMain ? ' Reopen the review when your families have spoken; it runs for a fresh 48 hours.' : ''}'
          : _gMain
          ? s.ownFamilyReviewed
                ? 'You chose Continue. If $name’s family does not pause, the Journey moves on to ${ZyraInsideContent.nextStageName(s.stage)}.'
                : '$stageTitle is complete. You have ${s.hoursLeft} hours to continue or pause. If you do nothing, the Journey moves on to ${ZyraInsideContent.nextStageName(s.stage)}.'
          : '${widget.ownMainName} and ${widget.peerMainName} have ${s.hoursLeft} hours to continue or pause. If no one pauses, the Journey moves on to ${ZyraInsideContent.nextStageName(s.stage)}.',
    ),
    const SizedBox(height: 20),
    panel([
      cap('FAMILY REVIEW', align: TextAlign.left),
      row(
        s.reviewComplete
            ? 'Review complete'
            : s.familyPaused
            ? 'Paused'
            : '${s.hoursLeft} hours left',
        icon: Icons.history,
        divider: false,
      ),
      row(
        '${_gMain ? 'You' : widget.ownMainName} · $_gOwn’s Main Guardian',
        status: s.reviewComplete || s.ownFamilyReviewed
            ? 'Continued'
            : s.familyPaused
            ? 'Paused'
            : 'Reviewing',
      ),
      row(
        '${widget.peerMainName} · $name’s Main Guardian',
        status: s.reviewComplete
            ? 'Continued'
            : s.familyPaused
            ? ''
            : 'Reviewing',
      ),
    ]),
    link(
      s.stage == 7 ? 'Read the answers again ›' : 'Read their answers ›',
      _gStartReading,
      key: 'guardian_inside_read',
    ),
  ];

  void _gStartReading() {
    if (canInteract && s.answersOpened) {
      updatePresentation(() => _guardianReading = 0);
    }
  }

  List<Widget> _gReader() {
    final i = _guardianReading!;
    final family = s.stage == 7 && i >= s.questionCount;
    final index = family ? i - s.questionCount : i;
    final q = family
        ? ZyraInsideContent.familyResponses[index]
        : ZyraInsideContent.questions(s.stage)[index];
    final own = family ? s.openedOwnMainAnswers : s.openedOwnAnswers;
    final peer = family ? s.openedPeerMainAnswers : s.openedPeerAnswers;
    return [
      cap(
        '${stageTitle.toUpperCase()} · ${i + 1} OF ${s.openedQuestionCount}',
        location: true,
      ),
      const SizedBox(height: 8),
      text(
        q.questionText(child: 'son or daughter'),
        ZyraText.smallTitle().copyWith(height: 1.3),
      ),
      const SizedBox(height: 14),
      answerPanel(
        family
            ? '${widget.peerMainName.toUpperCase()} · TO ${_gOwn.toUpperCase()}'
            : _gOwn.toUpperCase(),
        index < (family ? peer : own).length
            ? (family ? peer : own)[index]
            : '',
      ),
      const SizedBox(height: 8),
      answerPanel(
        family
            ? '${widget.guardianOwnMainAuthor ? 'YOU' : widget.guardianAnswerAuthorName.toUpperCase()} · TO ${name.toUpperCase()}'
            : name.toUpperCase(),
        index < (family ? own : peer).length
            ? (family ? own : peer)[index]
            : '',
      ),
    ];
  }

  Widget _gButton() {
    if (widget.endedSummary != null) {
      return button('Back to Journeys', () {
        widget.onLeave();
        return true;
      });
    }
    if (s.onHold) {
      return button(
        'Waiting for ${s.ownMainPresent ? name : _gOwn}’s Main Guardian',
        null,
      );
    }
    final reading = _guardianReading;
    if (reading != null && s.answersOpened) {
      final count = s.openedQuestionCount;
      return Row(
        children: [
          circle(
            Icons.arrow_back,
            () {
              if (canInteract) {
                updatePresentation(
                  () => _guardianReading = reading == 0 ? null : reading - 1,
                );
              }
            },
            reading == 0 ? 'Back' : 'Previous',
            size: 52,
            key: 'guardian_inside_reader_back',
          ),
          const SizedBox(width: 10),
          Expanded(
            child: button(
              reading < count - 1
                  ? 'Next · ${reading + 2} of ${s.openedQuestionCount}'
                  : 'Done reading',
              () {
                updatePresentation(
                  () => _guardianReading = reading < count - 1
                      ? reading + 1
                      : null,
                );
                return true;
              },
            ),
          ),
        ],
      );
    }
    if (_gWriting) {
      return Row(
        children: [
          circle(
            Icons.arrow_back,
            () => act(s.previousGuardianQuestion),
            'Previous question',
            size: 52,
            key: 'guardian_inside_question_back',
          ),
          const SizedBox(width: 10),
          Expanded(
            child: button(
              s.guardianEditingFromReview
                  ? 'Save answer'
                  : s.guardianQuestionIndex == 3
                  ? 'Review my answers'
                  : 'Next · Question ${s.guardianQuestionIndex + 2} of 4',
              s.guardianAnswers[s.guardianQuestionIndex].trim().isEmpty
                  ? null
                  : s.nextGuardianQuestion,
            ),
          ),
        ],
      );
    }
    if (_gReviewing) {
      return button(
        'Seal my answers',
        s.allGuardianAnswered ? s.sealGuardianAnswers : null,
      );
    }
    if (s.familyReviewStarted) {
      if (s.reviewComplete) {
        return button(
          '${ZyraInsideContent.nextStageName(s.stage)} is next',
          null,
        );
      }
      if (!_gMain) {
        return button(
          s.familyPaused
              ? 'Family Review paused'
              : 'Moves on in ${s.hoursLeft} hours',
          null,
        );
      }
      if (s.familyPaused) {
        return button('Reopen the review', s.reopenFamilyReview);
      }
      if (s.ownFamilyReviewed || s.reviewComplete) {
        return button('Moves on in ${s.hoursLeft} hours', null);
      }
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              key: const ValueKey('guardian_inside_pause'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 52),
                foregroundColor: _InsidePageState.gold,
              ),
              onPressed: () => act(
                () => s.applyFamilyReviewChoice(ownFamily: true, pause: true),
              ),
              child: const Text('Pause'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: button(
              'Continue',
              () => s.applyFamilyReviewChoice(ownFamily: true, pause: false),
            ),
          ),
        ],
      );
    }
    if (s.isQuestionStage && s.answersOpened) {
      return button('Read their answers', () {
        _gStartReading();
        return true;
      });
    }
    if (s.stage == 7 && _gMain && !s.ownMainSealed) {
      return button('Begin your questions', s.beginGuardianQuestions);
    }
    if (s.stage == 3) {
      return button(
        s.guardianExchangeComplete
            ? 'Faith & Values is next'
            : s.guardianSalamBackSent
            ? 'Salam sent'
            : 'Send Salam back to $name',
        !s.guardianExchangeComplete && !s.guardianSalamBackSent
            ? s.sendSalamBack
            : null,
      );
    }
    return button(
      s.stage == 1
          ? s.stageReady
                ? 'Compatibility is next'
                : 'Waiting for ${s.sentSalam ? name : '$_gOwn and $name'}'
          : s.stage == 2
          ? s.bio
                ? s.bioShared && s.peerBioShared
                      ? 'Meet the Guardians is next'
                      : 'Waiting for ${s.bioShared ? name : '$_gOwn and $name'}'
                : s.compatibilityChosen && s.peerCompatibilityChosen
                ? 'Journey Bio is next'
                : 'Waiting for ${s.compatibilityChosen ? name : '$_gOwn and $name'}'
          : s.stage == 7
          ? s.ownMainSealed
                ? 'Waiting for everyone'
                : 'Waiting for ${widget.ownMainName}, $_gOwn and $name'
          : 'Answers are sealed until both finish',
      null,
    );
  }

  Widget _gQuestionWriting() => questionWriting(0);

  Widget _gQuestionReview() => questionReview();

  Widget _gConversation() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          SizedBox(
            width: 76,
            height: 44,
            child: Stack(
              children: [
                portrait(widget.ownPhoto, 44, false),
                Positioned(
                  left: 32,
                  child: portrait(widget.peerPhoto, 44, false),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                text(
                  '$_gOwn & $name',
                  ZyraText.smallTitle(),
                  align: TextAlign.left,
                ),
                text(
                  'STAGE 8 OF 8 · OPEN CONVERSATION',
                  ZyraText.label(color: _InsidePageState.gold),
                  align: TextAlign.left,
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      bar(),
      Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 4),
        child: OutlinedButton(
          key: const ValueKey('inside_who_can_read'),
          onPressed: () {
            _guardianOptions = false;
            readers();
          },
          style: OutlinedButton.styleFrom(
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            side: BorderSide(color: ZyraColors.edgeSoftGold),
            backgroundColor: ZyraColors.highlightSurface,
            textStyle: ZyraText.detail().copyWith(letterSpacing: 0),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.shield_outlined,
                size: 14,
                color: _InsidePageState.gold,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: text(
                  _gWrite
                      ? 'You can read and write here'
                      : 'You can read this conversation',
                  ZyraText.detail(),
                ),
              ),
              const Icon(
                Icons.chevron_right,
                size: 14,
                color: _InsidePageState.gold,
              ),
            ],
          ),
        ),
      ),
      Expanded(
        child: SingleChildScrollView(
          reverse: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              cap('CONVERSATION STARTED · TODAY'),
              for (var i = 0; i < widget.messages.length; i++) ...[
                if (i == 0 ||
                    widget.messages[i - 1].author != widget.messages[i].author)
                  text(
                    widget.messages[i].mine
                        ? 'You'
                        : widget.messages[i].author ?? name,
                    ZyraText.label(),
                    align: widget.messages[i].mine
                        ? TextAlign.right
                        : TextAlign.left,
                  ),
                messageBubble(widget.messages[i], seen: false),
              ],
            ],
          ),
        ),
      ),
      if (_gWrite)
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('inside_message'),
                controller: _message,
                style: ZyraText.mainText(),
                decoration: InputDecoration(
                  hintText: 'Message $_gOwn and $name',
                  filled: true,
                  fillColor: ZyraColors.highlightSurface,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(99),
                    borderSide: BorderSide(color: ZyraColors.edgeSoftGold),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(99),
                    borderSide: BorderSide(color: ZyraColors.edgeGold),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            IconButton(
              key: const ValueKey('inside_send'),
              style: IconButton.styleFrom(
                minimumSize: const Size(48, 48),
                backgroundColor: ZyraColors.highlightSurface,
                side: BorderSide(color: ZyraColors.edgeSoftGold),
              ),
              icon: const Icon(
                Icons.send_outlined,
                color: _InsidePageState.gold,
                size: 20,
              ),
              onPressed: () {
                if (canInteract && _gWrite && _message.text.trim().isNotEmpty) {
                  widget.onSend(_message.text.trim());
                  _message.clear();
                }
              },
            ),
          ],
        )
      else
        panel([
          Row(
            children: [
              const Icon(
                Icons.lock_outline,
                size: 18,
                color: _InsidePageState.gold,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: text(
                  widget.guardianBasic
                      ? 'You can read this conversation. Writing comes with Guardian One.'
                      : 'You can read this conversation. $_gOwn has not switched Chat on for you.',
                  ZyraText.helper(),
                  align: TextAlign.left,
                ),
              ),
            ],
          ),
        ]),
      const SizedBox(height: 14),
      text(_gFoot, ZyraText.detail()),
    ],
  );
}
