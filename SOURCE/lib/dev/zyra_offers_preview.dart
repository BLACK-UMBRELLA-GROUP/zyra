import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../theme/zyra_button_style.dart';
import 'package:flutter/material.dart';

import '../data/zyra_membership_catalog.dart';
import '../models/zyra_offers_preview.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_confirm_sheet.dart';
import '../widgets/zyra_developer_title.dart';
import '../widgets/zyra_floating_surface.dart';
import '../widgets/zyra_tap_feedback.dart';

/// Copy metadata accompanies the original gift record. It does not infer a
/// gift kind from title/detail strings or grant a gift or entitlement.
@immutable
class ZyraEidGiftCopy {
  const ZyraEidGiftCopy({required this.title, required this.detail});
  static ZyraEidGiftCopy? fromInputs({
    required ZyraPreviewEid eid,
    required bool guardian,
    required bool one,
    required bool paid,
  }) {
    if (eid == ZyraPreviewEid.none || (one && !paid)) return null;
    if (!one) {
      return guardian
          ? const ZyraEidGiftCopy(
              title: ZyraSourceCopy(
                '{0} days of Guardian One',
                arguments: {'0': 3},
              ),
              detail: ZyraSourceCopy(
                'For {0} days from Eid day you can chat in your Seekers’ Journeys and write in the Guardian Circle. It stops by itself — nothing to pay.',
                arguments: {'0': 3},
              ),
            )
          : const ZyraEidGiftCopy(
              title: ZyraSourceCopy(
                '{0} Compatibility Unlock',
                arguments: {'0': 1},
              ),
              detail: ZyraSourceCopy(
                'A small Eid gift. Use it on your Journey — see how you match on one topic.',
              ),
            );
    }
    if (!guardian && eid == ZyraPreviewEid.fitr) {
      return const ZyraEidGiftCopy(
        title: ZyraSourceCopy('{0} Compatibility Unlocks', arguments: {'0': 3}),
        detail: ZyraSourceCopy(
          'Added to your account. Use them on any Journey, any time.',
        ),
      );
    }
    final pence = guardian
        ? ZyraMembershipCatalog.guardianOneMonthlyPence
        : ZyraMembershipCatalog.seekerOneMonthlyPence;
    return ZyraEidGiftCopy(
      title: const ZyraSourceCopy(
        '{0}% off your next month',
        arguments: {'0': 25},
      ),
      detail: ZyraSourceCopy(
        'Your next {0} payment is £{1} instead of £{2}. Nothing to do — it applies by itself.',
        arguments: {
          '0': guardian
              ? const ZyraSourceCopy('Guardian One')
              : const ZyraSourceCopy('Seeker One'),
          '1': ZyraPoundsArgument(pence * 3 ~/ 4),
          '2': ZyraPoundsArgument(pence),
        },
      ),
    );
  }

  final ZyraSourceCopy title, detail;
}

class ZyraPauseBeforeDeleteCard extends StatelessWidget {
  const ZyraPauseBeforeDeleteCard({super.key, required this.onPause});

  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ZyraColors.journeyGold.withValues(alpha: .09),
      border: Border.all(color: ZyraColors.journeyGold.withValues(alpha: .38)),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.pause_circle_outline,
            size: 23,
            color: ZyraColors.goldText,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ZyraAppText(
                  ZyraPlannedCopy.kc9a834c47323,
                  style: ZyraText.smallTitle(),
                ),
                const SizedBox(height: 5),
                _copy(
                  const ZyraSourceCopy(
                    'Pause My Profile hides you and keeps everything as it is. Come back whenever you’re ready.',
                  ),
                  13,
                ),
                const SizedBox(height: 7),
                _copy(
                  const ZyraSourceCopy(
                    'If you delete and come back later, you start again: a new identity check, and the £{0} joining fee if you choose Seeker Basic.',
                    arguments: {
                      '0': ZyraPoundsArgument(
                        ZyraMembershipCatalog.basicJoiningPence,
                      ),
                    },
                  ),
                  13,
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  key: const ValueKey('offer_pause_before_delete'),
                  style: ZyraButtonStyle.inCardWith(
                    OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 9,
                      ),
                      side: const BorderSide(color: ZyraColors.journeyGold),
                      foregroundColor: ZyraColors.goldTextStrong,
                    ),
                    apply: false,
                  ),
                  onPressed: ZyraTapFeedback.onTap(context, onPause),
                  child: const ZyraAppText(ZyraPlannedCopy.kc1efb59d44cf),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class ZyraRetentionPreviewSheet extends StatelessWidget {
  const ZyraRetentionPreviewSheet({
    super.key,
    required this.offer,
    required this.onStay,
    required this.onContinue,
  });

  final ZyraRetentionOfferPreview offer;
  final VoidCallback onStay, onContinue;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ZyraIvorySheet.decoration,
    child: ZyraIvorySheet(
      surfaceKey: const ValueKey('retention_offer_sheet'),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 19),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 21),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ZyraIvorySheetHandle(),
              const _GiftSymbol(size: 55),
              const SizedBox(height: 13),
              Text(
                (offer.growth
                        ? ZyraSourceCopy(
                            'Half price for {0} months?',
                            arguments: {'0': offer.mode.discountMonths},
                          )
                        : const ZyraSourceCopy('Stay for half price?'))
                    .display(context),
                textAlign: TextAlign.center,
                style: zyraAppReadingStyle(
                  context,
                  ZyraText.smallTitle(),
                  text:
                      (offer.growth
                              ? ZyraSourceCopy(
                                  'Half price for {0} months?',
                                  arguments: {'0': offer.mode.discountMonths},
                                )
                              : const ZyraSourceCopy('Stay for half price?'))
                          .display(context),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: SizedBox(
                  width: 300,
                  child: _copy(
                    ZyraSourceCopy(
                      offer.growth
                          ? '£{0} a month for the next {1} months. After that it’s £{2} a month, as now.'
                          : 'Your next month is £{0} instead of £{1}. After that it’s £{2} a month, as now.',
                      arguments: {
                        '0': ZyraPoundsArgument(offer.fullPrice ~/ 2),
                        '1': offer.growth
                            ? offer.mode.discountMonths
                            : ZyraPoundsArgument(offer.fullPrice),
                        '2': ZyraPoundsArgument(offer.fullPrice),
                      },
                    ),
                    13,
                    center: true,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Center(
                child: SizedBox(
                  width: 300,
                  child: _copy(
                    ZyraSourceCopy(
                      offer.growth
                          ? 'A thank-you for being with us. Offered once every {0} months. Charged to your Apple ID; cancel any time in App Store.'
                          : 'A thank-you for being with us. Offered once a year. Charged to your Apple ID; cancel any time in App Store.',
                      arguments: {if (offer.growth) '0': offer.mode.waitMonths},
                    ),
                    12,
                    center: true,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _GoldAction(
                label: ZyraSourceCopy(
                  offer.growth ? 'Stay for £{0} a month' : 'Stay for £{0}',
                  arguments: {'0': ZyraPoundsArgument(offer.fullPrice ~/ 2)},
                ),
                onPressed: onStay,
              ),
              const SizedBox(height: 8),
              TextButton(
                key: const ValueKey('retention_offer_continue'),
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 12,
                  ),
                  backgroundColor: Colors.transparent,
                  foregroundColor: ZyraColors.secondaryText,
                  textStyle: ZyraText.button(size: 13),
                ),
                onPressed: ZyraTapFeedback.onTap(context, onContinue),
                child: const ZyraAppText(ZyraPlannedCopy.kec1c08b54f56),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class ZyraEidGiftPreviewPage extends StatelessWidget {
  const ZyraEidGiftPreviewPage({
    super.key,
    required this.firstName,
    required this.gift,
    this.copy,
    required this.onThanks,
  });

  final String firstName;
  final ZyraEidGiftPreview gift;
  final ZyraEidGiftCopy? copy;
  final VoidCallback onThanks;

  @override
  Widget build(BuildContext context) => _OfferPage(
    title: 'Eid Mubarak',
    center: true,
    footer: _GoldAction(
      label: const ZyraSourceCopy('Thank you'),
      onPressed: onThanks,
    ),
    children: [
      const _GiftSymbol(size: 84),
      const SizedBox(height: 18),
      ZyraAppText(
        ZyraPlannedCopy.k33ab82ec7c38,
        arguments: {"0": zyraAppArgument(context, firstName)},
        textAlign: TextAlign.center,
        style: ZyraText.bigLine(),
      ),
      const SizedBox(height: 8),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: _copy(
          const ZyraSourceCopy(
            'Thank you for being part of ZYRA. May Allah accept from you and your family.',
          ),
          13,
          center: true,
        ),
      ),
      const SizedBox(height: 22),
      _OfferCard(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              ZyraAppText(
                ZyraPlannedCopy.kedbcd83ba84d,
                style: ZyraText.label(),
              ),
              const SizedBox(height: 8),
              Text(
                copy?.title.display(context) ?? gift.title,
                textAlign: TextAlign.center,
                style: zyraAppReadingStyle(
                  context,
                  ZyraText.smallTitle(),
                  text: copy?.title.display(context) ?? gift.title,
                ),
              ),
              const SizedBox(height: 8),
              copy == null
                  ? Text(
                      gift.detail,
                      textAlign: TextAlign.center,
                      style: zyraAppReadingStyle(
                        context,
                        ZyraText.body(
                          size: 13,
                          color: ZyraColors.secondaryText,
                        ),
                        text: gift.detail,
                      ),
                    )
                  : _copy(copy!.detail, 13, center: true),
            ],
          ),
        ),
      ),
    ],
  );
}

class ZyraRamadanDrawPreviewPage extends StatefulWidget {
  const ZyraRamadanDrawPreviewPage({
    super.key,
    required this.entered,
    required this.onEnter,
  });

  final bool entered;
  final VoidCallback onEnter;

  @override
  State<ZyraRamadanDrawPreviewPage> createState() =>
      _ZyraRamadanDrawPreviewPageState();
}

class _ZyraRamadanDrawPreviewPageState
    extends State<ZyraRamadanDrawPreviewPage> {
  bool _rulesOpen = false;

  @override
  void didUpdateWidget(covariant ZyraRamadanDrawPreviewPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.entered && !oldWidget.entered) _rulesOpen = false;
  }

  @override
  Widget build(BuildContext context) => _OfferPage(
    title: 'Ramadan gift draw',
    footer: widget.entered
        ? Container(
            key: const ValueKey('preview_draw_entered'),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: ZyraColors.positiveGreen.withValues(alpha: .09),
              border: Border.all(
                color: ZyraColors.positiveGreen.withValues(alpha: .35),
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  size: 20,
                  color: ZyraColors.greenText,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ZyraAppText(
                    "You’re in. We’ll tell you on Eid al-Fitr if you’ve won. Ramadan Mubarak.",
                    style: ZyraText.mainText(),
                  ),
                ),
              ],
            ),
          )
        : _GoldAction(
            label: const ZyraSourceCopy('Enter the draw'),
            onPressed: widget.onEnter,
          ),
    children: [
      const SizedBox(height: 12),
      const _GiftSymbol(size: 76),
      const SizedBox(height: 14),
      ZyraAppText(
        ZyraPlannedCopy.k820a561c3714,
        textAlign: TextAlign.center,
        style: ZyraText.bigLine(),
      ),
      const SizedBox(height: 10),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 26),
        child: _copy(
          const ZyraSourceCopy(
            'Enter once for a chance to win {0} months of ZYRA One. Free to enter — no payment and nothing to buy.',
            arguments: {'0': 6},
          ),
          13,
          center: true,
        ),
      ),
      const SizedBox(height: 30),
      ZyraAppText(
        ZyraPlannedCopy.k6a4cc4c27d2f,
        style: ZyraText.chapterLabel(color: ZyraColors.secondaryText),
      ),
      const SizedBox(height: 10),
      _OfferCard(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 4),
          child: Column(
            children: [
              _drawStep(
                Icons.touch_app_outlined,
                const ZyraSourceCopy('Tap Enter once'),
                const ZyraSourceCopy(
                  'One entry per person. Any member can enter.',
                ),
              ),
              const Divider(height: 1, color: ZyraColors.divider),
              _drawStep(
                Icons.event_outlined,
                const ZyraSourceCopy('Winners chosen after Ramadan'),
                const ZyraSourceCopy(
                  'At random, and told in the app on Eid al-Fitr.',
                ),
              ),
              const Divider(height: 1, color: ZyraColors.divider),
              _drawStep(
                Icons.verified_user_outlined,
                const ZyraSourceCopy(
                  'Win {0} months of ZYRA One',
                  arguments: {'0': 6},
                ),
                const ZyraSourceCopy(
                  'Seeker One or Guardian One. It doesn’t renew by itself.',
                ),
              ),
            ],
          ),
        ),
      ),
      TextButton(
        key: const ValueKey('preview_draw_rules'),
        style: TextButton.styleFrom(padding: EdgeInsets.zero),
        onPressed: ZyraTapFeedback.onTap(
          context,
          () => setState(() => _rulesOpen = !_rulesOpen),
        ),
        child: Row(
          children: [
            Expanded(
              child: ZyraAppText(
                ZyraPlannedCopy.k773d6dee2ace,
                style: ZyraText.mainText(),
              ),
            ),
            _copy(ZyraSourceCopy(_rulesOpen ? 'Hide' : 'Read'), 13),
          ],
        ),
      ),
      if (_rulesOpen)
        _copy(
          const ZyraSourceCopy(
            'ZYRA (Black Umbrella Group) runs this draw. Free to enter, one entry per person, open to members aged {0} and over. Winners are chosen at random after Ramadan and must have a verified ZYRA account to claim. The prize is {1} months of Seeker One or Guardian One, with no renewal charge. Apple is not a sponsor of this draw and is not involved in it in any way.',
            arguments: {'0': 18, '1': 6},
          ),
          14,
        ),
    ],
  );

  Widget _drawStep(
    IconData icon,
    ZyraSourceCopy title,
    ZyraSourceCopy detail,
  ) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: ZyraColors.goldText, size: 19),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.display(context),
                style: zyraAppReadingStyle(
                  context,
                  ZyraText.mainText(),
                  text: title.display(context),
                ),
              ),
              const SizedBox(height: 3),
              _copy(detail, 13),
            ],
          ),
        ),
      ],
    ),
  );
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ZyraFloatingSurface(
    radius: 20,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: ZyraColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    ),
  );
}

class _OfferPage extends StatelessWidget {
  const _OfferPage({
    required this.title,
    required this.children,
    required this.footer,
    this.center = false,
  });

  final String title;
  final List<Widget> children;
  final Widget footer;
  final bool center;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 16, 20, 30),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(1, 16, 1, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ZyraDeveloperTitle(
              child: ZyraAppText(title, style: ZyraText.pageTitle()),
            ),
            const SizedBox(height: 15),
            Expanded(
              child: LayoutBuilder(
                builder: (context, space) => SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (space.maxHeight - 16).clamp(
                        0.0,
                        double.infinity,
                      ),
                    ),
                    child: Align(
                      alignment: center
                          ? const Alignment(0, .16)
                          : Alignment.topCenter,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: children,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            footer,
          ],
        ),
      ),
    ),
  );
}

class _GoldAction extends StatelessWidget {
  const _GoldAction({required this.label, required this.onPressed});

  final ZyraSourceCopy label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    // The native default style owns the enabled shadow and removes it when
    // disabled; this historical wrapper contributes no second shadow.
    decoration: const BoxDecoration(),
    child: FilledButton(
      style: ZyraButtonStyle.main(
        FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          backgroundColor: ZyraColors.ivoryTop,
          foregroundColor: ZyraColors.espresso,
          shape: const StadiumBorder(side: BorderSide.none),
          textStyle: ZyraText.button(size: 14),
        ),
      ),
      onPressed: ZyraTapFeedback.onTap(context, onPressed),
      child: Text(
        label.display(context),
        textAlign: TextAlign.center,
        style: zyraAppReadingStyle(
          context,
          const TextStyle(),
          text: label.display(context),
        ),
      ),
    ),
  );
}

class _GiftSymbol extends StatelessWidget {
  const _GiftSymbol({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: ZyraColors.journeyGold.withValues(alpha: .12),
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.redeem, size: size * .45, color: ZyraColors.goldText),
    ),
  );
}

Widget _copy(ZyraSourceCopy copy, double size, {bool center = false}) =>
    Builder(
      builder: (context) {
        final text = copy.display(context);
        return Text(
          text,
          textAlign: center ? TextAlign.center : TextAlign.start,
          style: zyraAppReadingStyle(
            context,
            ZyraText.body(size: size, color: ZyraColors.secondaryText),
            text: text,
          ),
        );
      },
    );
