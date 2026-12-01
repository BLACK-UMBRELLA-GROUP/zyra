import '../theme/zyra_button_style.dart';
import 'zyra_tap_feedback.dart';
import 'package:flutter/material.dart';

import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';

/// Premium actions keep their existing icon, busy state and action ownership.
/// LOCK 14 V9 PF-17 applies the same default ivory chrome as ordinary actions.
class ZyraGoldActionPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool busy;
  final String busyLabel;
  final bool showTrailingChevron;

  const ZyraGoldActionPill({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.busy = false,
    this.busyLabel = 'Unlocking…',
    this.showTrailingChevron = true,
  });

  bool get _enabled => onPressed != null && !busy;

  @override
  Widget build(BuildContext context) {
    final foreground = ZyraColors.foreground;
    final gold = ZyraColors.espresso;
    const radius = BorderRadius.all(Radius.circular(999));

    return Semantics(
      button: true,
      enabled: _enabled,
      label: busy ? busyLabel : label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: _enabled ? ZyraButtonStyle.shadows : const [],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: radius,
              color: ZyraButtonStyle.fill(!_enabled),
              border: Border.fromBorderSide(ZyraButtonStyle.border(!_enabled)),
            ),
            child: InkWell(
              borderRadius: radius,
              onTap: ZyraTapFeedback.onTap(
                context,
                _enabled ? onPressed : null,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 10,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Padding(
                        // Keep the centred label clear of the trailing action
                        // at large accessibility text sizes. Equal left/right
                        // space preserves optical centring.
                        padding: EdgeInsets.symmetric(
                          horizontal: showTrailingChevron && !busy ? 28 : 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (busy)
                              SizedBox(
                                width: 17,
                                height: 17,
                                child: CircularProgressIndicator(
                                  strokeWidth: 1.7,
                                  color: gold,
                                ),
                              )
                            else
                              Icon(icon, size: 17, color: gold),
                            const SizedBox(width: 9),
                            Flexible(
                              child: Text(
                                busy ? busyLabel : label,
                                softWrap: true,
                                textAlign: TextAlign.center,
                                style: ZyraText.button(
                                  size: 14,
                                  color: foreground,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (showTrailingChevron && !busy)
                        Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: gold.withValues(alpha: 0.12),
                            ),
                            child: Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: gold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
