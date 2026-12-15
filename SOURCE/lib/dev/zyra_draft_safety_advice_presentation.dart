import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../widgets/zyra_developer_title.dart';
// LOCK22 V5/V6: local Seeker and Guardian advice. Navigation and account authority stay in the host.
import 'package:flutter/material.dart';

import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_floating_surface.dart';
import '../widgets/zyra_tap_feedback.dart';
import '../widgets/zyra_info_row.dart';

class ZyraDraftSafetyAdvicePresentation extends StatelessWidget {
  const ZyraDraftSafetyAdvicePresentation({
    super.key,
    required this.onReport,
    required this.onHelp,
    required this.canAct,
    this.guardian = false,
  });

  final bool guardian;
  final VoidCallback onReport, onHelp;
  final bool Function() canAct;

  static const _tips = [
    (
      Icons.groups,
      'Keep your family close',
      'Your Main Guardian is part of every Journey. Talk to your Guardians before you meet anyone.',
    ),
    (
      Icons.place,
      'Meet safely',
      'Meet in a public place, with a Guardian or family member there. Tell someone where you are going.',
    ),
    (
      Icons.payments,
      'Never send money',
      'No one on ZYRA should ask you for money, gifts or bank details. If they do, report them.',
    ),
    (
      Icons.lock_outline,
      'Protect your details',
      'Keep your address, workplace and finances private until you have met the family and feel sure.',
    ),
    (
      Icons.visibility_off_outlined,
      'Trust how you feel',
      'If something feels wrong, you can end a Journey, hide or block at any time. They are not told why.',
    ),
  ];

  static const _guardianTips = [
    (
      Icons.groups,
      "Support, don't decide",
      'You are part of every Journey a Seeker you support begins. They choose whether to continue; share your view in the Guardian Circle.',
    ),
    (
      Icons.place,
      'Be there when they meet',
      'First meetings should be in a public place, with you or another family member present.',
    ),
    (
      Icons.payments,
      'Never send money',
      'No one on ZYRA should ask you or the Seeker for money, gifts or bank details. If they do, report them.',
    ),
    (
      Icons.lock_outline,
      'Protect family details',
      'Keep your home address, work and family finances private until both families have met and feel sure.',
    ),
    (
      Icons.outlined_flag,
      'Speak up early',
      'If something worries you, talk to the Seeker first, and report the profile if you need to.',
    ),
  ];

  @override
  Widget build(BuildContext context) => SafeArea(
    child: LayoutBuilder(
      builder: (context, bounds) {
        // Fit Guardian's longer copy above the home indicator by reclaiming
        // lower whitespace on short viewports. x07's spacing stays unchanged.
        final compact = guardian && bounds.maxHeight < 860;
        return ZyraShadowScrollView(
          key: const ValueKey('draft_safety_advice_scroll'),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ZyraDeveloperTitle(
                child: ZyraAppText(
                  ZyraPlannedCopy.kdee10f271023,
                  style: ZyraText.pageTitle(),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Container(
                  key: const ValueKey('draft_safety_advice_monogram'),
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFA9792E).withValues(alpha: .7),
                    ),
                  ),
                  child: const ExcludeSemantics(
                    child: Icon(
                      Icons.health_and_safety,
                      color: ZyraColors.journeyGold,
                      size: 34,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ZyraAppText(
                guardian
                    ? 'Support a safe Journey'
                    : 'Stay safe on your Journey',
                textAlign: TextAlign.center,
                style: ZyraText.bigLine(),
              ),
              const SizedBox(height: 4),
              ZyraAppText(
                guardian ? 'ZYRA SAFETY · GUARDIANS' : 'ZYRA SAFETY',
                textAlign: TextAlign.center,
                style: ZyraText.label(),
              ),
              const SizedBox(height: 12),
              _card([
                for (final (icon, title, copy)
                    in (guardian ? _guardianTips : _tips))
                  ZyraInfoRow(
                    sourceCopy: true,
                    icon: icon,
                    title: title,
                    copy: copy,
                  ),
              ]),
              SizedBox(height: compact ? 8 : 16),
              _card([
                ZyraInfoRow(
                  sourceCopy: true,
                  key: const ValueKey('draft_safety_advice_report'),
                  icon: Icons.outlined_flag,
                  title: ZyraPlannedCopy.ka0ef30d81e30,
                  copy: ZyraPlannedCopy.k3755b7e4c8be,
                  onTap: ZyraTapFeedback.onTap(
                    context,
                    onReport,
                    canAct: canAct,
                  ),
                ),
                ZyraInfoRow(
                  sourceCopy: true,
                  key: const ValueKey('draft_safety_advice_help'),
                  icon: Icons.help_outline,
                  title: ZyraPlannedCopy.k7a34ff85344e,
                  onTap: ZyraTapFeedback.onTap(context, onHelp, canAct: canAct),
                ),
              ]),
              SizedBox(height: compact ? 6 : 14),
              ZyraAppText(
                "In danger right now? Call your local emergency number ({0} in the UK).",
                arguments: {"0": zyraAppArgument(context, 999)},
                key: const ValueKey('draft_safety_advice_emergency'),
                textAlign: TextAlign.center,
                style: ZyraText.subtext(
                  size: 12,
                  color: ZyraColors.secondaryStrong,
                ).copyWith(height: 1.4),
              ),
            ],
          ),
        );
      },
    ),
  );

  Widget _card(List<Widget> rows) => ZyraFloatingSurface(
    radius: 20,
    child: Container(
      decoration: BoxDecoration(
        color: ZyraColors.surfaceFill,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ZyraColors.surfaceBorder),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.only(left: 54, right: 16),
                child: Divider(height: 1, color: ZyraColors.divider),
              ),
            rows[i],
          ],
        ],
      ),
    ),
  );
}
