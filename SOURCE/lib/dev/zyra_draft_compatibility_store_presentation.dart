import 'zyra_app_copy.dart';
import 'zyra_membership_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../theme/zyra_button_style.dart';
import '../widgets/zyra_developer_title.dart';
import 'package:flutter/material.dart';

import '../data/zyra_membership_catalog.dart';
import '../models/zyra_compatibility_area.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_purchase_fine_print.dart';
import '../widgets/zyra_swipe_track.dart';
import '../widgets/zyra_floating_surface.dart';
import '../widgets/zyra_tap_feedback.dart';

/// LOCK 22 / PF-7 Unlocks catalogue. Balance is read-only and the 14 illustrated
/// examples remain local presentation data; selecting a pack is not payment.
class ZyraDraftCompatibilityStorePresentation extends StatefulWidget {
  const ZyraDraftCompatibilityStorePresentation({
    super.key,
    this.balance,
    this.isSeekerOne = false,
    this.canAct,
    this.onTerms,
    this.founderPreview = false,
    this.onPurchaseNotice,
    this.onSourceNotice,
    this.canRetainLegal,
    this.storePlatform = TargetPlatform.iOS,
  }) : assert(balance == null || balance >= 0);

  final int? balance;
  final bool isSeekerOne;
  final bool Function()? canAct;
  final VoidCallback? onTerms;
  final bool founderPreview;
  final ValueChanged<String>? onPurchaseNotice;
  final ValueChanged<ZyraSourceCopy>? onSourceNotice;
  final bool Function()? canRetainLegal;
  final TargetPlatform storePlatform;

  @override
  State<ZyraDraftCompatibilityStorePresentation> createState() =>
      _ZyraDraftCompatibilityStorePresentationState();
}

class _ZyraDraftCompatibilityStorePresentationState
    extends State<ZyraDraftCompatibilityStorePresentation> {
  String _selected = 'unlock_three';
  int _revision = 0;

  @override
  void didUpdateWidget(ZyraDraftCompatibilityStorePresentation oldWidget) {
    super.didUpdateWidget(oldWidget);
    _revision++;
  }

  bool _current(int revision) =>
      mounted &&
      revision == _revision &&
      (ModalRoute.of(context)?.isCurrent ?? false) &&
      (widget.canAct?.call() ?? true);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final scaler = MediaQuery.textScalerOf(context);
      final direction = Directionality.of(context);
      final balance = widget.balance ?? 0;
      final balanceLabel = zyraAppCopy(
        context,
        balance == 1 ? 'Unlock left' : 'Unlocks left',
      );
      final membershipLine = zyraAppCopy(
        context,
        widget.isSeekerOne
            ? '{0} MORE EACH MONTH WITH SEEKER ONE'
            : 'SEEKER ONE INCLUDES {0} EACH MONTH',
        arguments: {'0': zyraAppArgument(context, 3)},
      );
      final ringSize = _balanceDiameter(
        context,
        balance,
        width,
        scaler,
        direction,
      );
      final rail = (width - 16) / 3 < scaler.scale(78);
      // Offer text inherits button tracking; reserve the metrics it renders.
      final offerTextStyle =
          OutlinedButtonTheme.of(
            context,
          ).style?.textStyle?.resolve(const <WidgetState>{}) ??
          Theme.of(context).textTheme.labelLarge ??
          const TextStyle();
      final cardWidth = rail
          ? _preferredCardWidth(context, scaler, direction, offerTextStyle)
          : (width - 16) / 3;
      final cardHeight = _cardHeight(
        context,
        cardWidth,
        scaler,
        direction,
        offerTextStyle,
      );
      final pagerHeight = _previewHeight(
        context,
        width,
        scaler,
        direction,
        DefaultTextStyle.of(context).style.merge(_previewCounterStyle),
      );
      final headHeight = widget.balance == null
          ? 0.0
          : ringSize +
                14 +
                _textSize(
                  context,
                  balanceLabel,
                  _headStyle,
                  scaler,
                  direction,
                  width,
                ).height +
                8 +
                _textSize(
                  context,
                  membershipLine,
                  _capsStyle,
                  scaler,
                  direction,
                  width,
                ).height +
                22;
      final groupHeight = headHeight + pagerHeight + 16 + cardHeight;
      final titleHeight = _textSize(
        context,
        zyraAppCopy(context, 'Compatibility Unlocks'),
        _pageTitleStyle,
        scaler,
        direction,
        width,
      ).height;
      final footerHeight = _footerHeight(
        context,
        width,
        scaler,
        direction,
        founderPreview: widget.founderPreview,
      );
      final fits =
          constraints.hasBoundedHeight &&
          constraints.maxHeight >=
              titleHeight + 48 + groupHeight + footerHeight;
      final group = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.balance != null) ...[
            _BalanceHead(
              balance: balance,
              diameter: ringSize,
              label: balanceLabel,
              membershipLine: membershipLine,
            ),
            const SizedBox(height: 22),
          ],
          SizedBox(
            height: pagerHeight,
            child: _ScorePreviewPager(canAct: widget.canAct),
          ),
          const SizedBox(height: 16),
          _offerChoices(rail, cardWidth, cardHeight),
        ],
      );
      return ZyraShadowScrollView(
        key: const ValueKey('draft_compatibility_store_viewport'),
        child: SizedBox(
          height: fits ? constraints.maxHeight : null,
          child: Column(
            key: const ValueKey('draft_compatibility_store_presentation'),
            mainAxisSize: fits ? MainAxisSize.max : MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: ZyraDeveloperTitle(
                  child: ZyraAppText(
                    ZyraPlannedCopy.k66a9b88c9996,
                    key: const ValueKey('draft_compatibility_store_title'),
                    style: _pageTitleStyle,
                  ),
                ),
              ),
              if (fits)
                Expanded(child: Center(child: group))
              else ...[
                const SizedBox(height: 32),
                group,
                const SizedBox(height: 32),
              ],
              _footer(),
            ],
          ),
        ),
      );
    },
  );

  Widget _offerChoices(bool rail, double width, double height) {
    final revision = _revision;
    Widget choice(_StoreOffer offer) => _SelectableOffer(
      offer: offer,
      selected: _selected == offer.id,
      canAct: () => _current(revision),
      onSelect: () {
        if (!_current(revision)) return;
        setState(() {
          _selected = offer.id;
          _revision++;
        });
      },
    );
    if (rail) {
      return ZyraShadowScrollView(
        key: const ValueKey('draft_compatibility_store_packs_rail'),
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < _offers.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              SizedBox(width: width, height: height, child: choice(_offers[i])),
            ],
          ],
        ),
      );
    }
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < _offers.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: choice(_offers[i])),
          ],
        ],
      ),
    );
  }

  Widget _footer() {
    final revision = _revision;
    final terms = widget.onTerms;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ZyraFloatingSurface(
          radius: 999,
          gold: true,
          child: FilledButton(
            key: const ValueKey('draft_compatibility_store_continue'),
            // The approved draft has no checkout authority. Keep this disabled;
            // choosing a pack never debits the balance or grants an Unlock.
            onPressed: widget.founderPreview
                ? () {
                    if (!_current(revision)) return;
                    _previewSourceNotice(
                      const ZyraSourceCopy(ZyraPlannedCopy.k7c9621f5cfe9),
                    );
                  }
                : null,
            style: ZyraButtonStyle.main(
              FilledButton.styleFrom(
                minimumSize: const Size(44, 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                foregroundColor: ZyraColors.onPrimaryAction,
                backgroundColor: ZyraColors.ivoryTop,
                disabledForegroundColor: ZyraColors.onPrimaryAction,
                disabledBackgroundColor: ZyraColors.ivoryTop,
                side: BorderSide.none,
                shape: const StadiumBorder(),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            child: ZyraAppText(
              ZyraPlannedCopy.k31fbef162594,
              textAlign: TextAlign.center,
              style: _buttonStyle.copyWith(color: ZyraColors.onPrimaryAction),
            ),
          ),
        ),
        const SizedBox(height: 6),
        if (widget.founderPreview)
          ZyraPurchaseFinePrint(
            offer: ZyraPurchaseOffer.compatibilityUnlocks,
            onNotice: _previewNotice,
            onSourceNotice: _previewSourceNotice,
            canAct: () => _current(revision),
            canRetainLegal:
                widget.canRetainLegal ??
                () =>
                    mounted &&
                    revision == _revision &&
                    (widget.canAct?.call() ?? true),
          )
        else
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton(
                key: const ValueKey('draft_compatibility_store_terms'),
                onPressed: ZyraTapFeedback.onTap(
                  context,
                  terms,
                  canAct: () => _current(revision),
                ),
                style: TextButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 0,
                    vertical: 8,
                  ),
                  foregroundColor: ZyraColors.secondaryText,
                  disabledForegroundColor: ZyraColors.secondaryText,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: ZyraAppText('Purchase terms', style: _detailStyle),
              ),
              ZyraAppText(
                ' · Purchasing isn’t available yet',
                key: const ValueKey('draft_compatibility_store_unavailable'),
                textAlign: TextAlign.center,
                style: _detailStyle,
              ),
            ],
          ),
      ],
    );
  }

  void _previewSourceNotice(ZyraSourceCopy copy) {
    if (widget.onSourceNotice case final callback?) {
      callback(copy);
    } else if (widget.onPurchaseNotice case final callback?) {
      callback(copy.original);
    } else {
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text(copy.display(context))));
    }
  }

  void _previewNotice(String message) {
    if (widget.onPurchaseNotice case final callback?) {
      callback(message);
    } else {
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

class _BalanceHead extends StatelessWidget {
  const _BalanceHead({
    required this.balance,
    required this.diameter,
    required this.label,
    required this.membershipLine,
  });
  final int balance;
  final double diameter;
  final String label;
  final String membershipLine;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Center(
        child: Container(
          key: const ValueKey('draft_compatibility_store_balance'),
          width: diameter,
          height: diameter,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: ZyraColors.journeyGold.withValues(alpha: .70),
              width: 1,
            ),
          ),
          child: Center(
            child: ZyraAppText(
              ZyraPlannedCopy.ka00644508de9,
              arguments: {"0": zyraAppArgument(context, balance)},
              key: const ValueKey('draft_compatibility_store_balance_count'),
              textAlign: TextAlign.center,
              style: _balanceCountStyle,
            ),
          ),
        ),
      ),
      const SizedBox(height: 14),
      Text(
        label,
        key: const ValueKey('draft_compatibility_store_balance_label'),
        textAlign: TextAlign.center,
        style: zyraAppReadingStyle(context, _headStyle, text: label),
      ),
      const SizedBox(height: 8),
      Text(
        membershipLine,
        key: const ValueKey('draft_compatibility_store_membership_line'),
        textAlign: TextAlign.center,
        style: zyraAppReadingStyle(context, _capsStyle, text: membershipLine),
      ),
    ],
  );
}

class _ScorePreviewPager extends StatefulWidget {
  const _ScorePreviewPager({this.canAct});
  final bool Function()? canAct;

  @override
  State<_ScorePreviewPager> createState() => _ScorePreviewPagerState();
}

class _ScorePreviewPagerState extends State<_ScorePreviewPager> {
  final _pages = ZyraSwipeController();
  int _page = 0;
  int _revision = 0;
  static final _pageCount = 1 + _sampleScores.length;

  @override
  void didUpdateWidget(_ScorePreviewPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    _revision++;
  }

  bool _current(int revision) =>
      mounted &&
      revision == _revision &&
      (ModalRoute.of(context)?.isCurrent ?? false) &&
      (widget.canAct?.call() ?? true);

  Widget _arrow({required bool previous}) {
    final revision = _revision;
    final target = _page + (previous ? -1 : 1);
    return IconButton(
      key: ValueKey(
        'draft_compatibility_store_preview_${previous ? 'previous' : 'next'}',
      ),
      tooltip: previous
          ? zyraAppCopy(context, "Previous preview page")
          : zyraAppCopy(context, "Next preview page"),
      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      padding: const EdgeInsets.all(10),
      style: IconButton.styleFrom(
        minimumSize: const Size(44, 44),
        maximumSize: const Size(44, 44),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      color: ZyraColors.goldText,
      disabledColor: ZyraColors.goldText,
      onPressed: ZyraTapFeedback.onTap(
        context,
        target >= 0 && target < _pageCount
            ? () => _pages.animateTo(target)
            : null,
        canAct: () => _current(revision),
      ),
      icon: Icon(
        previous ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
        size: 20,
      ),
    );
  }

  Widget _navigation() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _arrow(previous: true),
      SizedBox(
        width: _previewCounterSize(
          context,
          MediaQuery.textScalerOf(context),
          Directionality.of(context),
          DefaultTextStyle.of(context).style.merge(_previewCounterStyle),
        ).width,
        child: Text(
          _previewCounterText(context, _page + 1, _pageCount),
          textDirection: TextDirection.ltr,
          key: const ValueKey('draft_compatibility_store_preview_position'),
          semanticsLabel: _page == 0
              ? zyraAppCopy(
                  context,
                  "Score preview page {0} of {1}: Locked score. Swipe left or right to see the illustrated design.",
                  arguments: {
                    "0": zyraAppArgument(context, 1),
                    "1": zyraAppArgument(context, _pageCount),
                  },
                )
              : zyraAppCopy(
                  context,
                  'Score preview page {0} of {1}: {2}. Not a real profile result.',
                  arguments: {
                    '0': zyraAppArgument(context, _page + 1),
                    '1': zyraAppArgument(context, _pageCount),
                    '2': _sampleScores[_page - 1].titleCopy.display(context),
                  },
                ),
          textAlign: TextAlign.center,
          softWrap: false,
          maxLines: 1,
          style: _previewCounterStyle,
        ),
      ),
      _arrow(previous: false),
    ],
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final stacked = _stackPreview(
        constraints.maxWidth,
        MediaQuery.textScalerOf(context),
      );
      final revision = _revision;
      final pages = ZyraSwipeTrack(
        key: const ValueKey('draft_compatibility_store_preview_pages'),
        controller: _pages,
        index: _page,
        itemCount: _pageCount,
        canAct: () => _current(revision),
        onSettled: (page) {
          setState(() {
            _page = page;
            _revision++;
          });
        },
        // The parent reserves every page's full reading height at this scale.
        // The adjacent example keeps its natural height during the swipe.
        itemBuilder: (context, page) => OverflowBox(
          minHeight: 0,
          maxHeight: double.infinity,
          alignment: Alignment.center,
          child: page == 0
              ? _PreviewRow(
                  key: const ValueKey(
                    'draft_compatibility_store_preview_locked',
                  ),
                  icon: Icons.lock_outline_rounded,
                  title: 'Your match, revealed',
                  subtitle: 'One profile. Every score.',
                  titleCopy: const ZyraSourceCopy('Your match, revealed'),
                  subtitleCopy: const ZyraSourceCopy(
                    'One profile. Every score.',
                  ),
                  semanticsCopy: const ZyraSourceCopy(
                    'Locked compatibility score preview. No scores or Guardian information are loaded.',
                  ),
                  semanticsLabel:
                      'Locked compatibility score preview. No scores or Guardian information are loaded.',
                )
              : _SampleScorePreview(
                  sample: _sampleScores[page - 1],
                  page: page,
                ),
        ),
      );
      return ZyraFloatingSurface(
        radius: 20,
        child: Container(
          key: const ValueKey('draft_compatibility_store_preview'),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: ZyraColors.surfaceFill,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: ZyraColors.surfaceBorder),
          ),
          child: stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: pages),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: _navigation(),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: pages),
                    const SizedBox(width: 6),
                    _navigation(),
                  ],
                ),
        ),
      );
    },
  );
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.semanticsLabel,
    required this.titleCopy,
    required this.subtitleCopy,
    required this.semanticsCopy,
    this.page,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final String semanticsLabel;
  final ZyraSourceCopy titleCopy, subtitleCopy, semanticsCopy;
  final int? page;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticsCopy.display(context),
    child: ExcludeSemantics(
      child: Row(
        children: [
          Icon(icon, size: 20, color: ZyraColors.journeyGold),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  titleCopy.display(context),
                  key: page == null
                      ? null
                      : ValueKey(
                          'draft_compatibility_store_example_title_$page',
                        ),
                  style: zyraAppReadingStyle(
                    context,
                    _bodyStyle,
                    text: titleCopy.display(context),
                  ),
                ),
                Text(
                  subtitleCopy.display(context),
                  key: page == null
                      ? null
                      : ValueKey(
                          'draft_compatibility_store_example_score_$page',
                        ),
                  style: zyraAppReadingStyle(
                    context,
                    _helperStyle,
                    text: subtitleCopy.display(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Locked sample bands describe the included design, never a real profile.
class _SampleScore {
  const _SampleScore(
    this.title,
    this.subtitle,
    this.titleCopy,
    this.subtitleCopy,
  );
  final String title;
  final String subtitle;
  final ZyraSourceCopy titleCopy, subtitleCopy;
}

// Fixed V388 sample order; these do not calculate or load a member result.
const _sampleBands = [
  ZyraCompatibilityBand.strong,
  ZyraCompatibilityBand.good,
  ZyraCompatibilityBand.strong,
  ZyraCompatibilityBand.strong,
  ZyraCompatibilityBand.good,
  ZyraCompatibilityBand.someDifferences,
  ZyraCompatibilityBand.strong,
  ZyraCompatibilityBand.good,
  ZyraCompatibilityBand.strong,
  ZyraCompatibilityBand.good,
  ZyraCompatibilityBand.someDifferences,
  ZyraCompatibilityBand.good,
];
final _sampleScores = [
  const _SampleScore(
    'Overall',
    '76%',
    ZyraSourceCopy('Overall'),
    ZyraSourceCopy('{0}%', arguments: {'0': 76}),
  ),
  for (final area in ZyraCompatibilityArea.values)
    _SampleScore(
      area.label,
      _sampleBands[area.index].label,
      ZyraSourceCopy(area.label),
      ZyraSourceCopy(_sampleBands[area.index].label),
    ),
];

class _SampleScorePreview extends StatelessWidget {
  const _SampleScorePreview({required this.sample, required this.page});
  final _SampleScore sample;
  final int page;

  @override
  Widget build(BuildContext context) => Semantics(
    key: ValueKey('draft_compatibility_store_example_$page'),
    child: _PreviewRow(
      icon: Icons.insights_outlined,
      title: sample.title,
      subtitle: sample.subtitle,
      titleCopy: sample.titleCopy,
      subtitleCopy: sample.subtitleCopy,
      semanticsCopy: ZyraSourceCopy.capture(
        'Score preview. {0}: {1}. Not a real profile result.',
        arguments: {'0': sample.titleCopy, '1': sample.subtitleCopy},
      ),
      page: page,
      semanticsLabel:
          'Score preview. ${sample.title}: '
          '${sample.subtitle}. '
          'Not a real profile result.',
    ),
  );
}

class _StoreOffer {
  const _StoreOffer({
    required this.id,
    required this.count,
    required this.pricePence,
    required this.unitLine,
  });
  final String id;
  final int count;
  final int pricePence;
  final String unitLine;
  String get quantity => '$count ${count == 1 ? 'Unlock' : 'Unlocks'}';
  ZyraSourceCopy get quantityCopy => ZyraSourceCopy.capture(
    count == 1 ? '{0} Unlock' : '{0} Unlocks',
    arguments: {'0': count},
  );
  ZyraSourceCopy get unitCopy => switch (id) {
    'unlock_single' => const ZyraSourceCopy('For one profile'),
    'unlock_three' => const ZyraSourceCopy(
      '£{0} each',
      arguments: {'0': ZyraPoundsArgument(233)},
    ),
    'unlock_five' => const ZyraSourceCopy(
      '£{0} each',
      arguments: {'0': ZyraPoundsArgument(200)},
    ),
    _ => throw StateError('Unknown fixed offer'),
  };
}

const _offers = [
  _StoreOffer(
    id: 'unlock_single',
    count: 1,
    pricePence: ZyraMembershipCatalog.compatibilitySinglePence,
    unitLine: 'For one profile',
  ),
  _StoreOffer(
    id: 'unlock_three',
    count: 3,
    pricePence: ZyraMembershipCatalog.compatibilityThreePence,
    unitLine: '£2.33 each',
  ),
  _StoreOffer(
    id: 'unlock_five',
    count: 5,
    pricePence: ZyraMembershipCatalog.compatibilityFivePence,
    unitLine: '£2.00 each',
  ),
];

class _SelectableOffer extends StatelessWidget {
  const _SelectableOffer({
    required this.offer,
    required this.selected,
    required this.canAct,
    required this.onSelect,
  });
  final _StoreOffer offer;
  final bool selected;
  final bool Function() canAct;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) => Semantics(
    key: ValueKey('draft_compatibility_store_${offer.id}_selection'),
    selected: selected,
    inMutuallyExclusiveGroup: true,
    button: true,
    onTap: ZyraTapFeedback.onTap(context, onSelect, canAct: canAct),
    label: [
      offer.quantityCopy.display(context),
      ZyraMembershipCopy.amount(offer.pricePence).display(context),
      offer.unitCopy.display(context),
    ].join(', '),
    child: ExcludeSemantics(
      child: ZyraFloatingSurface(
        radius: 16,
        child: OutlinedButton(
          key: ValueKey('draft_compatibility_store_${offer.id}'),
          onPressed: ZyraTapFeedback.onTap(context, onSelect, canAct: canAct),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(44, 92),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
            foregroundColor: ZyraColors.foreground,
            backgroundColor: ZyraColors.cardSurface,
            side: BorderSide(
              color: selected
                  ? ZyraColors.journeyGold
                  : ZyraColors.surfaceBorder,
              width: 1,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                offer.quantityCopy.display(context),
                textAlign: TextAlign.center,
                style: zyraAppReadingStyle(
                  context,
                  _helperStyle.copyWith(
                    color: selected ? ZyraColors.goldText : null,
                  ),
                  text: offer.quantityCopy.display(context),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                ZyraMembershipCopy.amount(offer.pricePence).display(context),
                textAlign: TextAlign.center,
                style: zyraAppReadingStyle(
                  context,
                  _priceStyle,
                  text: ZyraMembershipCopy.amount(
                    offer.pricePence,
                  ).display(context),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                offer.unitCopy.display(context),
                textAlign: TextAlign.center,
                style: zyraAppReadingStyle(
                  context,
                  _helperStyle,
                  text: offer.unitCopy.display(context),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Size _textSize(
  BuildContext context,
  String text,
  TextStyle style,
  TextScaler scaler,
  TextDirection direction,
  double maxWidth,
) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: zyraAppReadingStyle(context, style, text: text),
    ),
    textDirection: direction,
    textScaler: scaler,
  )..layout(maxWidth: maxWidth.clamp(1, double.infinity).toDouble());
  final size = painter.size;
  painter.dispose();
  return size;
}

double _balanceDiameter(
  BuildContext context,
  int balance,
  double width,
  TextScaler scaler,
  TextDirection direction,
) {
  final number = _textSize(
    context,
    zyraAppArgument(context, balance),
    _balanceCountStyle,
    scaler,
    direction,
    width - 26,
  );
  return (number.longestSide + 26).clamp(96, width).toDouble();
}

double _preferredCardWidth(
  BuildContext context,
  TextScaler scaler,
  TextDirection direction,
  TextStyle buttonTextStyle,
) {
  var width = 96.0;
  for (final offer in _offers) {
    for (final (text, style) in [
      (offer.quantityCopy.display(context), _helperStyle),
      (
        ZyraMembershipCopy.amount(offer.pricePence).display(context),
        _priceStyle,
      ),
      (offer.unitCopy.display(context), _helperStyle),
    ]) {
      final candidate =
          _textSize(
            context,
            text,
            buttonTextStyle.merge(style),
            scaler,
            direction,
            double.infinity,
          ).width +
          20;
      if (candidate > width) width = candidate;
    }
  }
  return width;
}

double _cardHeight(
  BuildContext context,
  double width,
  TextScaler scaler,
  TextDirection direction,
  TextStyle buttonTextStyle,
) {
  var height = 92.0;
  for (final offer in _offers) {
    final candidate =
        _textSize(
          context,
          offer.quantityCopy.display(context),
          buttonTextStyle.merge(_helperStyle),
          scaler,
          direction,
          width - 14,
        ).height +
        _textSize(
          context,
          ZyraMembershipCopy.amount(offer.pricePence).display(context),
          buttonTextStyle.merge(_priceStyle),
          scaler,
          direction,
          width - 14,
        ).height +
        _textSize(
          context,
          offer.unitCopy.display(context),
          buttonTextStyle.merge(_helperStyle),
          scaler,
          direction,
          width - 14,
        ).height +
        34;
    if (candidate > height) height = candidate;
  }
  return height;
}

bool _stackPreview(double width, TextScaler scaler) =>
    width < 340 || scaler.scale(14) > 18;

double _previewHeight(
  BuildContext context,
  double width,
  TextScaler scaler,
  TextDirection direction,
  TextStyle counterStyle,
) {
  final stacked = _stackPreview(width, scaler);
  final counter = _previewCounterSize(context, scaler, direction, counterStyle);
  final counterWidth = counter.width;
  final textWidth = width - 34 - 32 - (stacked ? 0 : counterWidth + 94);
  // PF-3 / PF-7: reserve the tallest of all 14 actual pages at this width and
  // text scale. Paging changes content, never this row's geometry.
  var textHeight = 0.0;
  for (final (title, subtitle) in [
    (
      zyraAppCopy(context, 'Your match, revealed'),
      zyraAppCopy(context, 'One profile. Every score.'),
    ),
    for (final sample in _sampleScores)
      (sample.titleCopy.display(context), sample.subtitleCopy.display(context)),
  ]) {
    final height =
        _textSize(
          context,
          title,
          _bodyStyle,
          scaler,
          direction,
          textWidth,
        ).height +
        _textSize(
          context,
          subtitle,
          _helperStyle,
          scaler,
          direction,
          textWidth,
        ).height;
    if (height > textHeight) textHeight = height;
  }
  final navigationHeight = counter.height.clamp(44, double.infinity).toDouble();
  return 22 +
      (stacked
          ? textHeight + 4 + navigationHeight
          : textHeight.clamp(navigationHeight, double.infinity));
}

TextStyle get _previewCounterStyle =>
    _detailStyle.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

Size _previewCounterSize(
  BuildContext context,
  TextScaler scaler,
  TextDirection direction,
  TextStyle style,
) => _textSize(
  context,
  _previewCounterText(context, 14, 14),
  style,
  scaler,
  TextDirection.ltr,
  double.infinity,
);

String _previewCounterText(BuildContext context, int page, int count) =>
    '${zyraAppArgument(context, page)} / ${zyraAppArgument(context, count)}';

double _footerHeight(
  BuildContext context,
  double width,
  TextScaler scaler,
  TextDirection direction, {
  bool founderPreview = false,
}) {
  final button =
      (_textSize(
                context,
                zyraAppCopy(context, 'Continue'),
                _buttonStyle,
                scaler,
                direction,
                width - 32,
              ).height +
              20)
          .clamp(ZyraButtonStyle.mainHeight, double.infinity)
          .toDouble();
  if (founderPreview) {
    final copy = _textSize(
      context,
      ZyraPurchaseFinePrint.sourceCopyFor(
        ZyraPurchaseOffer.compatibilityUnlocks,
      ).display(context),
      ZyraText.detail(),
      scaler,
      direction,
      width,
    );
    return button + 6 + copy.height + 4 + 44;
  }
  final terms = _textSize(
    context,
    zyraAppCopy(context, 'Purchase terms'),
    _detailStyle,
    scaler,
    direction,
    width,
  );
  final notice = _textSize(
    context,
    zyraAppCopy(context, ' · Purchasing isn’t available yet'),
    _detailStyle,
    scaler,
    direction,
    width,
  );
  final termsHeight = (terms.height + 16).clamp(44, double.infinity).toDouble();
  return button +
      6 +
      (terms.width + notice.width <= width
          ? termsHeight.clamp(notice.height, double.infinity)
          : termsHeight + notice.height);
}

TextStyle get _bodyStyle => ZyraText.mainText().copyWith(
  height: 1.4,
  leadingDistribution: TextLeadingDistribution.even,
  textBaseline: TextBaseline.alphabetic,
);
TextStyle get _helperStyle => ZyraText.helper().copyWith(
  height: 1.4,
  leadingDistribution: TextLeadingDistribution.even,
  textBaseline: TextBaseline.alphabetic,
);
TextStyle get _detailStyle => ZyraText.detail().copyWith(
  height: 1.4,
  leadingDistribution: TextLeadingDistribution.even,
  textBaseline: TextBaseline.alphabetic,
);
TextStyle get _buttonStyle => ZyraText.button().copyWith(
  height: 1.4,
  leadingDistribution: TextLeadingDistribution.even,
  textBaseline: TextBaseline.alphabetic,
);
TextStyle get _pageTitleStyle => ZyraText.title();
TextStyle get _headStyle => ZyraText.bigLine().copyWith(height: 1.2);
TextStyle get _capsStyle => ZyraText.label(color: ZyraColors.goldText).copyWith(
  height: 1.4,
  leadingDistribution: TextLeadingDistribution.even,
  textBaseline: TextBaseline.alphabetic,
);
TextStyle get _balanceCountStyle => ZyraText.heading(
  size: 40,
  color: ZyraColors.journeyGold,
).copyWith(height: 1.1);
TextStyle get _priceStyle => ZyraText.smallTitle().copyWith(height: 1.2);
