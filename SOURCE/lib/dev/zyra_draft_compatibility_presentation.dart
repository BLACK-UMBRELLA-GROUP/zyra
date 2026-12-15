import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../theme/zyra_button_style.dart';
import 'dart:ui' as ui;
import 'dart:math' as math;

import '../widgets/zyra_developer_title.dart';
import '../widgets/zyra_floating_surface.dart';
import '../widgets/zyra_tap_feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../models/zyra_compatibility_area.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import 'zyra_draft_compatibility_score_designs.dart';
import 'zyra_compatibility_artwork.dart';

/// Display-only Compatibility for the protected, fictional member preview.
///
/// The caller owns balances, reveal state, navigation and callback lifetime.
/// This widget cannot read answers, grant access, spend credits or load people.
/// The locked artwork is neutral, not a concealed or approximate score.
class ZyraDraftCompatibilityPresentation extends StatelessWidget {
  const ZyraDraftCompatibilityPresentation({
    super.key,
    required this.personName,
    required this.balance,
    required this.overallScore,
    required this.revealed,
    this.areaGate,
    this.areaBands,
    this.showDemoGuardian = true,
    this.guardian,
    this.selfPhotoUrl,
    this.personPhotoUrl,
    this.guardians = const [],
    this.unverifiedViewer = false,
    this.onUnlock,
    this.onBuyMore,
    this.canAct,
  }) : assert(balance >= 0),
       assert(overallScore >= 0 && overallScore <= 100),
       assert(areaGate == null || areaBands == null);

  final String personName;
  final int balance;
  final int overallScore;
  final bool revealed;
  final ZyraCompatibilityAreaGate? areaGate;
  final Map<ZyraCompatibilityArea, ZyraCompatibilityBand>? areaBands;

  /// Retained caller API; fictional identities require explicit admission.
  final bool showDemoGuardian;
  final Widget? guardian;
  final String? selfPhotoUrl, personPhotoUrl;
  final List<ZyraCompatibilityGuardian> guardians;
  final bool unverifiedViewer;
  final VoidCallback? onUnlock;
  final VoidCallback? onBuyMore;
  final bool Function()? canAct;

  String get _visibleName => unverifiedViewer
      ? personName.trim().split(RegExp(r'\s+')).first
      : personName;

  Widget _lockedActions() {
    final enabled = balance > 0 && onUnlock != null;
    return Builder(
      builder: (context) => Column(
        key: const ValueKey('draft_compatibility_actions'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            key: const ValueKey('draft_compatibility_split_pill'),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: const Color(0xFFA9792E).withValues(alpha: .5),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 11,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.lock_open_outlined,
                            size: 16,
                            color: ZyraColors.goldText,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              balance == 1
                                  ? ZyraSourceCopy.capture(
                                      "{0} Unlock",
                                      arguments: {"0": balance},
                                    ).display(context)
                                  : ZyraSourceCopy.capture(
                                      "{0} Unlocks",
                                      arguments: {"0": balance},
                                    ).display(context),
                              key: const ValueKey(
                                'draft_compatibility_balances',
                              ),
                              textAlign: TextAlign.center,
                              style: ZyraText.helper(
                                color: ZyraColors.espresso,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFA9792E).withValues(alpha: .08),
                        border: Border(
                          left: BorderSide(
                            color: const Color(
                              0xFFA9792E,
                            ).withValues(alpha: .5),
                          ),
                        ),
                      ),
                      child: TextButton(
                        key: const ValueKey('draft_compatibility_buy_more'),
                        onPressed: ZyraTapFeedback.onTap(
                          context,
                          onBuyMore,
                          canAct: canAct,
                        ),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(44, 44),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 10,
                          ),
                          foregroundColor: ZyraColors.goldText,
                          shape: const RoundedRectangleBorder(),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: ZyraAppText(
                          ZyraPlannedCopy.k3a51b41a2f80,
                          textAlign: TextAlign.center,
                          style: ZyraText.helper(
                            color: ZyraColors.goldTextStrong,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ZyraFloatingSurface(
            radius: 999,
            gold: true,
            child: FilledButton(
              key: const ValueKey('draft_compatibility_reveal'),
              onPressed: ZyraTapFeedback.onTap(
                context,
                enabled ? onUnlock : null,
                canAct: canAct,
              ),
              style: ZyraButtonStyle.main(
                FilledButton.styleFrom(
                  minimumSize: const Size(44, 50),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  foregroundColor: ZyraColors.onPrimaryAction,
                  backgroundColor: ZyraColors.ivoryTop,
                  side: BorderSide.none,
                  disabledBackgroundColor: ZyraColors.ivoryTop,
                  disabledForegroundColor: ZyraColors.onPrimaryAction,
                  shape: const StadiumBorder(),
                ),
              ),
              child: ZyraAppText(
                ZyraPlannedCopy.kdf2018f680ee,
                textAlign: TextAlign.center,
                style: ZyraText.button(size: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pair(double width) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      ZyraCompatibilityPortrait(size: 92, photo: selfPhotoUrl),
      SizedBox(
        width: math.min(110.0, math.max(34.0, width - 184)),
        child: SizedBox(
          height: 34,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Positioned(
                left: 0,
                right: 0,
                child: ZyraCompatibilityDots(),
              ),
              Container(
                key: const ValueKey('draft_compatibility_locked_halo'),
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ZyraColors.ivoryTop,
                  border: Border.all(
                    color: const Color(0xFFA9792E).withValues(alpha: .75),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: ZyraColors.espresso.withValues(alpha: .12),
                      offset: const Offset(0, 4),
                      blurRadius: 9.53,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  size: 17,
                  color: ZyraColors.goldText,
                ),
              ),
            ],
          ),
        ),
      ),
      ZyraCompatibilityPortrait(
        size: 92,
        photo: personPhotoUrl,
        initial: _visibleName.isEmpty ? '' : _visibleName[0],
        blurred: unverifiedViewer,
      ),
    ],
  );

  Widget _facts(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, fact) in [
          (
            Icons.insights,
            ZyraSourceCopy.capture("Overall + {0} areas", arguments: {"0": 12}),
          ),
          (
            Icons.lock_open_outlined,
            ZyraSourceCopy.capture("Uses {0} Unlock", arguments: {"0": 1}),
          ),
          (
            Icons.bookmark_border,
            ZyraSourceCopy.capture(
              "Stays open for {0}",
              arguments: {"0": _visibleName},
            ),
          ),
        ].indexed) ...[
          if (index != 0) const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
              decoration: BoxDecoration(
                color: ZyraColors.cardSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: ZyraColors.surfaceBorder),
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: 27,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Icon(
                        fact.$1,
                        size: 22,
                        color: ZyraColors.goldText,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    fact.$2.display(context),
                    textAlign: TextAlign.center,
                    style: ZyraText.helper(
                      color: ZyraColors.espresso,
                    ).copyWith(height: 1.35),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    ),
  );

  Widget _lockedAreas(BuildContext context) => Container(
    key: const ValueKey('draft_compatibility_card'),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    decoration: BoxDecoration(
      color: ZyraColors.cardSurface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: ZyraColors.surfaceBorder),
      boxShadow: ZyraColors.cardShadows,
    ),
    child: Column(
      children: [
        for (final (index, label) in [
          'Overall',
          ...ZyraCompatibilityArea.values.take(6).map((area) => area.label),
          '+ {0} more areas',
        ].indexed) ...[
          if (index != 0)
            Padding(
              padding: const EdgeInsets.only(left: 38),
              child: Divider(height: 1, color: ZyraColors.divider),
            ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: index == 7 ? 6 : 5),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    index == 7
                        ? zyraAppCopy(
                            context,
                            label,
                            arguments: {'0': zyraAppArgument(context, 6)},
                          )
                        : zyraAppCopy(context, label),
                    style: ZyraText.mainText(
                      color: index == 7
                          ? ZyraColors.secondaryText
                          : ZyraColors.espresso,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                if (index != 7) ...[
                  ExcludeSemantics(
                    child: Container(
                      width: 64,
                      height: 5,
                      decoration: BoxDecoration(
                        color: ZyraColors.espresso.withValues(alpha: .1),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      clipBehavior: Clip.antiAlias,
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: const [
                          .84,
                          .72,
                          .84,
                          .88,
                          .81,
                          .76,
                          .9,
                        ][index],
                        child: ImageFiltered(
                          imageFilter: ui.ImageFilter.blur(
                            sigmaX: 2,
                            sigmaY: 2,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFFA9792E,
                              ).withValues(alpha: .5),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                const Icon(
                  Icons.lock_outline,
                  size: 14,
                  color: ZyraColors.goldText,
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );

  Widget _locked(BuildContext context, BoxConstraints constraints) =>
      ZyraShadowScrollView(
        key: const ValueKey('draft_compatibility_viewport'),
        child: _CompatibilityLockedColumn(
          key: const ValueKey('draft_compatibility_presentation'),
          viewportHeight: constraints.hasBoundedHeight
              ? constraints.maxHeight
              : 0,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: ZyraDeveloperTitle(
                    child: ZyraAppText(
                      ZyraPlannedCopy.k501f6ef42d73,
                      style: ZyraText.pageTitle(),
                    ),
                  ),
                ),
              ),
            ),
            _pair(constraints.maxWidth),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Column(
                children: [
                  ZyraAppText(
                    ZyraPlannedCopy.k347e12983789,
                    arguments: {"0": zyraAppArgument(context, _visibleName)},
                    textAlign: TextAlign.center,
                    style: ZyraText.bigLine().copyWith(height: 1.2),
                  ),
                  const SizedBox(height: 5),
                  ZyraAppText(
                    ZyraPlannedCopy.k8b99e8a44282,
                    textAlign: TextAlign.center,
                    style: ZyraText.label(color: ZyraColors.goldText),
                  ),
                ],
              ),
            ),
            _facts(context),
            const SizedBox(height: 12),
            _lockedAreas(context),
            _lockedActions(),
            const SizedBox(height: 16),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // Disclosure remains caller-owned. The locked-in score reader is
      // never mounted, even offstage, until the caller grants result access.
      if (revealed) {
        final titleStyle = ZyraText.pageTitle();
        final heading = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ZyraDeveloperTitle(
              child: ZyraAppText(
                ZyraPlannedCopy.k501f6ef42d73,
                style: titleStyle,
              ),
            ),
            const SizedBox(height: 16),
          ],
        );
        final reader = ZyraCompatibilityScoreReader(
          key: ValueKey(areaGate != null),
          personName: _visibleName,
          overallScore: overallScore,
          areaGate: areaGate,
          areaBands: areaBands,
          showDemoGuardian: showDemoGuardian,
          guardian: guardian,
          selfPhotoUrl: selfPhotoUrl,
          personPhotoUrl: personPhotoUrl,
          guardians: guardians,
          unverifiedViewer: unverifiedViewer,
        );
        final headingHeight =
            16 +
            _textSize(
              context,
              'Compatibility score',
              titleStyle,
              constraints.maxWidth,
            ).height;
        final minimumReaderHeight =
            MediaQuery.textScalerOf(context).scale(14) > 20 ? 400.0 : 220.0;
        if (constraints.hasBoundedHeight &&
            constraints.maxHeight < headingHeight + minimumReaderHeight) {
          // Short landscape/very large text must scroll the composition, not
          // squeeze the pager or scale down its text and touch targets.
          return ZyraShadowScrollView(
            key: const ValueKey('draft_compatibility_reader_scroll_fallback'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heading,
                SizedBox(height: 400, child: reader),
              ],
            ),
          );
        }
        return Column(
          key: const ValueKey('draft_compatibility_presentation'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: constraints.hasBoundedHeight
              ? MainAxisSize.max
              : MainAxisSize.min,
          children: [
            heading,
            if (constraints.hasBoundedHeight)
              Expanded(child: reader)
            else
              SizedBox(height: 540, child: reader),
          ],
        );
      }
      return _locked(context, constraints);
    },
  );
}

/// CSS's capped first flex gap redistributes its excess to the second gap.
/// RenderFlex allocates both shares before applying a loose child's maxHeight,
/// leaving that excess below the actions. Measure the real children once so
/// wrapping and accessibility text determine the two gaps without estimates.
class _CompatibilityLockedColumn extends MultiChildRenderObjectWidget {
  const _CompatibilityLockedColumn({
    super.key,
    required this.viewportHeight,
    required super.children,
  });
  final double viewportHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _CompatibilityLockedLayout(viewportHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _CompatibilityLockedLayout renderObject,
  ) {
    renderObject.viewportHeight = viewportHeight;
  }
}

class _CompatibilityColumnParentData
    extends ContainerBoxParentData<RenderBox> {}

class _CompatibilityLockedLayout extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _CompatibilityColumnParentData>,
        RenderBoxContainerDefaultsMixin<
          RenderBox,
          _CompatibilityColumnParentData
        > {
  _CompatibilityLockedLayout(this._viewportHeight);
  double _viewportHeight;
  set viewportHeight(double value) {
    if (_viewportHeight == value) return;
    _viewportHeight = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _CompatibilityColumnParentData) {
      child.parentData = _CompatibilityColumnParentData();
    }
  }

  @override
  void performLayout() {
    final boxes = getChildrenAsList();
    final childConstraints = BoxConstraints.tightFor(
      width: constraints.maxWidth,
    );
    var contentHeight = 0.0;
    for (final child in boxes) {
      child.layout(childConstraints, parentUsesSize: true);
      contentHeight += child.size.height;
    }
    final free = _viewportHeight - contentHeight;
    final upper = math.min(40.0, math.max(6.0, math.min(free / 2, free - 8)));
    final lower = math.max(8.0, free - upper);
    var y = 0.0;
    for (var index = 0; index < boxes.length; index++) {
      if (index == 1) y += upper;
      if (index == 6) y += lower;
      final child = boxes[index];
      (child.parentData! as _CompatibilityColumnParentData).offset = Offset(
        0,
        y,
      );
      y += child.size.height;
    }
    size = constraints.constrain(Size(constraints.maxWidth, y));
  }

  @override
  double computeMinIntrinsicHeight(double width) => getChildrenAsList().fold(
    14.0,
    (height, child) => height + child.getMinIntrinsicHeight(width),
  );

  @override
  double computeMaxIntrinsicHeight(double width) => math.max(
    _viewportHeight,
    getChildrenAsList().fold(
      14.0,
      (height, child) => height + child.getMaxIntrinsicHeight(width),
    ),
  );

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

Size _textSize(
  BuildContext context,
  String text,
  TextStyle style,
  double width,
) {
  var measuredStyle = DefaultTextStyle.of(context).style.merge(style);
  if (MediaQuery.boldTextOf(context)) {
    measuredStyle = measuredStyle.merge(
      const TextStyle(fontWeight: FontWeight.bold),
    );
  }
  final measured = TextPainter(
    text: TextSpan(text: text, style: measuredStyle),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout(maxWidth: width);
  final size = measured.size;
  measured.dispose();
  return size;
}
