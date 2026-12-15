part of 'zyra_membership_preview.dart';

/// LOCK 55. The counts live only for the current visit. They are never saved
/// to the wallet, applied to a Guardian or passed to a checkout.
class ZyraFamilyPricingPreview extends StatefulWidget {
  const ZyraFamilyPricingPreview({
    super.key,
    required this.canAct,
    required this.onPreview,
  });

  final bool Function() canAct;
  final VoidCallback onPreview;

  @override
  State<ZyraFamilyPricingPreview> createState() => _FamilyPricingState();
}

class _FamilyPricingState extends State<ZyraFamilyPricingPreview> {
  static const _limit = ZyraMembershipCatalog.familyMaxPlaces;
  int _seekers = 1;
  int _guardians = 1;

  void _move(bool seeker, int count) {
    if (!mounted || !widget.canAct()) return;
    setState(() {
      if (seeker) {
        _seekers = count;
        _guardians = _guardians.clamp(0, _limit - count);
      } else {
        _guardians = count;
        _seekers = _seekers.clamp(0, _limit - count);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final quote = ZyraMembershipCatalog.familyQuote(_seekers, _guardians);
    return Material(
      color: Colors.transparent,
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, viewport) => SingleChildScrollView(
            key: const ValueKey('family_pricing_scroll'),
            padding: EdgeInsets.fromLTRB(21, 16, 21, bottom),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: viewport.maxHeight - 16 - bottom,
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ZyraDeveloperTitle(
                      child: ZyraAppText(
                        ZyraPlannedCopy.k720fef7e75d9,
                        style: ZyraText.pageTitle(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ZyraAppText(
                      ZyraPlannedCopy.k923862d3b3ff,
                      style: ZyraText.helper().copyWith(height: 1.5),
                    ),
                    const SizedBox(height: 14),
                    _membershipCard(
                      _calculation(quote),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 22),
                    ),
                    const SizedBox(height: 30),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: ZyraAppText(
                        ZyraPlannedCopy.k73519ff16b76,
                        style: ZyraText.label(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _membershipCard(
                      Column(
                        children: [
                          for (final n in [2, 5, 9]) _example(n),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(2, 10, 2, 12),
                      child: ZyraAppText(
                        ZyraPlannedCopy.ke0b52bbe512c,
                        arguments: {'0': zyraAppArgument(context, _limit)},
                        style: ZyraText.helper().copyWith(height: 1.5),
                      ),
                    ),
                    const Spacer(),
                    FilledButton(
                      key: const ValueKey('family_pricing_preview'),
                      onPressed: ZyraTapFeedback.onTap(
                        context,
                        quote.hasMembers ? widget.onPreview : null,
                        canAct: widget.canAct,
                      ),
                      style: ZyraButtonStyle.main(
                        FilledButton.styleFrom(
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                        ),
                      ),
                      child: ZyraAppText(
                        quote.hasMembers
                            ? ZyraPlannedCopy.k3e6a747f9e95
                            : ZyraPlannedCopy.k4a7d694c8ae8,
                        textAlign: TextAlign.center,
                        style: ZyraText.button(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _calculation(ZyraFamilyQuote quote) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _slider(true, _seekers),
      _slider(false, _guardians),
      _item(
        ZyraPlannedCopy.k2c4282d4c559,
        _seekers,
        ZyraMembershipCatalog.seekerOneMonthlyPence,
      ),
      _item(
        ZyraPlannedCopy.k729647e8c1ff,
        _guardians,
        ZyraMembershipCatalog.guardianOneMonthlyPence,
      ),
      Divider(height: 1, color: ZyraColors.divider),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: _line(
          ZyraAppText(
            ZyraPlannedCopy.k014bbef454a4,
            arguments: {'0': zyraAppArgument(context, quote.discountPercent)},
            style: ZyraText.mainText(color: ZyraColors.greenText),
          ),
          _amount(quote.savingPence, saving: true),
        ),
      ),
      Divider(height: 1, color: ZyraColors.journeyGold.withValues(alpha: .45)),
      Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Semantics(
          liveRegion: true,
          child: _line(
            ZyraAppText(
              quote.members == 1
                  ? ZyraPlannedCopy.k6d391a7623ec
                  : ZyraPlannedCopy.k2ca621e0e702,
              arguments: {'0': zyraAppArgument(context, quote.members)},
              style: ZyraText.mainText(),
            ),
            _amount(quote.formulaMonthlyPence, total: true),
          ),
        ),
      ),
    ],
  );

  Widget _slider(bool seeker, int count) {
    final label = seeker
        ? ZyraPlannedCopy.kbf722191b5b6
        : ZyraPlannedCopy.k633c4afb66c2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: _line(
            ZyraAppText(label, style: ZyraText.mainText()),
            ZyraAppText(
              ZyraPlannedCopy.ka00644508de9,
              arguments: {'0': zyraAppArgument(context, count)},
              style: ZyraText.smallTitle().copyWith(fontSize: 22, height: 1.45),
            ),
          ),
        ),
        const SizedBox(height: 2),
        SizedBox(
          height: 28,
          child: SliderTheme(
            data: zyraNumberedSliderTheme(
              context,
            ).copyWith(overlayShape: SliderComponentShape.noOverlay),
            child: Slider(
              key: ValueKey(seeker ? 'family_seekers' : 'family_guardians'),
              max: _limit.toDouble(),
              divisions: _limit,
              value: count.toDouble(),
              label: zyraAppCopy(context, label),
              semanticFormatterCallback: (value) =>
                  zyraAppArgument(context, value.round()),
              onChanged: (value) => _move(seeker, value.round()),
            ),
          ),
        ),
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (int i = 0; i <= _limit; i++)
                  ZyraAppText(
                    ZyraPlannedCopy.ka00644508de9,
                    arguments: {'0': zyraAppArgument(context, i)},
                    style:
                        ZyraText.label(
                          color: count == i
                              ? ZyraColors.goldText
                              : ZyraColors.secondaryText,
                        ).copyWith(
                          letterSpacing: 0,
                          height: 1.45,
                          fontWeight: count == i
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _item(String label, int count, int pence) => Column(
    children: [
      Divider(height: 1, color: ZyraColors.divider),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: _line(_itemLabel(label, count, pence), _amount(count * pence)),
      ),
    ],
  );

  Widget _itemLabel(String label, int count, int pence) {
    final text = zyraAppCopy(
      context,
      label,
      arguments: {
        '0': zyraAppArgument(context, count),
        '1': zyraAppArgument(context, ZyraPoundsArgument(pence)),
      },
    );
    // Keep the product, multiplication sign and GBP price in one left-to-right
    // run. The language catalog already isolates the two numeric arguments.
    final productStart = text.indexOf(
      label == ZyraPlannedCopy.k2c4282d4c559
          ? ZyraMembershipCatalog.seekerOneTitle
          : ZyraMembershipCatalog.guardianOneTitle,
    );
    final isolate =
        Directionality.of(context) == TextDirection.rtl && productStart >= 0;
    return Text(
      isolate
          ? '${text.substring(0, productStart)}\u2066${text.substring(productStart)}\u2069'
          : text,
      style: zyraAppReadingStyle(context, ZyraText.mainText(), text: text),
    );
  }

  Widget _amount(int pence, {bool total = false, bool saving = false}) {
    final amount = ZyraMembershipCopy.amount(pence).display(context);
    return Text(
      saving && Directionality.of(context) == TextDirection.rtl
          ? '−\u2066$amount\u2069'
          : saving
          ? '−$amount'
          : amount,
      textDirection: saving ? null : TextDirection.ltr,
      key: total ? const ValueKey('family_total') : null,
      style: total
          ? ZyraText.bigLine().copyWith(fontSize: 30, height: 1.45)
          : ZyraText.mainText(
              color: saving ? ZyraColors.greenText : ZyraColors.espresso,
            ),
    );
  }

  Widget _line(Widget label, Widget value) => Row(
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      Expanded(child: label),
      const SizedBox(width: 10),
      value,
    ],
  );

  Widget _example(int count) {
    final percent = ZyraMembershipCatalog.familyQuote(count, 0).discountPercent;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: ZyraAppText(
              count == 9
                  ? ZyraPlannedCopy.kb291ac6ea5d0
                  : ZyraPlannedCopy.k6ba81aa2b3e2,
              arguments: {
                '0': zyraAppArgument(context, count),
                if (count == 9) '1': zyraAppArgument(context, _limit),
              },
              style: ZyraText.mainText(),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: ZyraAppText(
              ZyraPlannedCopy.k49c53bdc515d,
              arguments: {'0': zyraAppArgument(context, percent)},
              textAlign: TextAlign.end,
              style: ZyraText.helper(color: ZyraColors.greenText),
            ),
          ),
        ],
      ),
    );
  }
}
