import 'zyra_named_copy_keys.dart';
import 'zyra_app_copy.dart';
import 'zyra_language_controller.dart';
import 'zyra_planned_copy_keys.dart';
import '../theme/zyra_button_style.dart';
import '../theme/zyra_card_metrics.dart';
import '../widgets/zyra_developer_title.dart';
import '../widgets/floating_nav_bar.dart';
import '../widgets/zyra_floating_surface.dart';
// LOCK 8 V3 / LOCK 15 V2: fictional Guardian presentation only. No service, RPC or member
// authority. The admitted shell owns changes and the lifetime of callbacks.
import 'package:flutter/material.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_preview_spacing.dart';
import '../theme/zyra_text.dart';
import '../theme/zyra_interaction_style.dart';
import '../widgets/zyra_tab_title.dart';
import '../widgets/zyra_request_tab_pill.dart';
import '../widgets/zyra_tap_feedback.dart';
import '../widgets/zyra_state_widgets.dart';
import '../widgets/zyra_profile_image.dart';
import '../widgets/zyra_profile_details_page.dart';
import '../widgets/zyra_browse_designs.dart' show ZyraBrowsePhotoBuilder;
import 'dart:ui' as ui;
import '../widgets/zyra_focus_dashboard.dart';
import '../widgets/zyra_profiles_components.dart';
import '../widgets/zyra_swipe_track.dart';
import '../models/seeker_profile.dart';
import 'zyra_request_activity_presentation.dart';
import 'zyra_one_journey_tab.dart'
    show ZyraJourneyTabCard, ZyraJourneyProfilesCard;
import 'zyra_one_journey_guardian_seeker.dart';
import 'zyra_one_journey_guardian_seekers.dart';
import 'zyra_one_journey_guardian_cards.dart';
import 'zyra_one_journey_guardian_action.dart';
import 'zyra_guardian_family_preview.dart';
import 'zyra_family_introduction_preview.dart';
import 'zyra_view_request_draft_model.dart' show DraftProfile, draftProfiles;
import 'zyra_planned_family_messaging_screens.dart'
    show ZyraFamilyMessageComposer;

enum ZyraGuardianReview { open, paused, continued }

enum ZyraGuardianConnection { pending, accepted, dismissed, blocked, none }

class ZyraGuardianTabsSnapshot {
  const ZyraGuardianTabsSnapshot({
    this.review = ZyraGuardianReview.open,
    this.hours = 41,
    this.reviewRevision = 0,
    this.connection = ZyraGuardianConnection.none,
    this.seeker = 0,
    this.requestSeeker = 0,
    this.requestsSent = false,
    this.requestsTab,
    this.connectReceived = false,
    this.networkIndex = 0,
    this.introduced = const {},
    this.sent = const {},
    this.attentionSeen = false,
    this.focusIndex = 0,
    this.consumedFocus = const {},
    this.freePlaceInviteExpiresAt,
  });
  // The existing fictional Family Review is already seen at startup.
  const ZyraGuardianTabsSnapshot.quiet()
    : this(consumedFocus: const {'review-open-0'});

  final ZyraGuardianReview review;
  final ZyraGuardianConnection connection;
  final int hours, seeker, requestSeeker, networkIndex, reviewRevision;
  final bool requestsSent, connectReceived, attentionSeen;
  final int? requestsTab;
  final Set<String> introduced, sent, consumedFocus;
  final int focusIndex;
  final DateTime? freePlaceInviteExpiresAt;
}

class _GuardianGlyphPainter extends CustomPainter {
  const _GuardianGlyphPainter({required this.check});

  final bool check;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    if (check) {
      path
        ..moveTo(size.width * .1, size.height * .52)
        ..lineTo(size.width * .38, size.height * .8)
        ..lineTo(size.width * .9, size.height * .18);
      canvas.drawPath(
        path,
        Paint()
          ..color = ZyraColors.foreground
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    } else {
      path
        ..moveTo(size.width * .1, size.height * .3)
        ..lineTo(size.width * .9, size.height * .3)
        ..lineTo(size.width * .5, size.height * .75)
        ..close();
      canvas.drawPath(path, Paint()..color = ZyraColors.foreground);
    }
  }

  @override
  bool shouldRepaint(covariant _GuardianGlyphPainter oldDelegate) =>
      oldDelegate.check != check;
}

class ZyraGuardianTabsState {
  ZyraGuardianTabsState([
    ZyraGuardianTabsSnapshot saved = const ZyraGuardianTabsSnapshot.quiet(),
  ]) : freePlaceInviteExpiresAt = saved.freePlaceInviteExpiresAt {
    review = saved.review;
    hours = saved.hours.clamp(0, 48);
    reviewRevision = saved.reviewRevision < 0 ? 0 : saved.reviewRevision;
    connection = saved.connection;
    seeker = saved.seeker.clamp(0, 1);
    requestSeeker = saved.requestSeeker.clamp(0, 2);
    requestsSent = saved.requestsSent;
    requestsTab = (saved.requestsTab ?? (saved.requestsSent ? 1 : 0)).clamp(
      0,
      2,
    );
    connectReceived = saved.connectReceived;
    networkIndex = saved.networkIndex.clamp(0, network.length - 1);
    introduced.addAll(
      saved.introduced.where(
        (id) => RegExp(r'^(adam|yusuf):(aisha|noor)$').hasMatch(id),
      ),
    );
    sent.addAll(saved.sent.where(validId));
    attentionSeen = saved.attentionSeen;
    focusIndex = saved.focusIndex < 0 ? 0 : saved.focusIndex;
    consumedFocus.addAll(saved.consumedFocus);
  }
  // Basic-only families are excluded before any Network card can be selected.
  static const candidates = [
    (
      id: 'aisha',
      name: 'Aisha',
      age: 29,
      city: 'London',
      guardianOne: true,
      verified: true,
    ),
    (
      id: 'basic-only',
      name: 'Basic-only sample',
      age: 27,
      city: 'York',
      guardianOne: false,
      verified: true,
    ),
    (
      id: 'noor',
      name: 'Noor',
      age: 25,
      city: 'Nottingham',
      guardianOne: true,
      verified: true,
    ),
    (
      id: 'unverified-sample',
      name: 'Hidden sample',
      age: 28,
      city: 'Leeds',
      guardianOne: true,
      verified: false,
    ),
  ];
  static final network = candidates
      .where((p) => p.guardianOne && p.verified)
      .toList(growable: false);
  static bool validId(String id) => network.any((p) => p.id == id);
  late ZyraGuardianReview review;
  late ZyraGuardianConnection connection;
  late int hours, seeker, requestSeeker, networkIndex, reviewRevision;
  late bool requestsSent, connectReceived, attentionSeen;
  late int requestsTab;
  final introduced = <String>{}, sent = <String>{}, consumedFocus = <String>{};
  late int focusIndex;
  // Explicitly seeded Founder sample. Never inferred from linked Guardians.
  final DateTime? freePlaceInviteExpiresAt;
  static const freePlaceInviteFocus = 'free-place-invite';
  String get reviewFocusId =>
      'review-${review == ZyraGuardianReview.paused ? 'paused' : 'open'}-$reviewRevision';
  String get seekerName => seeker == 0 ? 'Adam' : 'Yusuf';
  bool get main => seeker == 0;
  bool get canPrevious => networkIndex > 0;
  bool get canNext => networkIndex < network.length - 1;
  bool get hasUnseenReview =>
      review != ZyraGuardianReview.continued &&
      !consumedFocus.contains(reviewFocusId);
  bool get hasUnseenConnection =>
      connection == ZyraGuardianConnection.pending &&
      !consumedFocus.contains('connect-pending');
  bool get needsYou => hasUnseenReview || hasUnseenConnection;
  int get receivedCount =>
      connection == ZyraGuardianConnection.pending ||
          connection == ZyraGuardianConnection.accepted
      ? 1
      : 0;
  String get stage => switch (review) {
    ZyraGuardianReview.open => 'Family Review',
    ZyraGuardianReview.paused => 'Paused by family',
    ZyraGuardianReview.continued => 'Building a Life',
  };
  String get stageLine =>
      'Stage ${review == ZyraGuardianReview.continued ? 5 : 4} of 8 · $stage';
  String get introducedKey =>
      '${seekerName.toLowerCase()}:${network[networkIndex].id}';
  bool introducedForCurrent() => introduced.contains(introducedKey);
  int get introductionCount => introduced
      .where((id) => id.startsWith('${seekerName.toLowerCase()}:'))
      .length;
  ZyraGuardianTabsSnapshot get snapshot => ZyraGuardianTabsSnapshot(
    review: review,
    hours: hours,
    reviewRevision: reviewRevision,
    connection: connection,
    seeker: seeker,
    requestSeeker: requestSeeker,
    requestsSent: requestsSent,
    requestsTab: requestsTab,
    connectReceived: connectReceived,
    networkIndex: networkIndex,
    introduced: Set.unmodifiable(introduced),
    sent: Set.unmodifiable(sent),
    attentionSeen: attentionSeen,
    focusIndex: focusIndex,
    consumedFocus: Set.unmodifiable(consumedFocus),
    freePlaceInviteExpiresAt: freePlaceInviteExpiresAt,
  );
}

/// Display facts projected by the admitted shell; this card grants no access.
class ZyraGuardianJourneyCard {
  const ZyraGuardianJourneyCard({
    required this.id,
    required this.title,
    required this.details,
    required this.stageLine,
    this.stageLineCopy,
    this.photo,
    this.fullName,
    this.location,
    this.accessLabel,
    this.nextStep,
    this.seekerOne = false,
    this.unavailable = false,
    this.shared = true,
  });
  final String id, title, details, stageLine;
  final ZyraSourceCopy? stageLineCopy;
  final String? fullName, location, accessLabel, nextStep;
  final bool seekerOne, unavailable, shared;
  final ImageProvider? photo;
}

class ZyraGuardianJourneyPager extends StatefulWidget {
  const ZyraGuardianJourneyPager({
    super.key,
    required this.cards,
    required this.index,
    required this.identity,
    required this.onAction,
  }) : assert(cards.length > 0);
  final List<ZyraGuardianJourneyCard> cards;
  final int index;
  final Object? identity;
  final ValueChanged<String> onAction;

  @override
  State<ZyraGuardianJourneyPager> createState() => _GuardianJourneyPagerState();
}

class _GuardianJourneyPagerState extends State<ZyraGuardianJourneyPager> {
  int _revision = 0;
  final _track = ZyraSwipeController();

  @override
  Widget build(BuildContext context) {
    final revision = ++_revision;
    final identity = widget.identity;
    final index = widget.index.clamp(0, widget.cards.length - 1);
    final feedback = context
        .dependOnInheritedWidgetOfExactType<ZyraTapFeedback>();
    var revoked = false;
    bool current() {
      if (revoked) return false;
      if (!mounted ||
          revision != _revision ||
          !identical(identity, widget.identity) ||
          !(feedback?.canAct() ?? true)) {
        revoked = true;
        return false;
      }
      return true;
    }

    void select(int target) {
      if (!current() ||
          target == index ||
          target < 0 ||
          target >= widget.cards.length) {
        return;
      }
      setState(() => _revision++);
      widget.onAction('journey_select_${widget.cards[target].id}');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 24,
          child: Center(
            child: ZyraProfilesDots(
              count: widget.cards.length,
              index: index,
              dotKey: (i) => ValueKey('guardian_journey_dot_$i'),
              targetKey: (i) => ValueKey('guardian_journey_dot_target_$i'),
              canAct: current,
              onSelected: (target) {
                if (current()) _track.animateTo(target);
              },
            ),
          ),
        ),
        // The 6 pt dot ends 9 pt before the end of its touch slot.
        const SizedBox(height: 3),
        Expanded(
          child: ZyraSwipeTrack(
            key: const ValueKey('guardian_journey_card'),
            controller: _track,
            index: index,
            itemCount: widget.cards.length,
            motionIdentity: widget.cards.map((card) => card.id).join(','),
            canAct: current,
            onSettled: select,
            itemBuilder: (context, page) {
              final card = widget.cards[page];
              return Semantics(
                container: true,
                label: card.unavailable
                    ? zyraAppCopy(
                        context,
                        "User not found, {0} of {1}",
                        arguments: {
                          "0": zyraAppArgument(context, page + 1),
                          "1": zyraAppArgument(context, widget.cards.length),
                        },
                      )
                    : ZyraSourceCopy.capture(
                        '{0}, {1}, {2} of {3}',
                        arguments: {
                          '0': card.title,
                          '1': card.stageLineCopy ?? card.stageLine,
                          '2': page + 1,
                          '3': widget.cards.length,
                        },
                      ).display(context),
                child: ZyraJourneyProfilesCard(
                  surfaceKey: ValueKey('guardian_journey_person_${card.id}'),
                  scrollKey: ValueKey('guardian_journey_overlay_${card.id}'),
                  guardian: true,
                  card: ZyraJourneyTabCard(
                    id: card.id,
                    firstName: card.title,
                    fullName: card.title,
                    details: card.details,
                    stageNumber:
                        int.tryParse(
                          RegExp(
                                r'Stage (\d+)',
                              ).firstMatch(card.stageLine)?.group(1) ??
                              '',
                        ) ??
                        0,
                    stageLabel: card.stageLine.contains(' · ')
                        ? card.stageLine.split(' · ').skip(1).join(' · ')
                        : card.stageLine,
                    progressStage: !card.shared ? 0 : null,
                    nextStep: card.nextStep ?? card.stageLine,
                    photo: card.photo,
                    seekerOne: card.seekerOne,
                    unavailable: card.unavailable,
                  ),
                  unavailable: ZyraAppText(ZyraNamedCopy.k4a1793e9900c),
                  facts: [
                    ('WITH', card.fullName ?? card.details.split(' · ').first),
                    ('LOCATION', card.location ?? ''),
                    (
                      'YOU',
                      card.accessLabel ?? card.details.split('You: ').last,
                    ),
                    ('NEXT STEP', card.nextStep ?? card.stageLine),
                  ],
                  action: FilledButton(
                    key: const ValueKey('guardian_journey'),
                    onPressed: !card.shared
                        ? null
                        : ZyraTapFeedback.onTap(context, () {
                            if (!current() ||
                                page != index ||
                                _track.isMoving) {
                              return;
                            }
                            setState(() => _revision++);
                            widget.onAction('journey_open_${card.id}');
                          }, canAct: current),
                    style: ZyraButtonStyle.inCard(
                      FilledButton.styleFrom(
                        minimumSize: const Size(0, 52),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        backgroundColor: ZyraColors.goldTextFill,
                        foregroundColor: ZyraColors.foreground,
                        textStyle: ZyraText.button(size: 13),
                        shape: const StadiumBorder(),
                      ),
                    ),
                    child: ZyraAppText(
                      card.shared
                          ? ZyraPlannedCopy.k410819c1106a
                          : ZyraPlannedCopy.k4a21f25ee758,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// PF-8: the admitted caller owns families and actions. This pager owns only
/// the photo page; family swipes use the same track as Profiles.
class ZyraGuardianNetworkPager extends StatefulWidget {
  const ZyraGuardianNetworkPager({
    super.key,
    required this.profiles,
    required this.index,
    required this.seekerId,
    required this.seekerName,
    required this.unverified,
    required this.canAct,
    required this.introduced,
    required this.sent,
    required this.onAction,
    this.photoBuilder,
    this.identity,
  });
  final List<SeekerProfile> profiles;
  final int index;
  final String seekerId, seekerName;
  final bool unverified;
  final bool Function() canAct;
  final bool Function(String) introduced, sent;
  final ValueChanged<String> onAction;
  final ZyraBrowsePhotoBuilder? photoBuilder;
  final Object? identity;

  @override
  State<ZyraGuardianNetworkPager> createState() => _GuardianNetworkPagerState();
}

class _GuardianNetworkPagerState extends State<ZyraGuardianNetworkPager> {
  final _track = ZyraSwipeController();
  int _photoPage = 0, _revision = 0;

  @override
  void didUpdateWidget(ZyraGuardianNetworkPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index ||
        oldWidget.seekerId != widget.seekerId ||
        !identical(oldWidget.identity, widget.identity) ||
        oldWidget.unverified != widget.unverified ||
        oldWidget.profiles.map((p) => (p.id, p.photos.join('|'))).join() !=
            widget.profiles.map((p) => (p.id, p.photos.join('|'))).join()) {
      _photoPage = 0;
      _revision++;
    }
  }

  Widget _photo(
    BuildContext context,
    String source, {
    required double width,
    required double height,
    required Alignment alignment,
    required Key key,
  }) {
    final rendered =
        widget.photoBuilder?.call(
          context,
          source,
          width: width,
          height: height,
          alignment: alignment,
        ) ??
        ZyraProfileImage(
          source,
          width: width,
          height: height,
          alignment: alignment,
        );
    return widget.unverified
        ? ClipRect(
            key: key,
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: rendered,
            ),
          )
        : KeyedSubtree(key: key, child: rendered);
  }

  @override
  Widget build(BuildContext context) {
    final revision = ++_revision;
    final identity = widget.identity;
    final index = widget.index.clamp(0, widget.profiles.length - 1);
    final selected = widget.profiles[index];
    final page = _photoPage.clamp(0, selected.photos.length);
    final feedback = context
        .dependOnInheritedWidgetOfExactType<ZyraTapFeedback>();
    var revoked = false;
    bool current() {
      if (revoked) return false;
      if (!mounted ||
          revision != _revision ||
          !identical(identity, widget.identity) ||
          !widget.canAct() ||
          !(feedback?.canAct() ?? true)) {
        revoked = true;
        return false;
      }
      return true;
    }

    void photoPage(int target) {
      if (!current() || _track.isMoving) return;
      setState(() {
        _photoPage = target;
        _revision++;
      });
    }

    void act(String kind, SeekerProfile profile) {
      if (!current() || _track.isMoving || profile.id != selected.id) return;
      widget.onAction('network_${kind}_${widget.seekerId}:${profile.id}');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 24,
          child: ZyraProfilesDots(
            key: const ValueKey('guardian_network_photo_dots'),
            count: selected.photos.length + 1,
            index: page,
            dotKey: (i) => ValueKey('guardian_network_photo_dot_$i'),
            targetKey: (i) => ValueKey('guardian_network_photo_target_$i'),
            canAct: current,
            onSelected: photoPage,
          ),
        ),
        const SizedBox(height: 3),
        Expanded(
          child: ZyraSwipeTrack(
            key: const ValueKey('guardian_network_family_swipe'),
            controller: _track,
            index: index,
            itemCount: widget.profiles.length,
            motionIdentity: (
              widget.seekerId,
              widget.identity,
              widget.profiles.map((p) => p.id).join(','),
            ),
            canAct: current,
            onSettled: (target) {
              if (!current() || target == index) return;
              setState(() {
                _photoPage = 0;
                _revision++;
              });
              widget.onAction('network_select_${widget.profiles[target].id}');
            },
            itemBuilder: (context, family) {
              final person = widget.profiles[family];
              final personPage = family == index ? page : 0;
              final projected = SeekerProfile(
                id: person.id,
                firstName: person.firstName,
                surnameLine: widget.unverified ? null : person.surnameLine,
                age: person.age,
                city: widget.unverified ? 'Verify to see' : person.city,
                photos: person.photos,
                photoOne: person.photoOne,
                gender: person.gender,
                publicNationality: person.publicNationality,
                publicEthnicity: person.publicEthnicity,
                seekerPlan: person.seekerPlan,
                mainGuardianRelationship: person.mainGuardianRelationship,
              );
              final sent = widget.sent(person.id);
              final introduced = widget.introduced(person.id);
              Widget button(
                String label,
                String kind, {
                bool selected = false,
              }) => zyraProfilesPill(
                key: ValueKey('guardian_${kind}_confirm'),
                label: label,
                defaultAppearance: !selected,
                primary: selected,
                invitationSent: selected ? true : null,
                onTap: () => act(kind, person),
                minimumHeight: 48,
              );
              final actions = Column(
                key: const ValueKey('tour_network_actions'),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  button(
                    widget.unverified
                        ? 'Verify to connect'
                        : sent
                        ? 'Request sent'
                        : 'Connect with Guardian',
                    'connect',
                    selected: sent,
                  ),
                  const SizedBox(height: 8),
                  button(
                    widget.unverified
                        ? 'Verify to introduce'
                        : introduced
                        ? 'Introduced'
                        : 'Introduce to ${widget.seekerName}',
                    'introduce',
                    selected: introduced,
                  ),
                ],
              );
              return ZyraFloatingSurface(
                radius: 26,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: GestureDetector(
                    key: ValueKey('guardian_network_family_${person.id}'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (person.id == selected.id) {
                        photoPage((page + 1) % (person.photos.length + 1));
                      }
                    },
                    child: SizedBox.expand(
                      child: personPage == 0
                          ? ZyraProfileDetailsPage(
                              profile: projected,
                              fixedCard: true,
                              locationLabel: 'TOWN',
                              showCompatibility: false,
                              mainGuardianDetail: false,
                              showUnverifiedRing: false,
                              requestAction: actions,
                              requestActionHeight: 112,
                              firstPhoto: person.profilePhotoOne.isEmpty
                                  ? null
                                  : _photo(
                                      context,
                                      person.profilePhotoOne,
                                      width:
                                          ZyraProfileDetailsPage.photoSizeFor(
                                            person.seekerPlan,
                                          ),
                                      height:
                                          ZyraProfileDetailsPage.photoSizeFor(
                                            person.seekerPlan,
                                          ),
                                      alignment:
                                          ZyraProfileDetailsPage.photoAlignment,
                                      key: ValueKey(
                                        'guardian_network_initial_photo_${person.id}',
                                      ),
                                    ),
                            )
                          : _photo(
                              context,
                              person.photos[personPage - 1],
                              width: double.infinity,
                              height: double.infinity,
                              alignment: Alignment.center,
                              key: ValueKey(
                                'guardian_network_full_photo_${person.id}_$personPage',
                              ),
                            ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class ZyraGuardianTabsPresentation extends StatelessWidget {
  const ZyraGuardianTabsPresentation({
    super.key,
    required this.state,
    required this.page,
    required this.onAction,
    required this.photoFor,
    this.adamPhoto,
    this.adamAvatarAlignment = Offset.zero,
    required this.seekerGender,
    this.currentSeekerJourney,
    this.currentSeekerJourneyCopy,
    this.currentSeekerJourneyId,
    this.adamJourneyStage,
    this.linked = true,
    this.linkedSeekerNames = const ['Adam', 'Yusuf'],
    this.paid = true,
    this.adamMain = true,
    this.adamMembership = 'Seeker One',
    this.focusItems,
    this.circleFocus = const [],
    this.notificationCount = 0,
    this.newJourneyRequestCount = 0,
    this.receivedJourneyRequests = const [],
    this.sentJourneyRequests = const [],
    this.pastJourneyRequests = const [],
    this.requestSeekerNames = const [],
    this.endedJourneyCount = 0,
    this.tabClearance = false,
    this.canInteract,
    this.journeys = const [],
    this.journeyIndex = 0,
    this.journeyIdentity,
    this.familyOffer,
    this.freePlaceInvite = false,
    this.familyCanAct,
    this.introductionDeclined,
    this.introducingGuardianId = 'draft-guardian-hassan',
    this.madeIntroductions = const [],
    this.familyIntroductions,
    this.unverified = false,
    this.networkProfiles,
    this.networkPhotoBuilder,
    this.pastSummariesShared = false,
    this.seekersJourneys = const [],
    this.circleUnreadFor,
    this.salamBackFocus = const [],
    this.familyReviewVisible = true,
  });
  final ZyraGuardianTabsState state;
  final String page, seekerGender, adamMembership;
  final String? currentSeekerJourney, currentSeekerJourneyId;
  final ZyraSourceCopy? currentSeekerJourneyCopy;
  final String? adamJourneyStage;
  final ValueChanged<String> onAction;
  final String? Function(String) photoFor;
  final String? adamPhoto;
  final Offset adamAvatarAlignment;
  final bool linked, paid, adamMain;
  final bool unverified, pastSummariesShared;
  final List<ZyraGuardianCardJourney> seekersJourneys;
  final int Function(int)? circleUnreadFor;
  final List<ZyraFocusItem> salamBackFocus;
  final bool familyReviewVisible;
  final List<SeekerProfile>? networkProfiles;
  final ZyraBrowsePhotoBuilder? networkPhotoBuilder;
  final List<String> linkedSeekerNames;
  final List<ZyraFocusItem>? focusItems;
  final List<ZyraFocusItem> circleFocus;
  final int notificationCount, newJourneyRequestCount;
  final List<DraftProfile> receivedJourneyRequests, sentJourneyRequests;
  final List<Widget> pastJourneyRequests;
  final List<String> requestSeekerNames;
  final int endedJourneyCount;
  final bool tabClearance;
  final bool Function()? canInteract;
  final List<ZyraGuardianJourneyCard> journeys;
  final int journeyIndex;
  final Object? journeyIdentity;
  final ZyraGuardianFamilyInvite? familyOffer;
  final bool freePlaceInvite;
  final bool Function()? familyCanAct;
  final bool Function(String candidateId, String guardianId)?
  introductionDeclined;
  final String introducingGuardianId;
  final List<DraftProfile> madeIntroductions;
  final List<ZyraFamilyIntroductionPreview>? familyIntroductions;

  Iterable<ZyraFamilyIntroductionPreview> get _sentFamilyIntroductions =>
      familyIntroductions?.where((row) => row.id.startsWith('sent-')) ??
      const [];

  bool get _hasUnseenFamilyIntroduction =>
      !state.consumedFocus.contains('connect-pending') &&
      (state.hasUnseenConnection ||
          (familyIntroductions?.any(
                (row) =>
                    row.id == 'received-noor' &&
                    row.phase == ZyraFamilyIntroductionPhase.awaitingReply,
              ) ??
              false));

  String get _networkSeekerId => state.main ? 'draft-self' : 'draft-yusuf';
  Widget _text(
    Object text, {
    double size = 14,
    bool muted = false,
    bool gold = false,
  }) => Builder(
    builder: (context) {
      final shown = text is ZyraSourceCopy
          ? text.display(context)
          : text as String;
      final style = ZyraText.body(
        size: size,
        color: gold
            ? (size < 24 ? ZyraColors.goldText : ZyraColors.journeyGold)
            : muted
            ? ZyraColors.ink(.55)
            : ZyraColors.foreground,
      ).copyWith(height: 1.45);
      return Text(
        shown,
        style: zyraAppReadingStyle(context, style, text: shown),
      );
    },
  );
  Widget _title(String key, {double size = 28}) => ZyraAppText(
    key,
    style: ZyraText.heading(
      size: size,
    ).copyWith(fontWeight: FontWeight.w300, height: 1.2),
  );
  // R2 Larger Text: fit the longest word only when it cannot fit on one
  // line. Text still handles ordinary word wrapping and explicit line breaks.
  Widget _networkTitle() => Builder(
    builder: (context) {
      final label = zyraAppCopy(context, ZyraPlannedCopy.k1744b96470b5);
      return _fitNetworkLabel(
        label,
        zyraAppReadingStyle(context, ZyraText.pageTitle(), text: label),
        (scaler) =>
            ZyraTabTitle('Network', localizeCopy: true, textScaler: scaler),
      );
    },
  );

  Widget _networkLabel(Text label) => _fitNetworkLabel(
    label.data!,
    label.style!,
    (scaler) => scaler == null
        ? label
        : Text(
            label.data!,
            style: label.style,
            textAlign: label.textAlign,
            textScaler: scaler,
          ),
  );

  Widget _fitNetworkLabel(
    String label,
    TextStyle style,
    Widget Function(TextScaler?) buildLabel,
  ) => LayoutBuilder(
    builder: (context, constraints) {
      if (ZyraLanguageScope.previewOf(context) != null) return buildLabel(null);
      final scaler = MediaQuery.textScalerOf(context);
      final fontSize = style.fontSize!;
      if (scaler.scale(fontSize) <= fontSize) return buildLabel(null);
      var widest = 0.0;
      final painter = TextPainter(
        textDirection: Directionality.of(context),
        textScaler: scaler,
        locale: Localizations.maybeLocaleOf(context),
      );
      final inheritedStyle = DefaultTextStyle.of(context).style.merge(style);
      for (final word in label.split(RegExp(r'\s+'))) {
        painter.text = TextSpan(text: word, style: inheritedStyle);
        painter.layout();
        if (painter.width > widest) widest = painter.width;
      }
      painter.dispose();
      if (widest <= constraints.maxWidth) return buildLabel(null);
      return buildLabel(
        TextScaler.linear(
          scaler.scale(fontSize) /
              fontSize *
              constraints.maxWidth /
              widest *
              .995,
        ),
      );
    },
  );

  Text _buttonLabel(
    BuildContext context,
    String label, {
    bool network = false,
    bool requestSent = false,
    ZyraSourceCopy? copy,
  }) {
    var shown = label;
    var style = ZyraText.body(
      size: 13,
      color: requestSent ? ZyraColors.goldText : ZyraColors.foreground,
    ).copyWith(height: network ? 1.35 : 1.45);
    if (copy != null) {
      shown = copy.display(context);
      style = zyraAppReadingStyle(context, style, text: shown);
    }
    return Text(shown, textAlign: TextAlign.center, style: style);
  }

  Widget _button(
    String label,
    String action, {
    bool gold = false,
    bool network = false,
    bool requestSent = false,
    bool quiet = false,
    ZyraSourceCopy? copy,
  }) => Builder(
    builder: (context) {
      final text = _buttonLabel(
        context,
        label,
        network: network,
        requestSent: requestSent,
        copy: copy,
      );
      final button = TextButton(
        key: ValueKey('guardian_$action'),
        onPressed: ZyraTapFeedback.onTap(context, () => onAction(action)),
        style:
            (quiet || requestSent
            ? (ButtonStyle style) => style
            : ZyraButtonStyle.defaultStyle)(
              TextButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: network ? 10 : 14,
                  vertical: network ? 8 : 11,
                ),
                backgroundColor: quiet
                    ? Colors.transparent
                    : ZyraColors.surfaceFill,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                  side: quiet
                      ? BorderSide.none
                      : BorderSide(
                          color: gold
                              ? ZyraColors.journeyGold.withValues(alpha: .75)
                              : ZyraColors.surfaceBorder,
                        ),
                ),
              ),
            ),
        child: network ? _networkLabel(text) : text,
      );
      return ConstrainedBox(
        constraints: BoxConstraints(minHeight: network ? 52 : 46),
        child: requestSent
            ? ZyraFloatingSurface(radius: 28, child: button)
            : button,
      );
    },
  );
  Widget _box(
    Widget child, {
    bool gold = false,
    EdgeInsets padding = const EdgeInsets.all(16),
  }) => ZyraFloatingSurface(
    radius: 20,
    circle: false,
    gold: false,
    child: Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: ZyraColors.surfaceFill,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: gold
              ? ZyraColors.journeyGold.withValues(alpha: .6)
              : ZyraColors.surfaceBorder,
        ),
      ),
      child: child,
    ),
  );
  Widget _tile(
    ZyraSourceCopy title,
    ZyraSourceCopy detail,
    IconData icon,
    String action, {
    double bottomGap = 10,
  }) => Padding(
    padding: EdgeInsets.only(bottom: bottomGap),
    child: Builder(
      builder: (context) => InkWell(
        key: ValueKey('guardian_$action'),
        onTap: ZyraTapFeedback.onTap(context, () => onAction(action)),
        borderRadius: BorderRadius.circular(20),
        child: _box(
          Row(
            children: [
              ZyraFloatingSurface(
                radius: 12,
                circle: false,
                gold: false,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: ZyraColors.surfaceFill,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: ZyraColors.journeyGold, size: 20),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _text(title, size: 14),
                    _text(detail, size: 13, muted: true),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _text('›', muted: true),
            ],
          ),
        ),
      ),
    ),
  );
  Widget _header(
    Widget title, {
    Widget? trailing,
    CrossAxisAlignment alignment = CrossAxisAlignment.center,
    double bottomGap = 20,
  }) => Padding(
    padding: EdgeInsets.only(bottom: bottomGap),
    child: Row(
      crossAxisAlignment: alignment,
      children: [
        Expanded(child: title),
        ?trailing,
      ],
    ),
  );
  Widget _switcher(
    String label,
    String action, {
    bool chevron = true,
    bool enabled = true,
    IconData? icon,
  }) => Builder(
    builder: (context) {
      final switchable =
          enabled && (action != 'seeker' || linkedSeekerNames.length > 1);
      final text = label.replaceFirst(RegExp(r'^for '), '');
      return GestureDetector(
        key: ValueKey('guardian_$action'),
        behavior: HitTestBehavior.opaque,
        onTap: switchable
            ? ZyraTapFeedback.onTap(context, () => onAction(action))
            : null,
        child: ZyraFloatingSurface(
          radius: 22,
          child: Container(
            constraints: const BoxConstraints(minHeight: 38),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: ZyraColors.surfaceBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 14, color: ZyraColors.foreground),
                  const SizedBox(width: 4),
                ],
                _text(text, size: 14),
                if (chevron && switchable) ...[
                  const SizedBox(width: 4),
                  CustomPaint(
                    key: const ValueKey('guardian_seeker_chevron'),
                    size: const Size(12, 12),
                    painter: _GuardianGlyphPainter(check: false),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
  Widget _photo(String id) => ClipOval(
    child: ZyraAvatarImage(
      photoFor(id) ?? '',
      width: 54,
      height: 54,
      alignmentX: 0,
      alignmentY: 0,
    ),
  );
  Widget _segments(
    List<String> labels,
    int selected,
    String action, {
    bool sourceCopy = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: ZyraRequestTabRow(
      labels: labels,
      sourceCopy: sourceCopy,
      selectedIndex: selected,
      segmentKeys: [
        for (var i = 0; i < labels.length; i++) ValueKey('guardian_$action$i'),
      ],
      onChanged: (index) => onAction('$action$index'),
    ),
  );

  Widget _viewport(Widget child, {bool scroll = true, double bottom = 104}) =>
      Builder(
        builder: (context) {
          final clearance = tabClearance
              ? ZyraNavBarMetrics.contentBottomClearance(context)
              : bottom;
          return SafeArea(
            bottom: false,
            child: scroll
                ? ZyraShadowScrollView(
                    key: PageStorageKey('guardian_tabs_$page'),
                    padding: EdgeInsets.fromLTRB(
                      ZyraPreviewSpacing.pageMargin,
                      16,
                      ZyraPreviewSpacing.pageMargin,
                      clearance,
                    ),
                    child: child,
                  )
                : Padding(
                    padding: EdgeInsets.fromLTRB(
                      ZyraPreviewSpacing.pageMargin,
                      16,
                      ZyraPreviewSpacing.pageMargin,
                      tabClearance ? clearance : 0,
                    ),
                    child: child,
                  ),
          );
        },
      );
  Widget _quiet(
    String title,
    String detail,
    IconData icon, {
    bool network = false,
    Map<String, String> messageArguments = const {},
  }) {
    final empty = ZyraEmptyState(
      sourceCopy: true,
      messageArguments: messageArguments,
      icon: icon,
      title: title,
      message: detail,
      ctaLabel: network ? 'Open Network' : null,
      ctaKey: network ? const ValueKey('guardian_empty_network') : null,
      onCta: network ? () => onAction('network') : null,
    );
    return Expanded(
      child: tabClearance
          ? LayoutBuilder(
              builder: (context, bounds) => ZyraShadowScrollView(
                key: ValueKey('guardian_quick_empty_$page'),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: bounds.maxHeight),
                  child: empty,
                ),
              ),
            )
          : Builder(
              builder: (context) => Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.textScalerOf(context).scale(12.5) <= 12.5
                      ? 240
                      : 0,
                ),
                child: empty,
              ),
            ),
    );
  }

  List<ZyraFocusItem> _homeFocusItems(BuildContext context) {
    final review = state.review;
    final hours = state.hours;
    return [
      ...salamBackFocus,
      if (freePlaceInvite)
        ZyraFocusItem(
          id: ZyraGuardianTabsState.freePlaceInviteFocus,
          icon: Icons.verified_user_outlined,
          title: zyraAppCopy(
            context,
            '{0} asked you to be his Guardian',
            arguments: const {'0': 'Adam'},
          ),
          detail: zyraAppCopy(
            context,
            'His free Guardian Basic place is already used. You can still join on Guardian One.',
          ),
          actionLabel: zyraAppCopy(context, 'View'),
          actionKey: 'guardian_free_place_view',
          onAction: () => onAction('free_place_view'),
        ),
      if (familyOffer case final offer?)
        ZyraFocusItem(
          id: 'family-offer-${offer.revision}',
          icon: Icons.verified_user_outlined,
          title: zyraAppCopy(
            context,
            '{0} has given\nyou Guardian One',
            arguments: {'0': offer.seekerName},
          ),
          detail: ZyraSourceCopy.capture(
            'A place in {0}’s ZYRA Family. You pay nothing. Choose by {1}.',
            arguments: {
              '0': offer.seekerName,
              '1': ZyraDateArgument(
                offer.expiresAt,
                original: offer.chooseBy,
                style: ZyraDateArgumentStyle.monthDay,
              ),
            },
          ).display(context),
          actionLabel: zyraAppCopy(context, 'View'),
          actionKey: 'guardian_family_view',
          onAction: () => onAction('family_view'),
        ),
      if (linked &&
          familyReviewVisible &&
          review != ZyraGuardianReview.continued)
        ZyraFocusItem(
          id: state.reviewFocusId,
          icon: Icons.verified_user_outlined,
          title: zyraAppCopy(
            context,
            'Family Review for\n{0} and {1}',
            arguments: const {'0': 'Adam', '1': 'Sara'},
          ),
          detail: review == ZyraGuardianReview.paused
              ? zyraAppCopy(
                  context,
                  'You paused the move to Building a Life. {0} and {1} stay on Faith & Values. When your families have spoken, reopen the review for a fresh {2} hours.',
                  arguments: {
                    '0': 'Adam',
                    '1': 'Sara',
                    '2': zyraAppArgument(context, 48),
                  },
                )
              : zyraAppCopy(
                  context,
                  'Faith & Values is complete. Continue, or pause the move to the next stage. {0} hours left — if you do nothing, the Journey continues.',
                  arguments: {'0': zyraAppArgument(context, hours)},
                ),
          actionLabel: !adamMain
              ? ''
              : review == ZyraGuardianReview.paused
              ? zyraAppCopy(context, 'Reopen review')
              : zyraAppCopy(context, 'Continue'),
          actionKey: !adamMain
              ? null
              : review == ZyraGuardianReview.paused
              ? 'guardian_reopen'
              : 'guardian_continue',
          onAction: () {
            if (!adamMain) return;
            onAction(
              review == ZyraGuardianReview.paused ? 'reopen' : 'continue',
            );
          },
          secondaryLabel: adamMain && review == ZyraGuardianReview.open
              ? zyraAppCopy(context, 'Pause')
              : null,
          secondaryKey: 'guardian_pause',
          onSecondaryAction: adamMain && review == ZyraGuardianReview.open
              ? () => onAction('pause')
              : null,
        ),
      if (linked && paid && adamMain && _hasUnseenFamilyIntroduction)
        ZyraFocusItem(
          id: 'connect-pending',
          icon: Icons.forum_outlined,
          title: zyraAppCopy(
            context,
            '{0} · Connect\nwith Guardian',
            arguments: const {'0': 'Adam'},
          ),
          detail: zyraAppCopy(
            context,
            "{0}'s Main Guardian asks to connect about {1}.",
            arguments: const {'0': 'Noor', '1': 'Adam'},
          ),
          actionLabel: zyraAppCopy(context, 'View request'),
          actionKey: 'guardian_received',
          onAction: () => onAction('received'),
        ),
    ];
  }

  Widget _home(BuildContext context) {
    final hasRequest = linked && adamMain && newJourneyRequestCount > 0;
    final hasConnect =
        linked && paid && adamMain && _hasUnseenFamilyIntroduction;
    final items = [...circleFocus, ...(focusItems ?? _homeFocusItems(context))]
        .where((item) => !state.consumedFocus.contains(item.id))
        .toList(growable: false);
    return ZyraFocusDashboard(
      localizeCopy: true,
      canInteract: canInteract,
      greeting: linked
          ? zyraAppCopy(
              context,
              'Assalamu alaikum, {0}. You support {1} and {2}.',
              arguments: const {'0': 'Hassan', '1': 'Adam', '2': 'Yusuf'},
            )
          : zyraAppCopy(
              context,
              'Assalamu alaikum, {0}.',
              arguments: const {'0': 'Hassan'},
            ),
      items: items,
      initialIndex: state.focusIndex,
      onIndexChanged: (index) => onAction('focus_index_$index'),
      chips: [
        if (linked) ...[
          ZyraFocusChip(
            id: 'guardian_focus_adam',
            label: zyraAppCopy(
              context,
              '{0} · {1}',
              arguments: {
                '0': 'Adam',
                '1': zyraAppCopy(context, adamJourneyStage ?? state.stage),
              },
            ),
            icon: Icons.people_outline,
            onTap: () => onAction('focus_adam'),
          ),
          ZyraFocusChip(
            id: 'guardian_focus_yusuf',
            label: zyraAppCopy(
              context,
              '{0} · no Journey',
              arguments: const {'0': 'Yusuf'},
            ),
            icon: Icons.person_outline,
            onTap: () => onAction('focus_yusuf'),
          ),
        ],
      ],
      tiles: [
        ZyraFocusTile(
          id: 'guardian_requests',
          label: zyraAppCopy(context, 'Journey\nrequests'),
          status: hasRequest
              ? zyraAppCopy(
                  context,
                  '{0} new',
                  arguments: {'0': zyraAppArgument(context, newJourneyRequestCount)},
                )
              : zyraAppCopy(context, 'None'),
          icon: Icons.inbox_outlined,
          isNew: hasRequest,
          onTap: () => onAction('quick_requests'),
        ),
        ZyraFocusTile(
          id: 'guardian_connect',
          label: zyraAppCopy(context, 'Connect with\nGuardian'),
          status: paid
              ? hasConnect
                    ? zyraAppCopy(
                        context,
                        '{0} new',
                        arguments: {'0': zyraAppArgument(context, 1)},
                      )
                    : zyraAppCopy(
                        context,
                        '{0} sent',
                        arguments: {
                          '0': zyraAppArgument(
                            context,
                            familyIntroductions == null
                                ? state.sent.length
                                : _sentFamilyIntroductions.length,
                          ),
                        },
                      )
              : zyraAppCopy(context, 'Guardian One'),
          icon: Icons.forum_outlined,
          isNew: hasConnect,
          locked: !paid,
          onTap: () => onAction(paid ? 'quick_connect' : 'membership'),
        ),
        ZyraFocusTile(
          id: 'guardian_introductions',
          label: zyraAppCopy(context, 'Introductions'),
          status: paid
              ? zyraAppCopy(
                  context,
                  '{0} made',
                  arguments: {'0': zyraAppArgument(context, _madeIntroductionCount)},
                )
              : zyraAppCopy(context, 'Guardian One'),
          icon: Icons.groups_outlined,
          locked: !paid,
          onTap: () => onAction(paid ? 'quick_introductions' : 'membership'),
        ),
        ZyraFocusTile(
          id: 'guardian_ended',
          label: zyraAppCopy(context, 'Ended Journeys'),
          status: endedJourneyCount == 0
              ? zyraAppCopy(context, 'None')
              : zyraAppCopy(
                  context,
                  '{0} ended',
                  arguments: {'0': zyraAppArgument(context, endedJourneyCount)},
                ),
          icon: Icons.history,
          onTap: () => onAction('quick_ended'),
        ),
        ZyraFocusTile(
          id: 'guardian_notifications',
          label: zyraAppCopy(context, 'Notifications'),
          status: notificationCount > 0
              ? zyraAppCopy(
                  context,
                  '{0} new',
                  arguments: {'0': zyraAppArgument(context, notificationCount)},
                )
              : zyraAppCopy(context, 'Nothing new'),
          icon: Icons.notifications_none,
          isNew: notificationCount > 0,
          onTap: () => onAction('quick_notifications'),
        ),
      ],
    );
  }

  Widget _requests() {
    final eligible = linked && requestSeekerNames.isNotEmpty;
    final seeker = eligible
        ? requestSeekerNames[state.requestSeeker.clamp(
            0,
            requestSeekerNames.length - 1,
          )]
        : null;
    final requests = state.requestsTab == 1
        ? sentJourneyRequests
        : receivedJourneyRequests;
    return _viewport(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(
            ZyraDeveloperTitle(child: _title('Journey requests')),
            trailing: seeker == null
                ? null
                : _switcher(
                    seeker,
                    'request_seeker',
                    enabled: requestSeekerNames.length > 1,
                  ),
          ),
          _segments(
            const ['Received', 'Sent', 'Past'],
            state.requestsTab,
            'requests_tab_',
          ),
          if (!eligible)
            _text(const ZyraSourceCopy('Main Guardian only'), muted: true)
          else if (state.requestsTab == 2) ...[
            if (pastJourneyRequests.isEmpty)
              const ZyraRequestActivityEmpty(
                icon: Icons.history_outlined,
                title: 'No past requests.',
                message:
                    'Requests that were declined, expired or cancelled stay here.',
              )
            else
              for (final (i, row) in pastJourneyRequests.indexed) ...[
                if (i > 0)
                  const SizedBox(height: ZyraPreviewSpacing.cardToCard),
                row,
              ],
          ] else ...[
            for (final (i, person) in requests.indexed) ...[
              if (i > 0) const SizedBox(height: ZyraPreviewSpacing.cardToCard),
              _box(
                Row(
                  children: [
                    _photo(person.id.replaceFirst('draft-', '')),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${person.firstName} ${person.surname}'.trim(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            semanticsLabel:
                                '${person.firstName} ${person.surname}'.trim(),
                            style: ZyraText.body(
                              size: 20,
                              color: ZyraColors.foreground,
                            ).copyWith(height: 1.45),
                          ),
                          _text(
                            ZyraSourceCopy.capture(
                              '{0} · {1}',
                              arguments: {'0': person.age, '1': person.city},
                            ),
                            size: 13,
                            muted: true,
                          ),
                          _text(
                            state.requestsTab == 1
                                ? ZyraSourceCopy.capture(
                                    '{0} is waiting for a response',
                                    arguments: {'0': seeker},
                                  )
                                : ZyraSourceCopy.capture(
                                    'Journey request to {0}',
                                    arguments: {'0': seeker},
                                  ),
                            size: 13,
                            gold: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (requests.isEmpty)
              _text(
                state.requestsTab == 1
                    ? const ZyraSourceCopy('No sent requests yet.')
                    : const ZyraSourceCopy('No received requests yet.'),
                muted: true,
              ),
          ],
          if (eligible) ...[
            const SizedBox(height: 10),
            _text(
              const ZyraSourceCopy(
                'You see these as their Main Guardian. Each Seeker decides on their own requests.',
              ),
              size: 13,
              muted: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _connect() {
    final received = state.connectReceived;
    final empty = received
        ? (!linked || !adamMain || state.receivedCount == 0)
        : state.sent.isEmpty;
    return _viewport(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(ZyraDeveloperTitle(child: _title('Connect with Guardian'))),
          _segments(
            const ['Sent', 'Received'],
            received ? 1 : 0,
            'connect_tab_',
          ),
          if (empty)
            _quiet(
              received ? 'No requests received yet.' : 'No requests sent yet.',
              received
                  ? ZyraPlannedCopy.kdd2c7478e7bd
                  : ZyraPlannedCopy.k06e1c8dff1a1,
              Icons.forum_outlined,
              network: !received,
              messageArguments: const {'0': 'Adam'},
            )
          else ...[
            if (received)
              _connectionCard(
                'noor',
                accepted: state.connection == ZyraGuardianConnection.accepted,
              )
            else
              for (final (i, id) in state.sent.indexed) ...[
                if (i > 0)
                  const SizedBox(height: ZyraPreviewSpacing.cardToCard),
                _connectionCard(id),
              ],
            if (received &&
                state.connection == ZyraGuardianConnection.pending) ...[
              const SizedBox(height: 10),
              _text(
                ZyraSourceCopy.capture(
                  'Accepting opens a private chat between you and {0}’s Main Guardian about {1} and {0}. Only the two of you see it.',
                  arguments: {'0': 'Noor', '1': 'Adam'},
                ),
                size: 12,
                muted: true,
              ),
            ],
          ],
        ],
      ),
      scroll: !empty,
    );
  }

  String _familySeekerName(String id) => switch (id) {
    'draft-self' => 'Adam',
    'draft-yusuf' => 'Yusuf',
    _ => draftProfiles.firstWhere((p) => p.id == id).firstName,
  };

  String _familyStatus(
    ZyraFamilyIntroductionPreview row, {
    bool received = false,
  }) {
    final seeker = _familySeekerName(
      received ? row.receiverSeekerId : row.senderSeekerId,
    );
    final other = _familySeekerName(
      received ? row.senderSeekerId : row.receiverSeekerId,
    );
    return switch (row.phase) {
      ZyraFamilyIntroductionPhase.needsApproval =>
        'Waiting for $seeker’s Main Guardian to approve',
      ZyraFamilyIntroductionPhase.awaitingReply => 'Waiting for a response',
      ZyraFamilyIntroductionPhase.thinking =>
        'They replied: “Let us think about it”',
      ZyraFamilyIntroductionPhase.bothFamiliesOpen ||
      ZyraFamilyIntroductionPhase.choosingPlace =>
        'Both families are open · $seeker and $other are each asked privately',
      ZyraFamilyIntroductionPhase.preparing =>
        '$seeker and $other both said yes · Journey preparing',
      ZyraFamilyIntroductionPhase.notApproved => 'Not approved',
      ZyraFamilyIntroductionPhase.notTakenUp => 'Not taken up',
      ZyraFamilyIntroductionPhase.notTakenForward => 'Not taken forward',
    };
  }

  ZyraSourceCopy _familyStatusCopy(
    ZyraFamilyIntroductionPreview row, {
    bool received = false,
  }) {
    final seeker = _familySeekerName(
      received ? row.receiverSeekerId : row.senderSeekerId,
    );
    final other = _familySeekerName(
      received ? row.senderSeekerId : row.receiverSeekerId,
    );
    return switch (row.phase) {
      ZyraFamilyIntroductionPhase.needsApproval => ZyraSourceCopy(
        ZyraPlannedCopy.kd09487474889,
        arguments: {'0': seeker},
      ),
      ZyraFamilyIntroductionPhase.awaitingReply => const ZyraSourceCopy(
        ZyraPlannedCopy.kc0b6200d6314,
      ),
      ZyraFamilyIntroductionPhase.thinking => const ZyraSourceCopy(
        ZyraPlannedCopy.k8984584799f4,
        arguments: {'0': ZyraSourceCopy(ZyraPlannedCopy.k55f9d425b10a)},
      ),
      ZyraFamilyIntroductionPhase.bothFamiliesOpen ||
      ZyraFamilyIntroductionPhase.choosingPlace => ZyraSourceCopy(
        ZyraPlannedCopy.k12e31f32e119,
        arguments: {'0': seeker, '1': other},
      ),
      ZyraFamilyIntroductionPhase.preparing => ZyraSourceCopy(
        ZyraPlannedCopy.k673200215882,
        arguments: {'0': seeker, '1': other},
      ),
      ZyraFamilyIntroductionPhase.notApproved => const ZyraSourceCopy(
        ZyraPlannedCopy.kad2815011b06,
      ),
      ZyraFamilyIntroductionPhase.notTakenUp => const ZyraSourceCopy(
        ZyraPlannedCopy.k65fd70e68cc1,
      ),
      ZyraFamilyIntroductionPhase.notTakenForward => const ZyraSourceCopy(
        ZyraPlannedCopy.k707fb8ddc729,
      ),
    };
  }

  Widget _familyTitle(ZyraSourceCopy copy, {double size = 28}) => Builder(
    builder: (context) {
      final shown = copy.display(context);
      final style = ZyraText.heading(
        size: size,
      ).copyWith(fontWeight: FontWeight.w300, height: 1.2);
      return Text(
        shown,
        style: zyraAppReadingStyle(context, style, text: shown),
      );
    },
  );

  Widget _familyConnect() {
    final canReceive = linked && paid && adamMain;
    final received = canReceive && state.connectReceived;
    final rows = received
        ? familyIntroductions!.where((row) => row.id.startsWith('received-'))
        : _sentFamilyIntroductions;
    return _viewport(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(
            ZyraDeveloperTitle(
              child: _familyTitle(
                const ZyraSourceCopy(ZyraPlannedCopy.k0ca232135439),
              ),
            ),
          ),
          if (canReceive)
            _segments(
              const ['Sent', 'Received'],
              received ? 1 : 0,
              'connect_tab_',
              sourceCopy: true,
            ),
          if (rows.isEmpty)
            _quiet(
              received ? 'No requests received yet.' : 'No requests sent yet.',
              received
                  ? ZyraPlannedCopy.kdd2c7478e7bd
                  : ZyraPlannedCopy.k06e1c8dff1a1,
              Icons.forum_outlined,
              network: !received,
              messageArguments: const {'0': 'Adam'},
            )
          else ...[
            for (final (index, row) in rows.indexed) ...[
              if (index > 0)
                const SizedBox(height: ZyraPreviewSpacing.cardToCard),
              if (row.id == 'received-approval')
                _familyApproval(row)
              else
                _familyConnectionCard(row, received: received),
            ],
            if (received) ...[
              const SizedBox(height: 12),
              _familyField(
                'Only Main Guardians receive these. Choose a reply — the other family sees only your answer, no messages and no numbers. If both families are open, both Seekers are asked privately and a Journey begins only if both say yes.',
                const ZyraSourceCopy(ZyraPlannedCopy.kd437d9b4b0d7),
                size: 12,
                muted: true,
              ),
            ],
          ],
        ],
      ),
      scroll: rows.isNotEmpty,
    );
  }

  String _familyAction(String verb, ZyraFamilyIntroductionPreview row) =>
      'family_introduction:$verb:${row.id}:${row.phase.name}';

  Widget _familyApproval(ZyraFamilyIntroductionPreview row) {
    final person = draftProfiles.firstWhere(
      (p) => p.id == row.receiverSeekerId,
    );
    final status = switch (row.phase) {
      ZyraFamilyIntroductionPhase.needsApproval =>
        'Needs your approval · you are Adam’s Main Guardian',
      ZyraFamilyIntroductionPhase.notApproved => 'Not approved · Bilal is told',
      _ => 'You approved · sent to ${person.firstName}’s Main Guardian',
    };
    final statusCopy = switch (row.phase) {
      ZyraFamilyIntroductionPhase.needsApproval => const ZyraSourceCopy(
        ZyraPlannedCopy.k57b0de169bc1,
        arguments: {'0': 'Adam'},
      ),
      ZyraFamilyIntroductionPhase.notApproved => const ZyraSourceCopy(
        ZyraPlannedCopy.k3d8ca608cfec,
        arguments: {'0': 'Bilal'},
      ),
      _ => ZyraSourceCopy(
        ZyraPlannedCopy.k23fab77a7749,
        arguments: {'0': person.firstName},
      ),
    };
    return _familyConnectionBox(
      title: 'Bilal (Adam’s brother)',
      titleCopy: const ZyraSourceCopy(
        ZyraPlannedCopy.k5b5e8f059854,
        arguments: {'0': 'Bilal', '1': 'Adam'},
      ),
      subtitle:
          'Wants to introduce your family to ${person.firstName}’s · ${person.age} · ${person.city}',
      subtitleCopy: ZyraSourceCopy(
        ZyraPlannedCopy.ke8ba596e2c23,
        arguments: {'0': person.firstName, '1': person.age, '2': person.city},
      ),
      status: status,
      statusCopy: statusCopy,
      photo: 'maryam',
      actions: [
        if (row.phase == ZyraFamilyIntroductionPhase.needsApproval)
          _familyAnswerPair(
            row,
            decline: ('Not now', 'reject'),
            accept: ('Approve', 'approve'),
          ),
      ],
    );
  }

  Widget _familyConnectionCard(
    ZyraFamilyIntroductionPreview row, {
    required bool received,
  }) {
    final personId = received ? row.senderSeekerId : row.receiverSeekerId;
    final person = draftProfiles.firstWhere((p) => p.id == personId);
    final seeker = _familySeekerName(
      received ? row.receiverSeekerId : row.senderSeekerId,
    );
    final other = person.firstName;
    final awaitingReply =
        row.phase == ZyraFamilyIntroductionPhase.awaitingReply;
    final demo = switch (row.phase) {
      ZyraFamilyIntroductionPhase.needsApproval when !received => (
        'Demo: $seeker’s Main Guardian approves',
        'approve',
      ),
      ZyraFamilyIntroductionPhase.awaitingReply ||
      ZyraFamilyIntroductionPhase.thinking when !received => (
        'Demo: they reply “We’re open to this”',
        'open',
      ),
      ZyraFamilyIntroductionPhase.bothFamiliesOpen => (
        'Demo: $seeker and $other both say yes',
        'both_yes',
      ),
      _ => null,
    };
    final status = received && awaitingReply
        ? 'Asks to introduce your families · about $seeker'
        : received &&
              (row.phase == ZyraFamilyIntroductionPhase.thinking ||
                  row.phase == ZyraFamilyIntroductionPhase.notTakenUp)
        ? row.phase == ZyraFamilyIntroductionPhase.thinking
              ? 'You replied: “${row.reply!.label}”'
              : 'You replied: ${row.reply!.label}'
        : _familyStatus(row, received: received);
    final statusCopy = received && awaitingReply
        ? ZyraSourceCopy(
            ZyraPlannedCopy.k775ebb05cc98,
            arguments: {'0': seeker},
          )
        : received &&
              (row.phase == ZyraFamilyIntroductionPhase.thinking ||
                  row.phase == ZyraFamilyIntroductionPhase.notTakenUp)
        ? ZyraSourceCopy(
            row.phase == ZyraFamilyIntroductionPhase.thinking
                ? ZyraPlannedCopy.kb9c511ad26a3
                : ZyraPlannedCopy.ka7a8f101f439,
            arguments: {'0': ZyraSourceCopy(row.reply!.label)},
          )
        : _familyStatusCopy(row, received: received);
    return _familyConnectionBox(
      title: '$other’s Main Guardian',
      titleCopy: ZyraSourceCopy(
        ZyraPlannedCopy.k042a93f743a7,
        arguments: {'0': other},
      ),
      subtitle:
          'For $other, ${person.age} · ${person.city}${received ? '' : ' · about $seeker'}',
      subtitleCopy: ZyraSourceCopy(
        received
            ? ZyraPlannedCopy.k5d9e4e4fba55
            : ZyraPlannedCopy.k5994a6c42102,
        arguments: {'0': other, '1': person.age, '2': person.city, '3': seeker},
      ),
      status: status,
      statusCopy: statusCopy,
      photo: person.id.replaceFirst('draft-', ''),
      actions: [
        if (received && awaitingReply)
          for (final reply in ZyraFamilyIntroductionReply.values)
            _button(
              reply.label,
              _familyAction(reply.name, row),
              gold: reply == ZyraFamilyIntroductionReply.open,
              copy: ZyraSourceCopy(reply.label),
            )
        else if (received && row.phase == ZyraFamilyIntroductionPhase.thinking)
          _familyAnswerPair(
            row,
            decline: ('Not at this time', 'no'),
            accept: ('We’re open to this', 'open'),
          )
        else if (demo != null)
          _button(demo.$1, _familyAction(demo.$2, row)),
      ],
    );
  }

  Widget _familyAnswerPair(
    ZyraFamilyIntroductionPreview row, {
    required (String, String) decline,
    required (String, String) accept,
  }) => LayoutBuilder(
    builder: (context, constraints) {
      final declineCopy = ZyraSourceCopy(decline.$1);
      final acceptCopy = ZyraSourceCopy(accept.$1);
      bool fits(String original, ZyraSourceCopy copy) {
        final shown = _buttonLabel(context, original, copy: copy);
        final painter = TextPainter(
          text: TextSpan(text: shown.data, style: shown.style),
          textScaler: MediaQuery.textScalerOf(context),
          textDirection: Directionality.of(context),
          maxLines: 1,
        )..layout();
        final result = painter.width + 28 <= (constraints.maxWidth - 8) / 2;
        painter.dispose();
        return result;
      }

      final first = _button(
        decline.$1,
        _familyAction(decline.$2, row),
        quiet: true,
        copy: declineCopy,
      );
      final second = _button(
        accept.$1,
        _familyAction(accept.$2, row),
        gold: true,
        copy: acceptCopy,
      );
      if (!fits(decline.$1, declineCopy) || !fits(accept.$1, acceptCopy)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [first, const SizedBox(height: 8), second],
        );
      }
      return Row(
        children: [
          Expanded(child: first),
          const SizedBox(width: 8),
          Expanded(child: second),
        ],
      );
    },
  );

  Widget _familyConnectionBox({
    required String title,
    required String subtitle,
    required String status,
    required String photo,
    required List<Widget> actions,
    ZyraSourceCopy? titleCopy,
    ZyraSourceCopy? subtitleCopy,
    ZyraSourceCopy? statusCopy,
  }) => _box(
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _photo(photo),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _familyField(title, titleCopy, size: 20),
                  _familyField(subtitle, subtitleCopy, size: 13, muted: true),
                  _familyField(status, statusCopy, size: 13, gold: true),
                ],
              ),
            ),
          ],
        ),
        for (final action in actions) ...[const SizedBox(height: 8), action],
      ],
    ),
  );

  Widget _familyField(
    String original,
    ZyraSourceCopy? copy, {
    double size = 14,
    bool muted = false,
    bool gold = false,
  }) {
    if (copy == null) {
      return _text(original, size: size, muted: muted, gold: gold);
    }
    return Builder(
      builder: (context) {
        final shown = copy.display(context);
        final style = ZyraText.body(
          size: size,
          color: gold
              ? (size < 24 ? ZyraColors.goldText : ZyraColors.journeyGold)
              : muted
              ? ZyraColors.ink(.55)
              : ZyraColors.foreground,
        ).copyWith(height: 1.45);
        return Text(
          shown,
          style: zyraAppReadingStyle(context, style, text: shown),
        );
      },
    );
  }

  Widget _connectionCard(String id, {bool accepted = false}) {
    final person = ZyraGuardianTabsState.network.firstWhere((p) => p.id == id);
    return _box(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _photo(id),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _text(
                      ZyraSourceCopy.capture(
                        "{0}'s Main Guardian",
                        arguments: {'0': person.name},
                      ),
                      size: 20,
                    ),
                    _text(
                      ZyraSourceCopy.capture(
                        'For {0}, {1} · {2}',
                        arguments: {
                          '0': person.name,
                          '1': person.age,
                          '2': person.city,
                        },
                      ),
                      size: 13,
                      muted: true,
                    ),
                    _text(
                      id == 'noor' && state.connectReceived
                          ? accepted
                                ? const ZyraSourceCopy(
                                    'Connected · private chat',
                                  )
                                : ZyraSourceCopy.capture(
                                    'Asks to connect about {0}',
                                    arguments: {'0': 'Adam'},
                                  )
                          : const ZyraSourceCopy('Waiting for a response'),
                      size: 13,
                      gold: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (id == 'noor' && state.connectReceived) ...[
            const SizedBox(height: 12),
            if (accepted)
              _button(
                'Open chat',
                'chat',
                copy: const ZyraSourceCopy('Open chat'),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: _button(
                      'Accept',
                      'accept',
                      gold: true,
                      copy: const ZyraSourceCopy('Accept'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _button(
                      'Not now',
                      'dismiss',
                      copy: const ZyraSourceCopy('Not now'),
                    ),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }

  List<String> get _madeIntroductionEntries => {
    if (state.seekerName == 'Adam')
      for (final person in madeIntroductions)
        if (ZyraGuardianTabsState.validId(person.id.replaceFirst('draft-', '')))
          'adam:${person.id.replaceFirst('draft-', '')}',
    ...state.introduced.where(
      (id) => id.startsWith('${state.seekerName.toLowerCase()}:'),
    ),
  }.toList();

  int get _madeIntroductionCount => {
    ...state.introduced,
    for (final person in madeIntroductions)
      if (ZyraGuardianTabsState.validId(person.id.replaceFirst('draft-', '')))
        'adam:${person.id.replaceFirst('draft-', '')}',
  }.length;

  Widget _introductions() => _madeIntroductionEntries.isEmpty
      ? _viewport(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(
                ZyraDeveloperTitle(child: _title("Introductions you've made")),
              ),
              _quiet(
                'No introductions yet.',
                ZyraPlannedCopy.k21bba62d2a41,
                Icons.groups_outlined,
                network: true,
                messageArguments: {'0': state.seekerName},
              ),
            ],
          ),
          scroll: false,
        )
      : _viewport(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(
                ZyraDeveloperTitle(child: _title("Introductions you've made")),
              ),
              for (final (i, entry) in _madeIntroductionEntries.indexed) ...[
                if (i > 0)
                  const SizedBox(height: ZyraPreviewSpacing.cardToCard),
                _introductionMade(entry),
              ],
            ],
          ),
        );
  Widget _introductionMade(String entry) {
    final candidate = entry.split(':').last;
    final person = draftProfiles.firstWhere((p) => p.id == 'draft-$candidate');
    final declined =
        state.seekerName == 'Adam' &&
        (introductionDeclined?.call(person.id, introducingGuardianId) ?? false);
    return ZyraRequestActivityIdentity(
      key: ValueKey('guardian_introduction_$entry'),
      profile: SeekerProfile(
        id: person.id,
        firstName: person.firstName,
        surnameLine: person.surname,
        age: person.age,
        city: person.city,
        gender: 'female',
        photos: [?photoFor(candidate)],
      ),
      subtitle: declined
          ? 'Not taken forward'
          : 'Suggested to ${state.seekerName}',
      mutedSubtitle: declined,
    );
  }

  // Line119: the membership gate is a full-page presentation. The shell owns
  // linked names and the existing membership action; this grants no access.
  Widget _lockedNetwork(BuildContext context) {
    final names = linked ? linkedSeekerNames : const <String>[];
    final Object seeker = names.length == 1
        ? names.single
        : const ZyraSourceCopy('your Seekers');
    final Object suggestion = names.length == 1
        ? names.single
        : const ZyraSourceCopy('one of your Seekers');
    Widget row(IconData icon, ZyraSourceCopy title, ZyraSourceCopy detail) =>
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: ZyraColors.divider)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: ZyraColors.journeyGold.withValues(alpha: .5),
                  ),
                ),
                child: Icon(icon, color: ZyraColors.journeyGold, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.display(context),
                      style: zyraAppReadingStyle(
                        context,
                        ZyraText.mainText(),
                        text: title.display(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      detail.display(context),
                      style: zyraAppReadingStyle(
                        context,
                        ZyraText.body(
                          size: 13,
                          color: ZyraColors.foregroundMuted,
                        ),
                        text: detail.display(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
    return SafeArea(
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
            _header(_networkTitle()),
            Expanded(
              child: LayoutBuilder(
                builder: (context, bounds) => SingleChildScrollView(
                  key: const ValueKey('guardian_network_locked_scroll'),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: bounds.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    key: const ValueKey(
                                      'guardian_network_lock_circle',
                                    ),
                                    width: 102,
                                    height: 102,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: ZyraColors.journeyGold
                                            .withValues(alpha: .65),
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.lock_outline,
                                      color: ZyraColors.journeyGold,
                                      size: 34,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  ZyraAppText(
                                    ZyraPlannedCopy.kb5a9716fcd63,
                                    style: ZyraText.label(),
                                  ),
                                  const SizedBox(height: 6),
                                  ZyraAppText(
                                    "Network is part\nof Guardian One",
                                    textAlign: TextAlign.center,
                                    style: ZyraText.heading(size: 24).copyWith(
                                      fontWeight: FontWeight.w300,
                                      height: 1.25,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          row(
                            Icons.search,
                            const ZyraSourceCopy('Find other families'),
                            const ZyraSourceCopy(
                              'Browse Seekers whose Guardians are open to it',
                            ),
                          ),
                          row(
                            Icons.person_add_outlined,
                            ZyraSourceCopy.capture(
                              'Introduce someone to {0}',
                              arguments: {'0': seeker},
                            ),
                            ZyraSourceCopy.capture(
                              'Suggest a profile for {0} to look at',
                              arguments: {'0': suggestion},
                            ),
                          ),
                          row(
                            Icons.groups_outlined,
                            const ZyraSourceCopy(
                              'Connect with their Guardians',
                            ),
                            const ZyraSourceCopy(
                              'Talk Guardian to Guardian before anything moves',
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 12, bottom: 14),
                            child: ZyraAppText(
                              'Everything else you do for {0} stays the same.',
                              arguments: {
                                '0': zyraAppArgument(context, seeker),
                              },
                              textAlign: TextAlign.center,
                              style: ZyraText.body(
                                size: 13,
                                color: ZyraColors.foregroundMuted,
                              ),
                            ),
                          ),
                          TextButton(
                            key: const ValueKey('guardian_network_membership'),
                            onPressed: ZyraTapFeedback.onTap(
                              context,
                              () => onAction('membership'),
                            ),
                            style: ZyraButtonStyle.inCard(
                              TextButton.styleFrom(
                                minimumSize: const Size(double.infinity, 52),
                                backgroundColor: ZyraColors.primaryAction,
                                shape: const StadiumBorder(),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                            child: ZyraAppText(
                              ZyraPlannedCopy.k3627b76bb260,
                              style: ZyraText.body(
                                size: 13,
                                color: ZyraColors.onPrimaryAction,
                              ).copyWith(fontWeight: FontWeight.w400),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<SeekerProfile> get _networkPeople =>
      networkProfiles ??
      [
        for (final candidate in ZyraGuardianTabsState.network)
          for (final person in draftProfiles.where(
            (p) => p.id == 'draft-${candidate.id}',
          ))
            SeekerProfile(
              id: person.id,
              firstName: person.firstName,
              surnameLine: person.surname,
              age: person.age,
              city: person.city,
              photos: [?photoFor(candidate.id)],
              gender: 'female',
              seekerPlan: person.seekerOne ? ZyraPlan.one : ZyraPlan.basic,
              mainGuardianRelationship: 'Father',
              publicNationality: null,
              publicEthnicity: null,
            ),
      ];

  Widget _network(BuildContext context) {
    if (!paid && !unverified) return _lockedNetwork(context);
    final bottom = ZyraNavBarMetrics.contentBottomClearance(context);
    if (!linked) {
      return _viewport(
        Column(
          children: [
            _header(_networkTitle()),
            _tile(
              const ZyraSourceCopy('Invite your Seeker'),
              const ZyraSourceCopy('Support someone on their journey.'),
              Icons.add,
              'invite',
              bottomGap: 0,
            ),
          ],
        ),
        bottom: bottom,
      );
    }
    final people = _networkPeople;
    return _viewport(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(
            _networkTitle(),
            alignment: CrossAxisAlignment.start,
            bottomGap: 2,
            trailing: KeyedSubtree(
              key: const ValueKey('tour_network_seeker'),
              child: _switcher(state.seekerName, 'seeker'),
            ),
          ),
          Expanded(
            child: people.isEmpty
                ? const ZyraEmptyState(
                    sourceCopy: true,
                    icon: Icons.groups_outlined,
                    message: ZyraPlannedCopy.k87d4ac0f8697,
                  )
                : ZyraGuardianNetworkPager(
                    profiles: people,
                    index: state.networkIndex,
                    seekerId: _networkSeekerId,
                    seekerName: state.seekerName,
                    identity: journeyIdentity,
                    unverified: unverified,
                    canAct: canInteract ?? () => true,
                    photoBuilder: networkPhotoBuilder,
                    introduced: (familyId) => state.introduced.contains(
                      '${state.seekerName.toLowerCase()}:${familyId.replaceFirst('draft-', '')}',
                    ),
                    sent: (familyId) => familyIntroductions != null
                        ? _sentFamilyIntroductions.any(
                            (row) =>
                                row.senderSeekerId == _networkSeekerId &&
                                row.receiverSeekerId == familyId,
                          )
                        : state.sent.contains(
                            familyId.replaceFirst('draft-', ''),
                          ),
                    onAction: onAction,
                  ),
          ),
          SizedBox(height: bottom),
        ],
      ),
      scroll: false,
    );
  }

  Widget _confirm(bool introduction) {
    final people = _networkPeople;
    if (people.isEmpty) return const SizedBox.shrink();
    final person = people[state.networkIndex.clamp(0, people.length - 1)];
    final candidateId = person.id;
    final seekerId = _networkSeekerId;
    return ZyraGuardianActionPage(
      introduction: introduction,
      personName: person.firstName,
      personPhoto: person.profilePhotoOne.isEmpty
          ? null
          : person.profilePhotoOne,
      photoBuilder: networkPhotoBuilder,
      unverified: unverified,
      seekerName: state.seekerName,
      seekerGender: seekerGender,
      canAct: canInteract,
      onAction: (action) => onAction(
        action == 'introduce_send'
            ? 'introduce_$seekerId:$candidateId'
            : action == 'connect_send'
            ? 'connect_$seekerId:$candidateId'
            : action,
      ),
      familyIntroduction: familyIntroductions != null && !introduction,
      ownMainGuardian: state.main && adamMain,
    );
  }

  Widget _journeys(BuildContext context) => _viewport(
    Padding(
      padding: EdgeInsets.only(
        bottom: ZyraNavBarMetrics.contentBottomClearance(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.only(
              bottom: linked && journeys.isNotEmpty
                  ? ZyraPreviewSpacing.titleToDots
                  : 4,
            ),
            child: LayoutBuilder(
              key: const ValueKey('guardian_journeys_title_block'),
              builder: (context, constraints) {
                final switcher = _switcher('for ${state.seekerName}', 'seeker');
                if (MediaQuery.textScalerOf(context).scale(28) > 36 ||
                    constraints.maxWidth < 360) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ZyraTabTitle('Journeys', localizeCopy: true),
                      const SizedBox(height: 12),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: switcher,
                      ),
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(
                      child: ZyraTabTitle('Journeys', localizeCopy: true),
                    ),
                    switcher,
                  ],
                );
              },
            ),
          ),
          if (linked && journeys.isNotEmpty)
            Expanded(
              child: ZyraGuardianJourneyPager(
                cards: journeys,
                index: journeyIndex,
                identity: journeyIdentity,
                onAction: onAction,
              ),
            )
          else
            Expanded(
              child: ZyraEmptyState(
                icon: Icons.route_outlined,
                message: zyraAppCopy(context, ZyraPlannedCopy.k99bd450e88e5),
              ),
            ),
        ],
      ),
    ),
    scroll: false,
  );
  Widget _seekers(BuildContext context) => ZyraGuardianSeekersPager(
    linked: linked,
    paid: paid,
    journeys: seekersJourneys,
    circleUnreadFor: circleUnreadFor,
    pastSummariesShared: pastSummariesShared,
    selectedSeeker: state.seeker,
    adamMain: adamMain,
    adamMembership: adamMembership,
    adamJourney: currentSeekerJourney,
    adamPhoto: adamPhoto,
    adamAvatarAlignment: adamAvatarAlignment,
    identity: journeyIdentity,
    canAct: canInteract ?? () => true,
    onAction: onAction,
  );
  Widget _seeker() => ZyraGuardianSeekerPage(
    pastSummariesShared: pastSummariesShared,
    name: state.seekerName,
    photo: state.main ? adamPhoto : null,
    avatarAlignment: state.main ? adamAvatarAlignment : Offset.zero,
    gender: seekerGender,
    main: state.main && adamMain,
    linkedDate: state.main ? '20 Sep 2026' : '02 Oct 2026',
    linkedAt: state.main ? DateTime(2026, 9, 20) : DateTime(2026, 10, 2),
    journeys: state.main && adamMain
        ? paid
              ? 'View and Chat'
              : 'View only (Guardian Basic)'
        : 'As ${state.seekerName} allows, Journey by Journey',
    journeysCopy: state.main && adamMain
        ? paid
              ? const ZyraSourceCopy('View and Chat')
              : const ZyraSourceCopy('View only (Guardian Basic)')
        : ZyraSourceCopy.capture(
            'As {0} allows, Journey by Journey',
            arguments: {'0': state.seekerName},
          ),
    requests: state.main && adamMain ? 'You see them' : 'Main Guardian only',
    requestsCopy: state.main && adamMain
        ? const ZyraSourceCopy('You see them')
        : const ZyraSourceCopy('Main Guardian only'),
    currentJourney: currentSeekerJourney,
    currentJourneyCopy: currentSeekerJourneyCopy,
    onJourney: currentSeekerJourneyId == null
        ? null
        : () => onAction('seeker_journey_$currentSeekerJourneyId'),
    onCircle: () => onAction('circle'),
  );
  @override
  Widget build(BuildContext context) => switch (page) {
    'my_zyra' => _home(context),
    'requests' => _requests(),
    'connect' => familyIntroductions == null ? _connect() : _familyConnect(),
    'introductions' => _introductions(),
    'network' => _network(context),
    'introduce_confirm' => _confirm(true),
    'connect_confirm' => _confirm(false),
    'family_offer' =>
      familyOffer == null
          ? const SizedBox.shrink()
          : ZyraGuardianActionPage(
              introduction: false,
              personName: familyOffer!.seekerName,
              seekerName: familyOffer!.seekerName,
              seekerGender: familyOffer!.seekerGender,
              familyInvite: familyOffer,
              canAct: familyCanAct,
              onAction: onAction,
            ),
    'journeys' => _journeys(context),
    'seekers' => _seekers(context),
    'seeker' => _seeker(),
    _ => const SizedBox.shrink(),
  };
}

// LOCK8 V4: this accepted sample connection is Adam/Noor, independent of
// the currently selected Network person or supported Seeker.
class ZyraGuardianPrivateChat extends StatefulWidget {
  const ZyraGuardianPrivateChat({
    super.key,
    required this.onSend,
    required this.onReport,
    required this.onOptions,
    required this.canAct,
  });
  final VoidCallback onSend, onReport, onOptions;
  final bool Function() canAct;
  @override
  State<ZyraGuardianPrivateChat> createState() =>
      _ZyraGuardianPrivateChatState();
}

class _ZyraGuardianPrivateChatState extends State<ZyraGuardianPrivateChat> {
  final _controller = TextEditingController();
  final _messages = <String>[];
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _reportable(Widget child) {
    final canAct = widget.canAct;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      key: _messages.isEmpty ? const ValueKey('guardian_chat_report') : null,
      onLongPress: ZyraTapFeedback.onTap(
        context,
        widget.onReport,
        canAct: () => mounted && canAct(),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final canAct = widget.canAct;
    final onSend = widget.onSend;
    bool current() => mounted && canAct();
    final feedback = context
        .dependOnInheritedWidgetOfExactType<ZyraTapFeedback>();
    return ZyraTapFeedback(
      level: feedback?.level ?? () => ZyraInteractionStyle.hapticLevel,
      canAct: () => current() && (feedback?.canAct() ?? true),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: CustomScrollView(
                physics: const ScrollPhysics(),
                key: const ValueKey('guardian_chat_scroll'),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ZyraDeveloperTitle(
                            child: ZyraAppText(
                              'Guardian chat',
                              style: ZyraText.heading(
                                size: 28,
                              ).copyWith(fontWeight: FontWeight.w300),
                            ),
                          ),
                          const SizedBox(height: 20),
                          ZyraFloatingSurface(
                            radius: ZyraCardMetrics.floatingRadius,
                            child: Container(
                              key: const ValueKey('guardian_chat_header'),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: ZyraColors.surfaceFill,
                                borderRadius: BorderRadius.circular(
                                  ZyraCardMetrics.floatingRadius,
                                ),
                                border: Border.all(
                                  color: ZyraColors.surfaceBorder,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: ZyraColors.journeyGold,
                                      ),
                                    ),
                                    child: Text(
                                      'N',
                                      style: ZyraText.body(
                                        size: 20,
                                        color: ZyraColors.goldText,
                                      ).copyWith(fontWeight: FontWeight.w200),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ZyraAppText(
                                          "{0}’s Main Guardian",
                                          arguments: {"0": 'Noor'},
                                          style: ZyraText.mainText(),
                                        ),
                                        const SizedBox(height: 2),
                                        ZyraAppText(
                                          "ABOUT {0} AND {1}",
                                          arguments: {"0": 'ADAM', "1": 'NOOR'},
                                          style: ZyraText.label(),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ZyraFloatingSurface(
                                    circle: true,
                                    child: IconButton(
                                      key: const ValueKey(
                                        'guardian_chat_options',
                                      ),
                                      tooltip: zyraAppCopy(
                                        context,
                                        "Guardian chat options",
                                      ),
                                      style: IconButton.styleFrom(
                                        backgroundColor: ZyraColors.surfaceFill,
                                      ),
                                      onPressed: ZyraTapFeedback.onTap(
                                        context,
                                        widget.onOptions,
                                        canAct: () => current(),
                                      ),
                                      icon: const Icon(
                                        Icons.more_horiz,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _messages.isEmpty
                        ? Center(
                            child: _reportable(
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                  vertical: 28,
                                ),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 300,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.lock_outline,
                                        size: 24,
                                        color: ZyraColors.foregroundSecondary,
                                      ),
                                      const SizedBox(height: 14),
                                      ZyraAppText(
                                        "A private chat",
                                        textAlign: TextAlign.center,
                                        style: ZyraText.smallTitle(),
                                      ),
                                      const SizedBox(height: 6),
                                      ZyraAppText(
                                        "Only you and {0}’s Main Guardian see it. Keep it respectful — you can report anything here.",
                                        arguments: {"0": 'Noor'},
                                        textAlign: TextAlign.center,
                                        style: ZyraText.subtext(
                                          size: 13,
                                        ).copyWith(height: 1.45),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final message in _messages)
                                  Align(
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: _reportable(
                                      Container(
                                        margin:
                                            const EdgeInsetsDirectional.only(
                                              start: 68,
                                              top: 8,
                                            ),
                                        padding: const EdgeInsets.fromLTRB(
                                          14,
                                          10,
                                          14,
                                          10,
                                        ),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: ZyraColors.journeyGold,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              message,
                                              style: ZyraText.mainText(),
                                            ),
                                            const SizedBox(height: 4),
                                            ZyraAppText(
                                              ZyraPlannedCopy.ked5eb9a37e2d,
                                              style: ZyraText.detail(),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
            ZyraFamilyMessageComposer(
              controller: _controller,
              busy: !current(),
              contextEnabled: false,
              selectedContext: null,
              onChooseContext: () {},
              onRemoveContext: () {},
              onOpenContext: null,
              hint: 'Message Noor’s Main Guardian',
              privateGuardian: true,
              onSend: () {
                if (!current() || _controller.text.trim().isEmpty) return;
                setState(() => _messages.add(_controller.text.trim()));
                _controller.clear();
                onSend();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class ZyraGuardianChatOptions extends StatelessWidget {
  const ZyraGuardianChatOptions({
    super.key,
    required this.onReport,
    required this.onBlock,
    required this.onDone,
  });
  final VoidCallback onReport, onBlock, onDone;
  @override
  Widget build(BuildContext context) => Material(
    color: ZyraColors.modalSheetSurface,
    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
    child: SafeArea(
      top: false,
      bottom: false,
      child: SingleChildScrollView(
        key: const ValueKey('guardian_chat_options_scroll'),
        padding: const EdgeInsets.fromLTRB(23, 14, 23, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: ZyraColors.ink(.16),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 14),
            ZyraAppText('Guardian chat', style: ZyraText.smallTitle()),
            const SizedBox(height: 20),
            ListTile(
              key: const ValueKey('guardian_chat_options_report'),
              contentPadding: EdgeInsets.zero,
              minTileHeight: 48,
              dense: true,
              title: ZyraAppText(
                'Report a message',
                style: ZyraText.mainText(color: ZyraColors.dangerText),
              ),
              trailing: const Icon(Icons.chevron_right, size: 14),
              onTap: ZyraTapFeedback.onTap(context, onReport),
            ),
            Divider(color: ZyraColors.surfaceBorder, height: 1),
            ListTile(
              key: const ValueKey('guardian_chat_options_block'),
              contentPadding: EdgeInsets.zero,
              minTileHeight: 48,
              dense: true,
              title: ZyraAppText(
                "Block {0}’s Main Guardian",
                arguments: {"0": 'Noor'},
                style: ZyraText.mainText(color: ZyraColors.dangerText),
              ),
              trailing: const Icon(Icons.chevron_right, size: 14),
              onTap: ZyraTapFeedback.onTap(context, onBlock),
            ),
            Divider(color: ZyraColors.surfaceBorder, height: 1),
            const SizedBox(height: 16),
            ZyraFloatingSurface(
              gold: true,
              child: FilledButton(
                key: const ValueKey('guardian_chat_options_done'),
                style: ZyraButtonStyle.main(
                  FilledButton.styleFrom(
                    backgroundColor: ZyraColors.actionFill,
                    foregroundColor: ZyraColors.onAction,
                    minimumSize: const Size.fromHeight(46),
                  ),
                ),
                onPressed: ZyraTapFeedback.onTap(context, onDone),
                child: const ZyraAppText(ZyraPlannedCopy.k11a6767d5674),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
