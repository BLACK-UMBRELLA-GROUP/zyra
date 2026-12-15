import 'zyra_app_copy.dart';
import 'zyra_reference_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../theme/zyra_button_style.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/zyra_compatibility_area.dart';
import '../theme/zyra_motion.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_compatibility_area_row.dart';
import '../widgets/zyra_floating_surface.dart';
import '../widgets/zyra_profiles_components.dart';
import '../theme/zyra_card_metrics.dart';
import '../widgets/zyra_tap_feedback.dart';
import 'zyra_compatibility_artwork.dart';

/// The admitted owner supplies only the actions available for a locked area.
class ZyraCompatibilityAreaGate {
  const ZyraCompatibilityAreaGate({
    required this.guardian,
    this.canAct,
    this.onUpgrade,
    this.balance = 0,
    this.onUnlock,
    this.onBuyMore,
  }) : assert(
         canAct != null ||
             (onUpgrade == null && onUnlock == null && onBuyMore == null),
       );

  final bool guardian;
  final int balance;
  final bool Function()? canAct;
  final VoidCallback? onUpgrade, onUnlock, onBuyMore;
}

/// Presentation only, mounted by the protected caller after its local reveal.
///
/// The caller supplies the Overall value and any admitted area bands.
/// This reader never scores answers, loads a person, spends an unlock, grants
/// access, persists data or owns route navigation. Its only state is pagination.
class ZyraCompatibilityScoreReader extends StatefulWidget {
  const ZyraCompatibilityScoreReader({
    super.key,
    required this.personName,
    required this.overallScore,
    this.areaGate,
    this.areaBands,
    this.showDemoGuardian = true,
    this.guardian,
    this.selfPhotoUrl,
    this.personPhotoUrl,
    this.guardians = const [],
    this.unverifiedViewer = false,
  }) : assert(overallScore >= 0 && overallScore <= 100),
       assert(areaGate == null || areaBands == null);

  final String personName;
  final int overallScore;
  final ZyraCompatibilityAreaGate? areaGate;
  final Map<ZyraCompatibilityArea, ZyraCompatibilityBand>? areaBands;

  /// Retained caller API; fictional identities require explicit admission.
  final bool showDemoGuardian;
  final Widget? guardian;
  final String? selfPhotoUrl, personPhotoUrl;
  final List<ZyraCompatibilityGuardian> guardians;
  final bool unverifiedViewer;

  @override
  State<ZyraCompatibilityScoreReader> createState() =>
      _ZyraCompatibilityScoreReaderState();
}

class _ZyraCompatibilityScoreReaderState
    extends State<ZyraCompatibilityScoreReader> {
  // A newly revealed reader always starts on Overall, never a PageStorage page
  // left behind by another reveal. Rebuilding the same reveal keeps its pager.
  // Duplicate only the two end pages. After settling on a duplicate, recenter
  // invisibly on its identical real page, so every wrap travels one page.
  final _pages = PageController(initialPage: 1, keepPage: false);
  int _page = 0;
  int _personRevision = 0;
  bool _recentering = false;

  static const _ink = ZyraColors.espresso;
  static const _muted = ZyraColors.secondaryText;
  static const _pageCount = 2;

  String _name(int index) => index == 0 ? 'Overall' : 'Every area';
  String get _personName => widget.unverifiedViewer
      ? widget.personName.trim().split(RegExp(r'\s+')).first
      : widget.personName;

  @override
  void didUpdateWidget(covariant ZyraCompatibilityScoreReader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.personName != widget.personName ||
        oldWidget.overallScore != widget.overallScore ||
        (oldWidget.areaGate == null) != (widget.areaGate == null)) {
      final revision = ++_personRevision;
      _page = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || revision != _personRevision || !_pages.hasClients) {
          return;
        }
        _pages.jumpToPage(1);
      });
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (!_pages.hasClients) {
      return;
    }
    _recenterLoop();
    final target = _pages.page!.round() + (index - _page);
    final media = MediaQuery.of(context);
    if (media.disableAnimations || media.accessibleNavigation) {
      _pages.jumpToPage(target);
    } else {
      _pages.animateToPage(
        target,
        duration: ZyraMotion.duration,
        curve: ZyraMotion.curve,
      );
    }
  }

  void _recenterLoop() {
    if (_recentering || !_pages.hasClients) return;
    final index = _pages.page!.round();
    final target = index == 0
        ? _pageCount
        : (index == _pageCount + 1 ? 1 : null);
    if (target == null) return;
    // jumpToPage can itself dispatch ScrollEnd before updating the pixels.
    _recentering = true;
    try {
      _pages.jumpToPage(target);
    } finally {
      _recentering = false;
    }
  }

  bool _settleLoop(ScrollEndNotification notification) {
    if (notification.depth == 0) _recenterLoop();
    return false;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final height = constraints.hasBoundedHeight
          ? constraints.maxHeight
          : (MediaQuery.sizeOf(context).height * .72)
                .clamp(300.0, 760.0)
                .toDouble();
      return SizedBox(
        key: const ValueKey('draft_compatibility_score_reader'),
        height: height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _navigation(),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: ZyraColors.cardSurface,
                  borderRadius: BorderRadius.circular(
                    ZyraCardMetrics.floatingRadius,
                  ),
                  border: Border.all(color: ZyraColors.surfaceBorder),
                  boxShadow: ZyraColors.cardShadows,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    ZyraCardMetrics.floatingRadius,
                  ),
                  child: NotificationListener<ScrollEndNotification>(
                    onNotification: _settleLoop,
                    child: PageView.builder(
                      key: const ValueKey('draft_compatibility_score_pages'),
                      controller: _pages,
                      itemCount: _pageCount + 2,
                      onPageChanged: (index) =>
                          setState(() => _page = (index - 1) % _pageCount),
                      itemBuilder: (context, index) =>
                          _scorePage((index - 1) % _pageCount),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _navigation() {
    final owner = widget;
    final revision = _personRevision;
    bool current() =>
        mounted && identical(widget, owner) && revision == _personRevision;
    return Semantics(
      container: true,
      label: zyraAppCopy(
        context,
        'Page {0} of {1}: {2}',
        arguments: {
          '0': zyraAppArgument(context, _page + 1),
          '1': zyraAppArgument(context, _pageCount),
          '2': zyraAppCopy(context, _name(_page)),
        },
      ),
      child: ZyraProfilesDots(
        count: _pageCount,
        index: _page,
        dotKey: (index) => ValueKey('draft_compatibility_score_dot_$index'),
        targetKey: (index) =>
            ValueKey('draft_compatibility_score_dot_target_$index'),
        itemLabel: (index) => zyraAppCopy(
          context,
          'Show {0}',
          arguments: {'0': zyraAppCopy(context, _name(index))},
        ),
        exposeSemanticAction: true,
        canAct: current,
        onSelected: (index) {
          if (current()) _goTo(index);
        },
      ),
    );
  }

  Widget _scorePage(int index) {
    if (index == 1) return _areasPage();
    return LayoutBuilder(
      builder: (context, constraints) => ZyraShadowScrollView(
        key: const ValueKey('draft_compatibility_score_page_0'),
        primary: false,
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(0, constraints.maxHeight - 20),
          ),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(flex: 3),
                const SizedBox(height: 4),
                KeyedSubtree(
                  key: const ValueKey(
                    'draft_compatibility_score_artwork_halo_0',
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ZyraCompatibilityPortrait(
                        size: math.min(
                          66.0,
                          math.max(0.0, (constraints.maxWidth - 40 - 116) / 2),
                        ),
                        photo: widget.selfPhotoUrl,
                      ),
                      SizedBox(
                        width: math.min(
                          44.0,
                          math.max(0.0, (constraints.maxWidth - 40 - 248) / 2),
                        ),
                        child: const ZyraCompatibilityDots(),
                      ),
                      _ring(widget.overallScore),
                      SizedBox(
                        width: math.min(
                          44.0,
                          math.max(0.0, (constraints.maxWidth - 40 - 248) / 2),
                        ),
                        child: const ZyraCompatibilityDots(),
                      ),
                      ZyraCompatibilityPortrait(
                        size: math.min(
                          66.0,
                          math.max(0.0, (constraints.maxWidth - 40 - 116) / 2),
                        ),
                        photo: widget.personPhotoUrl,
                        blurred: widget.unverifiedViewer,
                        initial: _personName.isEmpty ? '' : _personName[0],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ZyraAppText(
                  ZyraPlannedCopy.k347e12983789,
                  arguments: {"0": zyraAppArgument(context, _personName)},
                  textAlign: TextAlign.center,
                  style: ZyraText.bigLine(color: _ink),
                ),
                const SizedBox(height: 4),
                ZyraAppText(
                  ZyraPlannedCopy.k10a80d3e8695,
                  key: const ValueKey('draft_compatibility_score_title_0'),
                  textAlign: TextAlign.center,
                  style: ZyraText.label(),
                ),
                const Spacer(flex: 5),
                const SizedBox(height: 8),
                if (widget.guardian case final guardian?)
                  guardian
                else if (widget.guardians.isNotEmpty) ...[
                  _label(
                    ZyraSourceCopy.capture(
                      '{0}’S GUARDIANS',
                      arguments: {'0': _personName.toUpperCase()},
                    ),
                  ),
                  _guardians(),
                ],
                if (widget.areaGate == null) _strongest(),
                const Spacer(flex: 5),
                const SizedBox(height: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(ZyraSourceCopy title) => Builder(
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(2, 14, 2, 6),
      child: Text(
        title.display(context),
        style: zyraAppReadingStyle(
          context,
          ZyraText.label(),
          text: title.display(context),
        ),
      ),
    ),
  );

  BoxDecoration _ivoryCard() => BoxDecoration(
    color: ZyraColors.cardSurface,
    borderRadius: BorderRadius.circular(ZyraCardMetrics.floatingRadius),
    border: Border.all(color: ZyraColors.surfaceBorder),
  );

  Widget _guardians() => Container(
    key: const ValueKey('draft_compatibility_guardian'),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    decoration: _ivoryCard(),
    child: Column(
      key: const ValueKey('draft_compatibility_guardian_result'),
      children: [
        for (final (index, person) in widget.guardians.indexed) ...[
          if (index != 0) Divider(height: 1, color: ZyraColors.divider),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ZyraColors.ivoryTop,
                    border: Border.all(color: ZyraColors.edgeSoftGold),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    person.initial,
                    style: ZyraText.body(size: 14, color: ZyraColors.goldText),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.unverifiedViewer
                            ? '${person.initial}.'
                            : '${person.initial}. ${person.surname}',
                        style: ZyraText.mainText(color: _ink),
                      ),
                      Text(
                        '${zyraReferenceCopy(context, ZyraReferenceCopyKind.relationship, person.relation)}${person.main ? ' · ${zyraAppCopy(context, 'Main Guardian')}' : ''}',
                        style: ZyraText.helper(color: _muted),
                      ),
                    ],
                  ),
                ),
                if (person.main)
                  const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Icon(
                      Icons.security,
                      size: 18,
                      color: ZyraColors.journeyGold,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    ),
  );

  Widget _strongest() {
    final areas = ZyraCompatibilityArea.values
        .where(
          (area) => widget.areaBands?[area] == ZyraCompatibilityBand.strong,
        )
        .take(3)
        .toList();
    if (areas.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _label(const ZyraSourceCopy('STRONGEST AREAS')),
        Container(
          key: const ValueKey('draft_compatibility_strongest_areas'),
          decoration: _ivoryCard(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          child: Column(
            children: [
              for (final (index, area) in areas.indexed) ...[
                if (index != 0) Divider(height: 1, color: ZyraColors.divider),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      Expanded(
                        child: ZyraAppText(
                          area.label,
                          style: ZyraText.mainText(color: _ink),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: ZyraColors.goldTextFill,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: ZyraColors.goldTextFill),
                        ),
                        child: ZyraAppText(
                          ZyraCompatibilityBand.strong.label,
                          style: ZyraText.helper(
                            color: _ink,
                          ).copyWith(letterSpacing: 0),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _areasPage() => LayoutBuilder(
    builder: (context, constraints) {
      final gate = widget.areaGate;
      // At compact heights, one wrapping label should grow only its own row.
      final shareHeight = constraints.maxHeight >= 540;
      final width = math.max(0.0, constraints.maxWidth - 32);
      final rows = [
        for (final area in ZyraCompatibilityArea.values)
          ZyraCompatibilityAreaRow(
            key: ValueKey(area),
            area: area,
            availableWidth: width,
            band: gate == null
                ? (widget.areaBands?[area] ??
                      ZyraCompatibilityBand.notEnoughAnswers)
                : null,
          ),
      ];
      return SingleChildScrollView(
        key: const ValueKey('draft_compatibility_areas'),
        primary: false,
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(0, constraints.maxHeight - 20),
          ),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZyraAppText(
                  "Every area",
                  key: const ValueKey('draft_compatibility_score_title_1'),
                  style: ZyraText.smallTitle(color: _ink),
                ),
                const SizedBox(height: 4),
                ZyraAppText(
                  "How you and {0} line up, area by area.",
                  arguments: {"0": zyraAppArgument(context, _personName)},
                  style: ZyraText.helper(color: _muted),
                ),
                const SizedBox(height: 6),
                for (final row in rows)
                  if (shareHeight) Expanded(child: row) else row,
                if (gate != null) _lockedAreaActions(context, gate),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _lockedAreaActions(
    BuildContext context,
    ZyraCompatibilityAreaGate gate,
  ) {
    final hasUnlock = gate.balance > 0;
    final primary = gate.guardian
        ? gate.onUpgrade
        : hasUnlock
        ? gate.onUnlock
        : gate.onBuyMore;
    if (primary == null && gate.onUpgrade == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        ZyraFloatingSurface(
          radius: 999,
          gold: true,
          child: FilledButton(
            key: const ValueKey('draft_compatibility_area_action'),
            onPressed: ZyraTapFeedback.onTap(
              context,
              primary,
              canAct: gate.canAct,
            ),
            style: ZyraButtonStyle.inCard(
              FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(46),
                backgroundColor: ZyraColors.ivoryTop,
                foregroundColor: ZyraColors.onPrimaryAction,
                shape: const StadiumBorder(),
              ),
            ),
            child: Text(
              gate.guardian
                  ? zyraAppCopy(context, 'See Guardian One')
                  : hasUnlock
                  ? zyraAppCopy(
                      context,
                      "See every area for {0}",
                      arguments: {"0": zyraAppArgument(context, _personName)},
                    )
                  : zyraAppCopy(
                      context,
                      "Get an Unlock for {0}",
                      arguments: {"0": zyraAppArgument(context, _personName)},
                    ),
              textAlign: TextAlign.center,
              style: ZyraText.helper(color: ZyraColors.espresso),
            ),
          ),
        ),
        if (!gate.guardian) ...[
          const SizedBox(height: 7),
          Text(
            hasUnlock
                ? zyraAppCopy(
                    context,
                    "Uses {0} Unlock · {1} left",
                    arguments: {
                      "0": zyraAppArgument(context, 1),
                      "1": zyraAppArgument(context, gate.balance),
                    },
                  )
                : zyraAppCopy(
                    context,
                    "{0} Unlocks left",
                    arguments: {"0": zyraAppArgument(context, 0)},
                  ),
            textAlign: TextAlign.center,
            style: ZyraText.helper().copyWith(height: 1.2, letterSpacing: 0),
          ),
          TextButton(
            key: const ValueKey('draft_compatibility_area_upgrade'),
            onPressed: ZyraTapFeedback.onTap(
              context,
              gate.onUpgrade,
              canAct: gate.canAct,
            ),
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 44),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: ZyraAppText(
              "Seeker One shows every area in every Journey ›",
              textAlign: TextAlign.center,
              style: ZyraText.helper(
                color: ZyraColors.goldText,
              ).copyWith(height: 1.35, letterSpacing: 0),
            ),
          ),
        ],
      ],
    );
  }

  Widget _number(int score) => LayoutBuilder(
    builder: (context, constraints) {
      const size = 31.0;
      final scoreText = '${zyraAppArgument(context, score)}%';
      var style = DefaultTextStyle.of(context).style
          .merge(ZyraText.heading(size: size, color: _ink))
          .copyWith(height: 1.08, inherit: false);
      if (MediaQuery.boldTextOf(context)) {
        style = style.merge(const TextStyle(fontWeight: FontWeight.bold));
      }
      double widthAt(double fontSize) {
        final measured = TextPainter(
          text: TextSpan(
            text: scoreText,
            style: style.copyWith(fontSize: fontSize),
          ),
          textDirection: TextDirection.ltr,
          textScaler: MediaQuery.textScalerOf(context),
          locale: Localizations.maybeLocaleOf(context),
        )..layout();
        final width = measured.width;
        measured.dispose();
        return width;
      }

      // Numerical artwork adapts to its own frame, not a whole-page scale.
      // Keep the complete number and percent together, including 100% at 200%.
      var fitted = size;
      if (constraints.hasBoundedWidth && widthAt(size) > constraints.maxWidth) {
        var lower = 0.0;
        var upper = size;
        // Measure every candidate: bold glyphs and nonlinear accessibility
        // scaling must not be approximated by one linear-size ratio.
        for (var attempt = 0; attempt < 18; attempt++) {
          final candidate = (lower + upper) / 2;
          if (widthAt(candidate) <=
              (constraints.maxWidth - .25).clamp(0, double.infinity)) {
            lower = candidate;
          } else {
            upper = candidate;
          }
        }
        fitted = lower;
      }
      return Text(
        scoreText,
        textDirection: TextDirection.ltr,
        key: const ValueKey('draft_compatibility_overall_score'),
        semanticsLabel: zyraAppCopy(
          context,
          'Score preview: Overall with {0}, {1} percent aligned. Not a real profile result.',
          arguments: {'0': _personName, '1': zyraAppArgument(context, score)},
        ),
        softWrap: false,
        textAlign: TextAlign.center,
        style: style.copyWith(fontSize: fitted),
      );
    },
  );

  Widget _ring(int score) => SizedBox(
    width: 116,
    height: 116,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: ExcludeSemantics(
            child: CustomPaint(painter: _OverallRing(score)),
          ),
        ),
        SizedBox(width: 88, child: _number(score)),
      ],
    ),
  );
}

/// Paints only the supplied Overall result.
class _OverallRing extends CustomPainter {
  const _OverallRing(this.score);

  final int score;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.max(1.0, math.min(size.width, size.height) / 2 - 8);
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..color = ZyraColors.journeyGold.withValues(alpha: .18);
    canvas.drawCircle(center, radius, paint);
    paint.color = ZyraColors.goldTextFill;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * score / 100, false, paint);
  }

  @override
  bool shouldRepaint(covariant _OverallRing oldDelegate) =>
      oldDelegate.score != score;
}
