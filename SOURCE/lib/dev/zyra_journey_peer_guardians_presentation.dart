import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../widgets/zyra_developer_title.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../services/zyra_guardian_info_service.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_profiles_components.dart';
import '../widgets/zyra_swipe_track.dart';
import 'zyra_one_journey_monogram_presentation.dart';

/// A read-only presentation of the Guardians disclosed for one other Seeker.
///
/// The caller owns subject selection and disclosure permission. This widget
/// neither fetches information nor substitutes a roster when it is unavailable.
/// Null means protected/unavailable; an empty list means confirmed none.
class ZyraJourneyPeerGuardiansPresentation extends StatelessWidget {
  ZyraJourneyPeerGuardiansPresentation({
    super.key,
    required this.subjectId,
    required this.firstName,
    required List<GuardianInfo>? guardians,
  }) : guardians = guardians == null
           ? null
           : List<GuardianInfo>.unmodifiable([
               ...guardians.where((guardian) => guardian.isMain),
               ...guardians.where((guardian) => !guardian.isMain),
             ]);

  final String subjectId;
  final String firstName;
  final List<GuardianInfo>? guardians;

  @override
  Widget build(BuildContext context) {
    final people = guardians;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Column(
          key: ValueKey('peer_guardians_$subjectId'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ZyraAppText(
              ZyraPlannedCopy.kce04fa00d643,
              arguments: {"0": zyraAppArgument(context, firstName)},
              key: const ValueKey('peer_guardians_context'),
              style: ZyraText.subtext(size: 13),
            ),
            const SizedBox(height: 12),
            ZyraDeveloperTitle(
              child: ZyraAppText(
                ZyraPlannedCopy.k633c4afb66c2,
                key: const ValueKey('peer_guardians_title'),
                style: ZyraText.pageTitle(),
                textAlign: TextAlign.left,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: people == null || people.isEmpty
                  ? _GuardianStatus(unavailable: people == null)
                  : _PeerGuardianPager(
                      // DTOs have no Guardian ID. Preserve equivalent roster
                      // rebuilds, but never carry an ordinal into a changed
                      // subject/disclosure or an altered/shrunk roster.
                      key: _PeerRosterKey(subjectId, people),
                      subjectId: subjectId,
                      people: people,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

typedef _GuardianValue = (String, String?, bool, String?, String?);

class _PeerRosterKey extends LocalKey {
  _PeerRosterKey(this.subjectId, List<GuardianInfo> people)
    : values = List<_GuardianValue>.unmodifiable([
        for (final person in people)
          (
            person.firstName,
            person.relationship,
            person.isMain,
            person.city,
            person.gender,
          ),
      ]);

  final String subjectId;
  final List<_GuardianValue> values;

  @override
  bool operator ==(Object other) =>
      other is _PeerRosterKey &&
      subjectId == other.subjectId &&
      listEquals(values, other.values);

  @override
  int get hashCode => Object.hash(subjectId, Object.hashAll(values));
}

class _PeerGuardianPager extends StatefulWidget {
  const _PeerGuardianPager({
    super.key,
    required this.subjectId,
    required this.people,
  });

  final String subjectId;
  final List<GuardianInfo> people;

  @override
  State<_PeerGuardianPager> createState() => _PeerGuardianPagerState();
}

class _PeerGuardianPagerState extends State<_PeerGuardianPager> {
  final _controller = ZyraSwipeController();
  int _page = 0;
  int _render = 0;

  @override
  Widget build(BuildContext context) {
    final render = ++_render;
    bool current() =>
        mounted &&
        render == _render &&
        (ModalRoute.of(context)?.isCurrent ?? true);
    return Column(
      children: [
        if (widget.people.length > 1) ...[
          Semantics(
            key: ValueKey('peer_guardians_position_${widget.subjectId}'),
            liveRegion: true,
            label: zyraAppCopy(
              context,
              "Guardian {0} of {1}",
              arguments: {
                "0": zyraAppArgument(context, _page + 1),
                "1": zyraAppArgument(context, widget.people.length),
              },
            ),
            child: ZyraProfilesDots(
              count: widget.people.length,
              index: _page,
              dotKey: (i) =>
                  ValueKey('peer_guardian_dot_${widget.subjectId}_$i'),
              targetKey: (i) => ValueKey('peer_guardian_dot_target_$i'),
              canAct: current,
              onSelected: _controller.animateTo,
            ),
          ),
          const SizedBox(height: 12),
        ],
        Expanded(
          child: ZyraSwipeTrack(
            key: ValueKey('peer_guardians_pager_${widget.subjectId}'),
            controller: _controller,
            index: _page,
            itemCount: widget.people.length,
            canAct: current,
            onSettled: (value) {
              if (current() && value >= 0 && value < widget.people.length) {
                setState(() => _page = value);
              }
            },
            itemBuilder: (context, index) => Semantics(
              key: ValueKey('peer_guardian_${widget.subjectId}_$index'),
              label: zyraAppCopy(
                context,
                "Guardian {0} of {1}: {2}",
                arguments: {
                  "0": zyraAppArgument(context, index + 1),
                  "1": zyraAppArgument(context, widget.people.length),
                  "2": zyraAppArgument(context, widget.people[index].firstName),
                },
              ),
              child: _PeerGuardianContent(
                subjectId: widget.subjectId,
                index: index,
                guardian: widget.people[index],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PeerGuardianContent extends StatelessWidget {
  const _PeerGuardianContent({
    required this.subjectId,
    required this.index,
    required this.guardian,
  });

  final String subjectId;
  final int index;
  final GuardianInfo guardian;

  @override
  Widget build(BuildContext context) {
    final name = guardian.firstName.trim();
    final relationship = guardian.relationshipLabel;
    final city = guardian.city?.trim();
    final gender = switch (guardian.gender) {
      'male' => 'Male',
      'female' => 'Female',
      _ => null,
    };
    final hasCity = city != null && city.isNotEmpty;
    final accent = ZyraColors.journeyGold;
    final avatar = ExcludeSemantics(
      child: ZyraGoldRingMonogram(
        key: ValueKey('peer_guardian_avatar_${subjectId}_$index'),
        name: name.isEmpty ? 'Guardian' : name,
        guardianOne: false,
        size: 64,
        fontSize: 24.32,
        // The adjacent name retains full text scaling.
        textScaler: TextScaler.noScaling,
      ),
    );
    final identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name.isEmpty ? zyraAppCopy(context, "Guardian") : name,
          style: ZyraText.title(),
        ),
        if (relationship != null) ...[
          const SizedBox(height: 3),
          ZyraAppText(
            relationship,
            style: ZyraText.helper(color: ZyraColors.ink(.58)),
          ),
        ],
      ],
    );
    final stackIdentity = MediaQuery.textScalerOf(context).scale(27) > 27 * 1.3;
    // Match the main Guardian page's quiet identity, role strip and sections,
    // without mounting any owner-management widget or inventing missing data.
    // Natural reading retains full text size rather than scaling a page down.
    return SingleChildScrollView(
      key: ValueKey('peer_guardian_reader_${subjectId}_$index'),
      primary: false,
      padding: const EdgeInsets.only(top: 4, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (stackIdentity) ...[
            Align(alignment: Alignment.centerLeft, child: avatar),
            const SizedBox(height: 14),
            identity,
          ] else
            Row(
              children: [
                avatar,
                const SizedBox(width: 14),
                Expanded(child: identity),
              ],
            ),
          const SizedBox(height: 14),
          Container(
            key: ValueKey('peer_guardian_role_${subjectId}_$index'),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: ZyraColors.surfaceFill,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: guardian.isMain
                    ? accent.withValues(alpha: .38)
                    : ZyraColors.surfaceBorder,
              ),
            ),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: Icon(
                    guardian.isMain
                        ? Icons.verified_user_outlined
                        : Icons.shield_outlined,
                    size: 17,
                    color: guardian.isMain ? accent : ZyraColors.ink(.58),
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: ZyraAppText(
                    guardian.isMain ? 'Main Guardian' : 'Additional Guardian',
                    style: ZyraText.body(
                      size: 13,
                      color: guardian.isMain ? ZyraColors.goldText : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (hasCity || gender != null) ...[
            const SizedBox(height: 20),
            Divider(height: 1, color: ZyraColors.ink(.12)),
            const SizedBox(height: 16),
            if (hasCity) _RecordedDetail(label: 'City', value: city),
            if (hasCity && gender != null) const SizedBox(height: 16),
            if (gender != null)
              _RecordedDetail(
                label: 'Gender',
                value: gender,
                sourceValue: true,
              ),
          ],
        ],
      ),
    );
  }
}

class _RecordedDetail extends StatelessWidget {
  const _RecordedDetail({
    required this.label,
    required this.value,
    this.sourceValue = false,
  });

  final String label;
  final String value;
  final bool sourceValue;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ZyraAppText(label, style: ZyraText.detail()),
      const SizedBox(height: 4),
      sourceValue
          ? ZyraAppText(value, style: ZyraText.helper())
          : Text(value, style: ZyraText.helper()),
    ],
  );
}

class _GuardianStatus extends StatelessWidget {
  const _GuardianStatus({required this.unavailable});

  final bool unavailable;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Icon(
              unavailable ? Icons.lock_outline : Icons.people_outline,
              size: 36,
              color: ZyraColors.foregroundMuted,
            ),
          ),
          const SizedBox(height: 16),
          ZyraAppText(
            unavailable
                ? "Guardian details are unavailable."
                : "No Guardians linked.",
            key: ValueKey(
              unavailable
                  ? 'peer_guardians_unavailable'
                  : 'peer_guardians_empty',
            ),
            style: ZyraText.body(size: 16),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
