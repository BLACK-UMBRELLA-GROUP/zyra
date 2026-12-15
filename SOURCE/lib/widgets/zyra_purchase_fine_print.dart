import 'package:flutter/material.dart';
import '../dev/zyra_app_copy.dart';
import '../dev/zyra_planned_copy_keys.dart';

import '../data/zyra_membership_catalog.dart';
import '../dev/zyra_legal_preview_content.dart';
import '../dev/zyra_legal_reader_preview.dart';
import '../theme/zyra_text.dart';
import '../theme/zyra_colors.dart';

/// LOCK 38 purchase disclosure for the detached Founder preview.
///
/// Prices come from the catalogue. LOCK 51 links open the local sample reader.
enum ZyraPurchaseOffer {
  seekerOne,
  guardianOne,
  seekerBasic,
  compatibilityUnlocks,
  zyraFamily,
}

class ZyraPurchaseFinePrint extends StatelessWidget {
  const ZyraPurchaseFinePrint({
    super.key,
    required this.offer,
    this.familyMonthlyPence,
    this.onNotice,
    this.onSourceNotice,
    this.canAct,
    this.disclosureColor,
    this.canRetainLegal,
    this.onLegalReturn,
    this.signupLegal = false,
  }) : assert(
         offer != ZyraPurchaseOffer.zyraFamily || familyMonthlyPence != null,
       );

  final ZyraPurchaseOffer offer;
  final int? familyMonthlyPence;
  final ValueChanged<String>? onNotice;
  final ValueChanged<ZyraSourceCopy>? onSourceNotice;
  final bool Function()? canAct;

  /// Q241 opt-in for the actual Basic comparison paragraph only.
  final Color? disclosureColor;

  final bool Function()? canRetainLegal;
  final VoidCallback? onLegalReturn;
  final bool signupLegal;

  static const restoreNotice =
      'ZYRA checks your Apple ID for earlier purchases.';
  static const appleNotice = "Apple's subscription sheet opens here.";

  static ZyraSourceCopy sourceCopyFor(
    ZyraPurchaseOffer offer, {
    int? familyMonthlyPence,
  }) => switch (offer) {
    ZyraPurchaseOffer.seekerOne => const ZyraSourceCopy(
      '{0} days free, then £{1} a month, renewing monthly until you cancel. Cancel at least {2} hours before it renews, in Apple settings. One free trial per person.',
      arguments: {
        '0': 14,
        '1': ZyraPoundsArgument(ZyraMembershipCatalog.seekerOneMonthlyPence),
        '2': 24,
      },
    ),
    ZyraPurchaseOffer.guardianOne => const ZyraSourceCopy(
      '{0} days free, then £{1} a month, renewing monthly until you cancel. Cancel at least {2} hours before it renews, in Apple settings. One free trial per person.',
      arguments: {
        '0': 14,
        '1': ZyraPoundsArgument(ZyraMembershipCatalog.guardianOneMonthlyPence),
        '2': 24,
      },
    ),
    ZyraPurchaseOffer.seekerBasic => const ZyraSourceCopy(
      'One payment of £{0}, charged to your Apple ID. Not a subscription.',
      arguments: {
        '0': ZyraPoundsArgument(ZyraMembershipCatalog.basicJoiningPence),
      },
    ),
    ZyraPurchaseOffer.compatibilityUnlocks => const ZyraSourceCopy(
      'Charged once to your Apple ID. Not a subscription.',
    ),
    ZyraPurchaseOffer.zyraFamily => ZyraSourceCopy(
      '£{0} a month, renewing monthly until you cancel. Cancel at least {1} hours before it renews, in Apple settings.',
      arguments: {'0': ZyraPoundsArgument(familyMonthlyPence!), '1': 24},
    ),
  };

  static String copyFor(ZyraPurchaseOffer offer, {int? familyMonthlyPence}) =>
      sourceCopyFor(offer, familyMonthlyPence: familyMonthlyPence).original;

  void _notice(BuildContext context, ZyraSourceCopy copy) {
    if (onSourceNotice case final callback?) {
      callback(copy);
      return;
    }
    final message = copy.original;
    if (onNotice case final callback?) {
      callback(message);
    } else {
      final shown = copy.display(context);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            shown,
            style: zyraAppReadingStyle(context, const TextStyle(), text: shown),
          ),
        ),
      );
    }
  }

  void _legal(BuildContext context, ZyraLegalPreviewDocument document) {
    openZyraLegalReader(
      context,
      document,
      canOpen: canAct ?? _allowedWhenUnscoped,
      canRetain: canRetainLegal ?? canAct ?? _allowedWhenUnscoped,
      signup: signupLegal,
      onReturn: onLegalReturn,
    );
  }

  static bool _allowedWhenUnscoped() => true;

  Widget _link(BuildContext context, String label, VoidCallback onTap) =>
      TextButton(
        key: ValueKey('purchase-${label.toLowerCase().replaceAll(' ', '-')}'),
        onPressed: () {
          if (canAct?.call() ?? true) onTap();
        },
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFF845F24),
          minimumSize: const Size(0, 44),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: const EdgeInsets.symmetric(horizontal: 6),
        ),
        child: ZyraAppText(
          label,
          style: ZyraText.body(size: 12, color: const Color(0xFF845F24)),
        ),
      );

  Widget _separator() =>
      Text('·', style: ZyraText.body(size: 12, color: const Color(0xFF845F24)));

  Widget _linkWithSeparator(
    BuildContext context,
    String label,
    VoidCallback onTap,
  ) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _separator(),
      const SizedBox(width: 2),
      Flexible(child: _link(context, label, onTap)),
    ],
  );

  Widget _disclosure(BuildContext context) {
    final shown = sourceCopyFor(
      offer,
      familyMonthlyPence: familyMonthlyPence,
    ).display(context);
    return Text(
      shown,
      textAlign: TextAlign.center,
      style: zyraAppReadingStyle(
        context,
        ZyraText.body(
          size: 12,
          color:
              disclosureColor ??
              (offer == ZyraPurchaseOffer.compatibilityUnlocks
                  ? ZyraColors.espresso
                  : ZyraColors.secondaryText),
        ),
        text: shown,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    key: ValueKey('purchase-fine-print-${offer.name}'),
    mainAxisSize: MainAxisSize.min,
    children: [
      _disclosure(context),
      const SizedBox(height: 4),
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 2,
        children: [
          _link(
            context,
            'Terms of use',
            () => _legal(context, ZyraLegalPreviewDocument.terms),
          ),
          _linkWithSeparator(
            context,
            'Privacy policy',
            () => _legal(context, ZyraLegalPreviewDocument.privacy),
          ),
          if (offer != ZyraPurchaseOffer.compatibilityUnlocks) ...[
            _linkWithSeparator(
              context,
              'Restore purchases',
              () => _notice(
                context,
                const ZyraSourceCopy(ZyraPlannedCopy.k8a02cafd4c70),
              ),
            ),
          ],
        ],
      ),
    ],
  );
}
