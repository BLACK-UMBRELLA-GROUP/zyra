import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../theme/zyra_button_style.dart';
import '../widgets/zyra_developer_title.dart';
import '../widgets/floating_nav_bar.dart';
import '../widgets/zyra_floating_surface.dart';
// LOCK13 presentation only. The shell retains every destination and gate.
import 'package:flutter/material.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_preview_spacing.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_seeker_avatar.dart';
import '../widgets/zyra_tap_feedback.dart';

class ZyraOneJourneyOptionsPage extends StatelessWidget {
  const ZyraOneJourneyOptionsPage({
    super.key,
    required this.id,
    required this.firstName,
    required this.surname,
    required this.details,
    required this.nationality,
    required this.stageNumber,
    required this.stageLabel,
    required this.photo,
    required this.onContinue,
    required this.options,
  });
  final String id, firstName, surname, details, nationality, stageLabel;
  final int stageNumber;
  final String? photo;
  final VoidCallback onContinue;
  final Widget options;

  Widget _identity(BuildContext context) => Column(
    children: [
      Container(
        key: ValueKey('journey_options_photo_$id'),
        width: 88,
        height: 88,
        padding: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: ZyraColors.journeyGold.withValues(alpha: .7),
          ),
        ),
        child: ZyraSeekerAvatar(photo: photo, size: 84, applyAvatarCrop: false),
      ),
      const SizedBox(height: 12),
      Text(
        '$firstName $surname'.trim(),
        textAlign: TextAlign.center,
        style: ZyraText.bigLine().copyWith(height: 1.2),
      ),
      const SizedBox(height: 8),
      Text(
        zyraAppCopy(
          context,
          "STAGE {0} OF {1} · {2}",
          arguments: {
            "0": zyraAppArgument(context, stageNumber),
            "1": zyraAppArgument(context, 8),
            "2": zyraAppCopy(context, stageLabel).toUpperCase(),
          },
        ),
        textAlign: TextAlign.center,
        style: ZyraText.label(color: ZyraColors.goldText).copyWith(height: 1.3),
      ),
      const SizedBox(height: 10),
      Text(
        '$details · $nationality',
        textAlign: TextAlign.center,
        style: ZyraText.body(
          size: 13,
          color: ZyraColors.mutedText,
        ).copyWith(height: 1.3),
      ),
    ],
  );

  Widget _continue(BuildContext context) => Material(
    type: MaterialType.transparency,
    borderRadius: BorderRadius.circular(999),
    child: InkWell(
      key: ValueKey('draft_journey_$id'),
      onTap: ZyraTapFeedback.onTap(context, onContinue),
      borderRadius: BorderRadius.circular(999),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 1.5),
        child: ZyraFloatingSurface(
          radius: 999,
          circle: false,
          gold: true,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            alignment: Alignment.center,
            decoration: ZyraButtonStyle.decoration(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: ZyraAppText(
                ZyraPlannedCopy.k3f72465ed8ee,
                textAlign: TextAlign.center,
                style: ZyraText.button(size: 14, color: ZyraColors.espresso),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        ZyraPreviewSpacing.pageMargin,
        16,
        ZyraPreviewSpacing.pageMargin,
        ZyraNavBarMetrics.contentBottomClearance(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ZyraDeveloperTitle(
            child: ZyraAppText(
              ZyraPlannedCopy.kfe50ed105fe4,
              style: ZyraText.pageTitle(),
            ),
          ),
          const SizedBox(height: 22),
          Expanded(
            child: SizedBox(
              key: ValueKey('journey_options_card_$id'),
              child: LayoutBuilder(
                builder: (context, bounds) {
                  final namePainter = TextPainter(
                    text: TextSpan(
                      text: '$firstName $surname'.trim(),
                      style: ZyraText.bigLine().copyWith(height: 1.2),
                    ),
                    textDirection: Directionality.of(context),
                    textScaler: MediaQuery.textScalerOf(context),
                    maxLines: 1,
                  )..layout(maxWidth: bounds.maxWidth);
                  final nameWraps = namePainter.didExceedMaxLines;
                  namePainter.dispose();
                  final reading =
                      nameWraps ||
                      MediaQuery.textScalerOf(context).scale(1) > 1 ||
                      MediaQuery.boldTextOf(context) ||
                      // The full V4 tab bar leaves 696 pt in the locked
                      // 430 × 932 default-text fixed layout.
                      bounds.maxHeight < 690 ||
                      bounds.maxWidth < 350;
                  final header = [
                    _identity(context),
                    const SizedBox(height: 12),
                    _continue(context),
                    const SizedBox(height: 12),
                  ];
                  return reading
                      ? ZyraShadowScrollView(
                          key: ValueKey('journey_options_scroll_$id'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [...header, options],
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ...header,
                            Expanded(child: options),
                          ],
                        );
                },
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
