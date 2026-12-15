import '../dev/zyra_app_copy.dart';
// Privacy indicator shown at the bottom of onboarding question content.
// Spec: Onboarding Rules & UX §SCREEN ANATOMY — Privacy indicator, and
// §PRIVACY INDICATOR — ASSIGNMENT BY QUESTION.

import 'package:flutter/material.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';

enum PrivacyLevel { public, unlock, private }

class PrivacyIndicator extends StatelessWidget {
  final PrivacyLevel level;
  final String? overrideText;
  final bool sourceCopy;
  final ZyraSourceCopy? overrideCopy;

  const PrivacyIndicator({
    super.key,
    required this.level,
    this.overrideText,
    this.sourceCopy = false,
    this.overrideCopy,
  });

  @override
  Widget build(BuildContext context) {
    late Color dot;
    late Color textColor;
    late String label;
    switch (level) {
      case PrivacyLevel.public:
        dot = ZyraColors.publicDot;
        textColor = ZyraColors.publicText;
        label = 'Shown on your profile.';
        break;
      case PrivacyLevel.unlock:
        dot = ZyraColors.unlockDot;
        textColor = ZyraColors.unlockText;
        label = 'Shown inside a mutual Journey.';
        break;
      case PrivacyLevel.private:
        dot = ZyraColors.privateDot;
        textColor = ZyraColors.privateText;
        label = 'Private. Used only by ZYRA.';
        break;
    }
    final original = overrideText ?? label;
    final shown =
        overrideCopy?.display(context) ??
        (sourceCopy && overrideText == null
            ? zyraAppCopy(context, label)
            : original);
    return Padding(
      padding: sourceCopy
          ? const EdgeInsetsDirectional.only(end: 52, top: 12, bottom: 4)
          : const EdgeInsets.only(right: 52, top: 12, bottom: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              shown,
              style: sourceCopy || overrideCopy != null
                  ? zyraAppReadingStyle(
                      context,
                      ZyraText.privacyText(color: textColor),
                      text: shown,
                    )
                  : ZyraText.privacyText(color: textColor),
            ),
          ),
        ],
      ),
    );
  }
}
