import 'zyra_app_copy.dart';
import 'zyra_membership_copy.dart';
import 'zyra_language_controller.dart';
import 'zyra_planned_copy_keys.dart';
import 'package:flutter/material.dart';

import '../data/zyra_membership_catalog.dart';
import '../theme/zyra_card_metrics.dart';
import '../theme/zyra_button_style.dart';
import '../widgets/zyra_haptics_setting.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_developer_title.dart';
import '../widgets/zyra_floating_surface.dart';
import '../widgets/zyra_tap_feedback.dart';
import 'zyra_one_journey_account_presentation.dart';

part 'zyra_family_pricing_preview.dart';

/// LOCK 42 §3b. Display-only local purchase sample, never receipt authority.
@immutable
class ZyraMembershipPreviewRecord {
  const ZyraMembershipPreviewRecord({
    required this.date,
    this.trial = false,
    this.freeFamilyPlaces = 1,
    this.paidMonths = 0,
  });

  factory ZyraMembershipPreviewRecord.sample() =>
      ZyraMembershipPreviewRecord(date: DateTime(2026, 12, 6), paidMonths: 2);

  final DateTime date;
  final bool trial;
  final int freeFamilyPlaces;
  final int paidMonths;

  String get dateLabel =>
      '${date.day} ${const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][date.month - 1]}';
}

/// Paid-plan page only. The Founder shell owns account and route freshness.
class ZyraMembershipPreview extends StatelessWidget {
  const ZyraMembershipPreview({
    super.key,
    required this.guardian,
    required this.record,
    required this.unlocks,
    required this.onUnlocks,
    required this.onFamily,
    required this.onCovered,
    required this.onCompare,
    required this.onRestore,
    required this.onCancel,
    this.familyPayer,
  });

  final bool guardian;
  final ZyraMembershipPreviewRecord? record;
  final int unlocks;
  final String? familyPayer;
  final VoidCallback onUnlocks, onFamily, onCovered, onCompare, onRestore;
  final VoidCallback onCancel;

  String get _plan => guardian
      ? ZyraMembershipCatalog.guardianOneTitle
      : ZyraMembershipCatalog.seekerOneTitle;
  bool get _trial => familyPayer == null && record?.trial == true;

  String get _billing {
    if (familyPayer case final payer?) return 'Paid by $payer · ZYRA Family';
    final price =
        '${ZyraMembershipCatalog.pounds(guardian ? ZyraMembershipCatalog.guardianOneMonthlyPence : ZyraMembershipCatalog.seekerOneMonthlyPence)} a month';
    final purchase = record;
    if (purchase == null) return price;
    if (purchase.trial) {
      final amount = ZyraMembershipCatalog.pounds(
        guardian
            ? ZyraMembershipCatalog.guardianOneMonthlyPence
            : ZyraMembershipCatalog.seekerOneMonthlyPence,
      );
      return 'Free trial · first payment of $amount on ${purchase.dateLabel}';
    }
    return '$price · renews ${purchase.dateLabel}';
  }

  ZyraSourceCopy get _billingCopy {
    if (familyPayer case final payer?) {
      return ZyraSourceCopy(
        'Paid by {0} · ZYRA Family',
        arguments: {'0': payer},
      );
    }
    final pence = guardian
        ? ZyraMembershipCatalog.guardianOneMonthlyPence
        : ZyraMembershipCatalog.seekerOneMonthlyPence;
    final purchase = record;
    if (purchase == null) {
      return ZyraSourceCopy(
        '£{0} a month',
        arguments: {'0': ZyraPoundsArgument(pence)},
      );
    }
    if (purchase.trial) {
      return ZyraSourceCopy(
        'Free trial · first payment of £{0} on {1}',
        arguments: {'0': ZyraPoundsArgument(pence), '1': purchase.date},
      );
    }
    return ZyraSourceCopy(
      '£{0} a month · renews {1}',
      arguments: {'0': ZyraPoundsArgument(pence), '1': purchase.date},
    );
  }

  @override
  Widget build(BuildContext context) => Material(
    key: const ValueKey('membership_paid_page'),
    color: Colors.transparent,
    child: DefaultTextStyle.merge(
      style: const TextStyle(letterSpacing: 0, height: 1.45),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) => SingleChildScrollView(
            key: const ValueKey('membership_paid_scroll'),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: viewport.maxHeight - 32),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: ZyraDeveloperTitle(
                        child: ZyraAppText(
                          ZyraPlannedCopy.k9feceb9333b5,
                          key: const ValueKey('membership_paid_title'),
                          style: ZyraText.pageTitle(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _planCard(context),
                    const SizedBox(height: 30),
                    Padding(
                      padding: const EdgeInsets.only(left: 2, bottom: 10),
                      child: ZyraAppText(
                        ZyraPlannedCopy.k036a27cbfee4,
                        style: ZyraText.label(),
                      ),
                    ),
                    _more(),
                    const SizedBox(height: 14),
                    const Spacer(),
                    _footer(context),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _planCard(BuildContext context) {
    final perks = guardian
        ? const [
            (
              Icons.show_chart,
              ZyraSourceCopy('See the Journeys your Seekers allow'),
            ),
            (
              Icons.chat_bubble_outline,
              ZyraSourceCopy('Chat in a Journey, when your Seeker allows it'),
            ),
            (Icons.groups, ZyraSourceCopy('Guardian Circle: read and write')),
            (
              Icons.diversity_3,
              ZyraSourceCopy(
                'Network, Introductions and Connect with Guardian',
              ),
            ),
          ]
        : const [
            (
              Icons.people_outline,
              ZyraSourceCopy('{0} Journey places', arguments: {'0': 3}),
            ),
            (
              Icons.search,
              ZyraSourceCopy('Unlimited profiles and every filter'),
            ),
            (
              Icons.auto_graph,
              ZyraSourceCopy(
                'Every Compatibility topic · {0} Unlocks a month',
                arguments: {'0': 3},
              ),
            ),
            (
              Icons.groups,
              ZyraSourceCopy('{0} Guardians on any plan', arguments: {'0': 10}),
            ),
          ];
    return _membershipCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: ZyraColors.journeyGold.withValues(alpha: .65),
                  ),
                ),
                child: ZyraAppText(
                  ZyraPlannedCopy.k2192e8955d5e,
                  style: ZyraText.label(color: ZyraColors.goldText),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ZyraAppText(_plan, style: ZyraText.smallTitle()),
                    const SizedBox(height: 2),
                    Text(
                      ZyraLanguageScope.previewOf(context)?.region == null
                          ? _billing
                          : _billingCopy.display(context),
                      key: const ValueKey('membership_billing'),
                      style: zyraAppReadingStyle(
                        context,
                        ZyraText.helper(
                          color: _trial
                              ? ZyraColors.greenText
                              : ZyraColors.secondaryText,
                        ),
                        text:
                            ZyraLanguageScope.previewOf(context)?.region == null
                            ? _billing
                            : _billingCopy.display(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: ZyraColors.divider),
          const SizedBox(height: 4),
          for (var i = 0; i < perks.length; i++) ...[
            if (i > 0) Divider(height: 1, color: ZyraColors.divider),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(perks[i].$1, size: 20, color: ZyraColors.journeyGold),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      perks[i].$2.display(context),
                      style: zyraAppReadingStyle(
                        context,
                        ZyraText.mainText(),
                        text: perks[i].$2.display(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
    );
  }

  Widget _more() => _membershipCard(
    Column(
      children: [
        if (!guardian) ...[
          _row(
            'Compatibility Unlocks',
            'unlocks',
            onUnlocks,
            value: '$unlocks left',
            valueCopy: ZyraSourceCopy('{0} left', arguments: {'0': unlocks}),
          ),
          _row(
            'ZYRA Family places',
            'family',
            onFamily,
            value: record == null ? null : '${record!.freeFamilyPlaces} free',
            valueCopy: record == null
                ? null
                : ZyraSourceCopy(
                    '{0} free',
                    arguments: {'0': record!.freeFamilyPlaces},
                  ),
          ),
        ] else
          _row(
            'Covered by a ZYRA Family?',
            'covered',
            onCovered,
            value: familyPayer == null ? null : 'Yes',
            valueCopy: familyPayer == null ? null : const ZyraSourceCopy('Yes'),
          ),
        _row('Compare plans', 'compare', onCompare),
        _row('Restore purchases', 'restore', onRestore),
      ],
    ),
  );

  Widget _row(
    String label,
    String id,
    VoidCallback action, {
    String? value,
    ZyraSourceCopy? valueCopy,
  }) => ZyraSettingsRow(
    key: ValueKey('membership_more_$id'),
    label: label,
    value: value,
    valueCopy: valueCopy,
    smooth: false,
    onTap: action,
    wrapValue: true,
    valueSize: 13.5,
    verticalPadding: 14,
    horizontalPadding: 22,
  );

  Widget _footer(BuildContext context) {
    final payer = familyPayer;
    final covered = payer != null;
    final ink = covered ? ZyraColors.journeyGold : ZyraColors.destructive;
    final purchase = record;
    final title = covered
        ? 'Covered by $payer’s ZYRA Family'
        : 'Cancel membership';
    final detail = covered
        ? 'Only $payer can change or cancel this place.'
        : 'Turn off renewal in App Store.${purchase == null ? '' : ' You keep $_plan until ${purchase.dateLabel}.'}';
    final titleCopy = covered
        ? ZyraSourceCopy(
            'Covered by {0}’s ZYRA Family',
            arguments: {'0': payer},
          )
        : const ZyraSourceCopy('Cancel membership');
    final detailCopy = covered
        ? ZyraSourceCopy(
            'Only {0} can change or cancel this place.',
            arguments: {'0': payer},
          )
        : purchase == null
        ? const ZyraSourceCopy('Turn off renewal in App Store.')
        : ZyraSourceCopy(
            'Turn off renewal in App Store. You keep {0} until {1}.',
            arguments: {'0': ZyraSourceCopy(_plan), '1': purchase.date},
          );
    final shownTitle = ZyraLanguageScope.previewOf(context)?.region == null
        ? title
        : titleCopy.display(context);
    final shownDetail = ZyraLanguageScope.previewOf(context)?.region == null
        ? detail
        : detailCopy.display(context);
    final content = Container(
      key: ValueKey(
        covered ? 'membership_family_card' : 'concept_cancel_membership',
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: .045),
        borderRadius: BorderRadius.circular(ZyraCardMetrics.floatingRadius),
        border: Border.all(color: ink.withValues(alpha: .3)),
      ),
      child: Row(
        children: [
          Icon(covered ? Icons.groups : Icons.close, size: 20, color: ink),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shownTitle,
                  style: zyraAppReadingStyle(
                    context,
                    ZyraText.mainText(
                      color: covered
                          ? ZyraColors.espresso
                          : ZyraColors.dangerTextStrong,
                    ),
                    text: shownTitle,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  shownDetail,
                  style: zyraAppReadingStyle(
                    context,
                    ZyraText.helper(color: ZyraColors.secondaryText),
                    text: shownDetail,
                  ),
                ),
              ],
            ),
          ),
          if (!covered) ...[
            const SizedBox(width: 10),
            Icon(Icons.chevron_right, size: 18, color: ZyraColors.ink(.3)),
          ],
        ],
      ),
    );
    if (covered) return content;
    return InkWell(
      onTap: ZyraTapFeedback.onTap(context, onCancel),
      borderRadius: BorderRadius.circular(ZyraCardMetrics.floatingRadius),
      child: content,
    );
  }
}

Widget _membershipCard(Widget child, {EdgeInsets padding = EdgeInsets.zero}) =>
    ZyraFloatingSurface(
      radius: 16,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: ZyraColors.cardSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ZyraColors.surfaceBorder),
        ),
        child: child,
      ),
    );
