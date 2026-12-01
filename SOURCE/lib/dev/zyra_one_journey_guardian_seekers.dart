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
  });
  final bool linked, adamMain;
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

  Widget _round(String key, IconData icon, String label, String action) =>
      ZyraFloatingSurface(
        circle: true,
        child: SizedBox.square(
          dimension: 38,
          child: Material(
            color: ZyraColors.cardSurface,
            shape: const CircleBorder(),
            child: IconButton(
              key: ValueKey(key),
              tooltip: label,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 38, height: 38),
              onPressed: ZyraTapFeedback.onTap(context, _action(action)),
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
              const Expanded(child: ZyraTabTitle('Seekers')),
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
            itemLabel: (i) => i == _people ? 'Invite a Seeker' : _name(i),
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

  Text _text(String value, double size, {bool muted = false}) => Text(
    value,
    style: ZyraText.body(
      size: size,
      color: muted ? ZyraColors.secondaryText : ZyraColors.foreground,
    ),
  );

  Widget _fact(int i, (String, String) fact, double width) => InkWell(
    key: fact.$1 == 'RELATIONSHIP' ? ValueKey('guardian_seeker_$i') : null,
    onTap: ZyraTapFeedback.onTap(context, _action('seeker_$i', card: i)),
    borderRadius: BorderRadius.circular(16),
    child: SizedBox(
      width: width,
      child: ZyraProfileFactTile(fact, tileWidth: width),
    ),
  );

  Widget _row(
    int i, {
    required String key,
    required IconData icon,
    required String label,
    String? detail,
    required String action,
  }) => ZyraFloatingSurface(
    radius: 16,
    child: Material(
      color: ZyraColors.cardSurface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: ValueKey(key),
        onTap: ZyraTapFeedback.onTap(context, _action(action, card: i)),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Icon(icon, color: ZyraColors.journeyGold, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _text(label, 15),
                    if (detail != null) ...[
                      const SizedBox(height: 4),
                      _text(detail, 12.5, muted: true),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, color: ZyraColors.ink(.3), size: 18),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _seeker(int i, double width, double height) {
    final name = _name(i);
    final journey = i == 0 ? widget.adamJourney : null;
    final parts = journey?.split(' · ');
    final membership = i == 0 ? widget.adamMembership : 'Seeker Basic';
    final one = membership == 'Seeker One';
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final avatarSize = math.max(
      72.0,
      math.min(150.0, height * (scale > 1.2 ? .18 : .23)),
    );
    final relationship = ('RELATIONSHIP', 'Father');
    final linked = ('LINKED', i == 0 ? '20 Sep 2026' : '02 Oct 2026');
    final half = (width - 10) / 2;
    final stack =
        ZyraProfileFactTile.needsFullWidth(context, relationship, half) ||
        ZyraProfileFactTile.needsFullWidth(context, linked, half);
    final role = i == 0 && widget.adamMain
        ? 'YOU ARE HIS MAIN GUARDIAN'
        : 'YOU ARE AN ADDITIONAL GUARDIAN';
    final nameStyle = ZyraText.heading(size: 28).copyWith(height: 1.1);
    final roleStyle = ZyraText.body(
      size: 11,
      color: ZyraColors.goldText,
    ).copyWith(letterSpacing: 1.3);
    final textHeight =
        zyraCardTextHeight(context, '$name Khan', nameStyle, width) +
        (one ? 7 + zyraCardOneHeight(context) : 0) +
        8 +
        zyraCardTextHeight(context, role, roleStyle, width);
    final journeyLabel = journey == null
        ? 'No current Journey'
        : 'Current Journey · ${parts!.first}';
    final journeyDetail = journey == null
        ? 'See $name’s page'
        : parts!.skip(1).join(' · ');
    double rowHeight(String label, String? detail) =>
        26 +
        math.max(
          22,
          zyraCardTextHeight(
                context,
                label,
                ZyraText.body(size: 15),
                width - 88,
              ) +
              (detail == null
                  ? 0
                  : 4 +
                        zyraCardTextHeight(
                          context,
                          detail,
                          ZyraText.body(size: 12.5),
                          width - 88,
                        )),
        );
    final pairHeight = stack
        ? ZyraProfileFactTile.heightFor(context, relationship, width) +
              10 +
              ZyraProfileFactTile.heightFor(context, linked, width)
        : math.max(
            ZyraProfileFactTile.heightFor(context, relationship, half),
            ZyraProfileFactTile.heightFor(context, linked, half),
          );
    final bodyHeight =
        36 +
        14 +
        pairHeight +
        10 +
        ZyraProfileFactTile.heightFor(context, (
          'MEMBERSHIP',
          membership,
        ), width) +
        10 +
        rowHeight(journeyLabel, journeyDetail) +
        10 +
        rowHeight('$name’s Guardian Circle', null);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Center(
              child: ZyraPhotoCardHeader(
                identity: 'seeker_$i',
                availableHeight: height - bodyHeight,
                width: width,
                portraitSize: avatarSize,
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
                      ZyraText.heading(
                        size: compact ? 24 : 28,
                      ).copyWith(height: 1.1),
                      textWidth,
                      align: compact ? TextAlign.start : TextAlign.center,
                    ),
                    if (one) ...[
                      const SizedBox(height: 7),
                      const ZyraOnePill(),
                    ],
                    const SizedBox(height: 8),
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
          const SizedBox(height: 10),
          _row(
            i,
            key: 'guardian_seekers_journey_$i',
            icon: Icons.people_outline,
            label: journey == null
                ? 'No current Journey'
                : 'Current Journey · ${parts!.first}',
            detail: journey == null
                ? 'See $name’s page'
                : parts!.skip(1).join(' · '),
            action: journey == null ? 'seeker_$i' : 'seekers_journey_$i',
          ),
          const SizedBox(height: 10),
          _row(
            i,
            key: 'guardian_seekers_circle_$i',
            icon: Icons.groups_outlined,
            label: '$name’s Guardian Circle',
            action: 'seekers_circle_$i',
          ),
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
          _text('Invite a Seeker', 20),
          const SizedBox(height: 14),
          _text('You can support up to 10 Seekers', 12.5, muted: true),
        ],
      ),
    ),
  );
}
