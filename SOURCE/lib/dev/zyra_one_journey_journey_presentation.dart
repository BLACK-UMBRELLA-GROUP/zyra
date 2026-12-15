import 'zyra_preview_context_menu.dart';
import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../widgets/zyra_developer_title.dart';
import '../widgets/zyra_floating_surface.dart';
// Current Journey presentation with caller-owned, disposable local actions.
// No JourneyFlowScreen, transport, member singleton or preference mutation.
import '../widgets/zyra_tap_feedback.dart';
import 'dart:async';

import 'package:flutter/material.dart';

import '../data/journey_questions.dart';
import '../data/zyra_journey_scroll.dart';
import '../data/zyra_journey_stages.dart';
import '../theme/zyra_motion.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_seeker_avatar.dart';

/// Current compact mutual-action layout with exclusively caller-owned facts.
/// The shell supplies the two admitted sample photos and the owner's crop.
class ZyraConceptJourneyThresholdBody extends StatelessWidget {
  const ZyraConceptJourneyThresholdBody({
    super.key,
    required this.firstName,
    required this.mine,
    required this.theirs,
    required this.headline,
    required this.body,
    this.headlineCopy,
    this.bodyCopy,
    this.selfPhoto,
    this.selfAvatarAlignment = Offset.zero,
    this.otherPhoto,
    this.salam = false,
    this.actionKey,
    this.actionLabel,
    this.actionLabelCopy,
    this.onAction,
    this.actionIcon = Icons.waving_hand_outlined,
  });
  final String firstName;
  final bool mine;
  final bool theirs;
  final String headline;
  final String body;
  final ZyraSourceCopy? headlineCopy, bodyCopy;
  final String? selfPhoto;
  final Offset selfAvatarAlignment;
  final String? otherPhoto;
  final bool salam;
  final Key? actionKey;
  final String? actionLabel;
  final ZyraSourceCopy? actionLabelCopy;
  final VoidCallback? onAction;
  final IconData actionIcon;

  @override
  Widget build(BuildContext context) {
    final shownHeadline = headlineCopy?.display(context) ?? headline;
    final shownBody = bodyCopy?.display(context) ?? body;
    final headlineStyle = salam && headline == 'Assalamu alaikum'
        ? ZyraText.heading(size: 29)
        : ZyraText.bigLine();
    final bodyStyle = salam && body == 'Wa alaikum assalam.'
        ? ZyraText.subtext(size: 14.5, color: ZyraColors.secondaryStrong)
        : ZyraText.helper(color: salam ? ZyraColors.secondaryStrong : null);
    Widget portrait(bool you, bool complete) {
      final name = you ? zyraAppCopy(context, 'You') : firstName;
      final labelKey = salam
          ? you
                ? complete
                      ? 'Salam sent'
                      : theirs
                      ? 'Return Salam'
                      : 'Not sent'
                : complete
                ? 'Salam received'
                : 'Awaiting Salam'
          : complete
          ? 'Done'
          : 'Waiting';
      final label = zyraAppCopy(context, labelKey);
      final photo = you ? selfPhoto : otherPhoto;
      return Semantics(
        label: '$name, $label',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedOpacity(
              duration: const Duration(milliseconds: 420),
              opacity: complete ? 1 : 0.38,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                width: 68,
                height: 68,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    width: 2,
                    color: salam && !complete
                        ? Colors.transparent
                        : (complete
                                  ? ZyraColors.journeyGold
                                  : ZyraColors.foreground)
                              .withValues(alpha: complete ? 0.9 : 0.32),
                  ),
                  boxShadow: complete
                      ? [
                          BoxShadow(
                            color: ZyraColors.journeyGold.withValues(
                              alpha: 0.2,
                            ),
                            blurRadius: 12,
                          ),
                        ]
                      : const [],
                ),
                child: ZyraSeekerAvatar(
                  photo: photo?.startsWith('data:image/') == true
                      ? photo
                      : null,
                  size: 60,
                  alignmentX: you ? selfAvatarAlignment.dx : 0,
                  alignmentY: you ? selfAvatarAlignment.dy : 0,
                  applyAvatarCrop: you,
                ),
              ),
            ),
            const SizedBox(height: 7),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 26),
              child: SizedBox(
                width: 92,
                child: ZyraAppText(
                  labelKey,
                  textAlign: TextAlign.center,
                  style: ZyraText.label(
                    color: complete
                        ? ZyraColors.foreground.withValues(alpha: 0.8)
                        : ZyraColors.secondaryText,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 230,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Positioned(
                  top: 33,
                  left: 68,
                  width: 94,
                  child: Container(
                    height: salam ? 1 : 1.5,
                    color: mine && theirs
                        ? ZyraColors.journeyGold.withValues(alpha: 0.74)
                        : ZyraColors.foreground.withValues(alpha: 0.28),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [portrait(true, mine), portrait(false, theirs)],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Center(
              child: Text(
                shownHeadline,
                style: zyraAppReadingStyle(
                  context,
                  headlineStyle,
                  text: shownHeadline,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 50),
            child: Center(
              child: Text(
                shownBody,
                style: zyraAppReadingStyle(context, bodyStyle, text: shownBody),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(height: 48),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 130),
            child: Center(
              child: actionLabel == null
                  ? null
                  : _LocalRoundAction(
                      key: actionKey,
                      label: actionLabelCopy?.display(context) ?? actionLabel!,
                      onTap: onAction,
                      icon: actionIcon,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The real first question and briefing, held as display-only in this bounded
/// comparison. It never submits, seals, rates or simulates an approval.
class ZyraConceptJourneyFirstQuestion extends StatelessWidget {
  const ZyraConceptJourneyFirstQuestion({super.key, required this.stage});
  final ZyraJourneyStage stage;

  @override
  Widget build(BuildContext context) {
    final questions = JourneyQuestions.forStageValue(stage.value);
    if (questions == null) return const SizedBox.shrink();
    final phase = int.parse(stage.value.substring('phase_'.length));
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  zyraAppCopy(context, stage.label).toUpperCase(),
                  style: ZyraText.label(color: ZyraColors.ink(0.54)),
                ),
              ),
              ZyraAppText(
                "Question {0} of {1}",
                arguments: {
                  "0": zyraAppArgument(context, 1),
                  "1": zyraAppArgument(context, questions.length),
                },
                style: ZyraText.detail(color: ZyraColors.ink(0.38)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: ZyraColors.cardSurface,
              border: Border.all(color: ZyraColors.surfaceBorder),
              boxShadow: ZyraColors.cardShadows,
            ),
            child: Text.rich(
              zyraAppRichCopy(
                context,
                '{private} After all {0}, you can review every answer before sealing. When you both seal, the answers open to both of you and your Guardians.',
                arguments: {'0': zyraAppArgument(context, questions.length)},
                highlighted: {
                  'private': ZyraRichCopyPart(
                    'You are answering privately.',
                    style: ZyraText.mainText(color: ZyraColors.goldText),
                  ),
                },
                style: ZyraText.mainText(
                  color: ZyraColors.foreground.withValues(alpha: 0.66),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          ZyraAppText(questions.first.text, style: ZyraText.subheading()),
          const SizedBox(height: 14),
          TextField(
            contextMenuBuilder: zyraPreviewTextFieldContextMenu(context),
            buildCounter: zyraPreviewPhoneRegionCounter(context),
            key: ValueKey('concept_phase_display_${stage.value}'),
            readOnly: true,
            maxLines: 5,
            maxLength: JourneyQuestions.answerCharacterLimitForPhase(phase),
            style: ZyraText.subheading(color: ZyraColors.foreground),
            decoration: InputDecoration(
              filled: true,
              fillColor: ZyraColors.ivoryTop,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              hintText: zyraAppCopy(context, 'In your own words…'),
              hintStyle: ZyraText.subheading(color: ZyraColors.secondaryText),
              counterStyle: ZyraText.detail(color: ZyraColors.ink(0.38)),
            ),
          ),
        ],
      ),
    );
  }
}

class _LocalRoundAction extends StatelessWidget {
  const _LocalRoundAction({
    super.key,
    required this.label,
    required this.onTap,
    required this.icon,
  });
  final String label;
  final VoidCallback? onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    label: label,
    onTap: ZyraTapFeedback.onTap(context, onTap),
    excludeSemantics: true,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: ZyraTapFeedback.onTap(context, onTap),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Opacity(
                opacity: onTap == null ? 0.45 : 1,
                child: SizedBox(
                  width: 76,
                  height: 76,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Transform.scale(
                        scale: 0.99,
                        child: Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: ZyraColors.journeyGold.withValues(
                                alpha: 0.28,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: ZyraColors.surfaceFill,
                          border: Border.all(
                            color: ZyraColors.foreground.withValues(
                              alpha: 0.28,
                            ),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: ZyraColors.warmOverlay.withValues(
                                alpha: 0.14,
                              ),
                              blurRadius: 21,
                            ),
                          ],
                        ),
                        child: Icon(
                          icon,
                          color: ZyraColors.journeyGold,
                          size: 25,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Text(
                label,
                style: ZyraText.button(
                  size: 14,
                  color: onTap == null ? ZyraColors.secondaryText : null,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// JourneyFlowScreen's small header, Quiet ribbon and vertically paged stage
/// arrivals/actions. The stage is display truth supplied by the caller; moving
/// among these pages never completes a stage or changes the local model.
///
/// [localActionBody] must be a bounded page body (it may own a scrollable).
/// [decisionBody] is optional and remains guarded by the caller's thresholds.
/// [options] can contain the caller's existing current-style contextual menu;
/// by default the current header's balancing 48px space is retained.
class ZyraConceptJourneyPresentation extends StatefulWidget {
  const ZyraConceptJourneyPresentation({
    super.key,
    required this.firstName,
    required this.stage,
    required this.localActionBody,
    required this.onBack,
    required this.onTimeline,
    this.showBackButton = true,
    this.onBio,
    this.options,
    this.decisionBody,
    this.historyBodies = const {},
    this.onActionVisibilityChanged,
    this.onViewedStageChanged,
    this.reviewOpen = false,
  });

  final String firstName;
  final ZyraJourneyStage stage;
  final Widget localActionBody;
  final VoidCallback onBack;
  final bool showBackButton;
  final VoidCallback onTimeline;
  final VoidCallback? onBio;
  final Widget? options;
  final Widget? decisionBody;
  final Map<String, Widget> historyBodies;
  final ValueChanged<bool>? onActionVisibilityChanged;
  final ValueChanged<ZyraJourneyStage>? onViewedStageChanged;
  final bool reviewOpen;

  @override
  State<ZyraConceptJourneyPresentation> createState() =>
      _ZyraConceptJourneyPresentationState();
}

class _ZyraConceptJourneyPresentationState
    extends State<ZyraConceptJourneyPresentation> {
  final _frameKeys = <String, GlobalKey<_StagePagesState>>{};
  GlobalKey<_StagePagesState> get _frameKey => _frameKeys.putIfAbsent(
    widget.stage.value,
    () => GlobalKey<_StagePagesState>(),
  );
  String? _viewedStage;

  @override
  void didUpdateWidget(covariant ZyraConceptJourneyPresentation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stage.value != widget.stage.value) _viewedStage = null;
  }

  @override
  Widget build(BuildContext context) {
    final surface = widget.stage.value;
    return Material(
      color: Colors.transparent,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: ZyraColors.brandGradient),
        child: Stack(
          children: [
            Positioned.fill(child: _JourneyAtmosphere(stage: widget.stage)),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 12, 4),
                    child: Row(
                      children: [
                        if (widget.showBackButton)
                          IconButton(
                            key: const ValueKey('concept_journey_back'),
                            tooltip: zyraAppCopy(context, 'Back'),
                            onPressed: ZyraTapFeedback.onTap(
                              context,
                              widget.onBack,
                            ),
                            icon: Icon(
                              Icons.arrow_back_ios_new,
                              color: ZyraColors.ink(0.70),
                              size: 18,
                            ),
                          ),
                        Expanded(
                          child: ZyraDeveloperTitle(
                            child: ZyraAppText(
                              ZyraPlannedCopy.kce04fa00d643,
                              arguments: {
                                "0": zyraAppArgument(context, widget.firstName),
                              },
                              style: ZyraText.title(),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        widget.options ?? const SizedBox(width: 48),
                      ],
                    ),
                  ),
                  ZyraConceptJourneyRibbon(
                    stage: _viewedStage ?? widget.stage.value,
                    reviewOpen: widget.reviewOpen,
                    onCompletedStageTap: (order) =>
                        _frameKey.currentState?.showCompleted(order),
                  ),
                  Expanded(
                    child: _JourneyVerticalStageSwap(
                      surfaceKey: widget.stage.value,
                      child: _StagePages(
                        key: _frameKey,
                        stage: widget.stage,
                        localActionBody: widget.localActionBody,
                        decisionBody: widget.decisionBody,
                        historyBodies: widget.historyBodies,
                        onTimeline: widget.onTimeline,
                        onActionVisibilityChanged: (visible) {
                          if (!mounted || widget.stage.value != surface) return;
                          widget.onActionVisibilityChanged?.call(visible);
                        },
                        onViewedStageChanged: (stage) {
                          if (!mounted || widget.stage.value != surface) return;
                          setState(() => _viewedStage = stage.value);
                          widget.onViewedStageChanged?.call(stage);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Exact current Quiet ribbon, using the unchanged eight canonical labels.
class ZyraConceptJourneyRibbon extends StatelessWidget {
  const ZyraConceptJourneyRibbon({
    super.key,
    required this.stage,
    required this.onCompletedStageTap,
    this.reviewOpen = false,
  });

  final String stage;
  final ValueChanged<int> onCompletedStageTap;
  final bool reviewOpen;

  @override
  Widget build(BuildContext context) {
    final current = ZyraJourneyStages.of(stage);
    if (current == null) return const SizedBox.shrink();
    const gold = ZyraColors.journeyGold;
    final children = <Widget>[];
    for (final candidate in ZyraJourneyStages.all) {
      if (children.isNotEmpty) children.add(const SizedBox(width: 3));
      if (candidate.order == current.order) {
        children.add(
          Flexible(
            fit: FlexFit.loose,
            child: IntrinsicWidth(
              child: Container(
                constraints: const BoxConstraints(minHeight: 24),
                padding: const EdgeInsets.symmetric(horizontal: 11),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: gold.withValues(alpha: 0.10),
                  border: Border.all(color: gold, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: gold.withValues(alpha: 0.30),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Text(
                  '${zyraAppArgument(context, current.order)} · ${zyraAppCopy(context, reviewOpen ? ZyraJourneyStages.familyReviewOverride : current.label)}',
                  style: ZyraText.detail(
                    color: ZyraColors.espresso,
                  ).copyWith(letterSpacing: 0),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        );
      } else {
        final walked = candidate.order < current.order;
        children.add(
          Semantics(
            button: walked,
            enabled: walked,
            label: walked
                ? zyraAppCopy(
                    context,
                    'View completed Stage {0}: {1}',
                    arguments: {
                      '0': zyraAppArgument(context, candidate.order),
                      '1': zyraAppCopy(context, candidate.label),
                    },
                  )
                : zyraAppCopy(
                    context,
                    'Stage {0}: {1}',
                    arguments: {
                      '0': zyraAppArgument(context, candidate.order),
                      '1': zyraAppCopy(context, candidate.label),
                    },
                  ),
            child: InkResponse(
              key: ValueKey('concept_journey_stage_${candidate.value}'),
              onTap: ZyraTapFeedback.onTap(
                context,
                walked ? () => onCompletedStageTap(candidate.order) : null,
              ),
              radius: 15,
              child: SizedBox(
                width: 20,
                height: 24,
                child: Center(
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: walked
                          ? gold.withValues(alpha: 0.68)
                          : ZyraColors.luxuryDarkPurple.withValues(alpha: 0.4),
                      border: walked
                          ? null
                          : Border.all(
                              color: ZyraColors.foreground.withValues(
                                alpha: 0.2,
                              ),
                              width: 1,
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: children,
      ),
    );
  }
}

class _StagePages extends StatefulWidget {
  const _StagePages({
    super.key,
    required this.stage,
    required this.localActionBody,
    required this.decisionBody,
    required this.historyBodies,
    required this.onTimeline,
    required this.onViewedStageChanged,
    this.onActionVisibilityChanged,
  });
  final ZyraJourneyStage stage;
  final Widget localActionBody;
  final Widget? decisionBody;
  final Map<String, Widget> historyBodies;
  final VoidCallback onTimeline;
  final ValueChanged<ZyraJourneyStage> onViewedStageChanged;
  final ValueChanged<bool>? onActionVisibilityChanged;
  @override
  State<_StagePages> createState() => _StagePagesState();
}

class _StagePagesState extends State<_StagePages> {
  late final PageController _pages;
  static const double _innerPullThreshold = 34;
  double _innerPullDistance = 0;
  bool _innerPullCommitted = false;
  int? _innerPullTargetPage;
  int get _arrival => ZyraJourneyScroll.arrivalPage(widget.stage.order - 1);
  int get _action => ZyraJourneyScroll.actionPage(widget.stage.order - 1);
  int get _decision => ZyraJourneyScroll.decisionPage(widget.stage.order - 1);
  @override
  void initState() {
    super.initState();
    _pages = PageController(initialPage: _arrival, keepPage: false);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _StagePages oldWidget) {
    super.didUpdateWidget(oldWidget);
    final changed = oldWidget.stage.value != widget.stage.value;
    final decisionArrived =
        oldWidget.decisionBody == null && widget.decisionBody != null;
    if (changed || decisionArrived) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showPage(changed ? _arrival : _decision);
      });
    }
  }

  void showPage(int page) {
    if (!mounted || !_pages.hasClients) return;
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(
        page,
        duration: ZyraMotion.duration,
        curve: ZyraMotion.curve,
      );
    }
  }

  void showCompleted(int order) {
    if (order > 0 && order < widget.stage.order) {
      showPage(order - 1);
    }
  }

  Future<void> _settleInnerScrollableAt(int targetPage) async {
    if (_innerPullCommitted || !_pages.hasClients || !mounted) return;
    _innerPullCommitted = true;
    try {
      if (MediaQuery.disableAnimationsOf(context)) {
        _pages.jumpToPage(targetPage);
      } else {
        await _pages.animateToPage(
          targetPage,
          duration: ZyraMotion.duration,
          curve: ZyraMotion.curve,
        );
      }
    } finally {
      _innerPullDistance = 0;
      _innerPullCommitted = false;
      _innerPullTargetPage = null;
    }
  }

  void _accumulateInnerPull({required int targetPage, required double delta}) {
    if (_innerPullCommitted || delta <= 0) return;
    if (_innerPullTargetPage != targetPage) {
      _innerPullTargetPage = targetPage;
      _innerPullDistance = 0;
    }
    _innerPullDistance = (_innerPullDistance + delta)
        .clamp(0, _innerPullThreshold)
        .toDouble();
    if (_innerPullDistance >= _innerPullThreshold) {
      unawaited(_settleInnerScrollableAt(targetPage));
    }
  }

  void _handlePageChanged(int page) {
    _innerPullDistance = 0;
    _innerPullCommitted = false;
    _innerPullTargetPage = null;
    widget.onActionVisibilityChanged?.call(
      ZyraJourneyScroll.isActionPage(
        page: page,
        completedStageCount: widget.stage.order - 1,
      ),
    );
    final viewedIndex = ZyraJourneyScroll.viewedStageIndex(
      page: page,
      completedStageCount: widget.stage.order - 1,
    );
    widget.onViewedStageChanged(
      viewedIndex < _arrival
          ? ZyraJourneyStages.all[viewedIndex]
          : widget.stage,
    );
  }

  bool _handleInnerActionScroll(ScrollNotification notification) {
    final delta = _pullPastStart(notification);
    if (delta != null) {
      _accumulateInnerPull(targetPage: _arrival, delta: delta);
    } else if (notification is ScrollEndNotification && !_innerPullCommitted) {
      _innerPullDistance = 0;
      _innerPullTargetPage = null;
    }
    return false;
  }

  bool _handleInnerHistoryScroll(ScrollNotification notification, int page) {
    // Reading-position restoration, accessibility reveal and ballistic
    // settling are not a deliberate pull beyond the end of a chapter.
    if ((notification is ScrollUpdateNotification &&
            notification.dragDetails == null) ||
        (notification is OverscrollNotification &&
            notification.dragDetails == null)) {
      return false;
    }
    final pastStart = _pullPastStart(notification);
    if (pastStart != null && page > 0) {
      _accumulateInnerPull(targetPage: page - 1, delta: pastStart);
      return false;
    }
    final pastEnd = _pullPastEnd(notification);
    if (pastEnd != null) {
      _accumulateInnerPull(targetPage: page + 1, delta: pastEnd);
      return false;
    }
    if (notification is ScrollEndNotification && !_innerPullCommitted) {
      _innerPullDistance = 0;
      _innerPullTargetPage = null;
    }
    return false;
  }

  double? _pullPastStart(ScrollNotification notification) {
    if (notification is OverscrollNotification &&
        notification.dragDetails != null &&
        notification.overscroll < 0) {
      return -notification.overscroll;
    }
    if (notification is ScrollUpdateNotification &&
        notification.dragDetails != null &&
        notification.metrics.pixels <= notification.metrics.minScrollExtent &&
        (notification.scrollDelta ?? 0) < 0) {
      return -(notification.scrollDelta ?? 0);
    }
    return null;
  }

  double? _pullPastEnd(ScrollNotification notification) {
    if (notification is OverscrollNotification &&
        notification.dragDetails != null &&
        notification.overscroll > 0) {
      return notification.overscroll;
    }
    if (notification is ScrollUpdateNotification &&
        notification.dragDetails != null &&
        notification.metrics.pixels >= notification.metrics.maxScrollExtent &&
        (notification.scrollDelta ?? 0) > 0) {
      return notification.scrollDelta;
    }
    return null;
  }

  @override
  // Every default completed body is now a reader, just like injected history.
  // Only the actual inner boundary notifications may transfer its reading
  // gesture to another stage; raw pointer travel is never proof of the end.
  Widget build(BuildContext context) => PageView.builder(
    key: const ValueKey('concept_current_journey_pages'),
    controller: _pages,
    scrollDirection: Axis.vertical,
    pageSnapping: true,
    allowImplicitScrolling: true,
    itemCount: _arrival + 2 + (widget.decisionBody == null ? 0 : 1),
    onPageChanged: _handlePageChanged,
    itemBuilder: (context, index) {
      if (index < _arrival) {
        final stage = ZyraJourneyStages.all[index];
        return LayoutBuilder(
          builder: (context, constraints) {
            double captionHeight(String label, double inset) {
              final painter =
                  TextPainter(
                    text: TextSpan(text: label, style: ZyraText.detail()),
                    textDirection: Directionality.of(context),
                    textScaler: MediaQuery.textScalerOf(context),
                  )..layout(
                    maxWidth: (constraints.maxWidth - inset).clamp(
                      1.0,
                      double.infinity,
                    ),
                  );
              final height = painter.height;
              painter.dispose();
              return height;
            }

            final top = index == 0
                ? 0.0
                : 8 + 10 + 24 + captionHeight('Stage $index above', 36) + 8;
            final bottom =
                34 +
                24 +
                30 +
                captionHeight('Stage ${index + 2} below', 60) +
                8;
            return Stack(
              fit: StackFit.expand,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: top, bottom: bottom),
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) =>
                        _handleInnerHistoryScroll(notification, index),
                    child:
                        widget.historyBodies[stage.value] ??
                        _CompletedStage(
                          stage: stage,
                          onTimeline: widget.onTimeline,
                        ),
                  ),
                ),
                if (index > 0)
                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _UpCue(
                        label: zyraAppCopy(
                          context,
                          'Stage {0} above',
                          arguments: {'0': zyraAppArgument(context, index)},
                        ),
                        onTap: () => showPage(index - 1),
                      ),
                    ),
                  ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    // The page-close chevron occupies the final26px above
                    // the safe inset; keep stage traversal above that gutter.
                    padding: const EdgeInsets.only(bottom: 34),
                    child: _DownCue(
                      label: zyraAppCopy(
                        context,
                        'Stage {0} below',
                        arguments: {'0': zyraAppArgument(context, index + 2)},
                      ),
                      onTap: () => showPage(index + 1),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      }
      if (index == _arrival) {
        return NotificationListener<ScrollNotification>(
          onNotification: (notification) =>
              _handleInnerHistoryScroll(notification, _arrival),
          child: ZyraConceptJourneyArrival(
            stage: widget.stage,
            onContinue: () => showPage(_action),
            onPrevious: _arrival == 0 ? null : () => showPage(_arrival - 1),
          ),
        );
      }
      if (index == _action) {
        return Column(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 58),
              child: Center(
                child: _UpCue(
                  label: zyraAppCopy(
                    context,
                    'Stage {0} arrival above',
                    arguments: {
                      '0': zyraAppArgument(context, widget.stage.order),
                    },
                  ),
                  onTap: () => showPage(_arrival),
                ),
              ),
            ),
            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: _handleInnerActionScroll,
                child: SizedBox.expand(child: widget.localActionBody),
              ),
            ),
          ],
        );
      }
      return NotificationListener<ScrollNotification>(
        onNotification: _handleInnerActionScroll,
        child: SizedBox.expand(child: widget.decisionBody),
      );
    },
  );
}

/// Canonical arrival wording and actual current chapter briefing geometry.
class ZyraConceptJourneyArrival extends StatelessWidget {
  const ZyraConceptJourneyArrival({
    super.key,
    required this.stage,
    required this.onContinue,
    this.onPrevious,
  });
  final ZyraJourneyStage stage;
  final VoidCallback onContinue;
  final VoidCallback? onPrevious;

  @override
  Widget build(BuildContext context) {
    final secondary = stage.guidingQuestion ?? stage.supportingLine;
    final questionCount = JourneyQuestions.forStageValue(stage.value)?.length;
    final downLabel = questionCount == null
        ? stage.order == 1
              ? zyraAppCopy(context, 'Scroll to begin')
              : zyraAppCopy(context, 'Continue')
        : zyraAppCopy(
            context,
            'Begin Question {0} of {1}',
            arguments: {
              '0': zyraAppArgument(context, 1),
              '1': zyraAppArgument(context, questionCount),
            },
          );
    final upLabel = zyraAppCopy(
      context,
      'Stage {0} above',
      arguments: {'0': zyraAppArgument(context, stage.order - 1)},
    );
    final body = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ZyraAppText(
          "STAGE {0} OF {1}",
          arguments: {
            "0": zyraAppArgument(context, stage.order),
            "1": zyraAppArgument(context, ZyraJourneyStages.count),
          },
          style: ZyraText.label(color: ZyraColors.ink(0.54)),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        ZyraAppText(
          stage.arrivalTitle ?? stage.label,
          style: ZyraText.bigLine(),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        ZyraAppText(
          stage.introduction,
          style: ZyraText.helper(
            color: ZyraColors.foreground.withValues(alpha: 0.9),
          ),
          textAlign: TextAlign.center,
        ),
        if (secondary != null) ...[
          const SizedBox(height: 10),
          ZyraAppText(
            secondary,
            style: ZyraText.helper(),
            textAlign: TextAlign.center,
          ),
        ],
        if (questionCount != null) ...[
          const SizedBox(height: 22),
          _QuestionBriefing(questionCount: questionCount),
        ],
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: LayoutBuilder(
        builder: (context, constraints) {
          double textHeight(String text, TextStyle style, double width) {
            final painter = TextPainter(
              text: TextSpan(
                text: text,
                style: zyraAppReadingStyle(
                  context,
                  DefaultTextStyle.of(context).style.merge(style),
                  text: text,
                ),
              ),
              textDirection: Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context),
              textAlign: TextAlign.center,
            )..layout(maxWidth: width.clamp(1.0, double.infinity).toDouble());
            final height = painter.height;
            painter.dispose();
            return height;
          }

          // Preserve current optical alignment for fitting bodies. Only an
          // overflowing body scrolls between the unchanged, measured cues.
          final upReserve = onPrevious == null
              ? 0.0
              : 16 +
                    10 +
                    24 +
                    textHeight(
                      upLabel,
                      ZyraText.detail(),
                      constraints.maxWidth - 36,
                    ) +
                    8;
          final downReserve =
              28 +
              24 +
              30 +
              textHeight(
                downLabel,
                ZyraText.detail(),
                constraints.maxWidth - 60,
              ) +
              8;
          final upperRequirement = upReserve / 0.44;
          final lowerRequirement = downReserve / 0.56;
          final reserved = upperRequirement > lowerRequirement
              ? upperRequirement
              : lowerRequirement;
          final maxBodyHeight = (constraints.maxHeight - reserved)
              .clamp(0.0, constraints.maxHeight.clamp(0.0, double.infinity))
              .toDouble();

          // Keep the complete scaled/wrapped heading, chapter label and at
          // least one prose line readable between fixed stage controls.
          // A fixed pixel cutoff can still clip large accessibility text.
          final minimumReadingHeight =
              (textHeight(
                        zyraAppCopy(
                          context,
                          'STAGE {0} OF {1}',
                          arguments: {
                            '0': zyraAppArgument(context, stage.order),
                            '1': zyraAppArgument(
                              context,
                              ZyraJourneyStages.count,
                            ),
                          },
                        ),
                        ZyraText.label(color: ZyraColors.ink(0.54)),
                        constraints.maxWidth,
                      ) +
                      10 +
                      textHeight(
                        zyraAppCopy(context, stage.arrivalTitle ?? stage.label),
                        ZyraText.bigLine(),
                        constraints.maxWidth,
                      ) +
                      16 +
                      textHeight('Ag', ZyraText.helper(), constraints.maxWidth))
                  .clamp(80.0, double.infinity)
                  .toDouble();
          // In smaller windows, the same content and controls scroll together.
          // Full text size, callbacks and parent stage ownership stay intact.
          if (maxBodyHeight < minimumReadingHeight) {
            // Reserve the existing page-close gutter outside the reader, not
            // just at its final scroll offset, so every visible control clears
            // the resting gold cue throughout scrolling/ensureVisible.
            return Padding(
              padding: const EdgeInsets.only(bottom: 34),
              child: ZyraShadowScrollView(
                key: const ValueKey('concept_journey_arrival_body'),
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onPrevious != null) ...[
                      _UpCue(label: upLabel, onTap: onPrevious!),
                      const SizedBox(height: 24),
                    ],
                    body,
                    const SizedBox(height: 28),
                    _DownCue(
                      key: const ValueKey('concept_journey_arrival_continue'),
                      label: downLabel,
                      onTap: onContinue,
                    ),
                  ],
                ),
              ),
            );
          }

          return Stack(
            children: [
              if (onPrevious != null)
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: _UpCue(label: upLabel, onTap: onPrevious!),
                  ),
                ),
              Align(
                alignment: const Alignment(0, -0.12),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxBodyHeight),
                  child: ZyraShadowScrollView(
                    key: const ValueKey('concept_journey_arrival_body'),
                    child: body,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 28),
                  child: _DownCue(
                    key: const ValueKey('concept_journey_arrival_continue'),
                    label: downLabel,
                    onTap: onContinue,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Current between-stage three-beat decision page; every callback stays local.
class ZyraConceptJourneyDecisionPresentation extends StatelessWidget {
  const ZyraConceptJourneyDecisionPresentation({
    super.key,
    required this.stage,
    required this.nextLabel,
    required this.completionConfirmed,
    required this.continueSelected,
    required this.onBack,
    required this.onSelectContinue,
    required this.onCommitContinue,
    required this.onPause,
    required this.onEnd,
    this.busy = false,
    this.canContinue = true,
  });
  final ZyraJourneyStage stage;
  final String nextLabel;
  final bool completionConfirmed;
  final bool continueSelected;
  final VoidCallback onBack;
  final VoidCallback onSelectContinue;
  final VoidCallback onCommitContinue;
  final VoidCallback onPause;
  final VoidCallback onEnd;
  final bool busy;
  final bool canContinue;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final centredHeight = constraints.hasBoundedHeight
          ? (constraints.maxHeight - 50).clamp(0.0, double.infinity).toDouble()
          : 0.0;
      return ZyraShadowScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(28, 22, 28, 28),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: centredHeight),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 350),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    button: true,
                    label: zyraAppCopy(
                      context,
                      'Return to the completed stage',
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: ZyraTapFeedback.onTap(
                        context,
                        busy ? null : onBack,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.keyboard_arrow_up_rounded,
                              size: 24,
                              color: ZyraColors.foreground.withValues(
                                alpha: 0.52,
                              ),
                            ),
                            ZyraAppText(
                              "Stage {0} completion above",
                              arguments: {
                                "0": zyraAppArgument(context, stage.order),
                              },
                              style: ZyraText.detail(
                                color: ZyraColors.foreground.withValues(
                                  alpha: 0.52,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  _DecisionBeat(
                    nodeColor: ZyraColors.journeyGold,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          completionConfirmed
                              ? zyraAppCopy(
                                  context,
                                  "STAGE {0} COMPLETE",
                                  arguments: {
                                    "0": zyraAppArgument(context, stage.order),
                                  },
                                )
                              : zyraAppCopy(
                                  context,
                                  "STAGE {0} CHECKPOINT",
                                  arguments: {
                                    "0": zyraAppArgument(context, stage.order),
                                  },
                                ),
                          style: ZyraText.label(color: ZyraColors.ink(0.54)),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          completionConfirmed
                              ? zyraAppCopy(context, stage.completionHeading)
                              : zyraAppCopy(context, "Ready to move forward?"),
                          style: ZyraText.bigLine(),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          completionConfirmed
                              ? zyraAppCopy(context, stage.completionLine)
                              : zyraAppCopy(
                                  context,
                                  "ZYRA will first confirm that both Main Guardians are present.",
                                ),
                          style: ZyraText.helper(),
                        ),
                      ],
                    ),
                  ),
                  _DecisionBeat(
                    nodeColor: ZyraColors.avatarWarmSand,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ZyraAppText(
                          "STAGE {0} AHEAD",
                          arguments: {
                            "0": zyraAppArgument(context, stage.order + 1),
                          },
                          style: ZyraText.label(color: ZyraColors.ink(0.54)),
                        ),
                        const SizedBox(height: 8),
                        ZyraAppText(nextLabel, style: ZyraText.bigLine()),
                        const SizedBox(height: 6),
                        ZyraAppText(
                          "The next chapter waits below.",
                          style: ZyraText.helper(),
                        ),
                      ],
                    ),
                  ),
                  _DecisionBeat(
                    nodeColor: ZyraColors.journeyDotGreen,
                    last: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ZyraAppText(
                          "YOUR DECISION",
                          style: ZyraText.label(color: ZyraColors.ink(0.54)),
                        ),
                        const SizedBox(height: 8),
                        ZyraAppText(
                          "How will you continue?",
                          style: ZyraText.bigLine(),
                        ),
                        const SizedBox(height: 6),
                        ZyraAppText(
                          "Continue, pause, or end your Journey.",
                          style: ZyraText.helper(),
                        ),
                        const SizedBox(height: 15),
                        _DecisionRail(
                          busy: busy,
                          continueSelected: continueSelected,
                          canContinue: canContinue,
                          onContinue: onSelectContinue,
                          onPause: onPause,
                          onEnd: onEnd,
                        ),
                        if (continueSelected) ...[
                          const SizedBox(height: 8),
                          _DownCue(
                            label: zyraAppCopy(context, 'Continue'),
                            onTap: busy || !canContinue
                                ? null
                                : onCommitContinue,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _QuestionBriefing extends StatelessWidget {
  const _QuestionBriefing({required this.questionCount});
  final int questionCount;
  @override
  Widget build(BuildContext context) => Semantics(
    label: zyraAppCopy(
      context,
      '{0} questions, one at a time. Answer privately, review and seal, then open together.',
      arguments: {'0': zyraAppArgument(context, questionCount)},
    ),
    child: ExcludeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: _BriefingStep(number: 1, label: 'Answer\nprivately'),
              ),
              const _BriefingConnector(),
              const Expanded(
                child: _BriefingStep(number: 2, label: 'Review\n& seal'),
              ),
              const _BriefingConnector(),
              const Expanded(
                child: _BriefingStep(number: 3, label: 'Open\ntogether'),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 13,
                color: ZyraColors.journeyGold,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: ZyraAppText(
                  '{0} questions · one at a time',
                  arguments: {'0': zyraAppArgument(context, questionCount)},
                  textAlign: TextAlign.center,
                  style: ZyraText.detail(color: ZyraColors.secondaryStrong),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _BriefingStep extends StatelessWidget {
  const _BriefingStep({required this.number, required this.label});
  final int number;
  final String label;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 27,
        height: 27,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: ZyraColors.journeyGold.withValues(alpha: 0.76),
          ),
        ),
        child: ZyraAppText(
          ZyraPlannedCopy.ka00644508de9,
          arguments: {"0": zyraAppArgument(context, number)},
          style: ZyraText.subtext(size: 9.5, color: ZyraColors.goldText),
        ),
      ),
      const SizedBox(height: 6),
      ZyraAppText(
        label,
        style: ZyraText.detail(
          color: ZyraColors.foreground.withValues(alpha: 0.78),
        ),
        textAlign: TextAlign.center,
      ),
    ],
  );
}

class _BriefingConnector extends StatelessWidget {
  const _BriefingConnector();
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 28,
    child: Padding(
      padding: const EdgeInsets.only(top: 13),
      child: Container(
        height: 1,
        color: ZyraColors.journeyGold.withValues(alpha: 0.34),
      ),
    ),
  );
}

class _CompletedStage extends StatelessWidget {
  const _CompletedStage({required this.stage, required this.onTimeline});
  final ZyraJourneyStage stage;
  final VoidCallback onTimeline;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => ZyraShadowScrollView(
      key: ValueKey('concept_completed_stage_reader_${stage.value}'),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: (constraints.maxHeight - 36).clamp(0.0, double.infinity),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle_outline_rounded,
                size: 25,
                color: ZyraColors.journeyGold.withValues(alpha: 0.72),
              ),
              const SizedBox(height: 11),
              ZyraAppText(
                'STAGE {0} · {1}',
                arguments: {
                  '0': zyraAppArgument(context, stage.order),
                  '1': zyraAppCopy(context, stage.label).toUpperCase(),
                },
                style: ZyraText.label(color: ZyraColors.ink(0.54)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              ZyraAppText(
                stage.completionHeading,
                style: ZyraText.bigLine(),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 7),
              ZyraAppText(
                stage.completionLine,
                style: ZyraText.helper(),
                textAlign: TextAlign.center,
              ),
              if (stage.guidingQuestion != null) ...[
                const SizedBox(height: 10),
                ZyraAppText(
                  stage.guidingQuestion!,
                  style: ZyraText.mainText(
                    color: ZyraColors.foreground.withValues(alpha: 0.62),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (stage.value == 'compatibility_reveal' ||
                  stage.kind == ZyraStageKind.sustained) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: ZyraTapFeedback.onTap(context, onTimeline),
                  child: ZyraAppText(
                    "Read this stage in your Timeline",
                    style: ZyraText.button(
                      size: 13,
                      color: ZyraColors.secondaryStrong,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class _UpCue extends StatelessWidget {
  const _UpCue({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    onTap: ZyraTapFeedback.onTap(context, onTap),
    excludeSemantics: true,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: ZyraTapFeedback.onTap(context, onTap),
        excludeFromSemantics: true,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.keyboard_arrow_up_rounded,
                size: 24,
                color: ZyraColors.foreground.withValues(alpha: 0.58),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: ZyraText.detail(
                  color: ZyraColors.foreground.withValues(alpha: 0.58),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _DownCue extends StatelessWidget {
  const _DownCue({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 560),
    curve: Curves.easeOutCubic,
    builder: (context, value, child) => Opacity(
      opacity: value,
      child: Transform.translate(
        offset: Offset(0, 10 * (1 - value)),
        child: child,
      ),
    ),
    child: Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      onTap: ZyraTapFeedback.onTap(context, onTap),
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: ZyraTapFeedback.onTap(context, onTap),
          excludeFromSemantics: true,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 30,
                  color: ZyraColors.foreground.withValues(alpha: 0.58),
                ),
                Text(
                  label,
                  style: ZyraText.detail(color: ZyraColors.secondaryStrong),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _DecisionBeat extends StatelessWidget {
  const _DecisionBeat({
    required this.nodeColor,
    required this.child,
    this.last = false,
  });
  final Color nodeColor;
  final Widget child;
  final bool last;
  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 34,
          child: Column(
            children: [
              const SizedBox(height: 3),
              Container(
                width: 15,
                height: 15,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: nodeColor,
                  border: Border.all(
                    color: ZyraColors.luxuryDarkPurple,
                    width: 3,
                  ),
                ),
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: 1,
                    color: ZyraColors.foreground.withValues(alpha: 0.28),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 28),
            child: child,
          ),
        ),
      ],
    ),
  );
}

class _DecisionRail extends StatelessWidget {
  const _DecisionRail({
    required this.busy,
    required this.continueSelected,
    required this.canContinue,
    required this.onContinue,
    required this.onPause,
    required this.onEnd,
  });
  final bool busy;
  final bool continueSelected;
  final bool canContinue;
  final VoidCallback onContinue;
  final VoidCallback onPause;
  final VoidCallback onEnd;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Divider(height: 1, color: ZyraColors.foreground.withValues(alpha: 0.24)),
      _DecisionAction(
        label: continueSelected ? 'Continue selected' : 'Continue',
        dotColor: ZyraColors.journeyDotGreen,
        selected: continueSelected,
        onTap: busy || !canContinue ? null : onContinue,
      ),
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => SizeTransition(
          sizeFactor: animation,
          alignment: Alignment.topCenter,
          child: FadeTransition(opacity: animation, child: child),
        ),
        child: continueSelected
            ? const SizedBox.shrink(key: ValueKey('continue-selected'))
            : Column(
                key: const ValueKey('all-decisions'),
                children: [
                  _DecisionAction(
                    label: 'Request Pause',
                    dotColor: ZyraColors.journeyGold,
                    onTap: busy ? null : onPause,
                  ),
                  _DecisionAction(
                    label: 'End Journey',
                    dotColor: ZyraColors.negativeRed,
                    destructive: true,
                    onTap: busy ? null : onEnd,
                  ),
                ],
              ),
      ),
    ],
  );
}

class _DecisionAction extends StatelessWidget {
  const _DecisionAction({
    required this.label,
    required this.dotColor,
    required this.onTap,
    this.destructive = false,
    this.selected = false,
  });
  final String label;
  final Color dotColor;
  final VoidCallback? onTap;
  final bool destructive;
  final bool selected;
  @override
  Widget build(BuildContext context) {
    final fade = onTap == null ? 0.42 : 1.0;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: ZyraTapFeedback.onTap(context, onTap),
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            color: selected
                ? ZyraColors.journeyGold.withValues(alpha: 0.09 * fade)
                : Colors.transparent,
            border: Border(
              bottom: BorderSide(
                color: selected
                    ? ZyraColors.journeyGold.withValues(alpha: 0.52 * fade)
                    : ZyraColors.foreground.withValues(alpha: 0.24 * fade),
              ),
            ),
          ),
          child: Row(
            children: [
              Opacity(
                opacity: fade,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dotColor,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: ZyraAppText(
                  label,
                  style: ZyraText.mainText(
                    color: onTap == null
                        ? ZyraColors.secondaryText
                        : destructive
                        ? ZyraColors.dangerText
                        : ZyraColors.foreground,
                  ),
                ),
              ),
              Opacity(
                opacity: fade,
                child: Icon(
                  selected ? Icons.check_rounded : Icons.chevron_right_rounded,
                  size: 20,
                  color: selected
                      ? ZyraColors.journeyGold
                      : ZyraColors.foreground.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _JourneyAtmosphere extends StatelessWidget {
  const _JourneyAtmosphere({required this.stage});
  final ZyraJourneyStage stage;
  @override
  Widget build(BuildContext context) {
    final shift = ((stage.order - 1) / (ZyraJourneyStages.count - 1)) * 28;
    return IgnorePointer(
      child: ClipRect(
        child: Stack(
          children: [
            Positioned(
              top: -66,
              right: -95 + shift,
              child: Transform.scale(
                scale: 1,
                child: _Glow(
                  size: 300,
                  colour: ZyraColors.actionFill,
                  opacity: 0.24,
                ),
              ),
            ),
            Positioned(
              bottom: -99,
              left: -105 + 28 - shift,
              child: Transform.scale(
                scale: 1.005,
                child: const _Glow(
                  size: 330,
                  colour: ZyraColors.avatarWarmSand,
                  opacity: 0.26,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({
    required this.size,
    required this.colour,
    required this.opacity,
  });
  final double size;
  final Color colour;
  final double opacity;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        colors: [
          colour.withValues(alpha: opacity),
          colour.withValues(alpha: 0),
        ],
      ),
    ),
  );
}

class _JourneyVerticalStageSwap extends StatefulWidget {
  const _JourneyVerticalStageSwap({
    required this.surfaceKey,
    required this.child,
  });
  final String surfaceKey;
  final Widget child;
  @override
  State<_JourneyVerticalStageSwap> createState() =>
      _JourneyVerticalStageSwapState();
}

class _JourneyVerticalStageSwapState extends State<_JourneyVerticalStageSwap>
    with SingleTickerProviderStateMixin {
  late Widget _current;
  Widget? _previous;
  late final AnimationController _controller;
  late final Animation<Offset> _incoming = Tween<Offset>(
    begin: const Offset(0, 1),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  late final Animation<Offset> _outgoing = Tween<Offset>(
    begin: Offset.zero,
    end: const Offset(0, -1),
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
      value: 1,
    );
    _current = widget.child;
  }

  @override
  void didUpdateWidget(covariant _JourneyVerticalStageSwap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.surfaceKey == widget.surfaceKey) {
      _current = widget.child;
      return;
    }
    _previous = _current;
    _current = widget.child;
    _controller.forward(from: 0).whenComplete(() {
      if (mounted) setState(() => _previous = null);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context) || _previous == null) {
      return SizedBox.expand(child: _current);
    }
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: SlideTransition(position: _outgoing, child: _previous),
          ),
          SlideTransition(position: _incoming, child: _current),
        ],
      ),
    );
  }
}
