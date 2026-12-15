import 'zyra_reference_copy.dart';
import 'zyra_language_routes.dart';
import 'zyra_app_copy.dart';
import 'zyra_language_controller.dart';
import 'zyra_planned_copy_keys.dart';
// LOCK 19: Founder preview Guardian cards.
import 'package:flutter/material.dart';
import '../data/zyra_guardian_capacity.dart';
import '../services/zyra_account_state.dart';
import '../state/app_state.dart' show ZyraPlan;
import '../services/zyra_wali_link_service.dart' show WaliLinkedPerson;
import 'zyra_planned_seeker_guardian_designs.dart';
import '../theme/zyra_motion.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_button_style.dart';
import '../theme/zyra_text.dart';
import '../widgets/floating_nav_bar.dart';
import '../widgets/zyra_floating_surface.dart';
import '../widgets/zyra_guardian_add_card.dart';
import '../widgets/zyra_menu_sheet.dart';
import 'zyra_one_journey_monogram_presentation.dart';
import '../widgets/zyra_profile_image.dart';
import '../widgets/zyra_profile_details_page.dart';
import '../widgets/zyra_photo_card_header.dart';
import '../widgets/zyra_one_pill.dart';
import '../widgets/zyra_profiles_components.dart';
import '../widgets/zyra_tab_title.dart';
import '../widgets/zyra_tap_feedback.dart';
import '../widgets/zyra_swipe_track.dart';
import 'zyra_conversation_unread_badge.dart';
import 'zyra_one_journey_guardian_family_sheet.dart';
import 'zyra_guardian_family_preview.dart';
import '../theme/zyra_preview_spacing.dart';

class ZyraGuardianCardPerson {
  const ZyraGuardianCardPerson({
    required this.person,
    required this.membership,
    required this.history,
    this.familyPlace = false,
    this.fullName,
  });
  final WaliLinkedPerson person;
  final String membership;
  final bool history, familyPlace;
  final String? fullName;
  bool get basic => membership == 'Guardian Basic';
}

// PF-24 changes only the menu presentation. The owner above still issues the
// same guarded intents and opens the existing LOCK 28 / Make Main B1 confirms.
class _GuardianCardMenuContent extends StatelessWidget {
  const _GuardianCardMenuContent({
    required this.person,
    required this.guardianOne,
    required this.canAct,
    required this.onSelect,
    required this.onCancel,
  });

  final WaliLinkedPerson person;
  final bool guardianOne;
  final bool Function() canAct;
  final ValueChanged<ZyraGuardianManagementAction> onSelect;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final main = person.isMain;
    final role = zyraAppCopy(
      context,
      main ? 'MAIN GUARDIAN' : 'ADDITIONAL GUARDIAN',
    );
    final originalRelation = person.relationshipLabel;
    final relation = originalRelation == null
        ? null
        : zyraReferenceCopy(
            context,
            ZyraReferenceCopyKind.relationship,
            originalRelation,
          );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: main
                  ? Border.all(
                      color: ZyraColors.journeyGold.withValues(alpha: .75),
                      width: 2,
                      strokeAlign: BorderSide.strokeAlignOutside,
                    )
                  : null,
            ),
            child: ZyraGoldRingMonogram(
              key: const ValueKey('guardian-card-menu-avatar'),
              name: person.firstName,
              guardianOne: guardianOne,
              showRing: false,
              size: 64,
              fontSize: 24,
              weight: FontWeight.w300,
              textScaler: TextScaler.noScaling,
              ringColor: Colors.transparent,
              initialColor: Colors.white,
              gradient: LinearGradient(
                begin: const Alignment(-.342020, -.939693),
                end: const Alignment(.342020, .939693),
                colors: [
                  person.firstName == 'Ibrahim'
                      ? const Color(0xFF6B7A6A)
                      : const Color(0xFF8A7660),
                  const Color(0xFF3E3328),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          person.firstName,
          textAlign: TextAlign.center,
          style: ZyraText.smallTitle().copyWith(height: 1.45),
        ),
        const SizedBox(height: 3),
        ZyraAppText(
          relation == null || relation.isEmpty
              ? main
                    ? 'MAIN GUARDIAN'
                    : 'ADDITIONAL GUARDIAN'
              : '{0} · {1}',
          arguments: {'0': role, '1': relation?.toUpperCase() ?? ''},
          textAlign: TextAlign.center,
          style: ZyraText.label(
            color: main ? ZyraColors.goldText : ZyraColors.secondaryText,
          ).copyWith(height: 1.45),
        ),
        const SizedBox(height: 16),
        DecoratedBox(
          decoration: BoxDecoration(
            color: ZyraColors.cardSurface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(62, 46, 30, .06),
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _GuardianCardMenuAction(
                  key: ValueKey(
                    main ? 'guardian-clear-main' : 'guardian-make-main',
                  ),
                  icon: Icons.security,
                  label: ZyraSourceCopy(
                    main ? 'Remove as Main Guardian' : 'Make Main Guardian',
                  ),
                  subtitle: main
                      ? const ZyraSourceCopy('You choose who takes over')
                      : ZyraSourceCopy.capture(
                          '{0} walks every Journey with you',
                          arguments: {'0': person.firstName},
                        ),
                  canAct: canAct,
                  onTap: () => onSelect(
                    main
                        ? ZyraGuardianManagementAction.clearMain
                        : ZyraGuardianManagementAction.makeMain,
                  ),
                  divider: true,
                ),
                _GuardianCardMenuAction(
                  key: const ValueKey('guardian-remove'),
                  icon: Icons.person_remove,
                  label: ZyraSourceCopy.capture(
                    'Remove {0}',
                    arguments: {'0': person.firstName},
                  ),
                  subtitle: const ZyraSourceCopy(
                    'They leave your Guardian Circle',
                  ),
                  destructive: true,
                  canAct: canAct,
                  onTap: () => onSelect(ZyraGuardianManagementAction.remove),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          key: const ValueKey('guardian-card-menu-cancel'),
          style: ZyraButtonStyle.main(
            OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: const StadiumBorder(),
            ),
          ),
          onPressed: ZyraTapFeedback.onTap(context, onCancel, canAct: canAct),
          child: ZyraAppText(
            ZyraPlannedCopy.k19766ed6ccb2,
            textAlign: TextAlign.center,
            style: ZyraText.body(
              size: 14,
              color: ZyraColors.espresso,
            ).copyWith(height: 1.45),
          ),
        ),
      ],
    );
  }
}

class _GuardianCardMenuAction extends StatelessWidget {
  const _GuardianCardMenuAction({
    super.key,
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.canAct,
    required this.onTap,
    this.divider = false,
    this.destructive = false,
  });

  final IconData icon;
  final ZyraSourceCopy label, subtitle;
  final bool divider, destructive;
  final bool Function() canAct;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: ZyraTapFeedback.onTap(context, onTap, canAct: canAct),
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
      decoration: BoxDecoration(
        border: divider
            ? const Border(
                bottom: BorderSide(color: Color.fromRGBO(62, 46, 30, .08)),
              )
            : null,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 22,
            color: destructive ? ZyraColors.dangerText : ZyraColors.journeyGold,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ZyraGuardianSourceText(
                  label,
                  style: ZyraText.body(
                    size: 14,
                    color: destructive
                        ? ZyraColors.dangerText
                        : ZyraColors.espresso,
                  ).copyWith(height: 1.45),
                ),
                const SizedBox(height: 2),
                ZyraGuardianSourceText(
                  subtitle,
                  style: ZyraText.helper().copyWith(height: 1.45),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right,
            size: 18,
            color: Color.fromRGBO(62, 46, 30, .3),
          ),
        ],
      ),
    ),
  );
}

class ZyraGuardianCardJourney {
  const ZyraGuardianCardJourney({
    required this.id,
    required this.attempt,
    required this.name,
    required this.stageName,
    required this.stageNumber,
    required this.view,
    required this.chat,
    required this.canChange,
    this.chatCanChange,
    this.stageNameCopy,
    this.photo,
  });
  final String id, name, stageName;
  final ZyraSourceCopy? stageNameCopy;
  final int? attempt;
  final int stageNumber;
  final String? photo;
  final bool view, chat, canChange;
  final bool? chatCanChange;
}

typedef ZyraGuardianCardPermission =
    void Function(
      String guardianId,
      String journeyId, {
      bool? view,
      bool? chat,
    });

class ZyraOneJourneyGuardianCards extends StatefulWidget {
  const ZyraOneJourneyGuardianCards({
    super.key,
    required this.people,
    required this.journeysFor,
    required this.capacity,
    required this.basic,
    required this.canAct,
    this.canActInOwnedMenu,
    this.onMenuRouteChanged,
    required this.interactionEpoch,
    required this.contextIdentity,
    required this.renderIdentity,
    required this.onPage,
    required this.onHistory,
    required this.onPermission,
    required this.makeMain,
    this.makeMainCheckStopped,
    required this.clearMain,
    required this.remove,
    required this.onAdd,
    this.onUpgrade,
    required this.onCircle,
    required this.unread,
    this.onResume,
    this.initialPage = 0,
    this.familyState = ZyraGuardianFamilyState.noFamily,
    this.familyInvited,
    this.onFamilyInvite,
    this.onFamilyCancel,
    this.previewInvitationNow,
    this.previewInvitationCancelled = false,
    this.onCancelPreviewInvitation,
    this.verifyFirst = false,
  });
  final List<ZyraGuardianCardPerson> people;
  final List<ZyraGuardianCardJourney> Function(String id) journeysFor;
  final int capacity, initialPage, unread;
  final bool basic;
  final bool verifyFirst;
  final bool Function() canAct;
  final bool Function()? canActInOwnedMenu;
  final void Function(ModalRoute<dynamic> route, {required bool open})?
  onMenuRouteChanged;
  final Object Function() interactionEpoch;
  final Object contextIdentity, renderIdentity;
  final ValueChanged<int> onPage;
  final void Function(String id, bool enabled) onHistory;
  final ZyraGuardianCardPermission onPermission;
  final GuardianMakeMainAction makeMain;

  /// True only when the phone authentication stopped the latest Make Main.
  final bool Function()? makeMainCheckStopped;
  final GuardianClearMainAction clearMain;
  final GuardianRemoveAction remove;
  final VoidCallback onAdd, onCircle;
  final VoidCallback? onResume, onUpgrade;
  final ZyraGuardianFamilyState familyState;
  final bool Function(String)? familyInvited;
  final ValueChanged<String>? onFamilyInvite, onFamilyCancel;
  static final previewInvitationSent = DateTime.utc(2026, 11, 2);
  static final previewInvitationExpiry = previewInvitationSent.add(
    ZyraGuardianFamilyInvite.lifetime,
  );
  final DateTime? previewInvitationNow;
  final bool previewInvitationCancelled;
  final VoidCallback? onCancelPreviewInvitation;

  @override
  State<ZyraOneJourneyGuardianCards> createState() => _GuardianCardsState();
}

class _GuardianCardsState extends State<ZyraOneJourneyGuardianCards> {
  int _index = 0, _render = 0;
  final _swipe = ZyraSwipeController();
  bool _returningFromMenu = false;
  final _invites = <String>{};
  Object? _sheetLease;
  ModalRoute<dynamic>? _sheetRoute;
  ModalRoute<bool>? _confirmRoute;
  bool Function()? _menuEpochCurrent;
  final _owner = (ZyraAccountState.userId, ZyraAccountState.generation);

  List<ZyraGuardianCardPerson> get _people => _orderedPeople(widget);

  List<ZyraGuardianCardPerson> _orderedPeople(
    ZyraOneJourneyGuardianCards source,
  ) {
    final all = <String, ZyraGuardianCardPerson>{
      for (final person in source.people) person.person.id: person,
    }.values.toList();
    all.sort((a, b) {
      if (a.person.isMain != b.person.isMain) return a.person.isMain ? -1 : 1;
      return (a.person.linkedAt ?? DateTime(2100)).compareTo(
        b.person.linkedAt ?? DateTime(2100),
      );
    });
    return all;
  }

  bool get _canShowInvitation =>
      !widget.basic && _people.isNotEmpty && !widget.previewInvitationCancelled;
  int get _guardianCount => _people.length + (_canShowInvitation ? 1 : 0);
  int get _length => _guardianCount + 1;
  ZyraGuardianCardPerson? get _person =>
      _index < _people.length ? _people[_index] : null;
  bool get _invitedCard => _canShowInvitation && _index == _people.length;
  String get _target =>
      _person?.person.id ?? (_invitedCard ? 'preview-invited-omar' : 'add');

  @override
  void initState() {
    super.initState();
    _index = widget.initialPage.clamp(0, _length - 1);
  }

  @override
  void didUpdateWidget(covariant ZyraOneJourneyGuardianCards oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldPeople = _orderedPeople(oldWidget);
    final oldPerson = _index < oldPeople.length ? oldPeople[_index] : null;
    final changedRender = oldWidget.renderIdentity != widget.renderIdentity;
    if (changedRender || oldWidget.canAct != widget.canAct) _render++;
    final hasAuthority = _menuEpochCurrent == null
        ? widget.canAct
        : widget.canActInOwnedMenu ?? widget.canAct;
    final changedContext =
        oldWidget.contextIdentity != widget.contextIdentity || !hasAuthority();
    final selectedHere =
        oldWidget.initialPage != widget.initialPage &&
        widget.initialPage == _index;
    if (oldWidget.initialPage != widget.initialPage) {
      _index = widget.initialPage;
    }
    _index = _index.clamp(0, _length - 1);
    final changedCard =
        oldPerson?.person.id != _person?.person.id ||
        oldPerson?.person.isMain != _person?.person.isMain ||
        oldWidget.basic != widget.basic ||
        oldWidget.capacity != widget.capacity;
    if (changedContext || changedCard || (changedRender && !selectedHere)) {
      _resetMotion();
      _render++;
    }
    final guardianChanged =
        changedContext || changedCard || (changedRender && _sheetLease != null);
    if (guardianChanged) _invites.clear();
    if (guardianChanged || _menuEpochCurrent?.call() == false) {
      _dismissOwnedSheet();
    }
  }

  void _dismissOwnedSheet() {
    _sheetLease = null;
    _menuEpochCurrent = null;
    final route = _sheetRoute;
    _sheetRoute = null;
    if (route != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (route.isActive) route.navigator?.removeRoute(route);
      });
    }
  }

  @override
  void dispose() {
    _dismissOwnedSheet();
    final confirmRoute = _confirmRoute;
    _confirmRoute = null;
    if (confirmRoute != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (confirmRoute.isActive) {
          confirmRoute.navigator?.removeRoute(confirmRoute, false);
        }
      });
    }
    super.dispose();
  }

  bool _current(int render, Object epoch, String target) =>
      mounted &&
      _owner == (ZyraAccountState.userId, ZyraAccountState.generation) &&
      widget.canAct() &&
      render == _render &&
      epoch == widget.interactionEpoch() &&
      _target == target &&
      _sheetLease == null &&
      !_returningFromMenu &&
      ModalRoute.of(context)?.isCurrent == true;

  bool Function() _lease([String? expectedTarget]) {
    final render = _render, epoch = widget.interactionEpoch();
    final target = expectedTarget ?? _target;
    final authority = widget.canAct;
    var revoked = target != _target;
    return () {
      if (revoked) return false;
      if (!authority() || !_current(render, epoch, target)) {
        revoked = true;
        return false;
      }
      return true;
    };
  }

  VoidCallback _action(VoidCallback action, {String? expectedTarget}) {
    final current = _lease(expectedTarget);
    return ZyraTapFeedback.onTap(
      context,
      action,
      canAct: () => !_swipe.isMoving && current(),
    )!;
  }

  void _select(int next) {
    setState(() {
      _index = next;
      _render++;
    });
    widget.onPage(next);
  }

  void _resetMotion() => _swipe.cancel();

  Future<void> _openMenu() async {
    final route = ModalRoute.of(context);
    final person = _person?.person;
    if (person == null || route?.isCurrent != true || _sheetLease != null) {
      return;
    }
    final navigator = Navigator.of(context, rootNavigator: true);
    final onMenuRouteChanged = widget.onMenuRouteChanged;
    final lease = Object();
    final authority = widget.canActInOwnedMenu ?? widget.canAct;
    final identity = widget.contextIdentity;
    final originRender = widget.renderIdentity;
    final basic = widget.basic;
    final capacity = widget.capacity;
    final epoch = widget.interactionEpoch;
    Object? sheetEpoch, confirmedEpoch;
    var confirmed = false;
    late final ModalBottomSheetRoute<ZyraGuardianManagementAction> menuRoute;
    _resetMotion();
    setState(() {
      _sheetLease = lease;
      _render++;
    });

    bool sameGuardian() =>
        mounted &&
        _owner == (ZyraAccountState.userId, ZyraAccountState.generation) &&
        identity == widget.contextIdentity &&
        _target == person.id &&
        _person?.person.isMain == person.isMain &&
        widget.basic == basic &&
        widget.capacity == capacity;

    bool ownsMenu() =>
        identical(_sheetLease, lease) &&
        sameGuardian() &&
        originRender == widget.renderIdentity &&
        authority() &&
        (widget.canActInOwnedMenu ?? widget.canAct)();

    bool current() =>
        ownsMenu() &&
        sheetEpoch == widget.interactionEpoch() &&
        menuRoute.isCurrent;

    // Ignore this route's own push and pop. A route pushed over this
    // still-active sheet invalidates the actions and dismisses only this sheet.
    _menuEpochCurrent = () =>
        sheetEpoch == null ||
        !menuRoute.isActive ||
        sheetEpoch == widget.interactionEpoch();

    final localizations = MaterialLocalizations.of(context);
    menuRoute = ModalBottomSheetRoute<ZyraGuardianManagementAction>(
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: navigator.context,
      ),
      isScrollControlled: true,
      useSafeArea: true,
      enableDrag: false,
      showDragHandle: false,
      barrierLabel: 'Dismiss Guardian actions',
      barrierOnTapHint: localizations.scrimOnTapHint(
        localizations.bottomSheetLabel,
      ),
      modalBarrierColor: const Color(0xFF1E1610).withValues(alpha: .38),
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (sheetContext) {
        bool choose(ZyraGuardianManagementAction action) {
          if (!current() || confirmedEpoch != null) return false;
          Navigator.of(sheetContext).pop(action);
          confirmedEpoch = epoch();
          return true;
        }

        final sheet = ZyraMenuSheet(
          surfaceKey: const ValueKey('guardian-card-menu-sheet'),
          horizontalPadding: 18,
          handleTopSpacing: 14,
          handleBottomSpacing: 14,
          useBottomSafeArea: false,
          children: [
            _GuardianCardMenuContent(
              person: person,
              guardianOne: _person?.basic == false,
              canAct: current,
              onSelect: choose,
              onCancel: () {
                if (current()) Navigator.of(sheetContext).pop();
              },
            ),
          ],
        );
        final feedback = sheetContext
            .dependOnInheritedWidgetOfExactType<ZyraTapFeedback>();
        return feedback == null
            ? sheet
            : ZyraTapFeedback(
                level: feedback.level,
                canAct: current,
                child: sheet,
              );
      },
    );
    _sheetRoute = menuRoute;
    ZyraGuardianManagementAction? selected;
    try {
      onMenuRouteChanged?.call(menuRoute, open: true);
      final result = navigator.push(menuRoute);
      sheetEpoch = epoch();
      selected = await result;
    } finally {
      onMenuRouteChanged?.call(menuRoute, open: false);
      if (mounted && identical(_sheetLease, lease)) {
        confirmed =
            selected != null &&
            confirmedEpoch == widget.interactionEpoch() &&
            route?.isCurrent == true &&
            ownsMenu();
        setState(() {
          _returningFromMenu = confirmed;
          _menuEpochCurrent = null;
          _sheetLease = null;
          _sheetRoute = null;
          _render++;
        });
        widget.onResume?.call();
      }
    }
    if (!confirmed || selected == null) return;

    final resumeEpoch = widget.interactionEpoch();
    try {
      // The shell binds its actions to its route epoch. After this menu's
      // confirmed pop, allow its requested rebuild to bind the new handlers.
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted ||
          !sameGuardian() ||
          !widget.canAct() ||
          route?.isCurrent != true ||
          resumeEpoch != widget.interactionEpoch()) {
        return;
      }
      ModalRoute<bool>? confirmRoute;
      var confirmEpoch = widget.interactionEpoch();
      final confirmRender = widget.renderIdentity;
      try {
        final pending = showZyraGuardianManagementConfirm(
          context: context,
          action: selected,
          person: person,
          founderMakeMain: true,
          onOpening: (opened) {
            _confirmRoute = confirmRoute = opened;
            onMenuRouteChanged?.call(opened, open: true);
          },
          canConfirm: () =>
              sameGuardian() &&
              confirmRender == widget.renderIdentity &&
              confirmEpoch == widget.interactionEpoch() &&
              (widget.canActInOwnedMenu ?? widget.canAct)(),
          onConfirmedPop: () => confirmEpoch = widget.interactionEpoch(),
        );
        confirmEpoch = widget.interactionEpoch();
        if (await pending != true) return;
      } finally {
        if (confirmRoute case final opened?) {
          if (identical(_confirmRoute, opened)) _confirmRoute = null;
          onMenuRouteChanged?.call(opened, open: false);
        }
      }
      if (!sameGuardian() ||
          confirmRender != widget.renderIdentity ||
          route?.isCurrent != true ||
          confirmEpoch != widget.interactionEpoch()) {
        return;
      }
      widget.onResume?.call();
      confirmEpoch = widget.interactionEpoch();
      await WidgetsBinding.instance.endOfFrame;
      if (!sameGuardian() ||
          !widget.canAct() ||
          route?.isCurrent != true ||
          confirmEpoch != widget.interactionEpoch()) {
        return;
      }
      final error = switch (selected) {
        ZyraGuardianManagementAction.makeMain =>
          await widget.makeMain(person.id)
              ? null
              : widget.makeMainCheckStopped?.call() == true
              ? null
              : "That didn't go through. Please try again.",
        ZyraGuardianManagementAction.clearMain =>
          await widget.clearMain(person.id)
              ? null
              : "That didn't go through. Please try again.",
        ZyraGuardianManagementAction.remove => await widget.remove(person.id),
      };
      if (error != null &&
          mounted &&
          sameGuardian() &&
          widget.canAct() &&
          route?.isCurrent == true) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
      }
    } finally {
      if (mounted) setState(() => _returningFromMenu = false);
    }
  }

  Future<void> _family(ZyraGuardianCardPerson person) async {
    if (!person.basic || _sheetLease != null) return;
    final lease = Object(), target = person.person.id;
    final ownerContext = widget.contextIdentity;
    final authority = widget.canAct;
    final originRender = widget.renderIdentity;
    final baseEpoch = widget.interactionEpoch();
    Object? sheetEpoch;
    BuildContext? ownedContext;
    _sheetLease = lease;
    setState(() {
      _render++;
    });
    bool retainLegal() =>
        mounted &&
        identical(_sheetLease, lease) &&
        _owner == (ZyraAccountState.userId, ZyraAccountState.generation) &&
        ownerContext == widget.contextIdentity &&
        originRender == widget.renderIdentity &&
        (widget.canActInOwnedMenu ?? widget.canAct)() &&
        _target == target &&
        ownedContext?.mounted == true;
    bool current() =>
        retainLegal() &&
        authority() &&
        widget.canAct() &&
        sheetEpoch == widget.interactionEpoch() &&
        ModalRoute.of(ownedContext!)?.isCurrent == true;
    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        barrierColor: const Color(0xFF1E1610).withValues(alpha: .38),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        builder: zyraLanguageRouteBuilder(context, (sheetContext) {
          ownedContext = sheetContext;
          _sheetRoute = ModalRoute.of(sheetContext);
          sheetEpoch ??= widget.interactionEpoch();
          return ZyraGuardianFamilySheet(
            guardianName: person.person.firstName,
            canAct: current,
            canRetainLegal: retainLegal,
            onLegalReturn: () => sheetEpoch = widget.interactionEpoch(),
            invited:
                widget.familyInvited?.call(target) ?? _invites.contains(target),
            familyState: widget.familyState,
            onInvite: () {
              if (current()) {
                setState(() {
                  _invites.add(target);
                  _render++;
                });
                widget.onFamilyInvite?.call(target);
              }
            },
            onCancelInvite: () {
              if (current()) {
                setState(() {
                  _invites.remove(target);
                  _render++;
                });
                widget.onFamilyCancel?.call(target);
              }
            },
            onClose: () {
              if (current()) Navigator.of(sheetContext).pop();
            },
          );
        }),
      );
    } finally {
      if (mounted && identical(_sheetLease, lease)) {
        setState(() {
          _sheetLease = null;
          _sheetRoute = null;
          _render++;
        });
        // No permission is replayed after the owned route has closed.
        if (baseEpoch == widget.interactionEpoch()) _resetMotion();
        widget.onResume?.call();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final scale = textScaler.scale(1);
    final largerText = textScaler.scale(14) > 14;
    final faceLease = _lease();
    final people = _people;
    final basicCapacity = widget.basic
        ? ZyraGuardianCapacity.fromCount(
            plan: ZyraPlan.basic,
            linkedGuardianCount: people.length,
            linkedBasicGuardianCount: people
                .where((person) => person.basic)
                .length,
          )
        : null;
    final upgrade = widget.onUpgrade;
    final bottom = ZyraNavBarMetrics.contentBottomClearance(context);
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          ZyraPreviewSpacing.pageMargin,
          16,
          ZyraPreviewSpacing.pageMargin,
          bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              key: const ValueKey('guardian-manager-title-block'),
              builder: (context, box) {
                const title = ZyraTabTitle(
                  'Guardian',
                  localizeCopy: true,
                  textKey: ValueKey('guardian-manager-title'),
                );
                final actions = Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ZyraConversationUnreadBadge(
                      unreadCount: widget.unread,
                      backgroundColor: ZyraColors.brandGradient.colors.first,
                      child: _round(
                        'guardian-family-messages-top',
                        Icons.forum_outlined,
                        widget.onCircle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    _round('guardian-add-top', Icons.add, widget.onAdd),
                  ],
                );
                if (box.maxWidth < 320 && scale > 1.3) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      title,
                      const SizedBox(height: 8),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: actions,
                      ),
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: title),
                    actions,
                  ],
                );
              },
            ),
            if (_length > 0) ...[
              const SizedBox(height: ZyraPreviewSpacing.titleToDots),
              ZyraProfilesDots(
                count: _length,
                index: _index,
                dotKey: (i) => ValueKey('guardian-card-dot-$i'),
                targetKey: (i) => ValueKey('guardian-card-dot-target-$i'),
                itemLabel: (i) => i < people.length
                    ? people[i].person.firstName
                    : i == _length - 1
                    ? zyraAppCopy(context, 'Add a Guardian')
                    : 'Omar',
                canAct: faceLease,
                canSelect: () => !_swipe.isMoving,
                onSelected: _swipe.animateTo,
                exposeSemanticAction: true,
              ),
              // The visible dot ends 9 pt before its 24 pt tap area.
              const SizedBox(height: 3),
            ] else
              const SizedBox(height: 8),
            Expanded(
              child: ZyraSwipeTrack(
                controller: _swipe,
                index: _index,
                itemCount: _length,
                canAct: faceLease,
                onSettled: _select,
                onDragSettled: ZyraTapFeedback.onTap(
                  context,
                  () {},
                  canAct: faceLease,
                ),
                itemBuilder: (context, index) {
                  final person = index < people.length ? people[index] : null;
                  final isAdd = index == _length - 1;
                  final target =
                      person?.person.id ??
                      (isAdd ? 'add' : 'preview-invited-omar');
                  return Stack(
                    key: ValueKey('guardian-card-$target'),
                    fit: StackFit.expand,
                    children: [
                      if (isAdd)
                        ZyraGuardianAddCard(
                          verifyFirst: widget.verifyFirst,
                          basicCapacity: basicCapacity,
                          onAdd: _action(widget.onAdd, expectedTarget: target),
                          onUpgrade: widget.basic && upgrade != null
                              ? _action(upgrade, expectedTarget: target)
                              : null,
                          allowContentScroll:
                              largerText || basicCapacity != null,
                        )
                      else
                        _card(person, target),
                      if (!isAdd && index > 0)
                        _edge(
                          left: true,
                          onTap: _action(
                            () => _swipe.animateTo(index - 1),
                            expectedTarget: target,
                          ),
                        ),
                      if (index + 1 < _length)
                        _edge(
                          left: false,
                          onTap: _action(
                            () => _swipe.animateTo(index + 1),
                            expectedTarget: target,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _edge({required bool left, required VoidCallback onTap}) =>
      PositionedDirectional(
        top: 0,
        bottom: 0,
        start: left ? 0 : null,
        end: left ? null : 0,
        width: 26,
        child: GestureDetector(
          key: ValueKey(
            left ? 'guardian-card-edge-left' : 'guardian-card-edge-right',
          ),
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: onTap,
        ),
      );

  Widget _card(ZyraGuardianCardPerson? person, String target) =>
      ZyraFloatingSurface(
        radius: 22,
        child: Container(
          decoration: BoxDecoration(
            color: ZyraColors.cardSurface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: ZyraColors.surfaceBorder),
          ),
          child: LayoutBuilder(
            builder: (context, box) {
              final useNaturalHeight =
                  person == null &&
                  MediaQuery.textScalerOf(context).scale(1) > 1.3;
              // At compact widths the wider photo gap still leaves enough
              // room for the full stage labels without scrolling the card.
              final compact = box.maxWidth < 360;
              final horizontalInset = compact ? 16.0 : 30.0;
              final content = Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalInset,
                  vertical: compact ? 12 : 16,
                ),
                child: person == null
                    ? _invited(
                        expandDetails: !useNaturalHeight,
                        width: box.maxWidth - 2 * horizontalInset,
                        height: box.maxHeight - (compact ? 24 : 32),
                      )
                    : _linked(
                        person,
                        box.maxWidth - 2 * horizontalInset,
                        compact: compact,
                        height: box.maxHeight - (compact ? 24 : 32),
                      ),
              );
              return SingleChildScrollView(
                key: ValueKey('guardian-card-content-$target'),
                primary: false,
                physics: ZyraMotion.fixedCardScrollPhysics,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  // At larger text the invitation uses the laid-out height,
                  // since intrinsic measurement can undercount wrapped lines.
                  child: useNaturalHeight
                      ? content
                      : IntrinsicHeight(child: content),
                ),
              );
            },
          ),
        ),
      );

  Widget _round(String key, IconData icon, VoidCallback callback) =>
      ZyraFloatingSurface(
        circle: true,
        child: SizedBox.square(
          dimension: 38,
          child: Material(
            color: ZyraColors.cardSurface,
            shape: const CircleBorder(),
            child: IconButton(
              key: ValueKey(key),
              onPressed: _action(callback),
              icon: Icon(icon, size: 20, color: ZyraColors.foreground),
              constraints: const BoxConstraints.tightFor(width: 38, height: 38),
              padding: EdgeInsets.zero,
            ),
          ),
        ),
      );

  Widget _top(
    String name,
    String role, {
    bool main = false,
    bool invited = false,
    required bool guardianOne,
    String? guardianId,
    required double width,
    required double availableHeight,
  }) {
    final shownRole = zyraAppCopy(context, role);
    final nameStyle = ZyraText.title().copyWith(height: 1.15);
    final roleStyle = ZyraText.label(
      color: main ? ZyraColors.goldText : ZyraColors.secondaryText,
    );
    final textHeight =
        zyraCardTextHeight(context, name, nameStyle, width) +
        (guardianOne ? 7 + zyraCardOneHeight(context) : 0) +
        6 +
        zyraCardTextHeight(context, shownRole, roleStyle, width);
    return Stack(
      key: const ValueKey('tour_guardian_name'),
      children: [
        Center(
          child: ZyraPhotoCardHeader(
            identity: guardianId ?? 'invited',
            availableHeight: availableHeight,
            width: width,
            portraitSize: 112,
            largeTextHeight: textHeight,
            portraitBuilder: (size) => ZyraGoldRingMonogram(
              name: name,
              guardianOne: guardianOne,
              size: invited && size < 100 ? 60 : size,
              fontSize: size < 100 ? 28 : 44,
              ringWidth: 1.5,
              textScaler: TextScaler.noScaling,
              artworkOpacity: invited ? .55 : 1,
            ),
            textBuilder: (textWidth, compact) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: compact
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              children: [
                zyraCardWords(
                  context,
                  name,
                  nameStyle,
                  textWidth,
                  align: compact ? TextAlign.start : TextAlign.center,
                ),
                if (guardianOne) ...[
                  const SizedBox(height: 7),
                  const ZyraOnePill(),
                ],
                const SizedBox(height: 6),
                zyraCardWords(
                  context,
                  shownRole,
                  roleStyle,
                  textWidth,
                  align: compact ? TextAlign.start : TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        if (!invited)
          Positioned(
            right: -10,
            top: -4,
            child: IconButton(
              key: const ValueKey('guardian-card-menu'),
              tooltip: zyraAppCopy(context, "Guardian actions"),
              icon: const Icon(Icons.more_horiz, size: 22),
              onPressed: _action(_openMenu, expectedTarget: guardianId),
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
            ),
          ),
      ],
    );
  }

  Widget _facts(
    (String, String) first,
    (String, String) second,
    String membership,
    double width,
  ) {
    final half = (width - 10) / 2;
    final stack =
        ZyraProfileFactTile.needsFullWidth(
          context,
          first,
          half,
          guardianLayout: true,
        ) ||
        ZyraProfileFactTile.needsFullWidth(
          context,
          second,
          half,
          guardianLayout: true,
        );
    Widget tile((String, String) fact, double w) =>
        ZyraProfileFactTile(fact, tileWidth: w, guardianLayout: true);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (stack) ...[
          tile(first, width),
          const SizedBox(height: 10),
          tile(second, width),
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: tile(first, half)),
              const SizedBox(width: 10),
              Expanded(child: tile(second, half)),
            ],
          ),
        const SizedBox(height: 10),
        tile(('MEMBERSHIP', membership), width),
      ],
    );
  }

  double _factsHeight(
    (String, String) first,
    (String, String) second,
    String membership,
    double width,
  ) {
    final half = (width - 10) / 2;
    final stack =
        ZyraProfileFactTile.needsFullWidth(
          context,
          first,
          half,
          guardianLayout: true,
        ) ||
        ZyraProfileFactTile.needsFullWidth(
          context,
          second,
          half,
          guardianLayout: true,
        );
    double height((String, String) fact, double w) =>
        ZyraProfileFactTile.heightFor(context, fact, w, guardianLayout: true);
    return (stack
            ? height(first, width) + 10 + height(second, width)
            : (height(first, half) > height(second, half)
                  ? height(first, half)
                  : height(second, half))) +
        10 +
        height(('MEMBERSHIP', membership), width);
  }

  String _date(DateTime? date, {bool short = false}) {
    if (date == null) return '';
    final region = ZyraLanguageScope.previewOf(context)?.region;
    if (region != null) return region.date(date);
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
    final day = date.day.toString();
    final month = months[date.month - 1];
    return short ? '$day $month' : '${day.padLeft(2, '0')} $month ${date.year}';
  }

  Widget _linked(
    ZyraGuardianCardPerson person,
    double width, {
    required bool compact,
    required double height,
  }) {
    final guardian = person.person;
    final rows = widget.journeysFor(guardian.id).take(widget.capacity).toList();
    final textScaler = MediaQuery.textScalerOf(context);
    final stackChips = MediaQuery.sizeOf(context).width < 400;
    final stackIdentity = width < 245 || textScaler.scale(12) > 16;
    final relationship = (
      'RELATIONSHIP',
      guardian.relationshipLabel == null
          ? zyraAppCopy(context, 'Guardian')
          : zyraReferenceCopy(
              context,
              ZyraReferenceCopyKind.relationship,
              guardian.relationshipLabel!,
            ),
    );
    final linked = (
      'LINKED',
      guardian.linkedAt == null
          ? zyraAppCopy(context, 'Not recorded')
          : _date(guardian.linkedAt),
    );
    final membership = person.familyPlace
        ? zyraAppCopy(context, 'Guardian One · Family place')
        : person.membership;
    final free = widget.capacity - rows.length;
    final bodyHeight =
        12 +
        _factsHeight(relationship, linked, membership, width) +
        14 +
        zyraCardTextHeight(
          context,
          zyraAppCopy(context, 'JOURNEY ACCESS'),
          ZyraText.label(),
          width,
        ) +
        6 +
        rows.length *
            (stackIdentity
                ? 105
                : stackChips
                ? 82
                : 74) +
        (free > 0 ? 56 : 0) +
        (textScaler.scale(14) > 18.21 ? 70 : 48);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _top(
            person.fullName ?? guardian.firstName,
            guardian.isMain ? 'YOUR MAIN GUARDIAN' : 'YOUR ADDITIONAL GUARDIAN',
            main: guardian.isMain,
            guardianId: guardian.id,
            guardianOne:
                person.familyPlace || person.membership == 'Guardian One',
            width: width,
            availableHeight: height - bodyHeight,
          ),
        ),
        SizedBox(height: compact ? 8 : 12),
        _facts(relationship, linked, membership, width),
        SizedBox(height: compact ? 12 : 14),
        ZyraAppText(
          ZyraPlannedCopy.kf5722edb3a0d,
          key: const ValueKey('guardian-card-journey-label'),
          style: ZyraText.label(),
        ),
        const SizedBox(height: 6),
        for (final row in rows)
          _journey(
            person,
            row,
            stackChips: stackChips,
            stackIdentity: stackIdentity,
            compact: compact,
          ),
        if (free > 0) _freePlace(guardian.firstName, free),
        _history(
          person,
          stackMain: guardian.isMain && textScaler.scale(14) > 18.21,
        ),
      ],
    );
  }

  Widget _history(ZyraGuardianCardPerson person, {bool stackMain = false}) {
    final id = person.person.id;
    final action = _action(
      () => widget.onHistory(id, !person.history),
      expectedTarget: id,
    );
    final label = ZyraAppText(
      ZyraPlannedCopy.kf394ba53a232,
      style: ZyraText.body(size: 14, color: ZyraColors.ink(.55)),
    );
    final alwaysShared = ZyraAppText(
      ZyraPlannedCopy.k9fbc0f8eacac,
      key: ValueKey('guardian-card-history-always-$id'),
      style: ZyraText.helper(color: ZyraColors.goldText),
    );
    return Container(
      key: const ValueKey('guardian-card-summary-row'),
      constraints: const BoxConstraints(minHeight: 42),
      padding: const EdgeInsets.only(top: 6),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: ZyraColors.ink(.10))),
      ),
      // Above the required 1.3 scale, the Main label and value take full
      // rows. The existing card scroll owns added height; no word is shrunk.
      child: stackMain
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                label,
                const SizedBox(height: 6),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: alwaysShared,
                ),
              ],
            )
          : Row(
              children: [
                Expanded(child: label),
                const SizedBox(width: 6),
                if (person.person.isMain)
                  alwaysShared
                else
                  GestureDetector(
                    onTap: action,
                    excludeFromSemantics: true,
                    child: Semantics(
                      key: ValueKey('guardian-card-history-$id'),
                      label: zyraAppCopy(context, 'Past Journey summaries'),
                      toggled: person.history,
                      onTap: action,
                      child: Container(
                        width: 44,
                        height: 26,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: person.history
                              ? ZyraColors.journeyGold.withValues(alpha: .25)
                              : ZyraColors.ink(.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: ZyraColors.ink(.08)),
                        ),
                        child: Align(
                          alignment: person.history
                              ? AlignmentDirectional.centerEnd
                              : AlignmentDirectional.centerStart,
                          child: Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: person.history
                                  ? ZyraColors.journeyGold
                                  : ZyraColors.ink(.55),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _journey(
    ZyraGuardianCardPerson person,
    ZyraGuardianCardJourney journey, {
    required bool stackChips,
    required bool stackIdentity,
    required bool compact,
  }) {
    final firstName = journey.name;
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
            name: firstName,
            size: 42,
            fontSize: 16,
            textScaler: TextScaler.noScaling,
          ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(firstName, style: ZyraText.mainText()),
              ZyraAppText(
                'Stage {0} of {1}\n{2}',
                arguments: {
                  '0': zyraAppArgument(context, journey.stageNumber),
                  '1': zyraAppArgument(context, 8),
                  '2':
                      journey.stageNameCopy?.display(context) ??
                      journey.stageName,
                },
                style: ZyraText.body(
                  size: 13,
                  color: ZyraColors.ink(.55),
                ).copyWith(height: 1.2, letterSpacing: 0),
              ),
              const SizedBox(height: 3),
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
    final view = _permission(person, journey, chat: false);
    final chat = _permission(person, journey, chat: true);
    final controls = stackChips
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [view, const SizedBox(height: 4), chat],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [view, const SizedBox(width: 4), chat],
          );
    return _accessRow(
      key: ValueKey('guardian-card-tile-${journey.id}'),
      child: stackIdentity
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [identity, const SizedBox(height: 4), controls],
            )
          : Row(
              children: [
                Expanded(child: identity),
                SizedBox(width: compact ? 2 : 4),
                controls,
              ],
            ),
    );
  }

  Widget _freePlace(String name, int count) => _accessRow(
    key: ValueKey('guardian-card-free-place-$count'),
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
              ZyraAppText(
                ZyraPlannedCopy.kd325eb110d79,
                arguments: {"0": zyraAppArgument(context, name)},
                style: ZyraText.helper(color: ZyraColors.ink(.55)),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _accessRow({required Key key, required Widget child}) => Container(
    key: key,
    alignment: Alignment.center,
    padding: const EdgeInsets.symmetric(vertical: 6),
    constraints: const BoxConstraints(minHeight: 56),
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: ZyraColors.ink(.10))),
    ),
    child: child,
  );

  Widget _permission(
    ZyraGuardianCardPerson person,
    ZyraGuardianCardJourney journey, {
    required bool chat,
  }) {
    final locked = chat && person.basic;
    final invited =
        locked &&
        (widget.familyInvited?.call(person.person.id) ??
            _invites.contains(person.person.id));
    final enabled = chat ? journey.chat : journey.view;
    final labelKey = chat ? (invited ? 'Invited' : 'Chat') : 'View';
    final label = zyraAppCopy(context, labelKey);
    final canChange =
        locked ||
        ((chat
                ? journey.chatCanChange ?? journey.canChange
                : journey.canChange) &&
            (!chat || journey.view));
    final action = canChange
        ? _action(
            () => locked
                ? _family(person)
                : widget.onPermission(
                    person.person.id,
                    journey.id,
                    view: chat ? null : !journey.view,
                    chat: chat ? !journey.chat : null,
                  ),
            expectedTarget: person.person.id,
          )
        : null;
    return Semantics(
      key: ValueKey(
        'guardian-card-${chat ? 'chat' : 'view'}-${person.person.id}-${journey.id}',
      ),
      label: label,
      button: locked,
      toggled: locked ? null : enabled,
      enabled: canChange,
      onTap: action,
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: action ?? () {},
          child: CustomPaint(
            foregroundPainter: locked
                ? ZyraGuardianDashedBorder(20, ZyraColors.ink(.12))
                : null,
            child: Container(
              constraints: const BoxConstraints(minHeight: 30),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: enabled
                    ? ZyraColors.journeyGold.withValues(alpha: .12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: locked
                    ? null
                    : Border.all(
                        color: enabled
                            ? ZyraColors.journeyGold
                            : ZyraColors.ink(.08),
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
                          ? ZyraColors.ink(.5)
                          : ZyraColors.journeyGold,
                    ),
                    const SizedBox(width: 2),
                  ],
                  ZyraAppText(
                    labelKey,
                    style: ZyraText.body(
                      size: 13,
                      color: locked || !enabled
                          ? ZyraColors.ink(.55)
                          : ZyraColors.goldTextStrong,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _invited({
    required bool expandDetails,
    required double width,
    required double height,
  }) {
    final sent = ZyraOneJourneyGuardianCards.previewInvitationSent;
    final expiry = ZyraOneJourneyGuardianCards.previewInvitationExpiry;
    final expired = !(widget.previewInvitationNow ?? sent).isBefore(expiry);
    final sentOn = _date(sent, short: true);
    final expiresOn = _date(expiry, short: true);
    final title = ZyraSourceCopy.capture(
      expired ? 'The invitation has expired' : 'Waiting for {0} to accept',
      arguments: {'0': 'Omar'},
    );
    final sentence = expired
        ? ZyraSourceCopy.capture(
            "{0} didn't accept within {1} days (ended {2}).",
            arguments: {'0': 'Omar', '1': 14, '2': expiresOn},
          )
        : ZyraSourceCopy.capture(
            'Invitation sent {0}. {1} has until {2} to accept in their app. Access starts once they accept.',
            arguments: {'0': sentOn, '1': 'Omar', '2': expiresOn},
          );
    final status = expired
        ? ZyraSourceCopy.capture('Expired {0}', arguments: {'0': expiresOn})
        : const ZyraSourceCopy('Waiting for {0}', arguments: {'0': 'Omar'});
    final cancel = widget.onCancelPreviewInvitation;
    final muted = ZyraColors.foregroundMuted;
    final details = CustomPaint(
      foregroundPainter: ZyraGuardianDashedBorder(
        16,
        ZyraColors.journeyGold.withValues(alpha: .3),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: expired ? 24 : 34,
              height: expired ? 24 : 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: expired
                    ? Border.all(color: ZyraColors.surfaceBorder)
                    : null,
              ),
              child: expired
                  ? Center(
                      child: Text(
                        '!',
                        style: ZyraText.body(size: 15, color: muted),
                      ),
                    )
                  : CustomPaint(
                      foregroundPainter: ZyraGuardianDashedBorder(
                        17,
                        ZyraColors.journeyGold.withValues(alpha: .55),
                      ),
                      child: Icon(
                        Icons.mail_outline,
                        size: 17,
                        color: ZyraColors.goldText,
                      ),
                    ),
            ),
            const SizedBox(height: 9),
            ZyraGuardianSourceText(
              title,
              textAlign: TextAlign.center,
              style: ZyraText.body(
                size: 14,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 270),
              child: ZyraGuardianSourceText(
                sentence,
                textAlign: TextAlign.center,
                style: ZyraText.body(
                  size: 13,
                  color: muted,
                ).copyWith(height: 1.45),
              ),
            ),
            if (!expired && cancel != null) ...[
              const SizedBox(height: 10),
              TextButton(
                key: const ValueKey('guardian-card-cancel-invitation'),
                onPressed: _action(
                  cancel,
                  expectedTarget: 'preview-invited-omar',
                ),
                child: ZyraAppText(
                  ZyraPlannedCopy.k11c9c977f31c,
                  style: ZyraText.body(size: 13, color: muted),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    final factsHeight = _factsHeight(
      (
        'RELATIONSHIP',
        zyraReferenceCopy(
          context,
          ZyraReferenceCopyKind.relationship,
          'Brother',
        ),
      ),
      ('STATUS', status.display(context)),
      zyraAppCopy(context, 'Not joined yet'),
      width,
    );
    final detailsWidth = (width - 32).clamp(1.0, 270.0);
    final detailsHeight =
        32 +
        (expired ? 24 : 34) +
        9 +
        zyraCardTextHeight(
          context,
          title.display(context),
          ZyraText.mainText().copyWith(
            height: 1.45,
            fontWeight: FontWeight.w600,
          ),
          detailsWidth,
        ) +
        6 +
        zyraCardTextHeight(
          context,
          sentence.display(context),
          ZyraText.helper().copyWith(height: 1.45),
          detailsWidth,
        ) +
        (!expired && cancel != null ? 62 : 0);
    final gap = width < 330 ? 8.0 : 12.0;
    final top = _top(
      'Omar',
      expired ? 'INVITATION EXPIRED' : 'INVITATION SENT',
      invited: true,
      guardianOne: false,
      width: width,
      availableHeight: height - factsHeight - 2 * gap - detailsHeight,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (expandDetails) Expanded(child: top) else top,
        SizedBox(height: gap),
        _facts(
          (
            'RELATIONSHIP',
            zyraReferenceCopy(
              context,
              ZyraReferenceCopyKind.relationship,
              'Brother',
            ),
          ),
          ('STATUS', status.display(context)),
          zyraAppCopy(context, 'Not joined yet'),
          width,
        ),
        SizedBox(height: gap),
        details,
      ],
    );
  }
}

/// Explicit known source copy only; never constructs keys from shown text.
class ZyraGuardianSourceText extends StatelessWidget {
  const ZyraGuardianSourceText(
    this.copy, {
    super.key,
    this.style,
    this.textAlign,
  });
  final ZyraSourceCopy copy;
  final TextStyle? style;
  final TextAlign? textAlign;
  @override
  Widget build(BuildContext context) {
    final text = copy.display(context);
    return Text(
      text,
      textAlign: textAlign,
      style: zyraAppReadingStyle(
        context,
        style ?? const TextStyle(),
        text: text,
      ),
    );
  }
}
