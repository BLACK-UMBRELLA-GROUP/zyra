import 'zyra_named_journey_copy_keys.dart';
import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../theme/zyra_button_style.dart';
import '../widgets/floating_nav_bar.dart';
import '../widgets/zyra_state_widgets.dart';
import '../widgets/zyra_floating_surface.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/zyra_motion.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_interaction_style.dart';
import '../theme/zyra_preview_spacing.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_journey_icon.dart';
import '../widgets/zyra_profiles_components.dart';
import '../widgets/zyra_tab_title.dart';
import '../widgets/zyra_tap_feedback.dart';
import '../widgets/zyra_swipe_track.dart';
import '../widgets/zyra_photo_text_fade.dart';
import '../widgets/zyra_one_pill.dart';
import '../widgets/zyra_photo_card_header.dart';

ScrollPhysics _fixedCardPhysics(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(14) > 14
    ? ZyraMotion.fixedCardScrollPhysics
    : const NeverScrollableScrollPhysics();

/// LOCK 13 V2 display facts. Ordering, stage and timer authority stay with the
/// local Journey owner; this widget never reads or changes a relationship.
@immutable
class ZyraJourneyTabCard {
  const ZyraJourneyTabCard({
    required this.id,
    required this.firstName,
    required this.details,
    required this.stageNumber,
    required this.stageLabel,
    required this.nextStep,
    this.photo,
    this.unavailable = false,
    this.fullName,
    this.age,
    this.location,
    this.seekerOne = false,
    this.actionLabel = 'Continue Journey',
    this.actionEnabled = true,
    this.progressStage,
  });

  final String id, firstName, details, stageLabel, nextStep;
  final int stageNumber;
  final int? progressStage;
  bool get hasStageProgress => stageNumber > 0 || progressStage != null;
  final ImageProvider? photo;
  final bool unavailable;
  final String? fullName, location;
  final int? age;
  final bool seekerOne;
  final String actionLabel;
  final bool actionEnabled;

  String get displayName =>
      fullName?.trim().isNotEmpty == true ? fullName!.trim() : firstName;
  String get displayAge => age != null ? '$age' : details.split(' · ').first;
  String get displayLocation =>
      location ??
      (details.contains(' · ') ? details.split(' · ').skip(1).join(' · ') : '');
}

/// The LOCK 13 photo surface, reused by Guardian Journeys (LOCK 8 V5).
/// Callers supply display content and retain all action/permission authority.
class ZyraJourneyPhotoCard extends StatelessWidget {
  const ZyraJourneyPhotoCard({
    super.key,
    required this.surfaceKey,
    required this.scrollKey,
    required this.children,
    this.photo,
    this.fadeTone = ZyraPhotoFadeTone.seeker,
    this.goldOutline = false,
  });
  final Key surfaceKey, scrollKey;
  final ImageProvider? photo;
  final List<Widget> children;
  final ZyraPhotoFadeTone fadeTone;
  final bool goldOutline;

  @override
  Widget build(BuildContext context) => ZyraFloatingSurface(
    radius: 22,
    circle: false,
    gold: false,
    child: Container(
      key: surfaceKey,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: ZyraColors.cardSurface,
        borderRadius: BorderRadius.circular(22),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: goldOutline
              ? ZyraColors.journeyGold
              : ZyraColors.surfaceBorder,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => ZyraPhotoTextFade(
          tone: fadeTone,
          children: [
            if (photo != null)
              Image(image: photo!, fit: BoxFit.cover)
            else
              Center(
                child: ZyraJourneyIcon(color: ZyraColors.ink(.35), size: 64),
              ),
            ZyraShadowScrollView(
              key: scrollKey,
              physics: _fixedCardPhysics(context),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A bounded, caller-controlled pager: a place per card and no wrap at the ends.
/// Every retained callback expires on a rebuild or page move, including an
/// index/account/route round trip back to the same displayed person.
class ZyraOneJourneyTab extends StatefulWidget {
  const ZyraOneJourneyTab({
    super.key,
    required this.journeys,
    required this.capacity,
    required this.index,
    required this.onIndexChanged,
    required this.onContinue,
    required this.onOptions,
    required this.onBrowse,
    required this.onPlans,
    required this.sessionIdentity,
    this.onEndUnavailable,
  }) : assert(capacity == 1 || capacity == 3);

  final List<ZyraJourneyTabCard> journeys;
  final int capacity, index;
  final ValueChanged<int> onIndexChanged;
  final VoidCallback onContinue, onOptions, onBrowse, onPlans;
  final VoidCallback? onEndUnavailable;
  final Object sessionIdentity;

  @override
  State<ZyraOneJourneyTab> createState() => _ZyraOneJourneyTabState();
}

class _ZyraOneJourneyTabState extends State<ZyraOneJourneyTab> {
  int _revision = 0;
  final _track = ZyraSwipeController();

  void _page(int target, bool Function() current) {
    if (!current() || target < 0 || target >= widget.capacity) return;
    // Expire the outgoing card synchronously, before the owner's next frame.
    setState(() => _revision++);
    widget.onIndexChanged(target);
  }

  Widget _button({
    required String key,
    required String label,
    required VoidCallback action,
    required bool Function() current,
    bool filled = false,
    bool outline = false,
    Color? color,
  }) => ZyraFloatingSurface(
    radius: 999,
    circle: false,
    gold: true,
    child: Material(
      color: filled ? ZyraColors.ivoryTop : Colors.transparent,
      shape: StadiumBorder(
        side: filled
            ? ZyraButtonStyle.border(false)
            : outline
            ? BorderSide(color: ZyraColors.journeyGold.withValues(alpha: .7))
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey(key),
        onTap: ZyraTapFeedback.onTap(context, action, canAct: current),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: filled ? 52 : 44),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: outline ? 16 : 20,
              vertical: 10,
            ),
            child: Center(
              child: ZyraAppText(
                label,
                textAlign: TextAlign.center,
                style: ZyraText.button(
                  size: outline ? 13 : 14,
                  color:
                      color ??
                      (filled
                          ? ZyraColors.luxuryDarkPurple
                          : ZyraColors.goldText),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _upsell(BuildContext context, bool Function() current) =>
      _DashedJourneySurface(
        key: const ValueKey('journey_tab_upsell'),
        child: ZyraShadowScrollView(
          key: const ValueKey('journey_tab_upsell_scroll'),
          physics: _fixedCardPhysics(context),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lock_outline,
                size: 20,
                color: ZyraColors.journeyGold,
              ),
              const SizedBox(height: 12),
              ZyraAppText(
                ZyraPlannedCopy.k0bfc45a1053b,
                textAlign: TextAlign.center,
                style: ZyraText.mainText(),
              ),
              const SizedBox(height: 4),
              ZyraAppText(
                "Up to {0} at once.",
                arguments: {"0": zyraAppArgument(context, 3)},
                textAlign: TextAlign.center,
                style: ZyraText.helper(color: ZyraColors.ink(.65)),
              ),
              const SizedBox(height: 8),
              _button(
                key: 'journey_tab_plans',
                label: 'See Seeker One ›',
                action: widget.onPlans,
                current: current,
              ),
            ],
          ),
        ),
      );

  Widget _empty(bool Function() current) => LayoutBuilder(
    builder: (context, constraints) => _DashedJourneySurface(
      key: const ValueKey('journey_tab_empty_surface'),
      freePlace: true,
      child: ZyraShadowScrollView(
        key: const ValueKey('journey_tab_empty_scroll'),
        physics: _fixedCardPhysics(context),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Padding(
            // Symmetric padding has no visible effect while the group is
            // centered. When Larger Text really overflows, the last item
            // must reach the viewport end without another trailing gap.
            padding: MediaQuery.textScalerOf(context).scale(14) > 14
                ? EdgeInsets.zero
                : const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ZyraEmptyState(
                  icon: Icons.route_outlined,
                  iconWidget: const ZyraJourneyIcon(
                    size: 34,
                    color: ZyraColors.journeyGold,
                  ),
                  title: 'No Journey yet',
                  titleKey: const ValueKey('journey_tab_empty_title'),
                  message:
                      'You have ${widget.capacity} ${widget.capacity == 1 ? 'place' : 'places'}. '
                      'Send a Journey request from Profiles to begin.',
                  ctaLabel: 'Browse profiles',
                  ctaKey: const ValueKey('journey_tab_browse'),
                  onCta: widget.onBrowse,
                  canAct: current,
                ),
                if (widget.capacity == 1) ...[
                  const SizedBox(height: ZyraPreviewSpacing.cardToCard),
                  _upsell(context, current),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _freePlace(bool Function() current, {int page = 0}) =>
      _DashedJourneySurface(
        key: ValueKey('journey_tab_free_$page'),
        freePlace: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: const ValueKey('journey_tab_browse'),
            borderRadius: BorderRadius.circular(22),
            onTap: ZyraTapFeedback.onTap(
              context,
              widget.onBrowse,
              canAct: current,
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomPaint(
                    painter: _JourneyDashedBorder(
                      color: ZyraColors.journeyGold.withValues(alpha: .6),
                      radius: 32,
                      strokeWidth: 1.5,
                    ),
                    child: SizedBox.square(
                      dimension: 64,
                      child: Center(
                        child: Icon(
                          Icons.add,
                          size: 26,
                          color: ZyraColors.journeyGold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ZyraAppText(
                    ZyraPlannedCopy.kc73e0c731e40,
                    textAlign: TextAlign.center,
                    style: ZyraText.smallTitle(),
                  ),
                  const SizedBox(height: 8),
                  ZyraAppText(
                    ZyraPlannedCopy.ke891893c8ed0,
                    textAlign: TextAlign.center,
                    style: ZyraText.helper(color: ZyraColors.secondaryText),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _continueButton(ZyraJourneyTabCard card, bool Function() current) =>
      zyraProfilesPill(
        key: const ValueKey('journey_tab_continue'),
        label: card.actionLabel,
        minimumHeight: 52,
        primary: true,
        defaultAppearance: true,
        onTap: !card.actionEnabled
            ? null
            : () {
                if (current()) widget.onContinue();
              },
      );

  Widget _unavailable(
    ZyraJourneyTabCard card,
    bool Function() current,
  ) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const ZyraJourneyIcon(size: 64, color: ZyraColors.secondaryText),
      const SizedBox(height: 12),
      ZyraAppText('User not found', style: ZyraText.smallTitle()),
      const SizedBox(height: 8),
      ZyraAppText(
        'This Journey place is retained. The profile and conversation are unavailable.',
        textAlign: TextAlign.center,
        style: ZyraText.helper(color: ZyraColors.secondaryText),
      ),
      if (widget.onEndUnavailable != null) ...[
        const SizedBox(height: 12),
        _button(
          key: 'journey_tab_end_unavailable',
          label: 'End Journey',
          action: widget.onEndUnavailable!,
          current: current,
          color: ZyraColors.dangerText,
        ),
      ],
    ],
  );

  Widget _journey(
    ZyraJourneyTabCard card,
    int index,
    bool Function() current,
  ) => Semantics(
    container: true,
    label: card.unavailable
        ? zyraAppCopy(
            context,
            "User not found, {0} of {1}",
            arguments: {
              "0": zyraAppArgument(context, index + 1),
              "1": zyraAppArgument(context, widget.capacity),
            },
          )
        : card.stageNumber > 0
        ? zyraAppCopy(
            context,
            'Journey with {0}, stage {1} of {2}, {3}, {4}, {5} of {6}',
            arguments: {
              '0': card.firstName,
              '1': zyraAppArgument(context, card.stageNumber),
              '2': zyraAppArgument(context, 8),
              '3': _journeyStageWords(context, card),
              '4': card.nextStep.replaceAll(' · ', ' '),
              '5': zyraAppArgument(context, index + 1),
              '6': zyraAppArgument(context, widget.capacity),
            },
          )
        : zyraAppCopy(
            context,
            'Journey with {0}, {1}, {2}, {3} of {4}',
            arguments: {
              '0': card.firstName,
              '1': _journeyStageWords(context, card),
              '2': card.nextStep.replaceAll(' · ', ' '),
              '3': zyraAppArgument(context, index + 1),
              '4': zyraAppArgument(context, widget.capacity),
            },
          ),
    child: ZyraJourneyProfilesCard(
      card: card,
      surfaceKey: ValueKey('journey_tab_person_${card.id}'),
      scrollKey: ValueKey('journey_tab_overlay_scroll_${card.id}'),
      facts: [
        (
          'AGE',
          card.age == null
              ? card.displayAge
              : zyraAppArgument(context, card.age),
        ),
        ('LOCATION', card.displayLocation),
        ('NEXT STEP', card.nextStep),
      ],
      action: _continueButton(card, current),
      unavailable: _unavailable(card, current),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final revision = ++_revision;
    final identity = widget.sessionIdentity;
    final index = widget.index.clamp(0, widget.capacity - 1);
    final card = index < widget.journeys.length ? widget.journeys[index] : null;
    final parentFeedback = context
        .dependOnInheritedWidgetOfExactType<ZyraTapFeedback>();
    bool current() =>
        mounted &&
        revision == _revision &&
        identical(identity, widget.sessionIdentity);
    final hasOptions = card != null && !card.unavailable;
    return ZyraTapFeedback(
      level: parentFeedback?.level ?? () => ZyraInteractionStyle.hapticLevel,
      canAct: () => current() && (parentFeedback?.canAct() ?? true),
      child: Builder(
        builder: (context) => SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              ZyraPreviewSpacing.pageMargin,
              16,
              ZyraPreviewSpacing.pageMargin,
              ZyraNavBarMetrics.contentBottomClearance(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.journeys.isEmpty) ...[
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: const Align(
                      alignment: AlignmentDirectional.topStart,
                      child: ZyraTabTitle('Journey', localizeCopy: true),
                    ),
                  ),
                  const SizedBox(height: ZyraPreviewSpacing.cardToCard),
                  Expanded(child: _empty(current)),
                ] else ...[
                  Stack(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: EdgeInsetsDirectional.only(
                              end: hasOptions ? 44 : 0,
                            ),
                            child: const ZyraTabTitle(
                              'Journey',
                              localizeCopy: true,
                            ),
                          ),
                          const SizedBox(
                            height: ZyraPreviewSpacing.titleToDots,
                          ),
                          SizedBox(
                            height: 24,
                            child: Center(
                              child: ZyraProfilesDots(
                                count: widget.capacity,
                                index: index,
                                dotKey: (i) => ValueKey('journey_tab_dot_$i'),
                                activeWidth: 30,
                                size: 6,
                                lift: 0,
                                canAct: current,
                                onSelected: (value) {
                                  if (current()) _track.animateTo(value);
                                },
                                targetKey: (i) =>
                                    ValueKey('journey_tab_dot_target_$i'),
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                        ],
                      ),
                      if (hasOptions)
                        PositionedDirectional(
                          top: 0,
                          end: 0,
                          width: 44,
                          height: 44,
                          child: IconButton(
                            key: ValueKey('draft_journey_options_${card.id}'),
                            tooltip: zyraAppCopy(
                              context,
                              "Journey options for {0}",
                              arguments: {
                                "0": zyraAppArgument(context, card.firstName),
                              },
                            ),
                            onPressed: ZyraTapFeedback.onTap(
                              context,
                              widget.onOptions,
                              canAct: current,
                            ),
                            icon: const Icon(
                              Icons.more_horiz,
                              color: ZyraColors.journeyGold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  Expanded(
                    child: ZyraSwipeTrack(
                      key: const ValueKey('journey_tab_card'),
                      controller: _track,
                      index: index,
                      itemCount: widget.capacity,
                      motionIdentity: identity,
                      canAct: () =>
                          current() && (parentFeedback?.canAct() ?? true),
                      onSettled: (value) => _page(value, current),
                      itemBuilder: (context, page) {
                        bool pageCurrent() => current() && page == index;
                        final journey = widget.journeys.elementAtOrNull(page);
                        return journey == null
                            ? _freePlace(pageCurrent, page: page)
                            : _journey(journey, page, pageCurrent);
                      },
                    ),
                  ),
                  if (widget.capacity == 1) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      height: math.min(
                        MediaQuery.textScalerOf(context).scale(14) > 14
                            ? 160.0
                            : 150.0,
                        MediaQuery.sizeOf(context).height * .23,
                      ),
                      child: _upsell(context, current),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

TextStyle get _journeyCaps => ZyraText.label(color: ZyraColors.goldText);

BoxDecoration get _journeyTileDecoration => BoxDecoration(
  color: ZyraColors.cardSurface,
  borderRadius: BorderRadius.circular(16),
  boxShadow: const [
    BoxShadow(
      color: Color.fromRGBO(62, 46, 30, .06),
      blurRadius: 14,
      offset: Offset(0, 4),
    ),
  ],
);

/// Preserve whole words, including stored hyphenated names and locations.
/// TextPainter uses the same inherited font, bold setting and scaler as Text.
TextPainter _journeyPainter(
  BuildContext context,
  TextStyle style,
  String text,
) {
  final inherited = DefaultTextStyle.of(context);
  final effective = inherited.style.merge(
    zyraAppReadingStyle(context, style, text: text),
  );
  return TextPainter(
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    textHeightBehavior: inherited.textHeightBehavior,
    textWidthBasis: inherited.textWidthBasis,
    text: TextSpan(
      style: MediaQuery.boldTextOf(context)
          ? effective.merge(const TextStyle(fontWeight: FontWeight.bold))
          : effective,
    ),
  );
}

bool _journeyWordFits(
  BuildContext context,
  String text,
  TextStyle style,
  double width,
) {
  final painter = _journeyPainter(context, style, text);
  final effective = painter.text!.style;
  try {
    for (final word in text.split(RegExp(r'\s+'))) {
      painter.text = TextSpan(text: word, style: effective);
      painter.layout();
      if (painter.width > width) return false;
    }
    return true;
  } finally {
    painter.dispose();
  }
}

Text _journeyWords(
  BuildContext context,
  String text,
  TextStyle style,
  double width, {
  TextAlign? align,
  Key? key,
}) {
  final painter = _journeyPainter(context, style, text);
  final effective = painter.text!.style;
  var rendered = text;
  var explicitLines = false;
  try {
    painter.text = TextSpan(text: text, style: effective);
    painter.layout(maxWidth: math.max(1.0, width - 2));
    final split = RegExp(r'\S+').allMatches(text).any((word) {
      final boxes = painter.getBoxesForSelection(
        TextSelection(baseOffset: word.start, extentOffset: word.end),
      );
      return boxes.isNotEmpty &&
          boxes.any((box) => (box.top - boxes.first.top).abs() > .01);
    });
    if (split) {
      final lines = <String>[];
      for (final paragraph in text.split('\n')) {
        var line = '';
        for (final word in paragraph.split(RegExp(r'\s+'))) {
          if (word.isEmpty) continue;
          final candidate = line.isEmpty ? word : '$line $word';
          painter.text = TextSpan(text: candidate, style: effective);
          painter.layout();
          if (line.isNotEmpty && painter.width > math.max(1.0, width - 2)) {
            lines.add(line);
            line = word;
          } else {
            line = candidate;
          }
        }
        lines.add(line);
      }
      rendered = lines.join('\n');
      explicitLines = true;
    }
  } finally {
    painter.dispose();
  }
  return Text(
    rendered,
    key: key,
    semanticsLabel: explicitLines ? text : null,
    textAlign: align,
    softWrap: explicitLines ? false : null,
    overflow: explicitLines ? TextOverflow.visible : null,
    style: zyraAppReadingStyle(context, style, text: text),
  );
}

class _JourneyIvorySurface extends StatelessWidget {
  const _JourneyIvorySurface({
    required this.surfaceKey,
    required this.child,
    this.goldOutline = false,
  });
  final Key surfaceKey;
  final Widget child;
  final bool goldOutline;

  @override
  Widget build(BuildContext context) => ZyraFloatingSurface(
    radius: 22,
    child: DecoratedBox(
      key: surfaceKey,
      decoration: BoxDecoration(
        color: ZyraColors.cardSurface,
        borderRadius: BorderRadius.circular(22),
        border: goldOutline
            ? Border.all(color: ZyraColors.journeyGold.withValues(alpha: .6))
            : null,
      ),
      child: child,
    ),
  );
}

class _JourneyAvatar extends StatelessWidget {
  const _JourneyAvatar({required this.card, required this.size});
  final ZyraJourneyTabCard card;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ring = card.seekerOne;
    final fallback = ColoredBox(
      color: ZyraColors.avatarPlaceholderFill,
      child: Center(
        child: Icon(
          Icons.person,
          color: ZyraColors.avatarSand,
          size: size * .98,
        ),
      ),
    );
    return Semantics(
      image: true,
      label: card.seekerOne
          ? zyraAppCopy(context, 'Seeker One profile photo')
          : zyraAppCopy(context, 'Profile photo'),
      excludeSemantics: true,
      child: Container(
        key: ValueKey('journey_tab_photo_${card.id}'),
        width: size,
        height: size,
        padding: EdgeInsets.all(ring ? 3 : 0),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: ring
              ? Border.all(
                  width: 1.5,
                  color: ZyraColors.journeyGold.withValues(alpha: .75),
                )
              : null,
        ),
        child: ClipOval(
          child: card.photo == null
              ? fallback
              : Image(
                  image: card.photo!,
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -.7),
                  excludeFromSemantics: true,
                  frameBuilder: (_, child, frame, synchronous) =>
                      frame != null || synchronous ? child : fallback,
                  errorBuilder: (_, _, _) => fallback,
                ),
        ),
      ),
    );
  }
}

class _JourneyName extends StatelessWidget {
  const _JourneyName({
    required this.card,
    required this.width,
    this.compact = false,
  });
  final ZyraJourneyTabCard card;
  final double width;
  final bool compact;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: compact
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.center,
    children: [
      _journeyWords(
        context,
        card.displayName,
        ZyraText.title(),
        width,
        align: compact ? TextAlign.start : TextAlign.center,
      ),
      if (card.seekerOne) ...[
        const SizedBox(height: 7),
        ZyraOnePill(key: ValueKey('journey_tab_one_${card.id}')),
      ],
    ],
  );
}

class _JourneyProgress extends StatelessWidget {
  const _JourneyProgress({required this.stage});
  final int stage;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var number = 1; number <= 8; number++) ...[
        if (number > 1) const SizedBox(width: 3),
        Expanded(
          child: Container(
            height: 4,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              color: number <= stage
                  ? ZyraColors.goldTextFill
                  : ZyraColors.warmOverlay.withValues(alpha: .12),
            ),
          ),
        ),
      ],
    ],
  );
}

class _JourneyTile extends StatelessWidget {
  const _JourneyTile({
    required this.label,
    required this.value,
    required this.width,
  });
  final String label, value;
  final double width;

  static TextStyle get labelStyle =>
      ZyraText.label(color: ZyraColors.secondaryText);
  static TextStyle get valueStyle =>
      ZyraText.helper(color: ZyraColors.espresso).copyWith(height: 1.3);

  @override
  Widget build(BuildContext context) => Container(
    key: ValueKey('journey_tab_tile_$label'),
    width: width,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: _journeyTileDecoration,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _journeyWords(
          context,
          zyraAppCopy(context, label),
          labelStyle,
          width - 28,
        ),
        const SizedBox(height: 4),
        _journeyWords(context, value, valueStyle, width - 28),
      ],
    ),
  );
}

/// Accepted B presentation for Seeker and Guardian cards. The admitted caller
/// projects the facts and owns the exact action; this widget grants no access.
class ZyraJourneyProfilesCard extends StatelessWidget {
  const ZyraJourneyProfilesCard({
    super.key,
    required this.card,
    required this.surfaceKey,
    required this.scrollKey,
    required this.facts,
    required this.action,
    this.unavailable,
    this.guardian = false,
  });
  final ZyraJourneyTabCard card;
  final Key surfaceKey, scrollKey;
  final List<(String, String)> facts;
  final Widget action;
  final Widget? unavailable;
  final bool guardian;

  @override
  Widget build(BuildContext context) => _JourneyIvorySurface(
    surfaceKey: surfaceKey,
    goldOutline: true,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final width = math.max(1.0, constraints.maxWidth - 32);
        final half = (width - 10) / 2;
        final pair = facts.take(2).toList();
        final stack = !pair.every(
          (fact) =>
              _journeyWordFits(
                context,
                zyraAppCopy(context, fact.$1),
                _JourneyTile.labelStyle,
                half - 30,
              ) &&
              _journeyWordFits(
                context,
                fact.$2,
                _JourneyTile.valueStyle,
                half - 30,
              ),
        );
        double tileHeight((String, String) fact, double tileWidth) =>
            28 +
            zyraCardTextHeight(
              context,
              zyraAppCopy(context, fact.$1),
              _JourneyTile.labelStyle,
              tileWidth - 28,
            ) +
            zyraCardTextHeight(
              context,
              fact.$2,
              _JourneyTile.valueStyle,
              tileWidth - 28,
            );
        final pairHeight = stack
            ? pair.map((f) => tileHeight(f, width)).reduce((a, b) => a + 10 + b)
            : pair.map((f) => tileHeight(f, half)).reduce(math.max);
        final factHeight =
            pairHeight +
            facts
                .skip(2)
                .fold<double>(0, (h, f) => h + 10 + tileHeight(f, width));
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final portraitSize = math.max(
          72.0,
          math.min(150.0, constraints.maxHeight * (scale > 1.2 ? .24 : .3)),
        );
        final stageCopy = _journeyStageWords(context, card);
        final stage = card.stageNumber > 0
            ? '${zyraAppCopy(context, ZyraPlannedCopy.k6e1cfbcabdff, arguments: {'0': zyraAppArgument(context, card.stageNumber), '1': zyraAppArgument(context, 8)}).toUpperCase()} · ${stageCopy.toUpperCase()}'
            : stageCopy;
        final textHeight =
            zyraCardTextHeight(
              context,
              card.displayName,
              ZyraText.title(),
              width,
            ) +
            (card.seekerOne ? 7 + zyraCardOneHeight(context) : 0) +
            8 +
            zyraCardTextHeight(context, stage, _journeyCaps, width) +
            (card.hasStageProgress ? 14 : 0);
        final actionHeight = math.max(
          52.0,
          zyraCardTextHeight(
                context,
                guardian ? 'Open Journey' : 'Continue Journey',
                zyraProfilesActionStyle(),
                width - 20,
              ) +
              16,
        );
        return ZyraShadowScrollView(
          key: scrollKey,
          physics: ZyraMotion.fixedCardScrollPhysics,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                child: card.unavailable
                    ? Center(child: unavailable)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: Center(
                              child: ZyraPhotoCardHeader(
                                identity: guardian
                                    ? 'guardian_${card.id}'
                                    : 'journey_${card.id}',
                                width: width,
                                availableHeight:
                                    constraints.maxHeight -
                                    36 -
                                    14 -
                                    factHeight -
                                    12 -
                                    actionHeight,
                                portraitSize: portraitSize,
                                largeTextHeight: textHeight,
                                portraitBuilder: (size) =>
                                    _JourneyAvatar(card: card, size: size),
                                textBuilder: (textWidth, compact) => Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: compact
                                      ? CrossAxisAlignment.start
                                      : CrossAxisAlignment.center,
                                  children: [
                                    _JourneyName(
                                      card: card,
                                      width: textWidth,
                                      compact: compact,
                                    ),
                                    const SizedBox(height: 8),
                                    _journeyWords(
                                      context,
                                      stage,
                                      _journeyCaps,
                                      textWidth,
                                      key: guardian
                                          ? const ValueKey(
                                              'guardian_journey_stage',
                                            )
                                          : null,
                                      align: compact
                                          ? TextAlign.start
                                          : TextAlign.center,
                                    ),
                                    if (card.hasStageProgress) ...[
                                      const SizedBox(height: 10),
                                      FractionallySizedBox(
                                        widthFactor: compact ? 1 : .7,
                                        child: _JourneyProgress(
                                          stage:
                                              card.progressStage ??
                                              card.stageNumber,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          if (stack) ...[
                            for (var i = 0; i < pair.length; i++) ...[
                              if (i > 0) const SizedBox(height: 10),
                              _JourneyTile(
                                label: pair[i].$1,
                                value: pair[i].$2,
                                width: width,
                              ),
                            ],
                          ] else
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (var i = 0; i < pair.length; i++) ...[
                                  if (i > 0) const SizedBox(width: 10),
                                  _JourneyTile(
                                    label: pair[i].$1,
                                    value: pair[i].$2,
                                    width: half,
                                  ),
                                ],
                              ],
                            ),
                          for (final fact in facts.skip(2)) ...[
                            const SizedBox(height: 10),
                            _JourneyTile(
                              label: fact.$1,
                              value: fact.$2,
                              width: width,
                            ),
                          ],
                          const SizedBox(height: 12),
                          action,
                        ],
                      ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _DashedJourneySurface extends StatelessWidget {
  const _DashedJourneySurface({
    super.key,
    required this.child,
    this.freePlace = false,
  });
  final Widget child;
  final bool freePlace;

  @override
  Widget build(BuildContext context) {
    final surface = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: freePlace
            ? const Color.fromRGBO(250, 245, 236, .5)
            : ZyraColors.surfaceFill,
        borderRadius: BorderRadius.circular(22),
      ),
      child: child,
    );
    return CustomPaint(
      foregroundPainter: _JourneyDashedBorder(
        color: freePlace
            ? ZyraColors.journeyGold.withValues(alpha: .5)
            : ZyraColors.surfaceBorder,
        strokeWidth: freePlace ? 1.5 : 1,
      ),
      child: freePlace
          ? surface
          : ZyraFloatingSurface(radius: 22, child: surface),
    );
  }
}

class _JourneyDashedBorder extends CustomPainter {
  const _JourneyDashedBorder({
    required this.color,
    this.radius = 22,
    this.strokeWidth = 1,
  });
  final Color color;
  final double radius, strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(strokeWidth / 2),
          Radius.circular(radius),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    for (final metric in path.computeMetrics()) {
      for (var offset = 0.0; offset < metric.length; offset += 5) {
        canvas.drawPath(
          metric.extractPath(offset, math.min(offset + 3, metric.length)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_JourneyDashedBorder oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.strokeWidth != strokeWidth;
}

String _journeyStageWords(BuildContext context, ZyraJourneyTabCard card) =>
    switch (card.stageLabel) {
      'SHARED WITH ADAM’S MAIN GUARDIAN' => zyraAppCopy(
        context,
        ZyraNamedJourneyCopy.k706b07af0465,
        arguments: {'0': 'Adam'},
      ).toUpperCase(),
      'Paused by family' => zyraAppCopy(
        context,
        ZyraNamedJourneyCopy.kf7f6f7aa4c2e,
      ),
      'Guardian Gate' => zyraAppCopy(
        context,
        ZyraNamedJourneyCopy.k6650426b4153,
      ),
      _ => zyraAppCopy(context, card.stageLabel),
    };
