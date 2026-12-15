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
                text(
                  zyraAppCopy(
                    context,
                    ZyraPlannedCopy.k1adfc1754b48,
                    arguments: {
                      '0': zyraAppArgument(context, _gOwn),
                      '1': zyraAppArgument(context, name),
                    },
                  ),
                  ZyraText.title(),
                ),
                help(
                  _gMain
                      ? zyraAppCopy(
                          context,
                          ZyraPlannedCopy.k18a32ad83a70,
                          arguments: {'0': zyraAppArgument(context, _gOwn)},
                        )
                      : zyraAppCopy(
                          context,
                          ZyraPlannedCopy.kfc54ad9244f4,
                          arguments: {'0': zyraAppArgument(context, _gOwn)},
                        ),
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
      ? widget.guardianBasic
            ? zyraAppCopy(
                context,
                ZyraInsideCaseCopy.k7de09ec779c1,
                arguments: {'0': zyraAppArgument(context, _gOwn)},
              )
            : zyraAppCopy(
                context,
                ZyraInsideCaseCopy.k096125be3a36,
                arguments: {'0': zyraAppArgument(context, _gOwn)},
              )
      : _gWrite
      ? zyraAppCopy(
          context,
          ZyraInsideCaseCopy.k894530f3b88f,
          arguments: {'0': zyraAppArgument(context, _gOwn)},
        )
      : zyraAppCopy(
          context,
          ZyraInsideCaseCopy.k986368add484,
          arguments: {'0': zyraAppArgument(context, _gOwn)},
        );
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
                    zyraAppCopy(context, ZyraPlannedCopy.kd7cd20f41f79),
                    key: 'inside_leave',
                  ),
                  circle(
                    Icons.more_horiz,
                    () {
                      _guardianOptions = true;
                      readers();
                    },
                    zyraAppCopy(context, ZyraPlannedCopy.kb2eeefa00b9a),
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
                            ? zyraAppCopy(
                                context,
                                ZyraPlannedCopy.k54c2c4813766,
                              )
                            : reading
                            ? zyraAppCopy(
                                context,
                                ZyraPlannedCopy.k18d01b0f048e,
                                arguments: {
                                  '0': zyraAppArgument(context, _gOwn),
                                  '1': zyraAppArgument(context, _gOwn),
                                  '2': zyraAppArgument(context, name),
                                },
                              )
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
    heading(
      zyraAppCopy(
        context,
        ZyraPlannedCopy.k09df2f7becde,
        arguments: {
          '0': zyraAppArgument(context, s.ownMainPresent ? name : _gOwn),
        },
      ),
    ),
    help(
      zyraAppCopy(
        context,
        ZyraInsideCaseCopy.k86dc93d7736f,
        arguments: {
          '0': zyraAppArgument(context, s.ownMainPresent ? name : _gOwn),
        },
      ),
    ),
    const SizedBox(height: 20),
    panel([
      cap(
        zyraAppCopy(
          context,
          ZyraInsideCaseCopy.kbb732cfb3c50,
          arguments: {
            '0': zyraAppArgument(context, s.ownMainPresent ? name : _gOwn),
          },
        ).toUpperCase(),
        align: TextAlign.left,
      ),
      row(zyraAppCopy(context, ZyraPlannedCopy.ka047367030df), divider: false),
    ]),
  ];
  List<Widget> _gEndedBody() {
    final end = widget.endedSummary!;
    return [
      heading(
        zyraAppCopy(
          context,
          ZyraPlannedCopy.kd9ace6fd7efb,
          arguments: {
            '0': zyraAppArgument(context, _gOwn),
            '1': zyraAppArgument(context, name),
          },
        ),
      ),
      help(
        zyraAppCopy(
          context,
          ZyraPlannedCopy.k3ff5f0f9c377,
          arguments: {'0': zyraAppArgument(context, _gOwn)},
        ),
      ),
      const SizedBox(height: 20),
      panel([
        cap(
          zyraAppCopy(context, ZyraPlannedCopy.kb1e48ac87265),
          align: TextAlign.left,
        ),
        row(
          zyraAppCopy(context, ZyraPlannedCopy.k1ddfdcddd78c),
          status: end.endedBy,
          icon: Icons.person_outline,
          divider: false,
        ),
        row(
          zyraAppCopy(context, ZyraPlannedCopy.kf81ab834de5f),
          status: end.reason,
          icon: Icons.help_outline,
        ),
        row(
          zyraAppCopy(context, ZyraPlannedCopy.kfe50ed105fe4),
          status: end.dates,
          icon: Icons.history,
        ),
        row(
          zyraAppCopy(context, ZyraPlannedCopy.k1dfd43176a2c),
          status: zyraAppCopy(
            context,
            ZyraInsideCaseCopy.kf196f9ba3076,
            arguments: {
              '0': zyraAppArgument(context, end.stage),
              '1': zyraAppArgument(
                context,
                zyraAppCopy(context, end.stageName),
              ),
            },
          ),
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
              ? zyraAppCopy(
                  context,
                  ZyraPlannedCopy.k5cc2da29cb5e,
                  arguments: {
                    '0': zyraAppArgument(context, _gOwn),
                    '1': zyraAppArgument(context, name),
                  },
                )
              : s.sentSalam
              ? zyraAppCopy(
                  context,
                  ZyraPlannedCopy.k3be9b34e60af,
                  arguments: {'0': zyraAppArgument(context, _gOwn)},
                )
              : zyraAppCopy(
                  context,
                  ZyraPlannedCopy.kf302d1721e73,
                  arguments: {
                    '0': zyraAppArgument(context, _gOwn),
                    '1': zyraAppArgument(context, name),
                  },
                ),
        ),
        help(
          s.stageReady
              ? zyraAppCopy(context, ZyraPlannedCopy.k9d30b6d39744)
              : s.sentSalam
              ? zyraAppCopy(
                  context,
                  ZyraPlannedCopy.k181f54340c17,
                  arguments: {'0': zyraAppArgument(context, name)},
                )
              : zyraAppCopy(context, ZyraPlannedCopy.kdb4c1e7ffc03),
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
              ? zyraAppCopy(
                  context,
                  ZyraPlannedCopy.k8bfee7217ac5,
                  arguments: {
                    '0': zyraAppArgument(context, _gOwn),
                    '1': zyraAppArgument(context, name),
                  },
                )
              : s.compatibilityChosen
              ? zyraAppCopy(
                  context,
                  ZyraPlannedCopy.k4475e12f8640,
                  arguments: {'0': zyraAppArgument(context, _gOwn)},
                )
              : zyraAppCopy(context, ZyraPlannedCopy.kea123fcdf2b6),
        ),
        if (both) ...[
          const SizedBox(height: 6),
          cap(zyraAppCopy(context, ZyraPlannedCopy.k10a80d3e8695)),
          const SizedBox(height: 20),
          strongestAreasPanel(),
          if (widget.guardianScoreAvailable)
            TextButton(
              key: widget.guardianCompatibilityActionKey == null
                  ? null
                  : ValueKey(widget.guardianCompatibilityActionKey!),
              onPressed: canInteract ? widget.onCompatibility : null,
              child: const ZyraAppText(ZyraPlannedCopy.k70ebffd589a4),
            ),
        ] else
          help(
            s.compatibilityChosen
                ? zyraAppCopy(
                    context,
                    ZyraPlannedCopy.kda2025c08cf6,
                    arguments: {'0': zyraAppArgument(context, name)},
                  )
                : zyraAppCopy(
                    context,
                    ZyraPlannedCopy.k34ecac08ac09,
                    arguments: {
                      '0': zyraAppArgument(context, _gOwn),
                      '1': zyraAppArgument(context, name),
                    },
                  ),
          ),
      ];
    }
    if (s.stage == 2) {
      final both = s.bioShared && s.peerBioShared;
      return [
        heading(
          both
              ? zyraAppCopy(context, ZyraPlannedCopy.k81999e271ea3)
              : s.bioShared
              ? zyraAppCopy(
                  context,
                  ZyraPlannedCopy.k06bde097f3b4,
                  arguments: {'0': zyraAppArgument(context, _gOwn)},
                )
              : zyraAppCopy(
                  context,
                  ZyraPlannedCopy.kd45b840c3f98,
                  arguments: {
                    '0': zyraAppArgument(context, _gOwn),
                    '1': zyraAppArgument(context, name),
                  },
                ),
        ),
        help(
          both
              ? zyraAppCopy(context, ZyraPlannedCopy.ke63160fb1cfa)
              : s.bioShared
              ? zyraAppCopy(
                  context,
                  ZyraPlannedCopy.k5f9464f73930,
                  arguments: {'0': zyraAppArgument(context, name)},
                )
              : zyraAppCopy(context, ZyraPlannedCopy.kef6b2c2016bc),
        ),
        SizedBox(height: both ? 6 : 22),
        if (both) ...[
          cap(
            zyraAppCopy(
              context,
              ZyraInsideCaseCopy.kaaf4a4ac0b00,
              arguments: {'0': zyraAppArgument(context, name)},
            ).toUpperCase(),
          ),
          const SizedBox(height: 12),
          text(
            '“I value faith, family and a peaceful home. I am looking for a marriage built on kindness, honesty and teamwork.”',
            ZyraText.smallTitle().copyWith(height: 1.5),
          ),
        ] else
          panel([
            cap(
              zyraAppCopy(context, ZyraPlannedCopy.k2cb5eba5be43),
              align: TextAlign.left,
            ),
            row(
              zyraAppCopy(context, ZyraPlannedCopy.k3517fdff15fc),
              icon: Icons.subject,
              divider: false,
            ),
            row(
              zyraAppCopy(context, ZyraPlannedCopy.k0f1e3f61231c),
              icon: Icons.diversity_3,
            ),
            row(
              zyraAppCopy(context, ZyraPlannedCopy.k7b41c105929d),
              icon: Icons.home_outlined,
            ),
            row(
              zyraAppCopy(context, ZyraPlannedCopy.k2c3c8c30d98f),
              icon: Icons.photo_camera_outlined,
            ),
          ]),
      ];
    }
    if (s.stage == 3) {
      return [
        heading(
          s.guardianExchangeComplete
              ? zyraAppCopy(context, ZyraPlannedCopy.k862ff9c4f52b)
              : s.guardianSalamBackSent
              ? zyraAppCopy(
                  context,
                  ZyraPlannedCopy.k161f9757209f,
                  arguments: {'0': zyraAppArgument(context, name)},
                )
              : zyraAppCopy(
                  context,
                  ZyraPlannedCopy.kbcce406a1d50,
                  arguments: {'0': zyraAppArgument(context, name)},
                ),
        ),
        help(
          s.guardianExchangeComplete
              ? zyraAppCopy(context, ZyraPlannedCopy.kc4cf8dead701)
              : s.guardianSalamBackSent
              ? zyraAppCopy(
                  context,
                  ZyraInsideCaseCopy.kbba9532a9256,
                  arguments: {'0': zyraAppArgument(context, 48)},
                )
              : zyraAppCopy(
                  context,
                  ZyraInsideCaseCopy.k9cde7e236032,
                  arguments: {'0': zyraAppArgument(context, 48)},
                ),
          top: 6,
        ),
        const SizedBox(height: 12),
        guardianPanel(
          zyraAppCopy(
            context,
            ZyraInsideCaseCopy.kbb732cfb3c50,
            arguments: {'0': zyraAppArgument(context, _gOwn)},
          ).toUpperCase(),
          widget.ownGuardians,
          replied: s.guardianSalamBackSent,
          note: zyraAppCopy(
            context,
            ZyraPlannedCopy.kc2ad39b8fb46,
            arguments: {'0': zyraAppArgument(context, name)},
          ),
        ),
        const SizedBox(height: 8),
        guardianPanel(
          zyraAppCopy(
            context,
            ZyraInsideCaseCopy.kbb732cfb3c50,
            arguments: {'0': zyraAppArgument(context, name)},
          ).toUpperCase(),
          widget.peerGuardians,
          replied: s.peerFamilyReplied,
          note: zyraAppCopy(
            context,
            ZyraPlannedCopy.kc2ad39b8fb46,
            arguments: {'0': zyraAppArgument(context, _gOwn)},
          ),
        ),
      ];
    }
    if (s.familyReviewStarted) return _gFamilyReview();
    final family = s.stage == 7;
    if (s.answersOpened) {
      return [
        heading(
          family
              ? zyraAppCopy(context, ZyraPlannedCopy.k7c92068d50c5)
              : zyraAppCopy(context, ZyraPlannedCopy.k29ee7bb83b1e),
        ),
        help(
          family
              ? zyraAppCopy(
                  context,
                  ZyraPlannedCopy.k6a9900047479,
                  arguments: {
                    '0': zyraAppArgument(context, _gOwn),
                    '1': zyraAppArgument(context, name),
                  },
                )
              : zyraAppCopy(
                  context,
                  ZyraPlannedCopy.k60a5093f5477,
                  arguments: {
                    '0': zyraAppArgument(context, _gOwn),
                    '1': zyraAppArgument(context, name),
                  },
                ),
        ),
      ];
    }
    if (family && s.ownMainSealed) {
      return [
        heading(
          _gMain
              ? zyraAppCopy(context, ZyraPlannedCopy.k122c916f48a3)
              : zyraAppCopy(
                  context,
                  ZyraPlannedCopy.ke01c45e45ce2,
                  arguments: {
                    '0': zyraAppArgument(context, widget.ownMainName),
                  },
                ),
        ),
        help(zyraAppCopy(context, ZyraPlannedCopy.kdf445492c743)),
        const SizedBox(height: 20),
        panel([
          cap(
            zyraAppCopy(context, ZyraPlannedCopy.k05c49d11085a),
            align: TextAlign.left,
          ),
          row(
            _gMain
                ? zyraAppCopy(context, ZyraPlannedCopy.k08b041935798)
                : zyraAppCopy(
                    context,
                    ZyraPlannedCopy.k5e1be32449c9,
                    arguments: {
                      '0': zyraAppArgument(context, widget.ownMainName),
                      '1': zyraAppArgument(context, _gOwn),
                    },
                  ),
            status: zyraAppCopy(context, ZyraPlannedCopy.kbbb86506271c),
            divider: false,
          ),
          row(
            _gOwn,
            status: s.ownSealed
                ? zyraAppCopy(context, ZyraPlannedCopy.kbbb86506271c)
                : zyraAppCopy(context, ZyraPlannedCopy.k870a40a28846),
            icon: Icons.person_outline,
          ),
          row(
            name,
            status: s.peerSealed
                ? zyraAppCopy(context, ZyraPlannedCopy.kbbb86506271c)
                : zyraAppCopy(context, ZyraPlannedCopy.k870a40a28846),
            icon: Icons.person_outline,
          ),
          row(
            zyraAppCopy(
              context,
              ZyraPlannedCopy.k5e1be32449c9,
              arguments: {
                '0': zyraAppArgument(context, widget.peerMainName),
                '1': zyraAppArgument(context, name),
              },
            ),
            status: s.peerMainSealed
                ? zyraAppCopy(context, ZyraPlannedCopy.kbbb86506271c)
                : zyraAppCopy(context, ZyraPlannedCopy.k870a40a28846),
          ),
        ]),
      ];
    }
    if (!family && s.ownSealed) {
      return [
        heading(
          zyraAppCopy(
            context,
            ZyraPlannedCopy.k98657638281e,
            arguments: {'0': zyraAppArgument(context, _gOwn)},
          ),
        ),
        help(
          zyraAppCopy(
            context,
            ZyraPlannedCopy.k1149234307f8,
            arguments: {'0': zyraAppArgument(context, name)},
          ),
        ),
      ];
    }
    return [
      heading(
        zyraAppCopy(
          context,
          ZyraInsideCaseCopy.k76d1d6166217,
          arguments: {
            '0': zyraAppArgument(context, zyraAppCopy(context, stageTitle)),
          },
        ),
      ),
      help(
        family
            ? zyraAppCopy(
                context,
                ZyraInsideCaseCopy.k7039caed19a1,
                arguments: {
                  '0': zyraAppArgument(
                    context,
                    zyraAppCopy(
                      context,
                      ZyraInsideContent.guidingPrompt(s.stage),
                    ),
                  ),
                  '1': zyraAppArgument(context, _gOwn),
                  '2': zyraAppArgument(context, name),
                },
              )
            : s.questionCount == 8
            ? zyraAppCopy(
                context,
                ZyraInsideCaseCopy.ka949c7edb990,
                arguments: {
                  '0': zyraAppArgument(
                    context,
                    zyraAppCopy(
                      context,
                      ZyraInsideContent.guidingPrompt(s.stage),
                    ),
                  ),
                  '1': zyraAppArgument(context, _gOwn),
                  '2': zyraAppArgument(context, name),
                },
              )
            : zyraAppCopy(
                context,
                ZyraInsideCaseCopy.kda31cb02603d,
                arguments: {
                  '0': zyraAppArgument(
                    context,
                    zyraAppCopy(
                      context,
                      ZyraInsideContent.guidingPrompt(s.stage),
                    ),
                  ),
                  '1': zyraAppArgument(context, _gOwn),
                  '2': zyraAppArgument(context, name),
                },
              ),
      ),
      const SizedBox(height: 20),
      panel([
        cap(
          zyraAppCopy(context, ZyraPlannedCopy.k478416a3e54f),
          align: TextAlign.left,
        ),
        if (family) ...[
          row(
            _gMain
                ? zyraAppCopy(
                    context,
                    ZyraInsideCaseCopy.kdac2245fa463,
                    arguments: {
                      '0': zyraAppArgument(context, 4),
                      '1': zyraAppArgument(context, name),
                    },
                  )
                : zyraAppCopy(
                    context,
                    ZyraInsideCaseCopy.k075cacb4f8e4,
                    arguments: {
                      '0': zyraAppArgument(context, widget.ownMainName),
                      '1': zyraAppArgument(context, 4),
                      '2': zyraAppArgument(context, name),
                    },
                  ),
            icon: Icons.subject,
            divider: false,
          ),
          row(
            zyraAppCopy(
              context,
              ZyraInsideCaseCopy.kf7d2e8729428,
              arguments: {
                '0': zyraAppArgument(context, _gOwn),
                '1': zyraAppArgument(context, 4),
                '2': zyraAppArgument(context, name),
              },
            ),
            icon: Icons.send_outlined,
          ),
          row(
            zyraAppCopy(
              context,
              ZyraPlannedCopy.k9064c833a5bc,
              arguments: {'0': zyraAppArgument(context, name)},
            ),
            icon: Icons.diversity_3,
          ),
        ] else
          row(
            zyraAppCopy(
              context,
              ZyraPlannedCopy.k3211aef92b5d,
              arguments: {
                '0': zyraAppArgument(context, _gOwn),
                '1': zyraAppArgument(context, name),
              },
            ),
            icon: Icons.subject,
            divider: false,
          ),
        row(
          family
              ? zyraAppCopy(context, ZyraInsideCaseCopy.k076c884a0b97)
              : zyraAppCopy(context, ZyraInsideCaseCopy.k2b5649012008),
          icon: Icons.lock_outline,
        ),
        row(
          zyraAppCopy(context, ZyraPlannedCopy.kf0097c709547),
          icon: Icons.format_list_bulleted,
        ),
        row(
          _gMain
              ? zyraAppCopy(
                  context,
                  ZyraInsideCaseCopy.k746470faea18,
                  arguments: {'0': zyraAppArgument(context, 48)},
                )
              : zyraAppCopy(
                  context,
                  ZyraInsideCaseCopy.k01e2b8823ae4,
                  arguments: {'0': zyraAppArgument(context, 48)},
                ),
          icon: Icons.shield_outlined,
        ),
      ]),
    ];
  }

  List<Widget> _gFamilyReview() => [
    heading(
      s.reviewComplete
          ? zyraAppCopy(context, ZyraPlannedCopy.kae7203334964)
          : s.familyPaused
          ? _gMain
                ? zyraAppCopy(context, ZyraPlannedCopy.kfe20d551e24e)
                : zyraAppCopy(context, ZyraPlannedCopy.kb2bfcece7c5b)
          : zyraAppCopy(context, ZyraPlannedCopy.k8d94fe08cd8d),
    ),
    help(
      s.reviewComplete
          ? zyraAppCopy(
              context,
              ZyraInsideCaseCopy.k3815c9fbf0f7,
              arguments: {
                '0': zyraAppArgument(
                  context,
                  zyraAppCopy(
                    context,
                    ZyraInsideContent.nextStageName(s.stage),
                  ),
                ),
              },
            )
          : s.familyPaused
          ? _gMain
                ? zyraAppCopy(
                    context,
                    ZyraInsideCaseCopy.k5a2213e55035,
                    arguments: {
                      '0': zyraAppArgument(context, _gOwn),
                      '1': zyraAppArgument(context, name),
                      '2': zyraAppArgument(
                        context,
                        zyraAppCopy(context, stageTitle),
                      ),
                      '3': zyraAppArgument(context, 48),
                    },
                  )
                : zyraAppCopy(
                    context,
                    ZyraInsideCaseCopy.k8c8a82a26692,
                    arguments: {
                      '0': zyraAppArgument(context, _gOwn),
                      '1': zyraAppArgument(context, name),
                      '2': zyraAppArgument(
                        context,
                        zyraAppCopy(context, stageTitle),
                      ),
                    },
                  )
          : _gMain
          ? s.ownFamilyReviewed
                ? zyraAppCopy(
                    context,
                    ZyraInsideCaseCopy.kfc0d399c2a4d,
                    arguments: {
                      '0': zyraAppArgument(context, name),
                      '1': zyraAppArgument(
                        context,
                        zyraAppCopy(
                          context,
                          ZyraInsideContent.nextStageName(s.stage),
                        ),
                      ),
                    },
                  )
                : zyraAppCopy(
                    context,
                    ZyraInsideCaseCopy.k33899c76efdd,
                    arguments: {
                      '0': zyraAppArgument(
                        context,
                        zyraAppCopy(context, stageTitle),
                      ),
                      '1': zyraAppArgument(context, s.hoursLeft),
                      '2': zyraAppArgument(
                        context,
                        zyraAppCopy(
                          context,
                          ZyraInsideContent.nextStageName(s.stage),
                        ),
                      ),
                    },
                  )
          : zyraAppCopy(
              context,
              ZyraInsideCaseCopy.k490b44320c73,
              arguments: {
                '0': zyraAppArgument(context, widget.ownMainName),
                '1': zyraAppArgument(context, widget.peerMainName),
                '2': zyraAppArgument(context, s.hoursLeft),
                '3': zyraAppArgument(
                  context,
                  zyraAppCopy(
                    context,
                    ZyraInsideContent.nextStageName(s.stage),
                  ),
                ),
              },
            ),
    ),
    const SizedBox(height: 20),
    panel([
      cap(
        zyraAppCopy(context, ZyraPlannedCopy.k4e3cc0182ffe),
        align: TextAlign.left,
      ),
      row(
        s.reviewComplete
            ? zyraAppCopy(context, ZyraPlannedCopy.k73e01b91e228)
            : s.familyPaused
            ? zyraAppCopy(context, ZyraPlannedCopy.ke159b06187d3)
            : zyraAppCopy(
                context,
                ZyraPlannedCopy.kdf0767f604cf,
                arguments: {'0': zyraAppArgument(context, s.hoursLeft)},
              ),
        icon: Icons.history,
        divider: false,
      ),
      row(
        zyraAppCopy(
          context,
          ZyraPlannedCopy.k5e1be32449c9,
          arguments: {
            '0': zyraAppArgument(
              context,
              _gMain
                  ? zyraAppCopy(context, ZyraPlannedCopy.k08b041935798)
                  : widget.ownMainName,
            ),
            '1': zyraAppArgument(context, _gOwn),
          },
        ),
        status: s.reviewComplete || s.ownFamilyReviewed
            ? zyraAppCopy(context, ZyraPlannedCopy.k37145972530b)
            : s.familyPaused
            ? zyraAppCopy(context, ZyraPlannedCopy.ke159b06187d3)
            : zyraAppCopy(context, ZyraPlannedCopy.kf25c17d74655),
      ),
      row(
        zyraAppCopy(
          context,
          ZyraPlannedCopy.k5e1be32449c9,
          arguments: {
            '0': zyraAppArgument(context, widget.peerMainName),
            '1': zyraAppArgument(context, name),
          },
        ),
        status: s.reviewComplete
            ? zyraAppCopy(context, ZyraPlannedCopy.k37145972530b)
            : s.familyPaused
            ? ''
            : zyraAppCopy(context, ZyraPlannedCopy.kf25c17d74655),
      ),
    ]),
    link(
      s.stage == 7
          ? zyraAppCopy(context, ZyraInsideCaseCopy.kbf1faa5de618)
          : zyraAppCopy(context, ZyraPlannedCopy.k60adefc84ef3),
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
        zyraAppCopy(
          context,
          ZyraInsideCaseCopy.k27cf576245ee,
          arguments: {
            '0': zyraAppArgument(
              context,
              zyraAppCopy(context, stageTitle).toUpperCase(),
            ),
            '1': zyraAppArgument(context, i + 1),
            '2': zyraAppArgument(context, s.openedQuestionCount),
          },
        ),
        location: true,
      ),
      const SizedBox(height: 8),
      text(
        _questionCopy(q, child: 'son or daughter'),
        ZyraText.smallTitle().copyWith(height: 1.3),
      ),
      const SizedBox(height: 14),
      answerPanel(
        family
            ? zyraAppCopy(
                context,
                ZyraInsideCaseCopy.k1b4157e390d0,
                arguments: {
                  '0': zyraAppArgument(
                    context,
                    widget.peerMainName.toUpperCase(),
                  ),
                  '1': zyraAppArgument(context, _gOwn.toUpperCase()),
                },
              )
            : _gOwn.toUpperCase(),
        index < (family ? peer : own).length
            ? (family ? peer : own)[index]
            : '',
      ),
      const SizedBox(height: 8),
      answerPanel(
        family
            ? zyraAppCopy(
                context,
                ZyraInsideCaseCopy.k1b4157e390d0,
                arguments: {
                  '0': zyraAppArgument(
                    context,
                    widget.guardianOwnMainAuthor
                        ? zyraAppCopy(context, ZyraPlannedCopy.ka0d4a6737a54)
                        : widget.guardianAnswerAuthorName.toUpperCase(),
                  ),
                  '1': zyraAppArgument(context, name.toUpperCase()),
                },
              )
            : name.toUpperCase(),
        index < (family ? own : peer).length
            ? (family ? own : peer)[index]
            : '',
      ),
    ];
  }

  Widget _gButton() {
    if (widget.endedSummary != null) {
      return button(zyraAppCopy(context, ZyraPlannedCopy.k1bea8a11803a), () {
        widget.onLeave();
        return true;
      });
    }
    if (s.onHold) {
      return button(
        zyraAppCopy(
          context,
          ZyraPlannedCopy.kc5826b5c6288,
          arguments: {
            '0': zyraAppArgument(context, s.ownMainPresent ? name : _gOwn),
          },
        ),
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
            reading == 0
                ? zyraAppCopy(context, ZyraPlannedCopy.k76900f1bfd16)
                : zyraAppCopy(context, ZyraInsideCaseCopy.ka57b08a480b8),
            size: 52,
            key: 'guardian_inside_reader_back',
          ),
          const SizedBox(width: 10),
          Expanded(
            child: button(
              reading < count - 1
                  ? zyraAppCopy(
                      context,
                      ZyraPlannedCopy.k1738cdbf3280,
                      arguments: {
                        '0': zyraAppArgument(context, reading + 2),
                        '1': zyraAppArgument(context, s.openedQuestionCount),
                      },
                    )
                  : zyraAppCopy(context, ZyraInsideCaseCopy.kacf97ab469c6),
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
            zyraAppCopy(context, ZyraInsideCaseCopy.kd237e091b80c),
            size: 52,
            key: 'guardian_inside_question_back',
          ),
          const SizedBox(width: 10),
          Expanded(
            child: button(
              s.guardianEditingFromReview
                  ? zyraAppCopy(context, ZyraPlannedCopy.k819ab9d8adb4)
                  : s.guardianQuestionIndex == 3
                  ? zyraAppCopy(context, ZyraInsideCaseCopy.k43637d05a081)
                  : zyraAppCopy(
                      context,
                      ZyraPlannedCopy.k9e8eae63274a,
                      arguments: {
                        '0': zyraAppArgument(
                          context,
                          s.guardianQuestionIndex + 2,
                        ),
                        '1': zyraAppArgument(context, 4),
                      },
                    ),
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
        zyraAppCopy(context, ZyraPlannedCopy.k989cd26c1a7e),
        s.allGuardianAnswered ? s.sealGuardianAnswers : null,
      );
    }
    if (s.familyReviewStarted) {
      if (s.reviewComplete) {
        return button(
          zyraAppCopy(
            context,
            ZyraNamedJourneyCopy.k35d6c7178951,
            arguments: {
              '0': zyraAppArgument(
                context,
                zyraAppCopy(context, ZyraInsideContent.nextStageName(s.stage)),
              ),
            },
          ),
          null,
        );
      }
      if (!_gMain) {
        return button(
          s.familyPaused
              ? zyraAppCopy(context, ZyraPlannedCopy.k921ef74cf465)
              : zyraAppCopy(
                  context,
                  ZyraPlannedCopy.k5e45a05179fb,
                  arguments: {'0': zyraAppArgument(context, s.hoursLeft)},
                ),
          null,
        );
      }
      if (s.familyPaused) {
        return button(
          zyraAppCopy(context, ZyraPlannedCopy.kbcd65872e57a),
          s.reopenFamilyReview,
        );
      }
      if (s.ownFamilyReviewed || s.reviewComplete) {
        return button(
          zyraAppCopy(
            context,
            ZyraPlannedCopy.k5e45a05179fb,
            arguments: {'0': zyraAppArgument(context, s.hoursLeft)},
          ),
          null,
        );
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
              child: const ZyraAppText(ZyraPlannedCopy.k858e4ba7a29f),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: button(
              zyraAppCopy(context, ZyraPlannedCopy.k31fbef162594),
              () => s.applyFamilyReviewChoice(ownFamily: true, pause: false),
            ),
          ),
        ],
      );
    }
    if (s.isQuestionStage && s.answersOpened) {
      return button(zyraAppCopy(context, ZyraPlannedCopy.k5d5d680fafe5), () {
        _gStartReading();
        return true;
      });
    }
    if (s.stage == 7 && _gMain && !s.ownMainSealed) {
      return button(
        zyraAppCopy(context, ZyraPlannedCopy.k6be6c9b0229e),
        s.beginGuardianQuestions,
      );
    }
    if (s.stage == 3) {
      return button(
        s.guardianExchangeComplete
            ? zyraAppCopy(context, ZyraPlannedCopy.kbb37cb886593)
            : s.guardianSalamBackSent
            ? zyraAppCopy(context, ZyraPlannedCopy.ke65e42b79f83)
            : zyraAppCopy(
                context,
                ZyraPlannedCopy.k280b188a5275,
                arguments: {'0': zyraAppArgument(context, name)},
              ),
        !s.guardianExchangeComplete && !s.guardianSalamBackSent
            ? s.sendSalamBack
            : null,
      );
    }
    return button(
      s.stage == 1
          ? s.stageReady
                ? zyraAppCopy(context, ZyraPlannedCopy.k578dc2eae636)
                : zyraAppCopy(
                    context,
                    ZyraPlannedCopy.k758c485c3d2c,
                    arguments: {
                      '0': zyraAppArgument(
                        context,
                        s.sentSalam
                            ? name
                            : zyraAppCopy(
                                context,
                                ZyraPlannedCopy.k8bfee7217ac5,
                                arguments: {
                                  '0': zyraAppArgument(context, _gOwn),
                                  '1': zyraAppArgument(context, name),
                                },
                              ),
                      ),
                    },
                  )
          : s.stage == 2
          ? s.bio
                ? s.bioShared && s.peerBioShared
                      ? zyraAppCopy(context, ZyraPlannedCopy.kdf4c48e83ac2)
                      : zyraAppCopy(
                          context,
                          ZyraPlannedCopy.k758c485c3d2c,
                          arguments: {
                            '0': zyraAppArgument(
                              context,
                              s.bioShared
                                  ? name
                                  : zyraAppCopy(
                                      context,
                                      ZyraPlannedCopy.k8bfee7217ac5,
                                      arguments: {
                                        '0': zyraAppArgument(context, _gOwn),
                                        '1': zyraAppArgument(context, name),
                                      },
                                    ),
                            ),
                          },
                        )
                : s.compatibilityChosen && s.peerCompatibilityChosen
                ? zyraAppCopy(context, ZyraPlannedCopy.kadd6bbdb70fb)
                : zyraAppCopy(
                    context,
                    ZyraPlannedCopy.k758c485c3d2c,
                    arguments: {
                      '0': zyraAppArgument(
                        context,
                        s.compatibilityChosen
                            ? name
                            : zyraAppCopy(
                                context,
                                ZyraPlannedCopy.k8bfee7217ac5,
                                arguments: {
                                  '0': zyraAppArgument(context, _gOwn),
                                  '1': zyraAppArgument(context, name),
                                },
                              ),
                      ),
                    },
                  )
          : s.stage == 7
          ? s.ownMainSealed
                ? zyraAppCopy(context, ZyraPlannedCopy.kc18e18fb4d84)
                : zyraAppCopy(
                    context,
                    ZyraPlannedCopy.ka0cfb40a5be9,
                    arguments: {
                      '0': zyraAppArgument(context, widget.ownMainName),
                      '1': zyraAppArgument(context, _gOwn),
                      '2': zyraAppArgument(context, name),
                    },
                  )
          : zyraAppCopy(context, ZyraPlannedCopy.k499c2f3caea0),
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
                PositionedDirectional(
                  start: 32,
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
                  zyraAppCopy(
                    context,
                    ZyraInsideCaseCopy.ka6a72f245e4b,
                    arguments: {
                      '0': zyraAppArgument(context, 8),
                      '1': zyraAppArgument(context, 8),
                    },
                  ).toUpperCase(),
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
                      ? zyraAppCopy(context, ZyraPlannedCopy.ka5db461c68a8)
                      : zyraAppCopy(context, ZyraPlannedCopy.k6003020d3fdb),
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
              cap(zyraAppCopy(context, ZyraPlannedCopy.kb52b8796992c)),
              for (var i = 0; i < widget.messages.length; i++) ...[
                if (i == 0 ||
                    widget.messages[i - 1].author != widget.messages[i].author)
                  text(
                    widget.messages[i].mine
                        ? zyraAppCopy(context, ZyraPlannedCopy.k08b041935798)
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
              child: ValueListenableBuilder<TextEditingValue>(
                valueListenable: _message,
                builder: (context, editing, _) => TextField(
                  contextMenuBuilder: zyraPreviewTextFieldContextMenu(context),
                  key: const ValueKey('inside_message'),
                  controller: _message,
                  style: zyraAppReadingStyle(
                    context,
                    ZyraText.mainText(),
                    text: editing.text,
                  ),
                  strutStyle: zyraInputStrut(context, editing.text),
                  textDirection: editing.text.isEmpty
                      ? null
                      : zyraOriginalTextDirection(context, editing.text),
                  textAlign:
                      zyraOriginalTextAlign(context, TextAlign.start) ??
                      TextAlign.start,
                  decoration: InputDecoration(
                    hintText: zyraAppCopy(
                      context,
                      ZyraPlannedCopy.k2660febaf89f,
                      arguments: {
                        '0': zyraAppArgument(context, _gOwn),
                        '1': zyraAppArgument(context, name),
                      },
                    ),
                    hintStyle: zyraInputHintStyle(
                      context,
                      zyraAppCopy(
                        context,
                        ZyraPlannedCopy.k2660febaf89f,
                        arguments: {
                          '0': zyraAppArgument(context, _gOwn),
                          '1': zyraAppArgument(context, name),
                        },
                      ),
                    ),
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
                      ? zyraAppCopy(context, ZyraPlannedCopy.kbd0400f9b350)
                      : zyraAppCopy(
                          context,
                          ZyraPlannedCopy.k58cca7285e97,
                          arguments: {'0': zyraAppArgument(context, _gOwn)},
                        ),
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
