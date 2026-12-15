import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../widgets/zyra_floating_surface.dart';
import '../theme/zyra_card_metrics.dart';
import '../theme/zyra_button_style.dart';
// Founder-selected Soft cards for caller-owned requests and Introductions.
// No member reads, preference writes, request decisions or acknowledgement.
import '../widgets/zyra_tap_feedback.dart';
import 'dart:async';

import 'package:flutter/material.dart';

import '../models/seeker_profile.dart';
import 'zyra_planned_connections_section_controller.dart';
import '../theme/zyra_motion.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_preview_spacing.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_profile_image.dart';
import '../widgets/zyra_request_tab_pill.dart';
import '../widgets/zyra_segmented_toggle.dart';
import '../widgets/zyra_state_widgets.dart';
import '../widgets/zyra_tab_title.dart';
import '../widgets/floating_nav_bar.dart';
import 'zyra_one_journey_discovery_presentation.dart'
    show ZyraOneJourneyConnectionsAction;

Color get _helperInk => Color.alphaBlend(
  ZyraColors.ink(.80),
  ZyraColors.isLightPalette ? Colors.white : ZyraColors.luxuryDarkPurple,
);

// LOCK 2 V4 uses the app's existing gold ink for every shared request-card
// status and chevron. Past outcomes keep their independent muted ink.
Color get _accentInk => ZyraColors.goldText;

bool _quietMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) ||
    MediaQuery.accessibleNavigationOf(context);

Icon _requestActivityChevron(bool open) => Icon(
  open ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
  color: _accentInk,
  size: 23,
);

Widget _requestActivityPortrait(SeekerProfile profile) {
  final photo = profile.photoUrl;
  // A retained URL cannot become a member/network lookup in this renderer.
  final image = photo.startsWith('data:image/')
      ? ZyraProfileImage(photo, width: 64, height: 64)
      : ColoredBox(
          color: ZyraColors.accentOnCanvas.withValues(alpha: .10),
          child: Center(
            child: Text(
              profile.firstName.isEmpty
                  ? '?'
                  : profile.firstName.characters.first,
              style: ZyraText.heading(
                size: 28,
                color: _accentInk,
                exempt: true,
              ),
            ),
          ),
        );
  return ClipOval(
    child: SizedBox(
      width: 64,
      height: 64,
      child: ExcludeSemantics(child: image),
    ),
  );
}

/// Owns only presentation/paging. A single-page leaf has no tab selector.
/// The shell owns the selection, current route and every member action.
class ZyraRequestActivityPresentation extends StatefulWidget {
  const ZyraRequestActivityPresentation({
    super.key,
    required this.labels,
    required this.pages,
    required this.selectedIndex,
    required this.onChanged,
    this.canInteract,
    this.segmentKeys = const [],
    this.title = 'Journey requests',
    this.tabClearance = false,
    this.wrapTitle,
    this.selectedTabFill,
  }) : assert(labels.length == pages.length),
       assert(labels.length > 0),
       assert(selectedIndex >= 0 && selectedIndex < labels.length);

  final List<String> labels;
  final List<List<Widget>> pages;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final bool Function()? canInteract;
  final List<Key> segmentKeys;
  final String title;
  final bool tabClearance;
  final Widget Function(Widget)? wrapTitle;
  final Color? selectedTabFill;

  @override
  State<ZyraRequestActivityPresentation> createState() =>
      _ZyraRequestActivityPresentationState();
}

class _ZyraRequestActivityPresentationState
    extends State<ZyraRequestActivityPresentation> {
  late final PageController _pager;
  int _selectionRevision = 0;
  int _renderRevision = 0;

  @override
  void initState() {
    super.initState();
    _pager = PageController(initialPage: widget.selectedIndex, keepPage: false);
  }

  void _select(int index, {bool synchronize = false}) {
    if (!mounted ||
        !_pager.hasClients ||
        (!synchronize && !(widget.canInteract?.call() ?? true)) ||
        index < 0 ||
        index >= widget.pages.length) {
      return;
    }
    ++_selectionRevision;
    if (_quietMotion(context)) {
      _pager.jumpToPage(index);
    } else {
      unawaited(ZyraSegmentedMotion.animateToPage(context, _pager, index));
    }
  }

  @override
  void didUpdateWidget(covariant ZyraRequestActivityPresentation oldWidget) {
    super.didUpdateWidget(oldWidget);
    final selection = ++_selectionRevision;
    final target = widget.selectedIndex;
    if (oldWidget.selectedIndex != target &&
        (!_pager.hasClients || _pager.page?.round() != target)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            selection == _selectionRevision &&
            target == widget.selectedIndex) {
          // Current caller selection may change while controls cover a page.
          // Synchronise it without treating restoration as a member action.
          _select(target, synchronize: true);
        }
      });
    }
  }

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  Widget _list(int index) {
    final content = widget.pages[index];
    final bottom = widget.tabClearance
        ? ZyraNavBarMetrics.contentBottomClearance(context)
        : 110.0;
    if (content.length == 1 && content.single is ZyraRequestActivityEmpty) {
      // Like the Journey empty page: centre in the available body, with
      // natural scrolling only when enlarged text needs more reading space.
      return Padding(
        // The locked normal frame reserves the lower quiet area. Enlarged
        // text reclaims it and keeps the existing natural reading scroll.
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          widget.tabClearance
              ? bottom
              : MediaQuery.textScalerOf(context).scale(12.5) <= 12.5
              ? 250
              : 110,
        ),
        child: LayoutBuilder(
          key: ValueKey('request_activity_empty_viewport_$index'),
          builder: (context, constraints) => ZyraShadowScrollView(
            key: PageStorageKey('concept_connections_page_$index'),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: content.single,
            ),
          ),
        ),
      );
    }
    return ListView.separated(
      physics: const ScrollPhysics(),
      key: PageStorageKey('concept_connections_page_$index'),
      padding: EdgeInsets.fromLTRB(
        ZyraPreviewSpacing.pageMargin,
        0,
        ZyraPreviewSpacing.pageMargin,
        bottom,
      ),
      itemCount: content.length,
      itemBuilder: (context, i) => content[i],
      separatorBuilder: (context, i) =>
          const SizedBox(height: ZyraPreviewSpacing.cardToCard),
    );
  }

  @override
  Widget build(BuildContext context) {
    final revision = ++_renderRevision;
    final multiplePages = widget.pages.length > 1;
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final style = ZyraText.pageTitle();
                final title = ZyraAppText(
                  widget.title,
                  key: const ValueKey('concept_connections_title'),
                  style: style,
                );
                return widget.wrapTitle?.call(title) ?? title;
              },
            ),
          ),
          if (multiplePages) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ZyraRequestTabRow(
                sourceCopy: true,
                labels: widget.labels,
                selectedIndex: widget.selectedIndex,
                segmentKeys: widget.segmentKeys,
                onChanged: (index) {
                  if (mounted && revision == _renderRevision) _select(index);
                },
              ),
            ),
            const SizedBox(height: 18),
          ],
          Expanded(
            child: !multiplePages
                ? _list(0)
                : PageView(
                    key: const ValueKey('request_activity_pager'),
                    controller: _pager,
                    physics: ZyraSegmentedMotion.pagePhysics,
                    onPageChanged: (index) {
                      if (mounted &&
                          revision == _renderRevision &&
                          (widget.canInteract?.call() ?? true)) {
                        widget.onChanged(index);
                      }
                    },
                    children: [
                      for (var index = 0; index < widget.pages.length; index++)
                        _list(index),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// One canonical Soft card. The caller owns and guards its expansion/actions.
class ZyraRequestActivityCard extends StatelessWidget {
  const ZyraRequestActivityCard({
    super.key,
    required this.profile,
    required this.subtitle,
    this.subtitleCopy,
    this.detailCopy,
    required this.cardId,
    required this.controller,
    required this.primary,
    required this.onToggle,
    this.headerKey,
    this.onReport,
    this.canInteract,
    this.actions = const [],
    this.pairedActions,
    this.quietAction,
    this.familyIntroduction = false,
    this.showPrimary = true,
    this.detail,
  });

  final SeekerProfile profile;
  final String subtitle;
  final ZyraSourceCopy? subtitleCopy, detailCopy;
  final String? detail;
  final String cardId;
  final ZyraConnectionsExpansionController controller;
  final ZyraOneJourneyConnectionsAction primary;
  final VoidCallback? onToggle;
  final VoidCallback? onReport;
  final bool Function()? canInteract;
  final Key? headerKey;
  final List<ZyraOneJourneyConnectionsAction> actions;
  final ZyraOneJourneyConnectionsAction? quietAction;
  final (ZyraOneJourneyConnectionsAction, ZyraOneJourneyConnectionsAction)?
  pairedActions;
  final bool familyIntroduction, showPrimary;

  Widget _portrait() => _requestActivityPortrait(profile);

  Widget _identity(BuildContext context) => _requestIdentity(
    context,
    profile,
    subtitle,
    subtitleCopy: subtitleCopy,
    nameKey: ValueKey('request_activity_name_$cardId'),
  );

  Widget _header(BuildContext context, bool open) => Semantics(
    button: true,
    expanded: open,
    enabled: onToggle != null,
    child: InkWell(
      key: headerKey,
      onTap: ZyraTapFeedback.onTap(
        context,
        onToggle == null
            ? null
            : () {
                if (canInteract?.call() == false) return;
                onToggle!();
                if (controller.value != cardId) return;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!context.mounted ||
                      controller.value != cardId ||
                      canInteract?.call() == false) {
                    return;
                  }
                  unawaited(
                    Scrollable.ensureVisible(
                      context,
                      alignment: 0,
                      duration: _quietMotion(context)
                          ? Duration.zero
                          : ZyraMotion.duration,
                      curve: ZyraMotion.curve,
                    ),
                  );
                });
              },
      ),
      borderRadius: BorderRadius.circular(ZyraCardMetrics.requestRadius),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final chevron = _requestActivityChevron(open);
            final stackIdentity =
                MediaQuery.textScalerOf(context).scale(1) > 1.3;
            if (stackIdentity) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [_portrait(), chevron],
                  ),
                  const SizedBox(height: 16),
                  _identity(context),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _portrait(),
                const SizedBox(width: 16),
                Expanded(child: _identity(context)),
                const SizedBox(width: 5),
                chevron,
              ],
            );
          },
        ),
      ),
    ),
  );

  Widget _button(
    ZyraOneJourneyConnectionsAction action, {
    bool quiet = false,
    bool affirmative = false,
  }) {
    final enabled = action.onTap != null;
    final ink = enabled && affirmative
        ? ZyraColors.goldText
        : enabled && action.dangerLabel
        ? ZyraColors.dangerText
        : enabled
        ? ZyraColors.foreground
        : ZyraColors.foreground;
    final radius = BorderRadius.circular(999);
    void invoke() {
      if (controller.value != cardId || canInteract?.call() == false) return;
      action.onTap?.call();
    }

    final onTap = enabled ? invoke : null;
    return Builder(
      builder: (context) => Semantics(
        button: true,
        enabled: enabled,
        label: action.labelCopy?.display(context) ?? action.label,
        onTap: ZyraTapFeedback.onTap(context, onTap),
        excludeSemantics: true,
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            key: action.key,
            onTap: ZyraTapFeedback.onTap(context, onTap),
            borderRadius: radius,
            child: Container(
              constraints: const BoxConstraints(minHeight: 46),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: quiet
                  ? BoxDecoration(borderRadius: radius)
                  : ZyraButtonStyle.decoration(disabled: !enabled),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (action.icon != null) ...[
                    Icon(action.icon, size: 18, color: ink),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      action.labelCopy?.display(context) ?? action.label,
                      textAlign: TextAlign.center,
                      style: zyraAppReadingStyle(
                        context,
                        ZyraText.button(size: 13, color: ink),
                        text:
                            action.labelCopy?.display(context) ?? action.label,
                      ),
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

  Widget _pairedRow(
    ZyraOneJourneyConnectionsAction decline,
    ZyraOneJourneyConnectionsAction accept,
  ) => LayoutBuilder(
    builder: (context, constraints) {
      final style = ZyraText.button(size: 13, color: ZyraColors.foreground);
      final scaler = MediaQuery.textScalerOf(context);
      final direction = Directionality.of(context);
      bool fits(String label) {
        final painter = TextPainter(
          text: TextSpan(
            text: label,
            style: zyraAppReadingStyle(
              context,
              MediaQuery.boldTextOf(context)
                  ? style.copyWith(fontWeight: FontWeight.bold)
                  : style,
              text: label,
            ),
          ),
          textScaler: scaler,
          textDirection: direction,
          maxLines: 1,
        )..layout();
        final fits = painter.width + 28 <= (constraints.maxWidth - 8) / 2;
        painter.dispose();
        return fits;
      }

      final first = _button(decline);
      final second = _button(accept, affirmative: true);
      if (!fits(decline.labelCopy?.display(context) ?? decline.label) ||
          !fits(accept.labelCopy?.display(context) ?? accept.label)) {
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

  Widget _expandedActions() => Builder(
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          if (showPrimary) _button(primary),
          if (detail != null) ...[
            const SizedBox(height: 10),
            Text(
              detailCopy?.display(context) ?? detail!,
              style: zyraAppReadingStyle(
                context,
                ZyraText.detail(color: _helperInk),
                text: detailCopy?.display(context) ?? detail!,
              ),
            ),
          ],
          if (quietAction case final action?) ...[
            const SizedBox(height: 10),
            _button(action, quiet: true, affirmative: true),
          ],
          for (final action in actions) ...[
            const SizedBox(height: 10),
            _button(action),
          ],
          if (pairedActions case (final decline, final accept)) ...[
            const SizedBox(height: 10),
            _pairedRow(decline, accept),
          ],
          if (onReport != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: zyraAppCopy(
                  context,
                  "Report {0}",
                  arguments: {"0": zyraAppArgument(context, profile.firstName)},
                ),
                onPressed: ZyraTapFeedback.onTap(context, () {
                  if (controller.value == cardId &&
                      canInteract?.call() != false) {
                    onReport!();
                  }
                }),
                icon: Icon(Icons.flag_outlined, size: 20, color: _helperInk),
                constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              ),
            ),
          ],
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String?>(
    valueListenable: controller,
    builder: (context, selected, _) {
      final open = selected == cardId;
      final actions = open
          ? _expandedActions()
          : const SizedBox(width: double.infinity);
      return ZyraFloatingSurface(
        radius: 26,
        circle: false,
        gold: false,
        child: Container(
          key: ValueKey('request_activity_card_$cardId'),
          decoration: BoxDecoration(
            color: open
                ? ZyraColors.surfaceEmphasisFill
                : ZyraColors.surfaceFill,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: familyIntroduction
                  ? ZyraColors.journeyGold
                  : open
                  ? ZyraColors.surfaceEmphasisBorder
                  : ZyraColors.surfaceBorder,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(context, open),
                // No RenderAnimatedSize exists on reduced-motion/accessibility
                // paths: zero-duration animation still had layout state/tickers.
                if (_quietMotion(context))
                  actions
                else
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: actions,
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Single outcomes keep their display-only card. A group can reveal history.
class ZyraPastRequestActivityCard extends StatelessWidget {
  const ZyraPastRequestActivityCard({
    super.key,
    required this.profile,
    required this.subtitle,
    this.subtitleCopy,
    this.statusCopy,
    this.askAgainCopy,
    this.historyCopies,
    required this.status,
    required this.cardId,
    this.controller,
    this.canInteract,
    this.history = const [],
    this.askAgain,
  });

  final SeekerProfile profile;
  final String subtitle;
  final ZyraSourceCopy? subtitleCopy, statusCopy, askAgainCopy;
  final List<({ZyraSourceCopy date, ZyraSourceCopy status})>? historyCopies;
  final String status;
  final String cardId;
  final ZyraConnectionsExpansionController? controller;
  final bool Function()? canInteract;
  final List<({String date, String status})> history;
  final String? askAgain;

  String get _name =>
      '${profile.firstName} ${profile.surnameLine ?? ''}'.trim();

  Widget _identity(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        _name,
        key: ValueKey('past_request_activity_name_$cardId'),
        style: zyraAppReadingStyle(context, ZyraText.smallTitle(), text: _name),
        semanticsLabel: _name,
      ),
      const SizedBox(height: 5),
      Text(
        subtitleCopy?.display(context) ?? subtitle,
        style: zyraAppReadingStyle(
          context,
          ZyraText.helper(color: _helperInk),
          text: subtitleCopy?.display(context) ?? subtitle,
        ),
      ),
      const SizedBox(height: 10),
      Text(
        statusCopy?.display(context) ?? status,
        key: ValueKey('past_request_activity_status_$cardId'),
        style: zyraAppReadingStyle(
          context,
          ZyraText.helper(color: _helperInk),
          text: statusCopy?.display(context) ?? status,
        ),
      ),
    ],
  );

  Widget _header({bool? open}) => LayoutBuilder(
    builder: (context, constraints) {
      final chevron = open == null ? null : _requestActivityChevron(open);
      final stackIdentity = MediaQuery.textScalerOf(context).scale(1) > 1.3;
      final portrait = _requestActivityPortrait(profile);
      if (stackIdentity) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (chevron == null)
              portrait
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [portrait, chevron],
              ),
            const SizedBox(height: 16),
            _identity(context),
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          portrait,
          const SizedBox(width: 16),
          Expanded(child: _identity(context)),
          if (chevron != null) ...[const SizedBox(width: 5), chevron],
        ],
      );
    },
  );

  Widget _surface({required Widget child, bool open = false}) =>
      ZyraFloatingSurface(
        radius: 26,
        circle: false,
        gold: false,
        child: Container(
          key: ValueKey('past_request_activity_card_$cardId'),
          decoration: BoxDecoration(
            color: open
                ? ZyraColors.surfaceEmphasisFill
                : ZyraColors.surfaceFill,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: open
                  ? ZyraColors.surfaceEmphasisBorder
                  : ZyraColors.surfaceBorder,
            ),
          ),
          child: child,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final expansion = controller;
    if (expansion == null) {
      return _surface(
        child: Padding(padding: const EdgeInsets.all(18), child: _header()),
      );
    }
    return ValueListenableBuilder<String?>(
      valueListenable: expansion,
      builder: (context, selected, _) {
        final open = selected == cardId;
        bool isCurrent() => canInteract?.call() != false;
        return _surface(
          open: open,
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  button: true,
                  expanded: open,
                  child: InkWell(
                    key: ValueKey('past_request_activity_header_$cardId'),
                    borderRadius: BorderRadius.circular(
                      ZyraCardMetrics.requestRadius,
                    ),
                    onTap: ZyraTapFeedback.onTap(context, () {
                      if (!isCurrent()) return;
                      if (expansion.value == cardId) {
                        expansion.close(cardId);
                        return;
                      }
                      expansion.open(cardId);
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (!context.mounted ||
                            expansion.value != cardId ||
                            !isCurrent()) {
                          return;
                        }
                        unawaited(
                          Scrollable.ensureVisible(
                            context,
                            alignment: 0,
                            duration: _quietMotion(context)
                                ? Duration.zero
                                : ZyraMotion.duration,
                            curve: ZyraMotion.curve,
                          ),
                        );
                      });
                    }),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: _header(open: open),
                    ),
                  ),
                ),
                if (open)
                  _PastRequestHistory(
                    entries: historyCopies == null
                        ? history
                        : [
                            for (final row in historyCopies!)
                              (
                                date: row.date.display(context),
                                status: row.status.display(context),
                              ),
                          ],
                    askAgain: askAgainCopy?.display(context) ?? askAgain,
                    canInteract: () => expansion.value == cardId && isCurrent(),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PastRequestHistory extends StatefulWidget {
  const _PastRequestHistory({
    required this.entries,
    required this.askAgain,
    required this.canInteract,
  });

  final List<({String date, String status})> entries;
  final String? askAgain;
  final bool Function() canInteract;

  @override
  State<_PastRequestHistory> createState() => _PastRequestHistoryState();
}

class _PastRequestHistoryState extends State<_PastRequestHistory> {
  static const _initialRowCount = 5;
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final entries = _showAll
        ? widget.entries
        : widget.entries.take(_initialRowCount);
    final muted = ZyraText.detail(color: _helperInk);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(height: 1, thickness: 1, color: ZyraColors.surfaceBorder),
          const SizedBox(height: 6),
          for (final entry in entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      entry.date,
                      style: zyraAppReadingStyle(
                        context,
                        muted,
                        text: entry.date,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      entry.status,
                      style: zyraAppReadingStyle(
                        context,
                        muted,
                        text: entry.status,
                      ),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ),
          if (!_showAll && widget.entries.length > _initialRowCount)
            InkWell(
              onTap: ZyraTapFeedback.onTap(context, () {
                if (widget.canInteract()) setState(() => _showAll = true);
              }),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: ZyraAppText(
                    "Show all {0}",
                    arguments: {
                      "0": zyraAppArgument(context, widget.entries.length),
                    },
                    style: ZyraText.helper(color: ZyraColors.goldText),
                  ),
                ),
              ),
            ),
          if (widget.askAgain case final line?)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                line,
                style: zyraAppReadingStyle(context, muted, text: line),
              ),
            ),
        ],
      ),
    );
  }
}

/// An empty collection uses the same quiet, unboxed state as Journey.
class ZyraRequestActivityEmpty extends StatelessWidget {
  const ZyraRequestActivityEmpty({
    super.key,
    required this.title,
    required this.message,
    required this.icon,
  });
  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => ZyraEmptyState(
    sourceCopy: true,
    key: const ValueKey('request_activity_empty'),
    icon: icon,
    title: title,
    message: message,
  );
}

Widget _requestIdentity(
  BuildContext context,
  SeekerProfile profile,
  String subtitle, {
  Key? nameKey,
  ZyraSourceCopy? subtitleCopy,
  bool mutedSubtitle = false,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(
      '${profile.firstName} ${profile.surnameLine ?? ''}'.trim(),
      key: nameKey,
      style: ZyraText.smallTitle(),
      semanticsLabel: '${profile.firstName} ${profile.surnameLine ?? ''}'
          .trim(),
    ),
    if (profile.age > 0 || profile.city.isNotEmpty) ...[
      const SizedBox(height: 5),
      Text(
        [
          if (profile.age > 0) zyraAppArgument(context, profile.age),
          if (profile.city.isNotEmpty) profile.city,
        ].join(' · '),
        style: ZyraText.helper(color: _helperInk),
      ),
    ],
    const SizedBox(height: 10),
    Text(
      subtitleCopy?.display(context) ?? subtitle,
      style: zyraAppReadingStyle(
        context,
        ZyraText.helper(color: mutedSubtitle ? _helperInk : _accentInk),
        text: subtitleCopy?.display(context) ?? subtitle,
      ),
    ),
  ],
);

/// The same request-card identity, displayed without an expansion action.
class ZyraRequestActivityIdentity extends StatelessWidget {
  const ZyraRequestActivityIdentity({
    super.key,
    required this.profile,
    required this.subtitle,
    this.subtitleCopy,
    this.mutedSubtitle = false,
  });
  final SeekerProfile profile;
  final String subtitle;
  final ZyraSourceCopy? subtitleCopy;
  final bool mutedSubtitle;

  @override
  Widget build(BuildContext context) => ZyraFloatingSurface(
    radius: 26,
    circle: false,
    gold: false,
    child: Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ZyraColors.surfaceFill,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: ZyraColors.surfaceBorder),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;
          final portrait = _requestActivityPortrait(profile);
          final identity = _requestIdentity(
            context,
            profile,
            subtitle,
            subtitleCopy: subtitleCopy,
            mutedSubtitle: mutedSubtitle,
          );
          return stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [portrait, const SizedBox(height: 16), identity],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    portrait,
                    const SizedBox(width: 16),
                    Expanded(child: identity),
                  ],
                );
        },
      ),
    ),
  );
}

/// LOCK 2 V4: caller-owned read-only archive doors. No disclosure is granted here.
class ZyraEndedJourneyArchivePresentation extends StatelessWidget {
  const ZyraEndedJourneyArchivePresentation({
    super.key,
    required this.profile,
    required this.onTimeline,
    required this.onBio,
    required this.onGuardians,
    this.canInteract,
    this.wrapTitle,
    this.keyPrefix = 'ended_archive',
    this.tabClearance = false,
  });
  final SeekerProfile profile;
  final VoidCallback onTimeline, onBio, onGuardians;
  final bool Function()? canInteract;
  final Widget Function(Widget)? wrapTitle;
  final String keyPrefix;
  final bool tabClearance;

  @override
  Widget build(BuildContext context) {
    final title = ZyraTabTitle(
      zyraAppCopy(
        context,
        'Journey with {0}',
        arguments: {'0': zyraAppArgument(context, profile.firstName)},
      ),
    );
    Widget row(String id, String label, IconData icon, VoidCallback action) =>
        ListTile(
          key: ValueKey('${keyPrefix}_${id}_${profile.id}'),
          minVerticalPadding: 20,
          leading: Icon(icon, color: _accentInk),
          title: ZyraAppText(label, style: ZyraText.mainText()),
          trailing: Icon(Icons.chevron_right, color: _helperInk),
          onTap: ZyraTapFeedback.onTap(context, () {
            if (canInteract?.call() != false) action();
          }),
        );
    Widget panel() => ZyraFloatingSurface(
      radius: 26,
      circle: false,
      gold: false,
      child: Container(
        decoration: BoxDecoration(
          color: ZyraColors.surfaceFill,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: ZyraColors.surfaceBorder),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: row(
                    'timeline',
                    'Timeline',
                    Icons.timeline,
                    onTimeline,
                  ),
                ),
              ),
              Divider(
                height: 1,
                indent: 54,
                endIndent: 18,
                color: ZyraColors.surfaceBorder,
              ),
              Expanded(
                child: Center(
                  child: row('bio', 'Journey Bio', Icons.subject, onBio),
                ),
              ),
              Divider(
                height: 1,
                indent: 54,
                endIndent: 18,
                color: ZyraColors.surfaceBorder,
              ),
              Expanded(
                child: Center(
                  child: row(
                    'guardians',
                    'Guardians',
                    Icons.people,
                    onGuardians,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    List<Widget> content(Widget doors) => [
      wrapTitle?.call(title) ?? title,
      const SizedBox(height: 24),
      ZyraRequestActivityIdentity(
        profile: profile,
        subtitle: 'Journey ended · Timeline kept',
        subtitleCopy: const ZyraSourceCopy('Journey ended · Timeline kept'),
      ),
      const SizedBox(height: 14),
      doors,
      const SizedBox(height: 16),
      ZyraAppText(
        ZyraPlannedCopy.k8b2939060901,
        textAlign: TextAlign.center,
        style: ZyraText.detail(color: _helperInk),
      ),
    ];
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final padding = EdgeInsets.fromLTRB(
            20,
            16,
            20,
            tabClearance ? 112 : 24,
          );
          final scale = MediaQuery.textScalerOf(context).scale(1);
          // A tall phone fills the locked panel. Compact/enlarged text scrolls
          // instead of compressing the shared identity or clipping an archive door.
          if (constraints.maxHeight >= 700 && scale <= 1.3) {
            return Padding(
              padding: padding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: content(Expanded(child: panel())),
              ),
            );
          }
          return ZyraShadowScrollView(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: content(SizedBox(height: 216 * scale, child: panel())),
            ),
          );
        },
      ),
    );
  }
}
