import 'zyra_app_copy.dart';
import 'zyra_language_controller.dart';
import 'zyra_reference_copy.dart';
import 'zyra_planned_copy_keys.dart';
// LOCK 35: caller-owned fictional Seekers, using the LOCK 26 swipe track.
import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../theme/zyra_colors.dart';
import '../theme/zyra_motion.dart';
import '../theme/zyra_preview_spacing.dart';
import '../theme/zyra_text.dart';
import '../widgets/floating_nav_bar.dart';
import '../widgets/zyra_floating_surface.dart';
import '../widgets/zyra_profiles_components.dart';
import '../widgets/zyra_profile_details_page.dart';
import '../widgets/zyra_one_pill.dart';
import '../widgets/zyra_photo_card_header.dart';
import '../widgets/zyra_seeker_avatar.dart';
import '../models/seeker_profile.dart';
import '../widgets/zyra_swipe_track.dart';
import '../widgets/zyra_tab_title.dart';
import '../widgets/zyra_tap_feedback.dart';
import 'zyra_one_journey_monogram_presentation.dart';
import 'zyra_one_journey_guardian_cards.dart';
import 'zyra_conversation_unread_badge.dart';
import '../widgets/zyra_guardian_add_card.dart';
import '../widgets/zyra_profile_image.dart';

class ZyraGuardianSeekersPager extends StatefulWidget {
  const ZyraGuardianSeekersPager({
    super.key,
    required this.linked,
    required this.selectedSeeker,
    required this.adamMain,
    required this.adamMembership,
    required this.adamJourney,
    required this.onAction,
    required this.canAct,
    required this.identity,
    this.adamPhoto,
    this.adamAvatarAlignment = Offset.zero,
    this.paid = true,
    this.journeys = const [],
    this.circleUnreadFor,
    this.pastSummariesShared = false,
  });
  final bool linked, adamMain, paid, pastSummariesShared;
  final List<ZyraGuardianCardJourney> journeys;
  final int Function(int)? circleUnreadFor;
  final int selectedSeeker;
  final String adamMembership;
  final String? adamJourney;
  final ValueChanged<String> onAction;
  final bool Function() canAct;
  final Object? identity;
  final String? adamPhoto;
  final Offset adamAvatarAlignment;

  @override
  State<ZyraGuardianSeekersPager> createState() =>
      _ZyraGuardianSeekersPagerState();
}

class _ZyraGuardianSeekersPagerState extends State<ZyraGuardianSeekersPager> {
  final _track = ZyraSwipeController();
  late int _index;
  int _revision = 0;
  int get _people => widget.linked ? 2 : 0;

  @override
  void initState() {
    super.initState();
    _index = widget.linked ? widget.selectedSeeker : 0;
  }

  @override
  void didUpdateWidget(ZyraGuardianSeekersPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.linked != widget.linked ||
        oldWidget.selectedSeeker != widget.selectedSeeker) {
      _index = widget.linked ? widget.selectedSeeker : 0;
      _revision++;
    }
  }

  VoidCallback _action(String action, {int? card}) {
    final revision = _revision;
    final callback = widget.onAction;
    final admitted = widget.canAct;
    return () {
      if (!mounted ||
          revision != _revision ||
          !admitted() ||
          _track.isMoving ||
          (card != null && card != _index)) {
        return;
      }
      callback(action);
    };
  }

  void _select(int index) {
    if (!widget.canAct() || index < 0 || index > _people) return;
    setState(() {
      _index = index;
      _revision++;
    });
    // Invite is a page, never a third Seeker or a Circle identity.
    widget.onAction('seekers_select_$index');
  }

  Widget _round(
    String key,
    IconData icon,
    String label,
    String action, {
    bool enabled = true,
  }) => ZyraFloatingSurface(
    circle: true,
    child: SizedBox.square(
      dimension: 38,
      child: Material(
        color: ZyraColors.cardSurface,
        shape: const CircleBorder(),
        child: IconButton(
          key: ValueKey(key),
          tooltip: zyraAppCopy(context, label),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 38, height: 38),
          onPressed: enabled
              ? ZyraTapFeedback.onTap(context, _action(action))
              : null,
          icon: Icon(icon, size: 20, color: ZyraColors.foreground),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => SafeArea(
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
          Row(
            key: const ValueKey('guardian_seekers_title_block'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: ZyraTabTitle('Seekers', localizeCopy: true),
              ),
              ZyraConversationUnreadBadge(
                unreadCount: _index < _people
                    ? widget.circleUnreadFor?.call(_index) ?? 0
                    : 0,
                backgroundColor: ZyraColors.brandGradient.colors.first,
                child: _round(
                  'guardian_seekers_chat',
                  Icons.forum_outlined,
                  'Guardian Circle',
                  'seekers_circle_$_index',
                  enabled: _index < _people,
                ),
              ),
              const SizedBox(width: 10),
              _round(
                'guardian_invite',
                Icons.add,
                'Invite your Seeker',
                'invite',
              ),
            ],
          ),
          const SizedBox(height: ZyraPreviewSpacing.titleToDots),
          ZyraProfilesDots(
            count: _people + 1,
            index: _index,
            dotKey: (i) => ValueKey('guardian_seekers_dot_$i'),
            targetKey: (i) => ValueKey('guardian_seekers_dot_target_$i'),
            itemLabel: (i) => i == _people
                ? zyraAppCopy(context, 'Invite a Seeker')
                : _name(i),
            canAct: widget.canAct,
            canSelect: () => !_track.isMoving,
            onSelected: _track.animateTo,
            exposeSemanticAction: true,
          ),
          const SizedBox(height: 3),
          Expanded(
            child: ZyraSwipeTrack(
              key: const ValueKey('guardian_seekers_track'),
              controller: _track,
              index: _index,
              itemCount: _people + 1,
              canAct: widget.canAct,
              motionIdentity: widget.identity,
              onSettled: _select,
              onDragSettled: ZyraTapFeedback.onTap(context, () {}),
              itemBuilder: (context, i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: _surface(i),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  String _name(int i) => i == 0 ? 'Adam' : 'Yusuf';

  Widget _surface(int i) => ZyraFloatingSurface(
    radius: 22,
    child: Material(
      key: ValueKey('guardian_seekers_card_$i'),
      color: ZyraColors.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: ZyraColors.surfaceBorder),
      ),
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          key: ValueKey('guardian_seekers_content_$i'),
          primary: false,
          physics: ZyraMotion.fixedCardScrollPhysics,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: IntrinsicHeight(
              child: i == _people
                  ? _invite(i)
                  : _seeker(i, box.maxWidth - 32, box.maxHeight),
            ),
          ),
        ),
      ),
    ),
  );

  Text _text(ZyraSourceCopy copy, double size, {bool muted = false}) => Text(
    copy.display(context),
    style: zyraAppReadingStyle(
      context,
      ZyraText.body(
        size: size,
        color: muted ? ZyraColors.secondaryText : ZyraColors.foreground,
      ),
      text: copy.display(context),
    ),
  );

  Widget _fact(int i, (String, String) fact, double width) => InkWell(
    key: fact.$1 == 'RELATIONSHIP' ? ValueKey('guardian_seeker_$i') : null,
    onTap: ZyraTapFeedback.onTap(context, _action('seeker_$i', card: i)),
    borderRadius: BorderRadius.circular(16),
    child: SizedBox(
      width: width,
      child: ZyraProfileFactTile(fact, tileWidth: width, guardianLayout: true),
    ),
  );

  Widget _seeker(int i, double width, double height) {
    final name = _name(i);
    final main = i == 0 && widget.adamMain;
    final membership = i == 0 ? widget.adamMembership : 'Seeker Basic';
    final one = membership == 'Seeker One';
    final rows = i == 0 ? widget.journeys : const <ZyraGuardianCardJourney>[];
    final capacity = one ? 3 : 1;
    final free = (capacity - rows.length).clamp(0, capacity);
    final relationship = (
      'RELATIONSHIP',
      zyraReferenceCopy(context, ZyraReferenceCopyKind.relationship, 'Father'),
    );
    final linked = (
      'LINKED',
      ZyraLanguageScope.previewOf(context)?.region?.date(
            i == 0 ? DateTime(2026, 9, 20) : DateTime(2026, 10, 2),
          ) ??
          (i == 0 ? '20 Sep 2026' : '02 Oct 2026'),
    );
    final half = (width - 10) / 2;
    final stack =
        ZyraProfileFactTile.needsFullWidth(
          context,
          relationship,
          half,
          guardianLayout: true,
        ) ||
        ZyraProfileFactTile.needsFullWidth(
          context,
          linked,
          half,
          guardianLayout: true,
        );
    final role = zyraAppCopy(
      context,
      main ? 'YOU ARE HIS MAIN GUARDIAN' : 'YOU ARE AN ADDITIONAL GUARDIAN',
    );
    final roleStyle = ZyraText.label(
      color: main ? ZyraColors.goldText : ZyraColors.secondaryText,
    );
    final nameStyle = ZyraText.title().copyWith(height: 1.15);
    final textHeight =
        zyraCardTextHeight(context, '$name Khan', nameStyle, width) +
        (one ? 7 + zyraCardOneHeight(context) : 0) +
        6 +
        zyraCardTextHeight(context, role, roleStyle, width);
    double factHeight((String, String) fact, double w) =>
        ZyraProfileFactTile.heightFor(context, fact, w, guardianLayout: true);
    final pairHeight = stack
        ? factHeight(relationship, width) + 10 + factHeight(linked, width)
        : math.max(factHeight(relationship, half), factHeight(linked, half));
    final large = MediaQuery.textScalerOf(context).scale(14) > 18.21;
    final bodyHeight =
        36 +
        14 +
        pairHeight +
        10 +
        factHeight(('MEMBERSHIP', membership), width) +
        14 +
        zyraCardTextHeight(
          context,
          zyraAppCopy(context, 'JOURNEY ACCESS'),
          ZyraText.label(),
          width,
        ) +
        6 +
        rows.length * (large ? 110 : 74) +
        (free > 0 ? 56 : 0) +
        (large ? 70 : 48);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              children: [
                Center(
                  child: ZyraPhotoCardHeader(
                    identity: 'seeker_$i',
                    availableHeight: height - bodyHeight,
                    width: width,
                    portraitSize: 112,
                    largeTextHeight: textHeight,
                    portraitBuilder: (size) => ZyraProfileDetailsAvatar(
                      size: size,
                      profile: SeekerProfile(
                        id: i == 0 ? 'draft-self' : 'draft-linked-yusuf',
                        firstName: name,
                        surnameLine: 'Khan',
                        age: 0,
                        city: '',
                        gender: 'male',
                        photos: i == 0 ? [?widget.adamPhoto] : const [],
                        seekerPlan: one ? ZyraPlan.one : ZyraPlan.basic,
                      ),
                      firstPhoto: i == 0 && widget.adamPhoto != null
                          ? ZyraSeekerAvatar(
                              photo: widget.adamPhoto,
                              size: size - (one ? 9 : 0),
                              alignmentX: widget.adamAvatarAlignment.dx,
                              alignmentY: widget.adamAvatarAlignment.dy,
                            )
                          : null,
                      showUnverifiedRing: false,
                    ),
                    textBuilder: (textWidth, compact) => Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: compact
                          ? CrossAxisAlignment.start
                          : CrossAxisAlignment.center,
                      children: [
                        zyraCardWords(
                          context,
                          '$name Khan',
                          nameStyle,
                          textWidth,
                          align: compact ? TextAlign.start : TextAlign.center,
                        ),
                        if (one) ...[
                          const SizedBox(height: 7),
                          const ZyraOnePill(),
                        ],
                        const SizedBox(height: 6),
                        zyraCardWords(
                          context,
                          role,
                          roleStyle,
                          textWidth,
                          align: compact ? TextAlign.start : TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: -8,
                  right: -6,
                  child: IconButton(
                    key: ValueKey('guardian_seekers_menu_$i'),
                    tooltip: zyraAppCopy(
                      context,
                      "Your role with {0}",
                      arguments: {"0": zyraAppArgument(context, name)},
                    ),
                    onPressed: ZyraTapFeedback.onTap(
                      context,
                      _action('seeker_$i', card: i),
                    ),
                    icon: const Icon(Icons.more_horiz, size: 22),
                    constraints: const BoxConstraints.tightFor(
                      width: 44,
                      height: 44,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (stack) ...[
            _fact(i, relationship, width),
            const SizedBox(height: 10),
            _fact(i, linked, width),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fact(i, relationship, half),
                const SizedBox(width: 10),
                _fact(i, linked, half),
              ],
            ),
          const SizedBox(height: 10),
          _fact(i, ('MEMBERSHIP', membership), width),
          const SizedBox(height: 14),
          ZyraAppText(ZyraPlannedCopy.kf5722edb3a0d, style: ZyraText.label()),
          const SizedBox(height: 6),
          for (final row in rows) _journey(i, row, width),
          if (free > 0) _freePlaces(name, main, free),
          _summary(i, main, large),
        ],
      ),
    );
  }

  Widget _mark(String label, bool enabled, {bool locked = false}) =>
      CustomPaint(
        foregroundPainter: locked
            ? ZyraGuardianDashedBorder(20, ZyraColors.surfaceBorder)
            : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: 30),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: enabled && !locked
                ? ZyraColors.journeyGold.withValues(alpha: .14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: locked
                ? null
                : Border.all(
                    color: enabled
                        ? ZyraColors.journeyGold
                        : ZyraColors.surfaceBorder,
                  ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (locked || enabled) ...[
                Icon(
                  locked ? Icons.lock_outline : Icons.check,
                  size: 12,
                  color: locked
                      ? ZyraColors.secondaryText
                      : ZyraColors.goldTextStrong,
                ),
                const SizedBox(width: 4),
              ],
              ZyraAppText(
                label,
                style: ZyraText.helper(
                  color: locked || !enabled
                      ? ZyraColors.secondaryText
                      : ZyraColors.goldTextStrong,
                ),
              ),
            ],
          ),
        ),
      );

  Widget _journey(int i, ZyraGuardianCardJourney journey, double width) {
    final controls = [
      _mark('View', journey.view),
      _mark('Chat', journey.chat && widget.paid, locked: !widget.paid),
    ];
    final vertical = MediaQuery.sizeOf(context).width < 400;
    final identity = Row(
      children: [
        if (journey.photo case final photo?)
          ClipOval(
            child: SizedBox.square(
              dimension: 42,
              child: ZyraProfileImage(photo, fit: BoxFit.cover),
            ),
          )
        else
          ZyraGoldRingMonogram(
            name: journey.name,
            size: 42,
            fontSize: 16,
            textScaler: TextScaler.noScaling,
          ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(journey.name, style: ZyraText.mainText()),
              ZyraAppText(
                'Stage {0} of {1}\n{2}',
                arguments: {
                  '0': zyraAppArgument(context, journey.stageNumber),
                  '1': zyraAppArgument(context, 8),
                  '2':
                      journey.stageNameCopy?.display(context) ??
                      journey.stageName,
                },
                style: ZyraText.helper().copyWith(height: 1.2),
              ),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: journey.stageNumber / 8,
                minHeight: 3,
                borderRadius: BorderRadius.circular(2),
                color: ZyraColors.journeyGold,
                backgroundColor: ZyraColors.ink(.10),
              ),
            ],
          ),
        ),
      ],
    );
    final marks = vertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              controls.first,
              const SizedBox(height: 4),
              controls.last,
            ],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [controls.first, const SizedBox(width: 5), controls.last],
          );
    return InkWell(
      key: ValueKey('guardian_seekers_journey_${i}_${journey.id}'),
      onTap: ZyraTapFeedback.onTap(
        context,
        _action('seekers_journey:$i:${journey.id}', card: i),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        constraints: const BoxConstraints(minHeight: 56),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: ZyraColors.surfaceBorder)),
        ),
        child: MediaQuery.textScalerOf(context).scale(14) > 18.21 && width < 340
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [identity, const SizedBox(height: 4), marks],
              )
            : Row(
                children: [
                  Expanded(child: identity),
                  const SizedBox(width: 5),
                  marks,
                ],
              ),
      ),
    );
  }

  Widget _freePlaces(String name, bool main, int count) => Container(
    padding: const EdgeInsets.symmetric(vertical: 6),
    constraints: const BoxConstraints(minHeight: 48),
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: ZyraColors.surfaceBorder)),
    ),
    child: Row(
      children: [
        CustomPaint(
          foregroundPainter: ZyraGuardianDashedBorder(
            15,
            ZyraColors.journeyGold,
          ),
          child: SizedBox.square(
            dimension: 30,
            child: Icon(Icons.add, size: 18, color: ZyraColors.journeyGold),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ZyraAppText(
                count == 1
                    ? '{0} free Journey place'
                    : '{0} free Journey places',
                arguments: {'0': zyraAppArgument(context, count)},
                style: ZyraText.mainText(),
              ),
              Text(
                main
                    ? zyraAppCopy(
                        context,
                        "You are part of every Journey {0} begins",
                        arguments: {"0": zyraAppArgument(context, name)},
                      )
                    : zyraAppCopy(
                        context,
                        "{0} sets your access when a Journey begins",
                        arguments: {"0": zyraAppArgument(context, name)},
                      ),
                style: ZyraText.helper(),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _summary(int i, bool main, bool large) {
    final label = ZyraAppText(
      ZyraPlannedCopy.kf394ba53a232,
      style: ZyraText.mainText(color: ZyraColors.secondaryText),
    );
    final value = ZyraAppText(
      main
          ? 'Always shared'
          : i == 0 && widget.pastSummariesShared
          ? 'Shared'
          : 'Not shared',
      style: ZyraText.mainText(
        color: main ? ZyraColors.goldText : ZyraColors.secondaryText,
      ),
    );
    return Container(
      key: ValueKey('guardian_seekers_summary_$i'),
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: ZyraColors.surfaceBorder)),
      ),
      child: large
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                label,
                const SizedBox(height: 6),
                Align(alignment: AlignmentDirectional.centerEnd, child: value),
              ],
            )
          : Row(
              children: [
                Expanded(child: label),
                const SizedBox(width: 8),
                value,
              ],
            ),
    );
  }

  Widget _invite(int i) => InkWell(
    key: const ValueKey('guardian_seekers_invite_card'),
    onTap: ZyraTapFeedback.onTap(context, _action('invite', card: i)),
    borderRadius: BorderRadius.circular(22),
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ZyraGoldRingMonogram(
            name: '+',
            size: 104,
            fontSize: 44,
            child: Icon(Icons.add, size: 44, color: ZyraColors.journeyGold),
          ),
          const SizedBox(height: 14),
          _text(const ZyraSourceCopy('Invite a Seeker'), 24),
          const SizedBox(height: 14),
          _text(
            const ZyraSourceCopy(
              'Share your ZYRA Code, or scan theirs. You can support up to {0} Seekers.',
              arguments: {'0': 10},
            ),
            13,
            muted: true,
          ),
        ],
      ),
    ),
  );
}
