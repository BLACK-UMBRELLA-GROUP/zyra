import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../theme/zyra_button_style.dart';
import 'package:flutter/material.dart';

import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_purchase_fine_print.dart';

/// LOCK 38 b07/b08. A detached explanation, never a payment or entitlement.
class ZyraGuardianBeforePayPreview extends StatefulWidget {
  const ZyraGuardianBeforePayPreview({
    super.key,
    required this.seekerFirstName,
    required this.canAct,
    this.onNotice,
    this.onSourceNotice,
  });

  final String seekerFirstName;
  final bool Function() canAct;
  final ValueChanged<String>? onNotice;
  final ValueChanged<ZyraSourceCopy>? onSourceNotice;

  @override
  State<ZyraGuardianBeforePayPreview> createState() =>
      _ZyraGuardianBeforePayPreviewState();
}

class _ZyraGuardianBeforePayPreviewState
    extends State<ZyraGuardianBeforePayPreview> {
  bool _understood = false;

  bool _canAct() =>
      mounted && ModalRoute.of(context)?.isCurrent == true && widget.canAct();

  void _sourceNotice(ZyraSourceCopy copy) {
    if (widget.onSourceNotice case final callback?) {
      callback(copy);
    } else if (widget.onNotice case final callback?) {
      callback(copy.original);
    } else {
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text(copy.display(context))));
    }
  }

  void _notice(String message) {
    if (widget.onNotice case final callback?) {
      callback(message);
    } else {
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Widget _card() {
    final name = widget.seekerFirstName;
    final style = ZyraText.mainText();
    return Container(
      key: const ValueKey('guardian-before-pay-card'),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: ZyraColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFECE5DA)),
        boxShadow: ZyraColors.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ZyraAppText(ZyraPlannedCopy.k7df4e94c22f9, style: style),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFE6DED3)),
          const SizedBox(height: 14),
          Text.rich(
            zyraAppRichCopy(
              context,
              '{lead} {0} chooses a Main Guardian and switches chat on or off for every other Guardian, Journey by Journey.',
              arguments: {'0': name},
              highlighted: {
                'lead': ZyraRichCopyPart(
                  '{0} decides.',
                  arguments: {'0': name},
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              },
              style: style,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFE6DED3)),
          const SizedBox(height: 14),
          Text.rich(
            zyraAppRichCopy(
              context,
              '{lead} It opens at the stages that allow it, and stops if the Journey ends or either family blocks.',
              highlighted: const {
                'lead': ZyraRichCopyPart(
                  'Chat follows the Journey.',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              },
              style: style,
            ),
          ),
        ],
      ),
    );
  }

  Widget _understandRow() => InkWell(
    key: const ValueKey('guardian-before-pay-understand'),
    onTap: () {
      if (_canAct()) setState(() => _understood = !_understood);
    },
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: _understood ? ZyraColors.goldTextFill : Colors.transparent,
              border: Border.all(
                color: _understood
                    ? ZyraColors.goldText
                    : const Color(0xFFB9B0A4),
              ),
              borderRadius: BorderRadius.circular(7),
            ),
            child: _understood
                ? const Icon(Icons.check, size: 19, color: ZyraColors.espresso)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ZyraAppText(
              ZyraPlannedCopy.k4000cfc6826d,
              arguments: {
                "0": zyraAppArgument(context, widget.seekerFirstName),
              },
              style: ZyraText.mainText(),
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [ZyraColors.ivoryTop, ZyraColors.ivoryBottom],
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, bounds) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: bounds.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ZyraAppText(
                        ZyraPlannedCopy.kc8b88fdbd5c0,
                        style: ZyraText.pageTitle(),
                      ),
                      const SizedBox(height: 22),
                      _card(),
                      const SizedBox(height: 6),
                      _understandRow(),
                      const Spacer(),
                      FilledButton(
                        key: const ValueKey('guardian-before-pay-continue'),
                        onPressed: _understood && _canAct()
                            ? () {
                                if (_canAct()) {
                                  _notice(ZyraPurchaseFinePrint.appleNotice);
                                }
                              }
                            : null,
                        style: ZyraButtonStyle.main(
                          FilledButton.styleFrom(
                            backgroundColor: ZyraColors.ivoryTop,
                            foregroundColor: ZyraColors.espresso,
                            disabledBackgroundColor: ZyraColors.ivoryTop
                                .withValues(alpha: .45),
                            disabledForegroundColor:
                                ZyraColors.strongSecondaryText,
                            minimumSize: const Size.fromHeight(50),
                            shape: const StadiumBorder(),
                          ),
                        ),
                        child: const ZyraAppText(ZyraPlannedCopy.k8a3768510305),
                      ),
                      const SizedBox(height: 8),
                      ZyraPurchaseFinePrint(
                        offer: ZyraPurchaseOffer.guardianOne,
                        onNotice: widget.onNotice,
                        onSourceNotice: _sourceNotice,
                        canAct: _canAct,
                        canRetainLegal: widget.canAct,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
