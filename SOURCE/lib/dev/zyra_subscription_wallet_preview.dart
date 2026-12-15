import 'zyra_language_routes.dart';
import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../widgets/zyra_request_tab_pill.dart';
import '../theme/zyra_button_style.dart';
import '../theme/zyra_card_metrics.dart';
import '../widgets/zyra_profile_content_sheet.dart';
import '../widgets/zyra_developer_title.dart';
import '../widgets/zyra_swipe_track.dart';
import '../widgets/zyra_confirm_sheet.dart';
import '../services/zyra_account_state.dart';
import 'zyra_preview_navigation_checkpoint.dart';
import '../widgets/zyra_tap_feedback.dart';
import '../widgets/zyra_profiles_components.dart';
import 'package:flutter/material.dart';

import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_state_widgets.dart';
import 'zyra_subscription_wallet_draft.dart';

/// Protected, detached examples. This view owns no real account or receipt.
class ZyraSubscriptionWalletPreview extends StatefulWidget {
  const ZyraSubscriptionWalletPreview({
    super.key,
    required this.draft,
    required this.onChanged,
    required this.onSwitch,
    required this.onSetup,
    required this.onMembership,
    this.currentRole = ZyraWalletRole.seeker,
    this.onBack,
    this.canAct,
    this.showBackButton = true,
    this.switchOnly = false,
  });

  final ZyraSubscriptionWalletDraft draft;
  final ValueChanged<ZyraSubscriptionWalletDraft> onChanged;
  final ValueChanged<ZyraWalletRole> onSwitch;
  final ValueChanged<ZyraWalletRole> onSetup;
  final ValueChanged<ZyraWalletRole> onMembership;
  final ZyraWalletRole currentRole;
  final VoidCallback? onBack;
  final bool Function()? canAct;
  final bool showBackButton;
  final bool switchOnly;

  @override
  State<ZyraSubscriptionWalletPreview> createState() =>
      _ZyraSubscriptionWalletPreviewState();
}

class _WalletHaloPager extends StatefulWidget {
  const _WalletHaloPager({
    super.key,
    required this.group,
    required this.count,
    required this.initialPage,
    required this.navigationHeight,
    required this.canAct,
    required this.onInteraction,
    required this.onChanged,
    required this.itemBuilder,
  });
  final String group;
  final int count;
  final int initialPage;
  final double navigationHeight;
  final bool Function() canAct;
  final VoidCallback onInteraction;
  final ValueChanged<int> onChanged;
  final IndexedWidgetBuilder itemBuilder;

  @override
  State<_WalletHaloPager> createState() => _WalletHaloPagerState();
}

class _WalletHaloPagerState extends State<_WalletHaloPager> {
  final _pages = ZyraSwipeController();
  late int _page = widget.initialPage;
  int _epoch = 0;

  bool _fresh(int epoch) => mounted && epoch == _epoch && widget.canAct();

  void _go(int page, int epoch) {
    if (!_fresh(epoch) ||
        _pages.isMoving ||
        page == _page ||
        page < 0 ||
        page >= widget.count) {
      return;
    }
    widget.onInteraction();
    _pages.animateTo(page);
  }

  @override
  Widget build(BuildContext context) {
    final epoch = ++_epoch;
    Widget arrow(bool previous) => IconButton(
      key: ValueKey('wallet_${widget.group}_${previous ? 'previous' : 'next'}'),
      tooltip: zyraAppCopy(
        context,
        widget.group == 'profiles'
            ? previous
                  ? 'Previous profile'
                  : 'Next profile'
            : previous
            ? 'Previous Family place'
            : 'Next Family place',
      ),
      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      padding: const EdgeInsets.all(10),
      style: IconButton.styleFrom(
        minimumSize: const Size(44, 44),
        maximumSize: const Size(44, 44),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      color: _walletGold,
      onPressed: ZyraTapFeedback.onTap(
        context,
        (previous ? _page > 0 : _page < widget.count - 1)
            ? () => _go(_page + (previous ? -1 : 1), epoch)
            : null,
      ),
      icon: Icon(
        previous ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
        size: 22,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ZyraSwipeTrack(
            key: ValueKey('wallet_${widget.group}_pages'),
            controller: _pages,
            index: _page,
            itemCount: widget.count,
            canAct: () => _fresh(epoch),
            onDragStart: widget.onInteraction,
            onSettled: (page) {
              setState(() => _page = page);
              widget.onChanged(page);
            },
            itemBuilder: widget.itemBuilder,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: widget.navigationHeight,
          child: Row(
            children: [
              arrow(true),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      zyraAppCopy(
                        context,
                        widget.group == 'profiles'
                            ? '{0} of {1} profiles'
                            : '{0} of {1} places',
                        arguments: {
                          '0': zyraAppArgument(context, _page + 1),
                          '1': zyraAppArgument(context, widget.count),
                        },
                      ),
                      key: ValueKey('wallet_${widget.group}_position'),
                      semanticsLabel: zyraAppCopy(
                        context,
                        widget.group == 'profiles'
                            ? 'Profile {0} of {1}'
                            : 'Family place {0} of {1}',
                        arguments: {
                          '0': zyraAppArgument(context, _page + 1),
                          '1': zyraAppArgument(context, widget.count),
                        },
                      ),
                      textAlign: TextAlign.center,
                      style: _walletBodyStyle(11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              arrow(false),
            ],
          ),
        ),
      ],
    );
  }
}

Color get _walletGold => ZyraColors.isLightPalette
    ? const Color(0xFF76531F)
    : ZyraColors.journeyGold;
TextStyle _walletBodyStyle(double size) =>
    ZyraText.body(size: size, color: ZyraColors.foreground).copyWith(
      height: 1.5,
      letterSpacing: .25,
      leadingDistribution: TextLeadingDistribution.even,
      textBaseline: TextBaseline.alphabetic,
    );
TextStyle _walletHeading(double size) =>
    ZyraText.heading(size: size, color: ZyraColors.foreground).copyWith(
      height: 1.25,
      letterSpacing: .25,
      leadingDistribution: TextLeadingDistribution.even,
      textBaseline: TextBaseline.alphabetic,
    );
TextStyle get _walletButtonStyle =>
    ZyraText.button(size: 13, color: ZyraColors.goldText).copyWith(
      height: 1.5,
      letterSpacing: .1,
      leadingDistribution: TextLeadingDistribution.even,
      textBaseline: TextBaseline.alphabetic,
    );
Size _walletTextSize(
  BuildContext context,
  String value,
  TextStyle style,
  TextScaler scaler,
  TextDirection direction,
  double width,
) {
  final painter = TextPainter(
    text: TextSpan(
      text: value,
      style: zyraAppReadingStyle(context, style, text: value),
    ),
    textScaler: scaler,
    textDirection: direction,
  )..layout(maxWidth: width.clamp(1, double.infinity).toDouble());
  final size = painter.size;
  painter.dispose();
  return size;
}

double _actionHeight(
  BuildContext context,
  String label,
  double width,
  TextScaler scaler,
  TextDirection direction,
) =>
    (_walletTextSize(
              context,
              label,
              _walletButtonStyle,
              scaler,
              direction,
              width - 32,
            ).height +
            20)
        .clamp(46, double.infinity)
        .toDouble();

bool _identityStacks(
  BuildContext context,
  String title,
  String subtitle,
  double titleSize,
  double width,
  TextScaler scaler,
  TextDirection direction,
) {
  final textWidth = width - 98; // The 80px halo and its 18px gap.
  for (final entry in [
    (title, _walletHeading(titleSize)),
    (subtitle, _walletBodyStyle(13)),
  ]) {
    for (final word in entry.$1.split(RegExp(r'\s+'))) {
      if (_walletTextSize(
            context,
            word,
            entry.$2,
            scaler,
            direction,
            double.infinity,
          ).width >
          textWidth) {
        return true;
      }
    }
  }
  return false;
}

double _identityHeight(
  BuildContext context,
  String title,
  String subtitle,
  double titleSize,
  double width,
  TextScaler scaler,
  TextDirection direction,
) {
  final stacked = _identityStacks(
    context,
    title,
    subtitle,
    titleSize,
    width,
    scaler,
    direction,
  );
  final textWidth = stacked ? width : width - 98;
  final textHeight =
      _walletTextSize(
        context,
        title,
        _walletHeading(titleSize),
        scaler,
        direction,
        textWidth,
      ).height +
      6 +
      _walletTextSize(
        context,
        subtitle,
        _walletBodyStyle(13),
        scaler,
        direction,
        textWidth,
      ).height;
  return stacked
      ? 80 + 12 + textHeight
      : textHeight.clamp(80, double.infinity).toDouble();
}

class ZyraSubscriptionSwitchPreview extends StatelessWidget {
  const ZyraSubscriptionSwitchPreview({
    super.key,
    required this.draft,
    required this.currentRole,
    required this.onChanged,
    required this.onSwitch,
    required this.onSetup,
    required this.onMembership,
    this.onBack,
    this.canAct,
    this.showBackButton = true,
  });

  final ZyraSubscriptionWalletDraft draft;
  final ZyraWalletRole currentRole;
  final ValueChanged<ZyraSubscriptionWalletDraft> onChanged;
  final ValueChanged<ZyraWalletRole> onSwitch;
  final ValueChanged<ZyraWalletRole> onSetup;
  final ValueChanged<ZyraWalletRole> onMembership;
  final VoidCallback? onBack;
  final bool Function()? canAct;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) => ZyraSubscriptionWalletPreview(
    draft: draft,
    currentRole: currentRole,
    onChanged: onChanged,
    onSwitch: onSwitch,
    onSetup: onSetup,
    onMembership: onMembership,
    onBack: onBack,
    canAct: canAct,
    showBackButton: showBackButton,
    switchOnly: true,
  );
}

ZyraSourceCopy _walletRoleCopy(ZyraWalletRole role) => switch (role) {
  ZyraWalletRole.seeker => const ZyraSourceCopy('Seeker'),
  ZyraWalletRole.guardian => const ZyraSourceCopy('Guardian'),
};
ZyraSourceCopy _walletProfileCopy(ZyraWalletRole role) => switch (role) {
  ZyraWalletRole.seeker => const ZyraSourceCopy('Seeker profile'),
  ZyraWalletRole.guardian => const ZyraSourceCopy('Guardian profile'),
};
ZyraSourceCopy _walletOneCopy(ZyraWalletRole role) => switch (role) {
  ZyraWalletRole.seeker => const ZyraSourceCopy('Seeker One'),
  ZyraWalletRole.guardian => const ZyraSourceCopy('Guardian One'),
};
ZyraSourceCopy _walletCoverageCopy(
  ZyraWalletRole role,
  ZyraWalletCoverage coverage,
) => switch (coverage) {
  ZyraWalletCoverage.individualOne =>
    role == ZyraWalletRole.seeker
        ? const ZyraSourceCopy('Seeker One · Individual')
        : const ZyraSourceCopy('Guardian One · Individual'),
  ZyraWalletCoverage.assignedFamily =>
    role == ZyraWalletRole.seeker
        ? const ZyraSourceCopy('Seeker One · ZYRA Family')
        : const ZyraSourceCopy('Guardian One · ZYRA Family'),
  ZyraWalletCoverage.basic =>
    role == ZyraWalletRole.seeker
        ? const ZyraSourceCopy('Seeker Basic')
        : const ZyraSourceCopy('Guardian Basic'),
  ZyraWalletCoverage.none => const ZyraSourceCopy('No membership confirmed'),
  ZyraWalletCoverage.unavailable => const ZyraSourceCopy(
    'Coverage unavailable',
  ),
};
ZyraSourceCopy _walletReadinessCopy(ZyraWalletReadiness readiness) =>
    switch (readiness) {
      ZyraWalletReadiness.ready => const ZyraSourceCopy('Profile ready'),
      ZyraWalletReadiness.unfinished => const ZyraSourceCopy(
        'Setup unfinished',
      ),
      ZyraWalletReadiness.missing => const ZyraSourceCopy('Profile not set up'),
      ZyraWalletReadiness.unknown => const ZyraSourceCopy(
        'Profile status unavailable',
      ),
    };
ZyraSourceCopy _walletPlaceStatusCopy(ZyraWalletPlace place) =>
    switch (place.state) {
      ZyraWalletPlaceState.available => const ZyraSourceCopy(
        'Available to use or assign',
      ),
      ZyraWalletPlaceState.assignedToSelf => const ZyraSourceCopy(
        'Used by you',
      ),
      ZyraWalletPlaceState.assignedToOther => ZyraSourceCopy(
        'Assigned to {0}',
        arguments: {'0': place.recipient},
      ),
      ZyraWalletPlaceState.invitationPending =>
        place.recipient == null
            ? const ZyraSourceCopy('Invitation pending · Recipient')
            : ZyraSourceCopy(
                'Invitation pending · {0}',
                arguments: {'0': place.recipient},
              ),
      ZyraWalletPlaceState.fundedUntilRenewal =>
        place.recipient == null
            ? const ZyraSourceCopy('Funded until renewal')
            : ZyraSourceCopy(
                'Funded until renewal · {0}',
                arguments: {'0': place.recipient},
              ),
    };

class _ZyraSubscriptionWalletPreviewState
    extends State<ZyraSubscriptionWalletPreview> {
  int _renderEpoch = 0;
  ModalRoute<bool>? _confirmationRoute;
  bool _family = false;
  int _profilePage = 0;
  int _familyPage = 0;
  Object? _pagerIdentity;
  GlobalKey<_WalletHaloPagerState> _pagerKey = GlobalKey();

  @override
  void didUpdateWidget(covariant ZyraSubscriptionWalletPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.draft, oldWidget.draft) ||
        widget.currentRole != oldWidget.currentRole ||
        widget.switchOnly != oldWidget.switchOnly) {
      _discardConfirmation();
    }
    if (widget.draft.ownerId != oldWidget.draft.ownerId ||
        widget.switchOnly != oldWidget.switchOnly) {
      _family = false;
      _profilePage = 0;
      _familyPage = 0;
    }
    if (_familyPage >= widget.draft.places.length) _familyPage = 0;
    _renderEpoch++;
  }

  @override
  void dispose() {
    _discardConfirmation();
    super.dispose();
  }

  bool Function() _fresh(int epoch) {
    final draft = widget.draft;
    final role = widget.currentRole;
    final switchOnly = widget.switchOnly;
    return () =>
        mounted &&
        epoch == _renderEpoch &&
        identical(widget.draft, draft) &&
        widget.draft.ownerId == draft.ownerId &&
        widget.draft.revision == draft.revision &&
        widget.currentRole == role &&
        widget.switchOnly == switchOnly &&
        (ModalRoute.of(context)?.isCurrent ?? false) &&
        (widget.canAct?.call() ?? true);
  }

  VoidCallback _guard(bool Function() fresh, VoidCallback action) => () {
    if (fresh()) action();
  };

  @override
  Widget build(BuildContext context) {
    final fresh = _fresh(++_renderEpoch);
    if (!widget.switchOnly) return _haloWallet(fresh);
    if (ZyraProfileSheetScope.of(context)) {
      return ZyraProfileSheetBody(
        sourceCopy: true,
        scrollKey: const ValueKey('wallet_switch_scroll'),
        title: 'Switch profile',
        children: [
          _body(
            ZyraSourceCopy(
              'Check the membership already covering your {0} profile before you continue.',
              arguments: {'0': _walletRoleCopy(widget.currentRole.other)},
            ),
            size: 13,
          ),
          const SizedBox(height: 12),
          _body(
            const ZyraSourceCopy(
              'No purchase, account or invitation is changed here.',
            ),
            size: 12,
          ),
          const SizedBox(height: 24),
          _roleCard(widget.currentRole.other, fresh),
        ],
      );
    }
    return SafeArea(
      child: SingleChildScrollView(
        key: const ValueKey('wallet_switch_scroll'),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.showBackButton && widget.onBack != null) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: const ValueKey('wallet_back'),
                  style: TextButton.styleFrom(
                    foregroundColor: ZyraColors.journeyGold,
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                  onPressed: ZyraTapFeedback.onTap(
                    context,
                    _guard(fresh, widget.onBack!),
                  ),
                  icon: const Icon(Icons.arrow_back, size: 22),
                  label: ZyraAppText(
                    ZyraPlannedCopy.k76900f1bfd16,
                    style: ZyraText.button(color: ZyraColors.goldText),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Semantics(
              header: true,
              child: ZyraDeveloperTitle(
                child: ZyraAppText(
                  ZyraPlannedCopy.kc1e0daeef31e,
                  style: ZyraText.pageTitle(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _body(
              ZyraSourceCopy(
                'Check the membership already covering your {0} profile before you continue.',
                arguments: {'0': _walletRoleCopy(widget.currentRole.other)},
              ),
              size: 14,
            ),
            const SizedBox(height: 12),
            _body(
              const ZyraSourceCopy(
                'No purchase, account or invitation is changed here.',
              ),
              size: 12,
            ),
            const SizedBox(height: 24),
            _roleCard(widget.currentRole.other, fresh),
            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }

  bool Function() _pageFresh(bool Function() fresh, bool family, int page) =>
      () =>
          fresh() &&
          _family == family &&
          (family ? _familyPage : _profilePage) == page;

  void _discardConfirmation() {
    final route = _confirmationRoute;
    if (route == null) return;
    _confirmationRoute = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (route.isActive) route.navigator?.removeRoute(route, false);
    });
  }

  Widget _haloWallet(bool Function() fresh) => SafeArea(
    child: LayoutBuilder(
      builder: (context, constraints) {
        final family = _family;
        bool pagerFresh() => fresh() && _family == family;
        final width = (constraints.maxWidth - 40)
            .clamp(1, double.infinity)
            .toDouble();
        final scaler = MediaQuery.textScalerOf(context);
        final direction = Directionality.of(context);
        double text(String value, TextStyle style, double available) =>
            _walletTextSize(
              context,
              value,
              style,
              scaler,
              direction,
              available,
            ).height;
        final titleStyle = ZyraText.pageTitle();
        final stacked =
            _walletTextSize(
              context,
              zyraAppCopy(context, 'Your subscriptions'),
              titleStyle,
              scaler,
              direction,
              double.infinity,
            ).width >
            width - 52;
        final titleHeight = text(
          zyraAppCopy(context, 'Your subscriptions'),
          titleStyle,
          stacked ? width : width - 52,
        );
        final headerHeight = stacked
            ? titleHeight + 44
            : titleHeight.clamp(44, double.infinity).toDouble();
        const pillHeight = 42.0;
        final navigationHeight =
            (text(
                      zyraAppCopy(
                        context,
                        _family ? '{0} of {1} places' : '{0} of {1} profiles',
                        arguments: {
                          '0': zyraAppArgument(
                            context,
                            _family
                                ? widget.draft.places.length
                                : ZyraWalletRole.values.length,
                          ),
                          '1': zyraAppArgument(
                            context,
                            _family
                                ? widget.draft.places.length
                                : ZyraWalletRole.values.length,
                          ),
                        },
                      ),
                      _walletBodyStyle(11),
                      width - 104,
                    ) +
                    13)
                .clamp(44, double.infinity)
                .toDouble();
        final availabilityHeight =
            _family &&
                widget.draft.inventoryAvailable &&
                widget.draft.places.isNotEmpty
            ? (text(
                            _availabilityCopy.display(context),
                            _walletBodyStyle(13),
                            width - 34,
                          ) +
                          26)
                      .clamp(52, double.infinity)
                      .toDouble() +
                  14
            : 0.0;
        var pageHeight = 0.0;
        if (_family) {
          if (!widget.draft.inventoryAvailable) {
            pageHeight =
                text(
                  _emptyPlacesCopy.display(context),
                  _walletBodyStyle(13),
                  width - 38,
                ) +
                38;
          } else {
            for (final place in widget.draft.places) {
              final candidate = _placeHeight(place, width, scaler, direction);
              if (candidate > pageHeight) pageHeight = candidate;
            }
          }
        } else {
          for (final role in ZyraWalletRole.values) {
            final candidate = _roleHeight(role, width, scaler, direction);
            if (candidate > pageHeight) pageHeight = candidate;
          }
        }
        final hasPages =
            !_family ||
            (widget.draft.inventoryAvailable && widget.draft.places.isNotEmpty);
        final backHeight = widget.showBackButton && widget.onBack != null
            ? (text(
                            zyraAppCopy(context, 'Back'),
                            _walletButtonStyle,
                            width - 8,
                          ) +
                          16)
                      .clamp(48, double.infinity)
                      .toDouble() +
                  12
            : 0.0;
        final fixedHeight =
            40 +
            backHeight +
            headerHeight +
            (hasPages ? 24 : 0) +
            16 +
            pillHeight +
            16 +
            availabilityHeight +
            (hasPages ? 12 + navigationHeight : 0);
        final fill =
            constraints.hasBoundedHeight &&
            constraints.maxHeight >= fixedHeight + pageHeight;
        final group = _family ? 'family' : 'profiles';
        final count = _family
            ? widget.draft.places.length
            : ZyraWalletRole.values.length;
        final current = _family ? _familyPage : _profilePage;
        final pagerIdentity = (group, widget.draft.ownerId, count);
        if (_pagerIdentity != pagerIdentity) {
          _pagerIdentity = pagerIdentity;
          _pagerKey = GlobalKey();
        }
        final pagerKey = _pagerKey;
        final pager = hasPages
            ? _WalletHaloPager(
                key: pagerKey,
                group: group,
                count: count,
                initialPage: current,
                navigationHeight: navigationHeight,
                canAct: pagerFresh,
                onInteraction: _guard(pagerFresh, _discardConfirmation),
                onChanged: (page) {
                  if (!pagerFresh() || page < 0 || page >= count) return;
                  setState(() {
                    _discardConfirmation();
                    if (family) {
                      _familyPage = page;
                    } else {
                      _profilePage = page;
                    }
                  });
                },
                itemBuilder: (context, page) => family
                    ? _haloPlaceCard(
                        widget.draft.places[page],
                        page,
                        _pageFresh(fresh, true, page),
                      )
                    : _haloRoleCard(
                        ZyraWalletRole.values[page],
                        _pageFresh(fresh, false, page),
                      ),
              )
            : widget.draft.inventoryAvailable
            ? ZyraEmptyState(
                sourceCopy: true,
                key: const ValueKey('wallet_places_empty'),
                icon: Icons.card_giftcard_outlined,
                message: _emptyPlacesCopy.key,
              )
            : _card(
                id: 'wallet_places_empty',
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [_body(_emptyPlacesCopy)],
                ),
              );
        final information = IconButton(
          key: const ValueKey('wallet_info'),
          tooltip: zyraAppCopy(context, "About your subscriptions"),
          constraints: const BoxConstraints.tightFor(width: 44, height: 44),
          style: IconButton.styleFrom(
            minimumSize: const Size(44, 44),
            maximumSize: const Size(44, 44),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: ZyraTapFeedback.onTap(
            context,
            _guard(fresh, _showInformation),
          ),
          icon: Icon(Icons.info_outline_rounded, size: 21, color: _walletGold),
        );
        final title = Semantics(
          header: true,
          child: ZyraDeveloperTitle(
            child: ZyraAppText(
              "Your subscriptions",
              key: const ValueKey('wallet_title'),
              style: titleStyle,
            ),
          ),
        );
        final headingContent = <Widget>[
          if (widget.showBackButton && widget.onBack != null) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const ValueKey('wallet_back'),
                style: TextButton.styleFrom(
                  foregroundColor: _walletGold,
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: ZyraTapFeedback.onTap(
                  context,
                  _guard(fresh, widget.onBack!),
                ),
                icon: const Icon(Icons.arrow_back, size: 22),
                label: ZyraAppText(
                  ZyraPlannedCopy.k76900f1bfd16,
                  style: _walletButtonStyle,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (stacked) ...[
            Align(alignment: Alignment.centerRight, child: information),
            title,
          ] else
            Row(
              children: [
                Expanded(child: title),
                const SizedBox(width: 8),
                information,
              ],
            ),
          if (hasPages)
            ZyraProfilesDots(
              count: count,
              index: current,
              dotKey: (i) => ValueKey('wallet_${group}_dot_$i'),
              targetKey: (i) => ValueKey('wallet_${group}_dot_target_$i'),
              itemLabel: (i) => zyraAppCopy(
                context,
                family ? 'Family place {0} of {1}' : 'Profile {0} of {1}',
                arguments: {
                  '0': zyraAppArgument(context, i + 1),
                  '1': zyraAppArgument(context, count),
                },
              ),
              canAct: pagerFresh,
              onSelected: (i) {
                if (!pagerFresh()) return;
                final state = pagerKey.currentState;
                if (state != null) state._go(i, state._epoch);
              },
            ),
          const SizedBox(height: 16),
          _groupPills(fresh, width, pillHeight, scaler, direction),
          const SizedBox(height: 16),
          if (availabilityHeight > 0) ...[
            Container(
              key: const ValueKey('wallet_availability'),
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: _walletGold.withValues(alpha: .08),
                border: Border.all(color: _walletGold.withValues(alpha: .35)),
                borderRadius: BorderRadius.circular(
                  ZyraCardMetrics.floatingRadius,
                ),
              ),
              child: Text(
                _availabilityCopy.display(context),
                style: zyraAppReadingStyle(
                  context,
                  _walletBodyStyle(13),
                  text: _availabilityCopy.display(context),
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
        ];
        if (_family &&
            widget.draft.inventoryAvailable &&
            widget.draft.places.isEmpty) {
          // Measure the shared empty state in the regular layout pass. It
          // fills the remaining body when it fits and can grow at larger text.
          if (!constraints.hasBoundedHeight) {
            return SingleChildScrollView(
              key: const ValueKey('wallet_scroll'),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [...headingContent, pager],
              ),
            );
          }
          return CustomScrollView(
            physics: const ScrollPhysics(),
            key: const ValueKey('wallet_scroll'),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: headingContent,
                  ),
                ),
              ),
              SliverLayoutBuilder(
                builder: (context, sliver) {
                  final remainingHeight =
                      sliver.viewportMainAxisExtent -
                      sliver.precedingScrollExtent;
                  return SliverToBoxAdapter(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: remainingHeight
                            .clamp(0.0, double.infinity)
                            .toDouble(),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                        child: pager,
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        }
        return SingleChildScrollView(
          key: const ValueKey('wallet_scroll'),
          child: SizedBox(
            height: fill ? constraints.maxHeight : null,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...headingContent,
                  if (fill)
                    Expanded(child: pager)
                  else
                    SizedBox(
                      height:
                          pageHeight + (hasPages ? 12 + navigationHeight : 0),
                      child: pager,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );

  ZyraSourceCopy get _availabilityCopy {
    final count = widget.draft.places
        .where((place) => place.state == ZyraWalletPlaceState.available)
        .length;
    return ZyraSourceCopy(
      count == 1 ? '{0} place available' : '{0} places available',
      arguments: {'0': count},
    );
  }

  ZyraSourceCopy get _emptyPlacesCopy => widget.draft.inventoryAvailable
      ? const ZyraSourceCopy(
          'No Family places. Your individual memberships stay separate.',
        )
      : const ZyraSourceCopy(
          'Your available places could not be checked. No places are assumed to be spare.',
        );

  Widget _groupPills(
    bool Function() fresh,
    double width,
    double height,
    TextScaler scaler,
    TextDirection direction,
  ) => KeyedSubtree(
    key: const ValueKey('wallet_groups_rail'),
    child: ZyraRequestTabRow(
      labels: const ['Profiles', 'Family places'],
      selectedIndex: _family ? 1 : 0,
      segmentKeys: const [
        ValueKey('wallet_group_profiles'),
        ValueKey('wallet_group_family'),
      ],
      onChanged: (index) {
        if (!fresh() || _family == (index == 1)) return;
        setState(() {
          _discardConfirmation();
          _family = index == 1;
        });
      },
    ),
  );

  void _showInformation() {
    showDialog<void>(
      context: context,
      builder: zyraLanguageRouteBuilder(
        context,
        (dialogContext) => Dialog(
          key: const ValueKey('wallet_info_dialog'),
          backgroundColor: ZyraColors.cardSurface,
          surfaceTintColor: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ZyraAppText(
                        "About your subscriptions",
                        style: _walletHeading(20),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('wallet_info_close'),
                      tooltip: zyraAppCopy(context, 'Close'),
                      constraints: const BoxConstraints(
                        minWidth: 44,
                        minHeight: 44,
                      ),
                      onPressed: ZyraTapFeedback.onTap(context, () {
                        if (dialogContext.mounted &&
                            (ModalRoute.of(dialogContext)?.isCurrent ??
                                false)) {
                          Navigator.of(dialogContext).pop();
                        }
                      }),
                      icon: Icon(Icons.close_rounded, color: _walletGold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _body(
                          const ZyraSourceCopy(
                            'No purchase, account or invitation is changed here.',
                          ),
                        ),
                        const SizedBox(height: 12),
                        _body(
                          const ZyraSourceCopy(
                            'Profile readiness and membership coverage are separate. Real paid subscriptions are not verified here.',
                          ),
                        ),
                        const SizedBox(height: 12),
                        _body(
                          const ZyraSourceCopy(
                            'Assigning a place does not create a Guardian link or permission to view or chat. Invitations need the recipient’s agreement. Funded places cannot be reused until renewal.',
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
      ),
    );
  }

  Widget _roleHalo(
    ZyraWalletRole role, {
    required ZyraSourceCopy title,
    required ZyraSourceCopy subtitle,
    required double titleSize,
  }) => LayoutBuilder(
    builder: (context, constraints) {
      final shownTitle = title.display(context);
      final shownSubtitle = subtitle.display(context);
      final stacked = _identityStacks(
        context,
        shownTitle,
        shownSubtitle,
        titleSize,
        constraints.maxWidth,
        MediaQuery.textScalerOf(context),
        Directionality.of(context),
      );
      final halo = ExcludeSemantics(
        child: Container(
          key: ValueKey('wallet_halo_${role.name}'),
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _walletGold.withValues(alpha: .08),
            border: Border.all(color: _walletGold.withValues(alpha: .7)),
            boxShadow: [
              BoxShadow(
                color: _walletGold.withValues(alpha: .08),
                blurRadius: 20,
              ),
            ],
          ),
          child: Icon(
            role == ZyraWalletRole.seeker
                ? Icons.person_outline
                : Icons.shield_outlined,
            size: 32,
            color: _walletGold,
          ),
        ),
      );
      final details = Column(
        crossAxisAlignment: stacked
            ? CrossAxisAlignment.stretch
            : CrossAxisAlignment.start,
        children: [
          Text(
            shownTitle,
            textAlign: stacked ? TextAlign.center : TextAlign.start,
            style: zyraAppReadingStyle(
              context,
              _walletHeading(titleSize),
              text: shownTitle,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            shownSubtitle,
            textAlign: stacked ? TextAlign.center : TextAlign.start,
            style: zyraAppReadingStyle(
              context,
              _walletBodyStyle(13),
              text: shownSubtitle,
            ),
          ),
        ],
      );
      return stacked
          ? Column(
              key: ValueKey('wallet_identity_${role.name}_stacked'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: halo),
                const SizedBox(height: 12),
                details,
              ],
            )
          : Row(
              key: ValueKey('wallet_identity_${role.name}_row'),
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                halo,
                const SizedBox(width: 18),
                Expanded(child: details),
              ],
            );
    },
  );

  ZyraSourceCopy _primaryLabel(ZyraWalletRole role) {
    final next = widget.draft.nextStep(role);
    if (role == widget.currentRole &&
        next == ZyraWalletNextStep.switchProfile) {
      return const ZyraSourceCopy('Current profile');
    }
    return switch (next) {
      ZyraWalletNextStep.switchProfile => ZyraSourceCopy(
        'Switch to {0}',
        arguments: {'0': _walletRoleCopy(role)},
      ),
      ZyraWalletNextStep.finishSetup => ZyraSourceCopy(
        'Finish {0} setup',
        arguments: {'0': _walletRoleCopy(role)},
      ),
      ZyraWalletNextStep.usePlace => ZyraSourceCopy(
        'Use a {0} place for me',
        arguments: {'0': _walletRoleCopy(role)},
      ),
      ZyraWalletNextStep.chooseMembership => ZyraSourceCopy(
        'Choose {0} membership',
        arguments: {'0': _walletRoleCopy(role)},
      ),
      ZyraWalletNextStep.startSetup => ZyraSourceCopy(
        'Set up {0} profile',
        arguments: {'0': _walletRoleCopy(role)},
      ),
      ZyraWalletNextStep.unavailable => const ZyraSourceCopy(
        'Check unavailable',
      ),
    };
  }

  Widget _haloRoleCard(ZyraWalletRole role, bool Function() fresh) {
    final facts = widget.draft.forRole(role);
    final next = widget.draft.nextStep(role);
    return _card(
      id: 'wallet_role_${role.name}',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _roleHalo(
            role,
            title: _walletProfileCopy(role),
            subtitle: _walletCoverageCopy(role, facts.coverage),
            titleSize: 20,
          ),
          const SizedBox(height: 16),
          _body(_walletReadinessCopy(facts.readiness)),
          const SizedBox(height: 12),
          _body(_roleDetail(role, next), size: 12),
          const SizedBox(height: 18),
          _action(
            id: 'wallet_primary_${role.name}',
            label: _primaryLabel(role),
            onPressed:
                (role == widget.currentRole &&
                        next == ZyraWalletNextStep.switchProfile) ||
                    next == ZyraWalletNextStep.unavailable
                ? null
                : _guard(fresh, () => _handlePrimary(role, next)),
          ),
        ],
      ),
    );
  }

  bool _canUsePlace(ZyraWalletPlace place) {
    final facts = widget.draft.forRole(place.role);
    return place.state == ZyraWalletPlaceState.available &&
        !facts.isOne &&
        facts.coverage != ZyraWalletCoverage.unavailable &&
        facts.readiness != ZyraWalletReadiness.unknown;
  }

  Widget _haloPlaceCard(
    ZyraWalletPlace place,
    int index,
    bool Function() fresh,
  ) => _card(
    id: 'wallet_place_${place.id}',
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _body(
          ZyraSourceCopy('Family place {0}', arguments: {'0': index + 1}),
          size: 11,
        ),
        const SizedBox(height: 12),
        _roleHalo(
          place.role,
          title: _walletOneCopy(place.role),
          subtitle: _walletPlaceStatusCopy(place),
          titleSize: 20,
        ),
        if (place.state == ZyraWalletPlaceState.invitationPending) ...[
          const SizedBox(height: 12),
          _body(
            const ZyraSourceCopy('Not active · awaiting recipient agreement'),
            size: 12,
          ),
        ],
        if (place.state == ZyraWalletPlaceState.fundedUntilRenewal) ...[
          const SizedBox(height: 12),
          _body(const ZyraSourceCopy('Not available to reassign'), size: 12),
        ],
        if (place.state == ZyraWalletPlaceState.available) ...[
          const SizedBox(height: 18),
          if (_canUsePlace(place)) ...[
            _action(
              id: 'wallet_use_${place.id}',
              label: const ZyraSourceCopy('Use for me'),
              onPressed: _guard(
                fresh,
                () => _confirmPlace(place, forSelf: true),
              ),
            ),
            const SizedBox(height: 8),
          ],
          _action(
            id: 'wallet_assign_${place.id}',
            label: const ZyraSourceCopy('Assign to someone'),
            onPressed: _guard(
              fresh,
              () => _confirmPlace(place, forSelf: false),
            ),
          ),
        ],
      ],
    ),
  );

  double _roleHeight(
    ZyraWalletRole role,
    double width,
    TextScaler scaler,
    TextDirection direction,
  ) {
    final inner = width - 38;
    double text(String value, TextStyle style, [double? available]) =>
        _walletTextSize(
          context,
          value,
          style,
          scaler,
          direction,
          available ?? inner,
        ).height;
    final facts = widget.draft.forRole(role);
    final hero = _identityHeight(
      context,
      _walletProfileCopy(role).display(context),
      _walletCoverageCopy(role, facts.coverage).display(context),
      23,
      inner,
      scaler,
      direction,
    );
    final action = _actionHeight(
      context,
      _primaryLabel(role).display(context),
      inner,
      scaler,
      direction,
    );
    return 38 +
        hero +
        16 +
        text(
          _walletReadinessCopy(facts.readiness).display(context),
          _walletBodyStyle(13),
        ) +
        12 +
        text(
          _roleDetail(role, widget.draft.nextStep(role)).display(context),
          _walletBodyStyle(12),
        ) +
        18 +
        action;
  }

  double _placeHeight(
    ZyraWalletPlace place,
    double width,
    TextScaler scaler,
    TextDirection direction,
  ) {
    final inner = width - 38;
    double text(String value, TextStyle style, [double? available]) =>
        _walletTextSize(
          context,
          value,
          style,
          scaler,
          direction,
          available ?? inner,
        ).height;
    final hero = _identityHeight(
      context,
      _walletOneCopy(place.role).display(context),
      _walletPlaceStatusCopy(place).display(context),
      20,
      inner,
      scaler,
      direction,
    );
    final numberHeight = text(
      ZyraSourceCopy(
        'Family place {0}',
        arguments: {'0': widget.draft.places.indexOf(place) + 1},
      ).display(context),
      _walletBodyStyle(11),
      inner,
    );
    var height = 38 + numberHeight + 12 + hero;
    if (place.state == ZyraWalletPlaceState.invitationPending) {
      height +=
          12 +
          text(
            zyraAppCopy(context, 'Not active · awaiting recipient agreement'),
            _walletBodyStyle(12),
          );
    }
    if (place.state == ZyraWalletPlaceState.fundedUntilRenewal) {
      height +=
          12 +
          text(
            zyraAppCopy(context, 'Not available to reassign'),
            _walletBodyStyle(12),
          );
    }
    if (place.state == ZyraWalletPlaceState.available) {
      height +=
          18 +
          _actionHeight(
            context,
            zyraAppCopy(context, 'Assign to someone'),
            inner,
            scaler,
            direction,
          );
      if (_canUsePlace(place)) {
        height +=
            8 +
            _actionHeight(
              context,
              zyraAppCopy(context, 'Use for me'),
              inner,
              scaler,
              direction,
            );
      }
    }
    return height;
  }

  Widget _roleCard(ZyraWalletRole role, bool Function() fresh) {
    final facts = widget.draft.forRole(role);
    final next = widget.draft.nextStep(role);
    final current = role == widget.currentRole;
    final readyCurrent = current && next == ZyraWalletNextStep.switchProfile;
    final label = _primaryLabel(role);
    return _card(
      id: 'wallet_role_${role.name}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                role == ZyraWalletRole.seeker
                    ? Icons.person_outline
                    : Icons.shield_outlined,
                color: ZyraColors.journeyGold,
                size: 27,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _walletProfileCopy(role).display(context),
                      style: zyraAppReadingStyle(
                        context,
                        ZyraText.heading(size: 20),
                        text: _walletProfileCopy(role).display(context),
                      ),
                    ),
                    const SizedBox(height: 7),
                    _body(_walletCoverageCopy(role, facts.coverage)),
                    const SizedBox(height: 6),
                    _body(_walletReadinessCopy(facts.readiness), size: 12),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _body(_roleDetail(role, next), size: 12),
          const SizedBox(height: 16),
          _action(
            id: 'wallet_primary_${role.name}',
            label: label,
            onPressed: readyCurrent || next == ZyraWalletNextStep.unavailable
                ? null
                : _guard(fresh, () => _handlePrimary(role, next)),
          ),
        ],
      ),
    );
  }

  ZyraSourceCopy _roleDetail(ZyraWalletRole role, ZyraWalletNextStep next) {
    final facts = widget.draft.forRole(role);
    return switch (next) {
      ZyraWalletNextStep.switchProfile =>
        facts.coverage == ZyraWalletCoverage.basic
            ? const ZyraSourceCopy(
                'Basic already covers this role. You do not need to buy it again to switch.',
              )
            : const ZyraSourceCopy(
                'This role is already covered. No additional membership purchase is needed to switch.',
              ),
      ZyraWalletNextStep.finishSetup => const ZyraSourceCopy(
        'Membership is already covered. Complete this profile’s setup without buying it again.',
      ),
      ZyraWalletNextStep.usePlace =>
        role == ZyraWalletRole.seeker
            ? const ZyraSourceCopy(
                'You have an available Seeker One place. Review using it for yourself before continuing.',
              )
            : const ZyraSourceCopy(
                'You have an available Guardian One place. Review using it for yourself before continuing.',
              ),
      ZyraWalletNextStep.chooseMembership => const ZyraSourceCopy(
        'This profile is ready, but it has no confirmed membership. Review a membership before continuing.',
      ),
      ZyraWalletNextStep.startSetup => const ZyraSourceCopy(
        'Set up this profile first. No membership is purchased automatically.',
      ),
      ZyraWalletNextStep.unavailable => const ZyraSourceCopy(
        'We cannot confirm this profile, coverage or available places. Nothing is treated as unpaid and no purchase is offered.',
      ),
    };
  }

  void _handlePrimary(ZyraWalletRole role, ZyraWalletNextStep expected) {
    if (widget.draft.nextStep(role) != expected) return;
    switch (expected) {
      case ZyraWalletNextStep.switchProfile:
        widget.onSwitch(role);
      case ZyraWalletNextStep.finishSetup:
      case ZyraWalletNextStep.startSetup:
        widget.onSetup(role);
      case ZyraWalletNextStep.chooseMembership:
        widget.onMembership(role);
      case ZyraWalletNextStep.usePlace:
        final available = widget.draft.availableFor(role);
        if (available.isEmpty) return;
        _confirmPlace(available.first, forSelf: true);
      case ZyraWalletNextStep.unavailable:
        return;
    }
  }

  Future<void> _confirmPlace(
    ZyraWalletPlace place, {
    required bool forSelf,
  }) async {
    if (_confirmationRoute != null ||
        ModalRoute.of(context)?.isCurrent != true ||
        !(widget.canAct?.call() ?? true)) {
      return;
    }
    final account = (ZyraAccountState.userId, ZyraAccountState.generation);
    final draft = widget.draft;
    final role = widget.currentRole;
    final switchOnly = widget.switchOnly;
    final page = (_family, _familyPage, _profilePage);
    final origin = ModalRoute.of(context);
    var stamp = ZyraPreviewRouteObserver.navigationRevision;
    late ModalRoute<bool> route;
    bool samePlace() =>
        mounted &&
        !ZyraAccountState.isSigningOut &&
        account == (ZyraAccountState.userId, ZyraAccountState.generation) &&
        identical(widget.draft, draft) &&
        role == widget.currentRole &&
        switchOnly == widget.switchOnly &&
        page == (_family, _familyPage, _profilePage) &&
        identical(_confirmationRoute, route) &&
        stamp == ZyraPreviewRouteObserver.navigationRevision;
    final recipient = place.role == ZyraWalletRole.seeker ? 'Amina' : 'Omar';
    try {
      final pending = showZyraConfirm(
        destructive: false,
        sourceCopy: true,
        context: context,
        title: forSelf ? 'Use this {0} place?' : 'Assign this {0} place?',
        titleArguments: {'0': _walletRoleCopy(place.role).display(context)},
        body: forSelf
            ? 'Profile setup stays separate. This preview makes no subscription changes.'
            : 'Preview an invitation for {0}. It stays pending until agreement and grants no access or Guardian link.',
        bodyArguments: forSelf
            ? const {}
            : {'0': zyraAppArgument(context, recipient)},
        primaryLabel: forSelf ? 'Use this place' : 'Preview invitation',
        secondaryLabel: 'Cancel',
        personName: forSelf ? null : recipient,
        icon: Icons.card_membership_outlined,
        sheetKey: const ValueKey('wallet_confirmation'),
        primaryKey: const ValueKey('wallet_confirm'),
        secondaryKey: const ValueKey('wallet_cancel'),
        onOpening: (opened) => _confirmationRoute = route = opened,
        canConfirm: samePlace,
        onConfirmedPop: () =>
            stamp = ZyraPreviewRouteObserver.navigationRevision,
      );
      stamp = ZyraPreviewRouteObserver.navigationRevision;
      if (await pending != true) return;
      await WidgetsBinding.instance.endOfFrame;
      if (!samePlace() ||
          origin?.isCurrent != true ||
          !(widget.canAct?.call() ?? true)) {
        return;
      }
      final next = forSelf
          ? draft.useAvailablePlace(place.role, placeId: place.id)
          : draft.assignFictionalRecipient(place.id);
      if (!identical(next, draft)) widget.onChanged(next);
    } finally {
      if (identical(_confirmationRoute, route)) _confirmationRoute = null;
    }
  }

  Widget _body(ZyraSourceCopy value, {double size = 13}) => Text(
    value.display(context),
    style: zyraAppReadingStyle(
      context,
      widget.switchOnly
          ? ZyraText.body(
              size: size,
              color: ZyraColors.foregroundBody,
            ).copyWith(height: 1.5)
          : _walletBodyStyle(size),
      text: value.display(context),
    ),
  );

  Widget _card({String? id, required Widget child}) => Container(
    key: id == null ? null : ValueKey(id),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: ZyraColors.cardSurface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: ZyraColors.surfaceBorder),
      boxShadow: ZyraColors.cardShadows,
    ),
    child: child,
  );

  Widget _action({
    required String id,
    required ZyraSourceCopy label,
    required VoidCallback? onPressed,
  }) => OutlinedButton(
    key: ValueKey(id),
    style: ZyraButtonStyle.inCard(
      OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: const StadiumBorder(),
      ),
    ),
    onPressed: ZyraTapFeedback.onTap(context, onPressed),
    child: Text(
      label.display(context),
      textAlign: TextAlign.center,
      style: zyraAppReadingStyle(
        context,
        ZyraText.button(size: 13),
        text: label.display(context),
      ),
    ),
  );
}
