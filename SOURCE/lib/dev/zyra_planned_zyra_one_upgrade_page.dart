import 'zyra_language_routes.dart';
import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../theme/zyra_button_style.dart';
import '../data/zyra_seeker_plan_limits.dart';
import '../data/zyra_seeker_basic_policy.dart';
import '../widgets/zyra_developer_title.dart';
import 'package:flutter/material.dart';

import '../data/zyra_membership_catalog.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_floating_surface.dart';
import '../widgets/zyra_glass_dialog.dart';
import '../widgets/zyra_tap_feedback.dart';
import '../widgets/zyra_purchase_fine_print.dart';
import 'zyra_guardian_before_pay_preview.dart';

/// LOCK 25. Include only the exact plan differences supported in this build.
class ZyraOneUpgradePage extends StatelessWidget {
  const ZyraOneUpgradePage({
    super.key,
    required this.guardian,
    required this.canContinue,
    required this.onBack,
    this.includesPreviewComparisons = false,
    this.includesProfileVideo = false,
    this.founderPreview = false,
    this.strongBasicComparisonDisclosure = false,
    this.seekerFirstName = 'Adam',
    this.onPurchaseNotice,
    this.onSourceNotice,
    this.childCanAct,
  });

  final bool guardian;
  final bool includesPreviewComparisons;
  final bool includesProfileVideo;
  final bool founderPreview;

  /// LOCK14 V9 / Q241: opt in only from the owned Basic comparison route.
  final bool strongBasicComparisonDisclosure;
  final String seekerFirstName;
  final ValueChanged<String>? onPurchaseNotice;
  final ValueChanged<ZyraSourceCopy>? onSourceNotice;

  /// Owner check for the pushed Before you pay route, where this page is covered.
  final bool Function()? childCanAct;
  final bool Function() canContinue;
  final VoidCallback onBack;

  List<_ComparisonData> get _seekerRows => [
    (
      'Journey places',
      const _ComparisonCell.number(1),
      const _ComparisonCell.number(3),
    ),
    (
      'Browse profiles',
      const _ComparisonCell.copy(
        ZyraSourceCopy('{0} every {1} hours', arguments: {'0': 25, '1': 4}),
      ),
      const _ComparisonCell.text('Unlimited'),
    ),
    (
      'Requests waiting at once',
      const _ComparisonCell.number(ZyraSeekerBasicPolicy.waitingRequestLimit),
      const _ComparisonCell.number(ZyraSeekerPlanLimits.oneWaitingRequestLimit),
    ),
    if (includesPreviewComparisons) ...[
      (
        'Compatibility score',
        const _ComparisonCell.text('Overall score'),
        const _ComparisonCell.text('Every topic'),
      ),
      (
        'Filters',
        const _ComparisonCell.text('Age and location'),
        const _ComparisonCell.text('All filters'),
      ),
    ],
    if (includesProfileVideo)
      (
        'Profile video',
        const _ComparisonCell.unavailable(),
        const _ComparisonCell.copy(
          ZyraSourceCopy('{0} silent video', arguments: {'0': 1}),
        ),
      ),
    (
      'Guardians',
      const _ComparisonCell.copy(
        ZyraSourceCopy('{0} on Guardian Basic', arguments: {'0': 1}),
      ),
      const _ComparisonCell.copy(
        ZyraSourceCopy('Any {0}', arguments: {'0': 10}),
      ),
    ),
    (
      'Look again at declined profiles',
      const _ComparisonCell.unavailable(),
      const _ComparisonCell.copy(
        ZyraSourceCopy('Up to {0}', arguments: {'0': 10}),
      ),
    ),
    (
      'Chaperoned video calls',
      const _ComparisonCell.unavailable(),
      const _ComparisonCell.text('Coming later'),
    ),
  ];

  List<_ComparisonData> get _guardianRows => [
    (
      'See the Journeys your Seeker allows',
      const _ComparisonCell.included(),
      const _ComparisonCell.included(),
    ),
    (
      'Family Review (Main Guardian)',
      const _ComparisonCell.included(),
      const _ComparisonCell.included(),
    ),
    (
      'Chat in a Journey, when your Seeker allows it',
      const _ComparisonCell.unavailable(),
      const _ComparisonCell.included(),
    ),
    if (includesPreviewComparisons)
      (
        'Compatibility score',
        const _ComparisonCell.text('Overall score'),
        const _ComparisonCell.text('Every topic'),
      ),
    (
      'Join chaperoned video calls',
      const _ComparisonCell.unavailable(),
      const _ComparisonCell.text('Coming later'),
    ),
  ];

  String get _title => guardian
      ? ZyraMembershipCatalog.guardianOneTitle
      : ZyraMembershipCatalog.seekerOneTitle;

  void _continue(BuildContext context) {
    if (!canContinue()) return;
    if (founderPreview) {
      if (guardian) {
        Navigator.of(context).push(
          zyraLanguageMaterialRoute<void>(
            sourceContext: context,
            builder: (_) => ZyraGuardianBeforePayPreview(
              seekerFirstName: seekerFirstName,
              canAct: childCanAct ?? canContinue,
              onNotice: onPurchaseNotice,
              onSourceNotice: onSourceNotice,
            ),
          ),
        );
      } else {
        _previewSourceNotice(
          context,
          const ZyraSourceCopy(ZyraPlannedCopy.k93193c4de133),
        );
      }
      return;
    }
    // The current catalogue has no purchasable store product. Keep its
    // unavailable path and omit both price and introductory offer claims.
    showZyraGlassDialog<void>(
      context: context,
      builder: (dialogContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ZyraAppText(_title, style: ZyraText.smallTitle()),
          const SizedBox(height: 8),
          ZyraAppText(
            ZyraMembershipCatalog.availability,
            textAlign: TextAlign.center,
            style: ZyraText.helper(color: ZyraColors.secondaryStrong),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () {
              if (ModalRoute.of(dialogContext)?.isCurrent ?? false) {
                Navigator.of(dialogContext).pop();
              }
            },
            child: const ZyraAppText('OK'),
          ),
        ],
      ),
    );
  }

  void _previewSourceNotice(BuildContext context, ZyraSourceCopy copy) {
    if (onSourceNotice case final callback?) {
      callback(copy);
    } else if (onPurchaseNotice case final callback?) {
      callback(copy.original);
    } else {
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text(copy.display(context))));
    }
  }

  void _previewNotice(BuildContext context, String message) {
    if (onPurchaseNotice case final callback?) {
      callback(message);
    } else {
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: LayoutBuilder(
      builder: (context, bounds) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final content = _content(context);
        if (!founderPreview || scale <= 1.2 || bounds.maxHeight >= 800) {
          return content;
        }
        return SingleChildScrollView(
          child: SizedBox(
            height: bounds.maxHeight + 250 * scale,
            child: content,
          ),
        );
      },
    ),
  );

  Widget _content(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (!founderPreview) ...[
              IconButton(
                tooltip: zyraAppCopy(context, 'Back'),
                onPressed: ZyraTapFeedback.onTap(context, onBack),
                icon: const Icon(Icons.arrow_back),
              ),
              const SizedBox(width: 4),
            ],
            Expanded(
              child: Semantics(
                header: true,
                child: ZyraDeveloperTitle(
                  child: ZyraAppText(_title, style: ZyraText.title()),
                ),
              ),
            ),
          ],
        ),
        if (founderPreview) ...[
          ZyraAppText(
            '£{0} a month · {1} days free to start',
            arguments: {
              '0': zyraAppArgument(
                context,
                ZyraPoundsArgument(
                  guardian
                      ? ZyraMembershipCatalog.guardianOneMonthlyPence
                      : ZyraMembershipCatalog.seekerOneMonthlyPence,
                ),
              ),
              '1': zyraAppArgument(context, 14),
            },
            style: ZyraText.helper(),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 12),
        Expanded(
          child: _ComparisonCard(rows: guardian ? _guardianRows : _seekerRows),
        ),
        const SizedBox(height: 12),
        ZyraAppText(
          guardian
              ? founderPreview
                    ? 'A Seeker can also cover you with a ZYRA Family place.'
                    : 'A Seeker can also cover you with a ZYRA Family place.'
              : founderPreview
              ? 'You keep everything you have now.'
              : 'You keep everything you have now.',
          style: ZyraText.detail(
            color: guardian
                ? ZyraColors.strongSecondaryText
                : ZyraColors.secondaryText,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        ZyraFloatingSurface(
          gold: true,
          radius: 28,
          child: FilledButton(
            key: const ValueKey('one-upgrade-continue'),
            onPressed: ZyraTapFeedback.onTap(
              context,
              () => _continue(context),
              canAct: canContinue,
            ),
            style: ZyraButtonStyle.main(
              FilledButton.styleFrom(
                backgroundColor: ZyraColors.ivoryTop,
                foregroundColor: ZyraColors.espresso,
                minimumSize: const Size.fromHeight(48),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                shape: const StadiumBorder(),
              ),
            ),
            child: Text(
              founderPreview
                  ? zyraAppCopy(
                      context,
                      "Start {0} days free",
                      arguments: {"0": zyraAppArgument(context, 14)},
                    )
                  : zyraAppCopy(context, 'Continue'),
            ),
          ),
        ),
        if (founderPreview) ...[
          const SizedBox(height: 8),
          ZyraPurchaseFinePrint(
            disclosureColor: strongBasicComparisonDisclosure
                ? ZyraColors.strongSecondaryText
                : null,
            offer: guardian
                ? ZyraPurchaseOffer.guardianOne
                : ZyraPurchaseOffer.seekerOne,
            onNotice: (message) => _previewNotice(context, message),
            onSourceNotice: (copy) => _previewSourceNotice(context, copy),
            canAct: canContinue,
            canRetainLegal: childCanAct,
          ),
        ],
        TextButton(
          onPressed: ZyraTapFeedback.onTap(context, onBack),
          child: const ZyraAppText(ZyraPlannedCopy.ka0e63d7c7125),
        ),
      ],
    ),
  );
}

typedef _ComparisonData = (String, _ComparisonCell, _ComparisonCell);

@immutable
class _ComparisonCell {
  const _ComparisonCell.text(this.key)
    : copy = null,
      number = null,
      glyph = null;
  const _ComparisonCell.copy(this.copy)
    : key = null,
      number = null,
      glyph = null;
  const _ComparisonCell.number(this.number)
    : key = null,
      copy = null,
      glyph = null;
  const _ComparisonCell.included()
    : key = null,
      copy = const ZyraSourceCopy('Included'),
      number = null,
      glyph = '✓';
  const _ComparisonCell.unavailable()
    : key = null,
      copy = const ZyraSourceCopy('Unavailable'),
      number = null,
      glyph = '—';
  final String? key;
  final ZyraSourceCopy? copy;
  final int? number;
  final String? glyph;
  String display(BuildContext context) => number != null
      ? zyraAppArgument(context, number)
      : glyph ??
            (key != null ? zyraAppCopy(context, key!) : copy!.display(context));
  String semantics(BuildContext context) =>
      copy?.display(context) ?? display(context);
}

class _ComparisonCard extends StatelessWidget {
  const _ComparisonCard({required this.rows});

  final List<_ComparisonData> rows;

  @override
  Widget build(BuildContext context) => ZyraFloatingSurface(
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: ZyraColors.cardSurface,
        border: Border.all(color: ZyraColors.surfaceBorder),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final rowWidth = constraints.maxWidth - 24;
            final stacked = _ComparisonRow.needsStacked(
              context,
              rows,
              rowWidth * .27 - 6,
            );
            final stackedPlanWidth = stacked ? rowWidth / 2 - 6 : null;
            return SingleChildScrollView(
              key: const ValueKey('one-upgrade-comparison'),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: _ComparisonRow(
                            '',
                            const _ComparisonCell.text('BASIC'),
                            const _ComparisonCell.text('ONE'),
                            header: true,
                            stackedPlanWidth: stackedPlanWidth,
                          ),
                        ),
                        for (final (label, basic, one) in rows)
                          Expanded(
                            child: DecoratedBox(
                              decoration: const BoxDecoration(
                                border: Border(
                                  top: BorderSide(color: ZyraColors.divider),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: _ComparisonRow(
                                  label,
                                  basic,
                                  one,
                                  stackedPlanWidth: stackedPlanWidth,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow(
    this.label,
    this.basic,
    this.one, {
    this.header = false,
    this.stackedPlanWidth,
  });

  final String label;
  final _ComparisonCell basic, one;
  final bool header;
  final double? stackedPlanWidth;

  static TextStyle _basicStyle(bool header) =>
      header ? ZyraText.label() : ZyraText.helper();

  static TextStyle _oneStyle(bool header) =>
      (header ? ZyraText.label() : ZyraText.helper(color: ZyraColors.goldText))
          .copyWith(fontWeight: FontWeight.w500);

  static TextStyle _resolvedStyle(BuildContext context, TextStyle style) {
    final effective = DefaultTextStyle.of(context).style.merge(style);
    return MediaQuery.boldTextOf(context)
        ? effective.copyWith(fontWeight: FontWeight.bold)
        : effective;
  }

  static bool needsStacked(
    BuildContext context,
    List<_ComparisonData> rows,
    double planWidth,
  ) {
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    try {
      for (final row in [
        (
          '',
          const _ComparisonCell.text('BASIC'),
          const _ComparisonCell.text('ONE'),
        ),
        ...rows,
      ]) {
        final header = row.$1.isEmpty;
        for (final (value, style) in [
          (row.$2, _basicStyle(header)),
          (row.$3, _oneStyle(header)),
        ]) {
          for (final word in value.display(context).split(RegExp(r'\s+'))) {
            painter.text = TextSpan(
              text: word,
              style: _resolvedStyle(
                context,
                zyraAppReadingStyle(context, style, text: word),
              ),
            );
            painter.layout();
            if (painter.width > planWidth) return true;
          }
        }
      }
      return false;
    } finally {
      painter.dispose();
    }
  }

  String _wholeWords(BuildContext context, String value, TextStyle style) {
    final width = stackedPlanWidth;
    if (width == null) return value;
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    try {
      final lines = <String>[];
      var line = '';
      for (final word in value.split(RegExp(r'\s+'))) {
        final candidate = line.isEmpty ? word : '$line $word';
        painter.text = TextSpan(
          text: candidate,
          style: _resolvedStyle(context, style),
        );
        painter.layout();
        if (line.isNotEmpty && painter.width > width) {
          lines.add(line);
          line = word;
        } else {
          line = candidate;
        }
      }
      lines.add(line);
      return lines.join('\n');
    } finally {
      painter.dispose();
    }
  }

  Widget _planCell(
    BuildContext context,
    _ComparisonCell cell,
    TextStyle style,
  ) {
    final value = cell.display(context);
    final readingStyle = zyraAppReadingStyle(context, style, text: value);
    final display = _wholeWords(context, value, readingStyle);
    return Expanded(
      flex: stackedPlanWidth == null ? 27 : 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Text(
          display,
          semanticsLabel: display == value ? null : value,
          textAlign: TextAlign.center,
          softWrap: stackedPlanWidth == null ? null : false,
          overflow: stackedPlanWidth == null ? null : TextOverflow.visible,
          style: readingStyle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    excludeSemantics: !header,
    label: header
        ? null
        : zyraAppCopy(
            context,
            '{0}. Basic, {1}. One, {2}.',
            arguments: {
              '0': zyraAppCopy(context, label),
              '1': basic.semantics(context),
              '2': one.semantics(context),
            },
          ),
    child: stackedPlanWidth != null && !header
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ZyraAppText(label, style: ZyraText.mainText()),
              Row(
                children: [
                  _planCell(context, basic, _basicStyle(header)),
                  _planCell(context, one, _oneStyle(header)),
                ],
              ),
            ],
          )
        : Row(
            children: [
              if (stackedPlanWidth == null)
                Expanded(
                  flex: 46,
                  // Keep the blank header's line height without a copy lookup.
                  child: header
                      ? Text('', style: ZyraText.mainText())
                      : ZyraAppText(label, style: ZyraText.mainText()),
                ),
              _planCell(context, basic, _basicStyle(header)),
              _planCell(context, one, _oneStyle(header)),
            ],
          ),
  );
}
