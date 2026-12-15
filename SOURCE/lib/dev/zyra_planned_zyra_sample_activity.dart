import 'zyra_language_routes.dart';
import 'zyra_app_copy.dart';
import 'zyra_language_controller.dart';
import 'zyra_planned_copy_keys.dart';
import 'package:flutter/material.dart';

import '../data/zyra_journey_stages.dart';
import 'zyra_draft_timeline_presentation.dart';
import 'zyra_full_profile_preview.dart';
import 'zyra_family_introduction_preview.dart';
import 'zyra_draft_browse_utility_presentation.dart';
import 'zyra_draft_compatibility_presentation.dart';
import 'zyra_draft_compatibility_people.dart';
import 'zyra_draft_compatibility_preview.dart';
import 'zyra_help_safety_preview.dart';
import 'zyra_draft_timeline_preview.dart';
import 'zyra_one_journey_discovery_presentation.dart';
import 'zyra_request_activity_presentation.dart';
import 'zyra_request_capacity_choice.dart';
import 'zyra_view_request_draft_model.dart'
    show DraftProfile, DraftPastRequestOutcome;
import '../state/app_state.dart';
import '../state/zyra_developer_samples.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_confirm_sheet.dart';
import '../widgets/zyra_developer_title.dart';
import '../widgets/zyra_floating_surface.dart';
import '../widgets/zyra_profile_image.dart';
import 'zyra_planned_connections_section_controller.dart';

final _samples = ZyraDeveloperSamples.instance;

ZyraSourceCopy? _sampleScopedCopy(BuildContext context, ZyraSourceCopy copy) =>
    ZyraLanguageScope.previewOf(context)?.region == null ? null : copy;

ZyraSourceCopy _sampleRequestStatusCopy(
  DraftPastRequestOutcome status,
) => switch (status) {
  DraftPastRequestOutcome.notTakenUp => const ZyraSourceCopy('Not taken up'),
  DraftPastRequestOutcome.cancelled => const ZyraSourceCopy('Cancelled'),
  DraftPastRequestOutcome.youDeclined => const ZyraSourceCopy('You declined'),
  DraftPastRequestOutcome.youLetItGo => const ZyraSourceCopy('You let it go'),
};

// This reference field is produced only by ZyraDeveloperSamples._introductionFor
// from its declared Father/Mother/Brother labels, separately from the name.
ZyraSourceCopy _sampleIntroductionRelation(
  ZyraSampleIntroduction introduction,
) => ZyraSourceCopy(introduction.relation);

void _sampleCompatibility(
  BuildContext context,
  DraftProfile person,
  bool Function() current,
) {
  if (!_foreground(context)) return;
  final openingGeneration = _samples.generation;
  final originRoute = ModalRoute.of(context);
  bool admitted() =>
      context.mounted &&
      originRoute?.isActive == true &&
      _samples.isCurrentLease(openingGeneration) &&
      current() &&
      _samples.isSampleProfileVisible(person.id);
  if (!admitted()) return;
  Navigator.of(context).push<void>(
    zyraLanguageMaterialRoute<void>(
      sourceContext: context,
      builder: (_) => Scaffold(
        body: _SamplePageCanvas(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: ListenableBuilder(
                listenable: _samples,
                builder: (context, _) {
                  if (!admitted()) return const _SampleBack();
                  return ZyraDraftCompatibilityPresentation(
                    personName: person.firstName,
                    selfPhotoUrl:
                        'assets/dev/one_journey_photos/seeker_self.jpg',
                    personPhotoUrl: draftCompatibilityPhoto(person),
                    guardians: draftCompatibilityGuardians(person),
                    unverifiedViewer: _samples.unverified,
                    balance: 0,
                    overallScore: ZyraDraftCompatibilityPreview(
                      person.id,
                      balance: 0,
                    ).overallScore,
                    revealed: false,
                    canAct: admitted,
                  );
                },
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _sampleProfileOption(
  BuildContext profileContext,
  BuildContext originContext,
  DraftProfile person,
  ZyraFullProfileOption option,
  bool Function() current,
) async {
  if (!current() || !_samples.isSampleProfileVisible(person.id)) return;
  final lease = _samples.generation;
  if (option == ZyraFullProfileOption.report) {
    Navigator.of(profileContext).push<void>(
      zyraLanguageMaterialRoute<void>(
        sourceContext: profileContext,
        builder: (reportContext) => Scaffold(
          body: _SamplePageCanvas(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: ZyraDraftReportPresentation(
                  profile: _samples.profileFor(person),
                  ownerIdentity: (_samples.generation, person.id),
                  canSelect: current,
                  onSubmit: () {
                    if (!current()) return;
                    Navigator.of(reportContext).push<void>(
                      zyraLanguageMaterialRoute<void>(
                        sourceContext: reportContext,
                        builder: (doneContext) => Scaffold(
                          body: _SamplePageCanvas(
                            child: ZyraHelpSafetyPreview(
                              screen: ZyraHelpSafetyScreen.reportSent,
                              guardian: false,
                              firstName: '',
                              reportedName: person.firstName,
                              onReportDone: () {
                                if (!current()) return;
                                Navigator.of(doneContext).pop();
                                Navigator.of(reportContext).pop();
                              },
                              onBlockReported: () {
                                if (!current()) return;
                                Navigator.of(doneContext).pop();
                                Navigator.of(reportContext).pop();
                                _sampleProfileOption(
                                  profileContext,
                                  originContext,
                                  person,
                                  ZyraFullProfileOption.block,
                                  current,
                                );
                              },
                              onContactSent: () {},
                              onOpenData: () {},
                              onOpenDelete: () {},
                              onRequestData: () {},
                              onDelete: () {},
                              onClose: () {},
                              onDone: () {},
                              onLegal: (_) {},
                              onSubscriptions: () {},
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return;
  }
  final hide = option == ZyraFullProfileOption.hide;
  final journey = (_samples.activeRows ?? const <ZyraSampleJourney>[])
      .where((row) => row.person.id == person.id)
      .firstOrNull;
  if (journey != null) {
    final confirmed = await showZyraConfirm(
      context: profileContext,
      title:
          '${hide ? 'Hide' : 'Block'} ${person.firstName} and end your Journey?',
      body: hide
          ? 'Hiding ends this Journey permanently first. Your Timeline stays. ${person.firstName} won’t appear again. You can undo this in Settings → Hidden and blocked.'
          : 'Blocking ends this Journey permanently first. Your Timeline stays. ${person.firstName} can’t see or contact you and won’t be told you blocked them.',
      primaryLabel: hide ? 'End Journey and hide' : 'End Journey and block',
      secondaryLabel: 'Keep this Journey',
      canConfirm: () =>
          current() && (_samples.activeRows?.contains(journey) ?? false),
      visibilityListenable: _samples,
      isVisible: current,
    );
    if (!profileContext.mounted ||
        confirmed != true ||
        !current() ||
        !_samples.endActive(journey)) {
      return;
    }
  }
  if (!profileContext.mounted || !_samples.isCurrentLease(lease)) {
    return;
  }
  final changed = hide
      ? _samples.hideSampleProfile(person)
      : _samples.blockSampleProfile(person);
  if (!changed) return;
  Navigator.of(profileContext).pop();
  if (originContext.mounted) {
    _notice(
      originContext,
      journey == null
          ? hide
                ? 'Hidden. You can show them again in Settings → Hidden and blocked.'
                : 'Blocked. They can no longer see you or contact you.'
          : hide
          ? 'Your Journey with ${person.firstName} has ended. ${person.firstName} won’t appear again.'
          : 'Your Journey with ${person.firstName} has ended and ${person.firstName} is blocked.',
      sourceCopy: journey == null
          ? hide
                ? const ZyraSourceCopy(
                    'Hidden. You can show them again in Settings → Hidden and blocked.',
                  )
                : const ZyraSourceCopy(
                    'Blocked. They can no longer see you or contact you.',
                  )
          : ZyraSourceCopy(
              hide
                  ? 'Your Journey with {0} has ended. {1} won’t appear again.'
                  : 'Your Journey with {0} has ended and {1} is blocked.',
              arguments: {'0': person.firstName, '1': person.firstName},
            ),
    );
  }
}

bool _foreground(BuildContext context) =>
    context.mounted && (ModalRoute.of(context)?.isCurrent ?? true);

void showZyraSampleProfile(
  BuildContext context,
  DraftProfile person,
  bool Function() current, {
  String? suggestedBy,
  ZyraSourceCopy? suggestedByCopy,
  bool familyIntroduction = false,
  ZyraFullProfileSituation situation = ZyraFullProfileSituation.general,
  VoidCallback? onAction,
  ValueChanged<BuildContext>? onActionFromProfile,
  ValueChanged<BuildContext>? onSecondaryFromProfile,
  VoidCallback? onSecondary,
}) {
  if (!_foreground(context) || !current()) return;
  final originContext = context;
  Navigator.of(context).push<void>(
    zyraLanguageMaterialRoute<void>(
      sourceContext: context,
      fullscreenDialog: false,
      builder: (_) => ListenableBuilder(
        listenable: _samples,
        builder: (context, _) {
          if (!current()) return const Scaffold(body: _SampleBack());
          final profile = ZyraFullProfilePreview(
            profile: _samples.profileFor(person),
            situation: situation,
            introductionByline: suggestedBy,
            introductionBylineCopy: suggestedByCopy,
            familyIntroduction: familyIntroduction,
            canAct: current,
            photoBuilder:
                (
                  context,
                  source, {
                  required width,
                  required height,
                  required alignment,
                }) => ZyraProfileImage(
                  source.startsWith('data:image/') ? source : '',
                  width: width,
                  height: height,
                  fit: BoxFit.cover,
                  alignment: alignment,
                ),
            onAction: onActionFromProfile == null && onAction == null
                ? null
                : () {
                    if (!_foreground(context) || !current()) return;
                    if (onActionFromProfile != null) {
                      onActionFromProfile(context);
                    } else {
                      onAction!();
                    }
                  },
            onSecondary: onSecondary == null && onSecondaryFromProfile == null
                ? null
                : () {
                    if (!_foreground(context) || !current()) return;
                    if (onSecondaryFromProfile != null) {
                      onSecondaryFromProfile(context);
                    } else {
                      onSecondary!();
                    }
                  },
            onCompatibility: () =>
                _sampleCompatibility(context, person, current),
            onOption: (option) => _sampleProfileOption(
              context,
              originContext,
              person,
              option,
              current,
            ),
          );
          return familyIntroduction
              ? Material(type: MaterialType.transparency, child: profile)
              : profile;
        },
      ),
    ),
  );
}

void _notice(BuildContext context, String text, {ZyraSourceCopy? sourceCopy}) {
  if (context.mounted) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          sourceCopy?.display(context) ?? text,
          style: zyraAppReadingStyle(
            context,
            const TextStyle(),
            text: sourceCopy?.display(context) ?? text,
          ),
        ),
      ),
    );
  }
}

String _date(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final suffix = date.year == DateTime.now().year ? '' : ' ${date.year}';
  return '${date.day} ${months[date.month - 1]}$suffix';
}

String _name(DraftProfile person) =>
    '${person.firstName} ${person.surname}'.trim();

/// The same three request tabs and grouped Past cards used by LOCK 2 V3.
class ZyraDeveloperJourneyRequestsScreen extends StatefulWidget {
  const ZyraDeveloperJourneyRequestsScreen({
    super.key,
    this.tabClearance = false,
    this.initialTab = 0,
    this.onTabChanged,
    this.wrapTitle,
    this.sentCount,
    this.additionalSent,
  });

  final bool tabClearance;
  final int initialTab;
  final ValueChanged<int>? onTabChanged;
  final Widget Function(Widget)? wrapTitle;
  final Widget Function()? sentCount;
  final List<Widget> Function()? additionalSent;

  @override
  State<ZyraDeveloperJourneyRequestsScreen> createState() =>
      _ZyraDeveloperJourneyRequestsScreenState();
}

class _ZyraDeveloperJourneyRequestsScreenState
    extends State<ZyraDeveloperJourneyRequestsScreen> {
  final _expansion = ZyraConnectionsExpansionController();
  late int _tab;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab.clamp(0, 2);
  }

  @override
  void dispose() {
    _expansion.dispose();
    super.dispose();
  }

  bool _current() => mounted && _foreground(context) && _samples.isAuthorized;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: _SamplePageCanvas(
      child: ListenableBuilder(
        listenable: _samples,
        builder: (context, _) => !_samples.isAuthorized
            ? const _SampleBack()
            : ZyraRequestActivityPresentation(
                title: 'Journey requests',
                tabClearance: widget.tabClearance,
                wrapTitle:
                    widget.wrapTitle ??
                    ((title) => _SampleRouteTitle(title: title)),
                labels: const ['Received', 'Sent', 'Past'],
                selectedIndex: _tab,
                canInteract: _current,
                onChanged: (tab) {
                  if (!_current() || tab < 0 || tab > 2 || tab == _tab) return;
                  _expansion.collapseAll();
                  setState(() => _tab = tab);
                  widget.onTabChanged?.call(tab);
                },
                pages: [_pending(true), _pending(false), _past()],
              ),
      ),
    ),
  );

  List<Widget> _pending(bool incoming) {
    final rows =
        (incoming ? _samples.receivedRows : _samples.sentRows) ?? const [];
    final count = incoming ? null : widget.sentCount?.call();
    final extra = incoming
        ? const <Widget>[]
        : widget.additionalSent?.call() ?? const [];
    if (rows.isEmpty && extra.isEmpty) {
      return [
        ?count,
        ZyraRequestActivityEmpty(
          icon: Icons.mail_outline_rounded,
          title: incoming
              ? 'No received requests yet.'
              : 'No sent requests yet.',
          message: incoming
              ? 'Your Journey requests will appear here.'
              : 'Requests you send will appear here.',
        ),
      ];
    }
    return [
      ?count,
      ...extra,
      for (final request in rows) _requestCard(request),
    ];
  }

  Widget _requestCard(ZyraSampleRequest request) {
    final id = 'sample-request-${request.incoming}-${request.person.id}';
    final lease = _samples.generation;
    bool visible() => _samples.isCurrentLease(lease);
    bool present() => visible() && _samples.isRequestCurrent(request);
    bool current() =>
        _current() && _tab == (request.incoming ? 0 : 1) && present();
    final expiry = request.expiresAt;
    return ZyraRequestActivityCard(
      key: ValueKey(id),
      headerKey: ValueKey('$id-header'),
      profile: _samples.profileFor(request.person),
      subtitleCopy: request.incoming
          ? request.suggestedByOwnGuardian
                ? ZyraSourceCopy(
                    'Suggested by {0}’s Guardian',
                    arguments: {'0': request.person.firstName},
                  )
                : const ZyraSourceCopy('Journey request')
          : expiry == null
          ? const ZyraSourceCopy('Waiting for a response')
          : _sampleScopedCopy(
              context,
              ZyraSourceCopy(
                'Request sent. It expires on {0}.',
                arguments: {'0': expiry.toLocal()},
              ),
            ),
      subtitle: request.incoming
          ? request.suggestedByOwnGuardian
                ? 'Suggested by ${request.person.firstName}’s Guardian'
                : 'Journey request'
          : expiry == null
          ? 'Waiting for a response'
          : 'Request sent. It expires on ${MaterialLocalizations.of(context).formatMediumDate(expiry.toLocal())}.',
      cardId: id,
      controller: _expansion,
      canInteract: current,
      onToggle: () {
        if (!current()) return;
        if (_expansion.value == id) {
          _expansion.close(id);
        } else {
          _expansion.open(id);
        }
      },
      primary: ZyraOneJourneyConnectionsAction(
        label: 'View profile',
        labelCopy: const ZyraSourceCopy('View profile'),
        icon: Icons.visibility_outlined,
        onTap: () => showZyraSampleProfile(
          context,
          request.person,
          present,
          situation: request.incoming
              ? ZyraFullProfileSituation.received
              : ZyraFullProfileSituation.sent,
          onAction: request.incoming && _samples.canAccept(request)
              ? () {
                  if (!present()) return;
                  Navigator.of(context).pop();
                  _accept(request);
                }
              : null,
          onSecondary: request.incoming
              ? () async {
                  if (!present()) return;
                  final confirmed = await showZyraConfirm(
                    sourceCopy: true,
                    context: context,
                    title: ZyraPlannedCopy.k089868d4bc15,
                    body: ZyraPlannedCopy.kf3bd5b35479e,
                    primaryLabel: ZyraPlannedCopy.ka2d285b35287,
                    secondaryLabel: ZyraPlannedCopy.k3259de868228,
                    canConfirm: present,
                    visibilityListenable: _samples,
                    isVisible: visible,
                  );
                  if (!mounted ||
                      !context.mounted ||
                      confirmed != true ||
                      !present()) {
                    return;
                  }
                  if (_samples.declineOrCancel(request)) {
                    Navigator.of(context).pop();
                    _expansion.close(id);
                  }
                }
              : null,
        ),
      ),
      pairedActions: request.incoming
          ? (
              ZyraOneJourneyConnectionsAction(
                label: 'Decline',
                labelCopy: const ZyraSourceCopy('Decline'),
                icon: null,
                onTap: () =>
                    _showRequestRemoval(request, id, current, present, visible),
              ),
              ZyraOneJourneyConnectionsAction(
                label: 'Accept request',
                labelCopy: const ZyraSourceCopy('Accept request'),
                icon: null,
                onTap: _samples.canAccept(request)
                    ? () {
                        if (current()) _accept(request);
                      }
                    : null,
              ),
            )
          : null,
      actions: request.incoming
          ? const []
          : [
              ZyraOneJourneyConnectionsAction(
                label: 'Cancel request',
                labelCopy: const ZyraSourceCopy('Cancel request'),
                icon: Icons.close,
                onTap: () =>
                    _showRequestRemoval(request, id, current, present, visible),
              ),
            ],
    );
  }

  Future<void> _accept(ZyraSampleRequest request) async {
    if (!_samples.canAccept(request)) return;
    if (_samples.hasSparePlace) {
      final preparing = _samples.accept(request);
      if (preparing != null) _showPreparation(preparing);
      return;
    }
    final choices = _samples.capacityChoices(request);
    if (choices.isEmpty) return;
    final expectedGeneration = _samples.generation;
    final expectedCapacity = _samples.capacity;
    final expectedPlaces = _samples.placesUsed;
    final expectedActiveIds = _samples.activeRows
        ?.map((row) => row.id)
        .join(',');
    ZyraSampleJourney? selected;
    final preparing = await Navigator.of(context).push<ZyraSampleJourney>(
      zyraLanguageMaterialRoute<ZyraSampleJourney>(
        sourceContext: context,
        builder: (routeContext) => Scaffold(
          body: ListenableBuilder(
            listenable: _samples,
            builder: (context, _) {
              bool present() =>
                  _samples.isCurrentLease(expectedGeneration) &&
                  _samples.capacity == expectedCapacity &&
                  _samples.placesUsed == expectedPlaces &&
                  _samples.activeRows?.map((row) => row.id).join(',') ==
                      expectedActiveIds &&
                  _samples.isRequestCurrent(request);
              if (!present()) return const _SampleBack();
              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: StatefulBuilder(
                    builder: (context, setState) => ZyraRequestCapacityChoice(
                      firstName: request.person.firstName,
                      capacity: _samples.capacity,
                      selectedId: selected?.id,
                      items: [
                        for (final row in choices)
                          ZyraRequestCapacityItem(
                            id: row.id,
                            name: _name(row.person),
                            subtitle: '${row.person.age} · ${row.person.city}',
                            subtitleCopy: ZyraSourceCopy(
                              '{0} · {1}',
                              arguments: {
                                '0': row.person.age,
                                '1': row.person.city,
                              },
                            ),
                            portrait: ZyraProfileImage(
                              _samples.profileFor(row.person).photoUrl,
                              width: 52,
                              height: 52,
                            ),
                          ),
                      ],
                      onSelected: (id) {
                        if (_foreground(context) && present()) {
                          setState(
                            () => selected = choices.firstWhere(
                              (row) => row.id == id,
                            ),
                          );
                        }
                      },
                      onContinue: selected == null
                          ? null
                          : () async {
                              final ending = selected!;
                              if (!_foreground(context) || !present()) return;
                              final confirmed = await showZyraConfirm(
                                sourceCopy: true,
                                bodyArguments: {
                                  "0": (ending.person.firstName).toString(),
                                  "1": (request.person.firstName).toString(),
                                },
                                context: context,
                                title: ZyraPlannedCopy.keb2d835f92f7,
                                body: ZyraPlannedCopy.kceaffa8c1f45,
                                primaryLabel: ZyraPlannedCopy.kd5c097a09fa8,
                                secondaryLabel: ZyraPlannedCopy.k5e1229b96fde,
                                canConfirm: present,
                                visibilityListenable: _samples,
                                isVisible: () =>
                                    _samples.isCurrentLease(expectedGeneration),
                              );
                              if (confirmed != true ||
                                  !context.mounted ||
                                  !_foreground(context) ||
                                  !present()) {
                                return;
                              }
                              final preparing = _samples.accept(
                                request,
                                replace: ending,
                              );
                              if (preparing != null) {
                                Navigator.of(context).pop(preparing);
                              }
                            },
                      onCancel: () {
                        if (_foreground(context)) Navigator.of(context).pop();
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    if (preparing != null &&
        mounted &&
        _current() &&
        _samples.isCurrentLease(expectedGeneration)) {
      _showPreparation(preparing);
    }
  }

  void _showPreparation(ZyraSampleJourney row) {
    _expansion.collapseAll();
    _openSampleJourney(context, row);
  }

  Future<void> _showRequestRemoval(
    ZyraSampleRequest request,
    String id,
    bool Function() current,
    bool Function() present,
    bool Function() visible,
  ) async {
    if (!current()) return;
    final confirmed = await showZyraConfirm(
      sourceCopy: true,
      context: context,
      title: request.incoming
          ? ZyraPlannedCopy.k089868d4bc15
          : ZyraPlannedCopy.k1046a5651648,
      body: request.incoming
          ? ZyraPlannedCopy.kf3bd5b35479e
          : ZyraPlannedCopy.k7c1c0c5c72e5,
      primaryLabel: request.incoming
          ? ZyraPlannedCopy.ka2d285b35287
          : ZyraPlannedCopy.k56196683592d,
      secondaryLabel: ZyraPlannedCopy.k3259de868228,
      canConfirm: present,
      visibilityListenable: _samples,
      isVisible: visible,
    );
    if (confirmed == true && current() && _samples.declineOrCancel(request)) {
      _expansion.close(id);
    }
  }

  List<Widget> _past() {
    final rows = _samples.history ?? const [];
    if (rows.isEmpty) {
      return const [
        ZyraRequestActivityEmpty(
          icon: Icons.history_outlined,
          title: 'No past requests.',
          message:
              'Requests that were declined, expired or cancelled stay here.',
        ),
      ];
    }
    final groups = <(String, bool), List<ZyraSamplePastRequest>>{};
    for (final row in rows) {
      (groups[(row.request.person.id, row.request.incoming)] ??= []).add(row);
    }
    return [for (final group in groups.values) _pastCard(group)];
  }

  Widget _pastCard(List<ZyraSamplePastRequest> group) {
    final generation = _samples.generation;
    final latest = group.first;
    final request = latest.request;
    final id = 'sample-past-${request.person.id}-${request.incoming}';
    final direction = request.incoming ? 'Received' : 'Sent';
    final grouped = group.length > 1;
    final askAgain = grouped ? _samples.pastRequestAskAgainAfter(latest) : null;
    return ZyraPastRequestActivityCard(
      key: ValueKey(id),
      cardId: id,
      profile: _samples.profileFor(request.person),
      subtitleCopy: _sampleScopedCopy(
        context,
        ZyraSourceCopy(
          grouped
              ? request.incoming
                    ? 'Last received {0} · {1} requests'
                    : 'Last sent {0} · {1} requests'
              : request.incoming
              ? 'Received {0}'
              : 'Sent {0}',
          arguments: {'0': request.date, if (grouped) '1': group.length},
        ),
      ),
      statusCopy: _sampleRequestStatusCopy(latest.status),
      subtitle: grouped
          ? 'Last ${direction.toLowerCase()} ${_date(request.date)} · ${group.length} requests'
          : '$direction ${_date(request.date)}',
      status: latest.label,
      controller: grouped ? _expansion : null,
      canInteract: () =>
          _current() &&
          _samples.isCurrentLease(generation) &&
          _tab == 2 &&
          (_samples.history?.contains(latest) ?? false),
      historyCopies:
          !grouped || ZyraLanguageScope.previewOf(context)?.region == null
          ? null
          : [
              for (final row in group)
                (
                  date: ZyraSourceCopy(
                    request.incoming ? 'Received {0}' : 'Sent {0}',
                    arguments: {'0': row.request.date},
                  ),
                  status: _sampleRequestStatusCopy(row.status),
                ),
            ],
      history: grouped
          ? [
              for (final row in group)
                (
                  date: '$direction ${_date(row.request.date)}',
                  status: row.label,
                ),
            ]
          : const [],
      askAgainCopy: askAgain == null
          ? null
          : _sampleScopedCopy(
              context,
              ZyraSourceCopy(
                'You can ask {0} again from {1}.',
                arguments: {'0': request.person.firstName, '1': askAgain},
              ),
            ),
      askAgain: askAgain != null
          ? 'You can ask ${request.person.firstName} again from ${_date(askAgain)}.'
          : null,
    );
  }
}

class ZyraSampleEndedJourneyCard extends StatelessWidget {
  const ZyraSampleEndedJourneyCard({
    super.key,
    required this.row,
    required this.controller,
    this.onViewArchive,
    this.admitRestart,
  });
  final ZyraSampleJourney row;
  final ZyraConnectionsExpansionController controller;
  final VoidCallback? onViewArchive;
  final bool Function(BuildContext)? admitRestart;

  bool _present() => _samples.endedRows?.contains(row) ?? false;

  Future<void> _remove(BuildContext context, int generation) async {
    bool current() => _samples.isCurrentLease(generation) && _present();
    if (!_foreground(context) || !current()) return;
    final confirm = await showZyraConfirm(
      sourceCopy: true,
      bodyArguments: {"0": (row.person.firstName).toString()},
      context: context,
      title: ZyraPlannedCopy.kadb88971df27,
      body: ZyraPlannedCopy.kd208874be58e,
      primaryLabel: ZyraPlannedCopy.k87b4e97ef71e,
      secondaryLabel: ZyraPlannedCopy.k5e1229b96fde,
      canConfirm: current,
      visibilityListenable: _samples,
      isVisible: current,
    );
    if (confirm == true &&
        context.mounted &&
        _foreground(context) &&
        current() &&
        _samples.removeEnded(row)) {
      _notice(
        context,
        'Removed from your Journeys.',
        sourceCopy: const ZyraSourceCopy('Removed from your Journeys.'),
      );
    }
  }

  void _archive(BuildContext context, int generation) {
    if (!_foreground(context) ||
        !_samples.isCurrentLease(generation) ||
        !_present()) {
      return;
    }
    if (onViewArchive case final open?) {
      open();
      return;
    }
    Navigator.of(context).push<void>(
      zyraLanguageMaterialRoute<void>(
        sourceContext: context,
        builder: (_) => Scaffold(
          body: ZyraSampleEndedJourneyArchive(
            row: row,
            wrapTitle: (title) => _SampleRouteTitle(title: title),
          ),
        ),
      ),
    );
  }

  Future<void> _restart(BuildContext context, int generation) async {
    bool current() => _samples.isCurrentLease(generation) && _present();
    if (!_foreground(context) ||
        !current() ||
        !_samples.mayRestart(row) ||
        admitRestart?.call(context) == false) {
      return;
    }
    final confirm = await showZyraConfirm(
      sourceCopy: true,
      bodyArguments: {"0": (row.person.firstName).toString()},
      destructive: false,
      context: context,
      title: ZyraPlannedCopy.k7916fa9d5243,
      body: ZyraPlannedCopy.k25ae6e15058e,
      primaryLabel: ZyraPlannedCopy.k3a69f897298e,
      secondaryLabel: ZyraPlannedCopy.k5e1229b96fde,
      canConfirm: () => current() && _samples.mayRestart(row),
      visibilityListenable: _samples,
      isVisible: current,
    );
    if (confirm == true &&
        context.mounted &&
        _foreground(context) &&
        current() &&
        admitRestart?.call(context) != false &&
        _samples.restart(row)) {
      _notice(
        context,
        'Journey request sent.',
        sourceCopy: const ZyraSourceCopy('Journey request sent.'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final generation = _samples.generation;
    bool current() => _samples.isCurrentLease(generation) && _present();
    final id = 'sample-ended-${row.id}';
    return ZyraRequestActivityCard(
      key: ValueKey(id),
      headerKey: ValueKey('$id-header'),
      profile: _samples.profileFor(row.person),
      subtitle: 'Journey ended · Timeline kept',
      subtitleCopy: const ZyraSourceCopy('Journey ended · Timeline kept'),
      cardId: id,
      controller: controller,
      canInteract: () => _foreground(context) && current(),
      onToggle: () {
        if (!_foreground(context) || !current()) return;
        if (controller.value == id) {
          controller.close(id);
        } else {
          controller.open(id);
        }
      },
      primary: ZyraOneJourneyConnectionsAction(
        label: 'View Timeline',
        labelCopy: const ZyraSourceCopy('View Timeline'),
        icon: Icons.history_outlined,
        onTap: () => _archive(context, generation),
      ),
      actions: [
        ZyraOneJourneyConnectionsAction(
          label: 'Request a new Journey',
          labelCopy: const ZyraSourceCopy('Request a new Journey'),
          icon: Icons.people_outline,
          onTap: _samples.mayRestart(row)
              ? () => _restart(context, generation)
              : null,
        ),
        ZyraOneJourneyConnectionsAction(
          label: 'Remove from my Journeys',
          labelCopy: const ZyraSourceCopy('Remove from my Journeys'),
          icon: Icons.close,
          dangerLabel: true,
          onTap: () => _remove(context, generation),
        ),
      ],
    );
  }
}

/// The caller owns the archive route and its real navigation. Only this
/// selected sample attempt is projected; a later attempt cannot replace it.
class ZyraSampleEndedJourneyArchive extends StatefulWidget {
  const ZyraSampleEndedJourneyArchive({
    super.key,
    required this.row,
    required this.wrapTitle,
    this.tabClearance = false,
    this.canInteract,
  });
  final ZyraSampleJourney row;
  final Widget Function(Widget) wrapTitle;
  final bool tabClearance;
  final bool Function()? canInteract;

  @override
  State<ZyraSampleEndedJourneyArchive> createState() =>
      _ZyraSampleEndedJourneyArchiveState();
}

class _ZyraSampleEndedJourneyArchiveState
    extends State<ZyraSampleEndedJourneyArchive> {
  late final ZyraSampleJourney row;
  late final int generation;
  final _sourceLifetime = ValueNotifier(true);
  late final _archiveListenable = Listenable.merge([_samples, _sourceLifetime]);

  @override
  void initState() {
    super.initState();
    row = widget.row;
    generation = _samples.generation;
  }

  bool _present() =>
      mounted &&
      _sourceLifetime.value &&
      identical(widget.row, row) &&
      (_samples.endedRows?.contains(row) ?? false);

  @override
  void dispose() {
    final lifetime = _sourceLifetime;
    // A detail route can outlive its source page. Withdraw it after the
    // source's frame is unlocked rather than notifying during disposal.
    // The value remains owned by any pushed detail until that route retires.
    Future<void>.microtask(() {
      lifetime.value = false;
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _SamplePageCanvas(
    child: ListenableBuilder(
      listenable: _samples,
      builder: (context, _) =>
          !_samples.isCurrentLease(generation) || !_present()
          ? const _SampleBack()
          : ZyraEndedJourneyArchivePresentation(
              profile: _samples.profileFor(row.person),
              wrapTitle: widget.wrapTitle,
              tabClearance: widget.tabClearance,
              canInteract: () =>
                  _foreground(context) &&
                  (widget.canInteract?.call() ?? true) &&
                  _samples.isCurrentLease(generation) &&
                  _present(),
              onTimeline: () => _archiveDetail(context, generation, 0),
              onBio: () => _archiveDetail(context, generation, 1),
              onGuardians: () => _archiveDetail(context, generation, 2),
            ),
    ),
  );

  void _archiveDetail(BuildContext context, int generation, int page) {
    bool present() => _samples.isCurrentLease(generation) && _present();
    if (!_foreground(context) ||
        !present() ||
        widget.canInteract?.call() == false) {
      return;
    }
    Navigator.of(context).push<void>(
      zyraLanguageMaterialRoute<void>(
        sourceContext: context,
        builder: (_) => Scaffold(
          body: _SamplePageCanvas(
            child: ListenableBuilder(
              listenable: _archiveListenable,
              builder: (context, _) {
                if (!present()) return const _SampleBack();
                if (page == 0) {
                  return SafeArea(
                    child: Column(
                      children: [
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: BackButton(),
                        ),
                        Expanded(
                          child: ZyraDraftTimelinePresentation(
                            subjectId: row.id,
                            firstName: row.person.firstName,
                            ownedViewport: true,
                            view: ZyraDraftTimelineView(
                              frozen: true,
                              entries: [
                                ZyraDraftTimelineEntry(
                                  type: 'journey_ended',
                                  occurredOn: row.endedAt,
                                  attemptId: row.id,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                final bio = page == 1;
                return SafeArea(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
                    children: [
                      _SampleRouteTitle(
                        title: ZyraAppText(
                          bio ? 'Journey Bio' : 'Guardians',
                          style: ZyraText.pageTitle(),
                        ),
                      ),
                      const SizedBox(height: 20),
                      ZyraFloatingSurface(
                        circle: false,
                        gold: false,
                        radius: 22,
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: ZyraColors.cardSurface,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: ZyraColors.surfaceBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ZyraAppText(
                                bio
                                    ? "Not shared in this Journey"
                                    : "No saved Guardian details",
                                style: ZyraText.smallTitle(),
                              ),
                              const SizedBox(height: 10),
                              ZyraAppText(
                                bio
                                    ? "Journey Bio was not shared before this Journey ended. Opening its archive does not unlock private details."
                                    : "No Guardian details were saved in this archive. Today’s Guardian list is not a record of this past Journey.",
                                style: ZyraText.body(size: 14),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

void _openSampleJourney(BuildContext context, ZyraSampleJourney row) {
  if (!_foreground(context) || !(_samples.activeRows?.contains(row) ?? false)) {
    return;
  }
  final lease = _samples.generation;
  Navigator.of(context).push<void>(
    zyraLanguageMaterialRoute<void>(
      sourceContext: context,
      builder: (_) => _SampleJourneyScreen(attemptId: row.id, lease: lease),
    ),
  );
}

class _SampleJourneyScreen extends StatelessWidget {
  const _SampleJourneyScreen({required this.attemptId, required this.lease});
  final String attemptId;
  final int lease;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: _SamplePageCanvas(
      child: ListenableBuilder(
        listenable: _samples,
        builder: (context, _) {
          final row = _samples.activeRows
              ?.where((row) => row.id == attemptId)
              .firstOrNull;
          if (row == null || !_samples.isCurrentLease(lease)) {
            return const _SampleBack();
          }
          final person = row.person;
          final ownReady = _samples.ready(row, peer: false);
          final peerReady = _samples.ready(row, peer: true);
          final stage = ZyraJourneyStages.of(row.stage);
          bool present() =>
              _samples.isCurrentLease(lease) &&
              (_samples.activeRows?.contains(row) ?? false);
          return SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 20, 10),
                  child: Row(
                    children: [
                      const BackButton(),
                      Expanded(
                        child: ZyraDeveloperTitle(
                          child: ZyraAppText(
                            ZyraPlannedCopy.kce04fa00d643,
                            arguments: {
                              "0": zyraAppArgument(context, person.firstName),
                            },
                            style: ZyraText.pageTitle(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    physics: const ScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    children: [
                      if (row.preparing) ...[
                        ZyraAppText(
                          "Choose to begin, together.",
                          style: ZyraText.bigLine(),
                        ),
                        const SizedBox(height: 12),
                        ZyraAppText(
                          "You both accepted the invitation. Each person still chooses to begin. Until then, no conversation or private compatibility result opens.",
                          style: ZyraText.subtext(size: 14),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          ownReady
                              ? zyraAppCopy(context, "You: ready")
                              : zyraAppCopy(context, "You: not yet confirmed"),
                          style: ZyraText.body(
                            size: 14,
                            color: ZyraColors.accentOnCanvas,
                          ),
                        ),
                        Text(
                          peerReady
                              ? zyraAppCopy(
                                  context,
                                  "{0}: ready",
                                  arguments: {
                                    "0": zyraAppArgument(
                                      context,
                                      person.firstName,
                                    ),
                                  },
                                )
                              : zyraAppCopy(
                                  context,
                                  "{0}: waiting",
                                  arguments: {
                                    "0": zyraAppArgument(
                                      context,
                                      person.firstName,
                                    ),
                                  },
                                ),
                          style: ZyraText.subtext(size: 14),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed: ownReady
                              ? null
                              : () {
                                  if (_foreground(context) && present()) {
                                    _samples.markReady(row, peer: false);
                                  }
                                },
                          child: ZyraAppText(
                            ownReady ? "You are ready" : "I’m ready to begin",
                          ),
                        ),
                        OutlinedButton(
                          onPressed: peerReady
                              ? null
                              : () {
                                  if (_foreground(context) && present()) {
                                    _samples.markReady(row, peer: true);
                                  }
                                },
                          child: Text(
                            'Demo: ${person.firstName} confirms readiness',
                          ),
                        ),
                        FilledButton(
                          onPressed: ownReady && peerReady
                              ? () {
                                  if (_foreground(context) && present()) {
                                    _samples.begin(row);
                                  }
                                }
                              : null,
                          child: const ZyraAppText('Begin your Journey'),
                        ),
                      ] else if (stage != null) ...[
                        ZyraAppText(stage.label, style: ZyraText.bigLine()),
                        const SizedBox(height: 12),
                        ZyraAppText(
                          stage.introduction,
                          style: ZyraText.subtext(size: 14),
                        ),
                      ],
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () async {
                          if (!_foreground(context) || !present()) return;
                          final confirmed = await _confirmEnd(
                            context,
                            row,
                            present,
                            lease,
                          );
                          if (confirmed &&
                              context.mounted &&
                              _foreground(context) &&
                              present() &&
                              _samples.endActive(row)) {
                            Navigator.of(context).pop();
                          }
                        },
                        child: const ZyraAppText(ZyraPlannedCopy.k6d284de37f22),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

Future<bool> _confirmEnd(
  BuildContext context,
  ZyraSampleJourney row,
  bool Function() present,
  int lease,
) async =>
    await showZyraConfirm(
      sourceCopy: true,
      bodyArguments: {"0": (row.person.firstName).toString()},
      context: context,
      title: ZyraPlannedCopy.k403e6b252d0e,
      body: row.preparing
          ? ZyraPlannedCopy.kf54dc5997473
          : ZyraPlannedCopy.k11ba5f5bdf57,
      primaryLabel: ZyraPlannedCopy.k6d284de37f22,
      secondaryLabel: ZyraPlannedCopy.k5e1229b96fde,
      canConfirm: present,
      visibilityListenable: _samples,
      isVisible: () => _samples.isCurrentLease(lease),
    ) ==
    true;

class _SampleRouteTitle extends StatelessWidget {
  const _SampleRouteTitle({required this.title});
  final Widget title;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const BackButton(),
      Expanded(child: ZyraDeveloperTitle(child: title)),
    ],
  );
}

class _SampleBack extends StatelessWidget {
  const _SampleBack();

  @override
  Widget build(BuildContext context) => Material(
    color: ZyraColors.ivoryTop,
    child: const SafeArea(
      child: Align(alignment: Alignment.topLeft, child: BackButton()),
    ),
  );
}

class _SamplePageCanvas extends StatelessWidget {
  const _SamplePageCanvas({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: ZyraColors.genderGradient(AppState.instance.gender),
    ),
    child: child,
  );
}

class ZyraSampleActiveJourneyCard extends StatelessWidget {
  const ZyraSampleActiveJourneyCard({super.key, required this.row});
  final ZyraSampleJourney row;

  @override
  Widget build(BuildContext context) {
    final lease = _samples.generation;
    bool present() =>
        _samples.isCurrentLease(lease) &&
        (_samples.activeRows?.contains(row) ?? false);
    return ZyraOneJourneyConnectionsActiveCard(
      profile: _samples.profileFor(row.person),
      stageLabel: row.preparing
          ? 'Preparing'
          : ZyraJourneyStages.labelFor(row.stage),
      primaryAction: OutlinedButton(
        onPressed: () {
          if (present()) _openSampleJourney(context, row);
        },
        child: const ZyraAppText(ZyraPlannedCopy.k3f72465ed8ee),
      ),
      actions: Row(
        children: [
          TextButton(
            onPressed: () => showZyraSampleProfile(
              context,
              row.person,
              present,
              situation: ZyraFullProfileSituation.journey,
              onAction: () {
                if (!present()) return;
                Navigator.of(context).pop();
                _openSampleJourney(context, row);
              },
            ),
            child: const ZyraAppText(ZyraPlannedCopy.kd4788f256f73),
          ),
          TextButton(
            onPressed: () async {
              if (!_foreground(context) || !present()) return;
              final confirmed = await _confirmEnd(context, row, present, lease);
              if (confirmed &&
                  context.mounted &&
                  _foreground(context) &&
                  present()) {
                _samples.endActive(row);
              }
            },
            child: const ZyraAppText(ZyraPlannedCopy.k6d284de37f22),
          ),
        ],
      ),
    );
  }
}

Future<void> showZyraSampleFamilyAnswerOutcome(
  BuildContext context,
  ZyraFamilyIntroductionPreview row,
  DraftProfile person,
  int lease, {
  required bool Function() current,
  required bool peerFull,
  VoidCallback? onResolved,
}) async {
  if (!context.mounted ||
      !_foreground(context) ||
      !current() ||
      !_samples.isCurrentLease(lease) ||
      !identical(_samples.familyIntroduction(row.id), row) ||
      _samples.familyIntroductionPerson(row) != person) {
    return;
  }
  switch (row.phase) {
    case ZyraFamilyIntroductionPhase.bothFamiliesOpen:
      _notice(
        context,
        'Your answer is saved.',
        sourceCopy: const ZyraSourceCopy('Your answer is saved.'),
      );
    case ZyraFamilyIntroductionPhase.notTakenForward:
      onResolved?.call();
      _notice(
        context,
        'Not taken forward. Neither of you is told who answered no.',
        sourceCopy: const ZyraSourceCopy(
          'Not taken forward. Neither of you is told who answered no.',
        ),
      );
    case ZyraFamilyIntroductionPhase.choosingPlace:
      await _prepareSampleFamily(
        context,
        row,
        person,
        lease,
        current: current,
        peerFull: peerFull,
        onResolved: onResolved,
      );
    default:
      return;
  }
}

void _showSampleFamilyPreparation(
  BuildContext context,
  ZyraSampleJourney journey,
) {
  _notice(
    context,
    'You both said yes. Your Journey with ${journey.person.firstName} is preparing.',
    sourceCopy: ZyraSourceCopy(
      'You both said yes. Your Journey with {0} is preparing.',
      arguments: {'0': journey.person.firstName},
    ),
  );
  _openSampleJourney(context, journey);
}

Future<void> _prepareSampleFamily(
  BuildContext context,
  ZyraFamilyIntroductionPreview row,
  DraftProfile person,
  int lease, {
  required bool Function() current,
  required bool peerFull,
  VoidCallback? onResolved,
}) async {
  bool canChoose() =>
      _samples.isCurrentLease(lease) &&
      identical(_samples.familyIntroduction(row.id), row) &&
      _samples.familyIntroductionPerson(row) == person &&
      row.phase == ZyraFamilyIntroductionPhase.choosingPlace;
  if (!current() || !canChoose() || _samples.hasHeldFamilyPlace(row)) return;
  if (peerFull && _samples.holdFamilyIntroductionPlace(row)) return;
  var preparing = peerFull ? null : _samples.reserveFamilyIntroduction(row);
  if (preparing == null) {
    final choices = _samples.familyIntroductionPlaceChoices(row);
    if (choices.isEmpty) return;
    ZyraSampleJourney? selected;
    preparing = await Navigator.of(context).push<ZyraSampleJourney>(
      zyraLanguageMaterialRoute(
        sourceContext: context,
        builder: (context) => Scaffold(
          body: _SamplePageCanvas(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: StatefulBuilder(
                  builder: (context, changeSelection) => ZyraRequestCapacityChoice(
                    firstName: person.firstName,
                    capacity: _samples.capacity,
                    holdEnding: peerFull,
                    selectedId: selected?.id,
                    items: [
                      for (final journey in choices)
                        ZyraRequestCapacityItem(
                          id: journey.id,
                          name: _name(journey.person),
                          subtitle:
                              '${journey.person.age} · ${journey.person.city}',
                          subtitleCopy: ZyraSourceCopy(
                            '{0} · {1}',
                            arguments: {
                              '0': journey.person.age,
                              '1': journey.person.city,
                            },
                          ),
                          portrait: ZyraProfileImage(
                            _samples.profileFor(journey.person).photoUrl,
                            width: 52,
                            height: 52,
                          ),
                        ),
                    ],
                    onSelected: (id) {
                      if (!_foreground(context) || !canChoose()) return;
                      changeSelection(() {
                        selected = choices.firstWhere((r) => r.id == id);
                      });
                    },
                    onContinue: selected == null
                        ? null
                        : () async {
                            final ending = selected!;
                            if (!_foreground(context) || !canChoose()) return;
                            if (peerFull) {
                              if (_samples.holdFamilyIntroductionPlace(
                                row,
                                replace: ending,
                              )) {
                                Navigator.of(context).pop();
                              }
                              return;
                            }
                            final confirmed = await showZyraConfirm(
                              sourceCopy: true,
                              bodyArguments: {
                                "0": (ending.person.firstName).toString(),
                                "1": (person.firstName).toString(),
                              },
                              context: context,
                              title: ZyraPlannedCopy.keb2d835f92f7,
                              body: ZyraPlannedCopy.kceaffa8c1f45,
                              primaryLabel: ZyraPlannedCopy.kd5c097a09fa8,
                              secondaryLabel: ZyraPlannedCopy.k5e1229b96fde,
                              canConfirm: canChoose,
                              visibilityListenable: _samples,
                              isVisible: () => _samples.isCurrentLease(lease),
                            );
                            if (!context.mounted ||
                                confirmed != true ||
                                !_foreground(context) ||
                                !canChoose()) {
                              return;
                            }
                            final result = _samples.reserveFamilyIntroduction(
                              row,
                              replace: ending,
                            );
                            if (result != null) {
                              Navigator.of(context).pop(result);
                            }
                          },
                    onCancel: () {
                      if (_foreground(context)) Navigator.of(context).pop();
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
  if (context.mounted &&
      preparing != null &&
      current() &&
      _samples.isCurrentLease(lease)) {
    onResolved?.call();
    _showSampleFamilyPreparation(context, preparing);
  }
}

class ZyraSampleIntroductionsList extends StatefulWidget {
  const ZyraSampleIntroductionsList({
    super.key,
    required this.wrapTitle,
    this.tabClearance = false,
    this.admitRequest,
    this.onAskMyGuardians,
    this.familyPeerFull,
  });
  final Widget Function(Widget) wrapTitle;
  final bool tabClearance;
  final bool Function(BuildContext)? admitRequest;
  final void Function(String personId, String? familyId)? onAskMyGuardians;
  final bool Function(String personId)? familyPeerFull;

  @override
  State<ZyraSampleIntroductionsList> createState() =>
      _ZyraSampleIntroductionsListState();
}

class _ZyraSampleIntroductionsListState
    extends State<ZyraSampleIntroductionsList> {
  final _expansion = ZyraConnectionsExpansionController();
  int _tab = 0;

  @override
  void dispose() {
    _expansion.dispose();
    super.dispose();
  }

  bool _current() => mounted && _foreground(context) && _samples.isAuthorized;

  @override
  Widget build(BuildContext context) => _SamplePageCanvas(
    child: ListenableBuilder(
      listenable: _samples,
      builder: (context, _) => !_samples.isAuthorized
          ? const _SampleBack()
          : ZyraRequestActivityPresentation(
              title: 'Introductions',
              selectedTabFill: ZyraColors.frostSelectedFill,
              wrapTitle: widget.wrapTitle,
              tabClearance: widget.tabClearance,
              labels: const ['Received', 'Past'],
              selectedIndex: _tab,
              canInteract: _current,
              onChanged: (tab) {
                if (!_current() || tab < 0 || tab > 1 || tab == _tab) return;
                _expansion.collapseAll();
                setState(() => _tab = tab);
              },
              pages: [_received(), _past()],
            ),
    ),
  );

  List<Widget> _received() {
    final rows = _samples.receivedIntroductions;
    final familyRows = _samples.familyIntroductions.where(
      (row) =>
          _samples.familyIntroductionPerson(row) != null &&
          (row.phase == ZyraFamilyIntroductionPhase.bothFamiliesOpen ||
              row.phase == ZyraFamilyIntroductionPhase.choosingPlace),
    );
    if (rows.isEmpty && familyRows.isEmpty) {
      return const [
        ZyraRequestActivityEmpty(
          icon: Icons.groups_outlined,
          title: 'No introductions yet',
          message: 'People your Guardians put forward will appear here.',
        ),
      ];
    }
    return [
      for (final row in familyRows)
        _familyCard(row, _samples.familyIntroductionPerson(row)!),
      for (final introduction in rows) _receivedCard(introduction),
    ];
  }

  Widget _familyCard(ZyraFamilyIntroductionPreview row, DraftProfile person) {
    final id = 'family-introduction-${row.id}';
    final side = _samples.ownFamilyIntroductionSide(row)!;
    final otherSide = side == ZyraFamilyIntroductionSide.sender
        ? ZyraFamilyIntroductionSide.receiver
        : ZyraFamilyIntroductionSide.sender;
    final phase = row.phase;
    final waiting = row.hasAnswered(side);
    final choosing = phase == ZyraFamilyIntroductionPhase.choosingPlace;
    final held = _samples.hasHeldFamilyPlace(row);
    final ending = _samples.heldFamilyEnding(row)?.person.firstName;
    final other = person.firstName;
    final lease = _samples.generation;
    bool present() =>
        _samples.isCurrentLease(lease) &&
        identical(_samples.familyIntroduction(row.id), row) &&
        _samples.familyIntroductionPerson(row) == person &&
        row.phase == phase &&
        _samples.hasHeldFamilyPlace(row) == held &&
        row.hasAnswered(side) == waiting;
    bool current() => _current() && _tab == 0 && present();
    void showAnswerOutcome() => showZyraSampleFamilyAnswerOutcome(
      context,
      row,
      person,
      lease,
      current: () => _current() && _tab == 0,
      peerFull: widget.familyPeerFull?.call(person.id) ?? false,
      onResolved: _expansion.collapseAll,
    );
    void ownAnswer(bool yes, {bool fromProfile = false}) {
      if (!present() || (!fromProfile && !current())) return;
      if (!_samples.saveFamilyIntroductionAnswer(row, side: side, yes: yes)) {
        return;
      }
      if (fromProfile) Navigator.of(context).pop();
      showAnswerOutcome();
    }

    return ZyraRequestActivityCard(
      key: ValueKey(id),
      headerKey: ValueKey('$id-header'),
      profile: _samples.profileFor(person),
      subtitleCopy: held
          ? ZyraSourceCopy(
              'You both said yes · waiting for {0}',
              arguments: {'0': other},
            )
          : choosing
          ? const ZyraSourceCopy('You both said yes')
          : waiting
          ? ZyraSourceCopy(
              'Your answer is saved · waiting for {0}',
              arguments: {'0': person.firstName},
            )
          : const ZyraSourceCopy('Both families agree to introduce you'),
      detailCopy: held
          ? ending == null
                ? ZyraSourceCopy(
                    'Waiting for {0} to confirm. Nothing changes for you until then.',
                    arguments: {'0': other},
                  )
                : ZyraSourceCopy(
                    'Waiting for {0} to confirm. Your Journey with {1} ends only when they confirm.',
                    arguments: {'0': other, '1': ending},
                  )
          : !waiting || choosing
          ? null
          : ZyraSourceCopy(
              '{0} won’t see your answer, and you won’t see theirs, until you have both answered.',
              arguments: {'0': person.firstName},
            ),
      subtitle: held
          ? 'You both said yes · waiting for $other'
          : choosing
          ? 'You both said yes'
          : waiting
          ? 'Your answer is saved · waiting for ${person.firstName}'
          : 'Both families agree to introduce you',
      familyIntroduction: true,
      detail: held
          ? 'Waiting for $other to confirm. ${ending == null ? 'Nothing changes for you until then.' : 'Your Journey with $ending ends only when they confirm.'}'
          : !waiting || choosing
          ? null
          : '${person.firstName} won’t see your answer, and you won’t see theirs, until you have both answered.',
      cardId: id,
      controller: _expansion,
      canInteract: current,
      quietAction: row.canChangeAnswer(side)
          ? ZyraOneJourneyConnectionsAction(
              label: 'Change my answer',
              labelCopy: const ZyraSourceCopy('Change my answer'),
              icon: null,
              onTap: () {
                if (current()) _samples.changeFamilyIntroductionAnswer(row);
              },
            )
          : null,
      onToggle: () {
        if (!current()) return;
        if (_expansion.value == id) {
          _expansion.close(id);
        } else {
          _expansion.open(id);
        }
      },
      showPrimary: !waiting,
      primary: ZyraOneJourneyConnectionsAction(
        label: 'View profile',
        labelCopy: const ZyraSourceCopy('View profile'),
        icon: Icons.visibility_outlined,
        onTap: () => showZyraSampleProfile(
          context,
          person,
          present,
          situation: ZyraFullProfileSituation.introduction,
          familyIntroduction: true,
          onAction: () => ownAnswer(true, fromProfile: true),
          onSecondary: () => ownAnswer(false, fromProfile: true),
        ),
      ),
      pairedActions: waiting
          ? null
          : (
              ZyraOneJourneyConnectionsAction(
                label: 'Not for me',
                labelCopy: const ZyraSourceCopy('Not for me'),
                icon: null,
                onTap: () => ownAnswer(false),
              ),
              ZyraOneJourneyConnectionsAction(
                label: 'I’d like to begin',
                labelCopy: const ZyraSourceCopy('I’d like to begin'),
                icon: null,
                onTap: () => ownAnswer(true),
              ),
            ),
      actions: [
        if (!waiting && widget.onAskMyGuardians != null)
          ZyraOneJourneyConnectionsAction(
            label: 'Ask my Guardians',
            labelCopy: const ZyraSourceCopy('Ask my Guardians'),
            icon: Icons.chat_bubble_outline,
            onTap: () {
              if (current()) widget.onAskMyGuardians!(person.id, row.id);
            },
          ),
        if (waiting && !choosing)
          for (final yes in [true, false])
            ZyraOneJourneyConnectionsAction(
              label: 'Demo: ${person.firstName} says ${yes ? 'yes' : 'no'}',
              icon: null,
              onTap: () {
                if (!current() ||
                    !_samples.saveFamilyIntroductionAnswer(
                      row,
                      side: otherSide,
                      yes: yes,
                    )) {
                  return;
                }
                showAnswerOutcome();
              },
            ),
        if (held)
          for (final confirm in [true, false])
            ZyraOneJourneyConnectionsAction(
              label: confirm
                  ? 'Demo: $other confirms'
                  : 'Demo: $other doesn’t go ahead',
              icon: null,
              onTap: () {
                if (!current()) return;
                if (confirm) {
                  final journey = _samples.confirmFamilyIntroductionPeer(row);
                  if (journey != null) {
                    _expansion.collapseAll();
                    _showSampleFamilyPreparation(context, journey);
                  }
                } else if (_samples.letFamilyIntroductionGo(row)) {
                  _expansion.collapseAll();
                  _notice(
                    context,
                    'Not taken forward.',
                    sourceCopy: const ZyraSourceCopy('Not taken forward.'),
                  );
                }
              },
            )
        else if (choosing)
          ZyraOneJourneyConnectionsAction(
            label: 'Choose a place',
            labelCopy: const ZyraSourceCopy('Choose a place'),
            icon: null,
            onTap: () {
              if (current()) showAnswerOutcome();
            },
          ),
      ],
    );
  }

  Widget _receivedCard(ZyraSampleIntroduction introduction) {
    final person = introduction.person;
    final id = 'sample-introduction-${person.id}';
    final lease = _samples.generation;
    bool present() =>
        _samples.isCurrentLease(lease) && _samples.hasIntroduction(person);
    bool current() => _current() && _tab == 0 && present();
    return ZyraRequestActivityCard(
      key: ValueKey(id),
      headerKey: ValueKey('$id-header'),
      profile: _samples.profileFor(person),
      subtitle:
          'Put forward by ${introduction.guardianName} · ${introduction.relation}',
      subtitleCopy: ZyraSourceCopy(
        'Put forward by {0} · {1}',
        arguments: {
          '0': introduction.guardianName,
          '1': _sampleIntroductionRelation(introduction),
        },
      ),
      cardId: id,
      controller: _expansion,
      canInteract: current,
      onToggle: () {
        if (!current()) return;
        if (_expansion.value == id) {
          _expansion.close(id);
        } else {
          _expansion.open(id);
        }
      },
      primary: ZyraOneJourneyConnectionsAction(
        label: 'View profile',
        labelCopy: const ZyraSourceCopy('View profile'),
        icon: Icons.visibility_outlined,
        onTap: () => showZyraSampleProfile(
          context,
          person,
          present,
          suggestedBy:
              '${introduction.guardianName} · ${introduction.relation}',
          suggestedByCopy: ZyraSourceCopy(
            '{0} · {1}',
            arguments: {
              '0': introduction.guardianName,
              '1': _sampleIntroductionRelation(introduction),
            },
          ),
          situation: ZyraFullProfileSituation.introduction,
          onActionFromProfile: (profileContext) {
            if (!present() ||
                !_samples.canRequestIntroduction(person) ||
                widget.admitRequest?.call(profileContext) == false ||
                !_samples.requestIntroduction(person)) {
              return;
            }
            Navigator.of(profileContext).pop();
            _expansion.collapseAll();
            _notice(
              context,
              'Request sent to ${person.firstName}. It’s in Journey requests → Sent.',
              sourceCopy: ZyraSourceCopy(
                'Request sent to {0}. It’s in Journey requests → Sent.',
                arguments: {'0': person.firstName},
              ),
            );
          },
          onSecondary: () {
            if (!present() || !_samples.declineIntroduction(person)) return;
            Navigator.of(context).pop();
            _expansion.collapseAll();
            _notice(
              context,
              'Declined. ${introduction.guardianName} sees “Not taken forward”.',
              sourceCopy: ZyraSourceCopy(
                'Declined. {0} sees “Not taken forward”.',
                arguments: {'0': introduction.guardianName},
              ),
            );
          },
        ),
      ),
      actions: [
        if (widget.onAskMyGuardians != null)
          ZyraOneJourneyConnectionsAction(
            label: 'Ask my Guardians',
            labelCopy: const ZyraSourceCopy('Ask my Guardians'),
            icon: Icons.chat_bubble_outline,
            onTap: () {
              if (current()) widget.onAskMyGuardians!(person.id, null);
            },
          ),
      ],
      pairedActions: (
        ZyraOneJourneyConnectionsAction(
          label: 'Decline',
          labelCopy: const ZyraSourceCopy('Decline'),
          icon: null,
          onTap: () {
            if (!current() || !_samples.declineIntroduction(person)) return;
            _expansion.collapseAll();
            _notice(
              context,
              'Declined. ${introduction.guardianName} sees “Not taken forward”.',
              sourceCopy: ZyraSourceCopy(
                'Declined. {0} sees “Not taken forward”.',
                arguments: {'0': introduction.guardianName},
              ),
            );
          },
        ),
        ZyraOneJourneyConnectionsAction(
          label: 'Request a Journey',
          labelCopy: const ZyraSourceCopy('Request a Journey'),
          icon: null,
          onTap: _samples.canRequestIntroduction(person)
              ? () {
                  if (!current() ||
                      !_samples.canRequestIntroduction(person) ||
                      widget.admitRequest?.call(context) == false ||
                      !_samples.requestIntroduction(person)) {
                    return;
                  }
                  _expansion.collapseAll();
                  _notice(
                    context,
                    'Request sent to ${person.firstName}. It’s in Journey requests → Sent.',
                    sourceCopy: ZyraSourceCopy(
                      'Request sent to {0}. It’s in Journey requests → Sent.',
                      arguments: {'0': person.firstName},
                    ),
                  );
                }
              : null,
        ),
      ),
    );
  }

  List<Widget> _past() {
    final rows = _samples.pastIntroductions;
    final family = _samples.familyIntroductions.where(
      (row) =>
          _samples.familyIntroductionPerson(row) != null &&
          (row.phase == ZyraFamilyIntroductionPhase.preparing ||
              row.phase == ZyraFamilyIntroductionPhase.notTakenForward),
    );
    if (rows.isEmpty && family.isEmpty) {
      return const [
        ZyraRequestActivityEmpty(
          icon: Icons.history_outlined,
          title: 'No past introductions.',
          message: 'Introductions you declined or took forward stay here.',
        ),
      ];
    }
    return [
      for (final row in family)
        ZyraPastRequestActivityCard(
          key: ValueKey('past-family-introduction-${row.id}'),
          cardId: 'past-family-introduction-${row.id}',
          profile: _samples.profileFor(_samples.familyIntroductionPerson(row)!),
          subtitle: 'Introduced ${_date(row.date)} · family introduction',
          subtitleCopy: _sampleScopedCopy(
            context,
            ZyraSourceCopy(
              'Introduced {0} · family introduction',
              arguments: {'0': row.date},
            ),
          ),
          statusCopy: row.phase == ZyraFamilyIntroductionPhase.preparing
              ? const ZyraSourceCopy('You both said yes · Journey begun')
              : const ZyraSourceCopy('Not taken forward'),
          status: row.phase == ZyraFamilyIntroductionPhase.preparing
              ? 'You both said yes · Journey begun'
              : 'Not taken forward',
        ),
      for (final row in rows)
        ZyraPastRequestActivityCard(
          key: ValueKey('sample-past-introduction-${row.sequence}'),
          cardId: 'sample-past-introduction-${row.sequence}',
          profile: _samples.profileFor(row.introduction.person),
          subtitle:
              'Introduced ${_date(row.introduction.introducedAt)} · from ${row.introduction.guardianName}',
          statusCopy: switch (row.outcome) {
            ZyraSampleIntroductionOutcome.requested => const ZyraSourceCopy(
              'Journey requested',
            ),
            ZyraSampleIntroductionOutcome.declined => const ZyraSourceCopy(
              'You declined',
            ),
          },
          subtitleCopy: _sampleScopedCopy(
            context,
            ZyraSourceCopy(
              'Introduced {0} · from {1}',
              arguments: {
                '0': row.introduction.introducedAt,
                '1': row.introduction.guardianName,
              },
            ),
          ),
          status: row.label,
        ),
    ];
  }
}
