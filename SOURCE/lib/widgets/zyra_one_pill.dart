import '../dev/zyra_app_copy.dart';
import '../dev/zyra_planned_copy_keys.dart';
import 'package:flutter/material.dart';

import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';

/// LOCK 4 V5 PF-18. The caller places this seven points below the name.
class ZyraOnePill extends StatelessWidget {
  const ZyraOnePill({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: ZyraColors.journeyGold.withValues(alpha: .6)),
    ),
    child: ZyraAppText(
      ZyraPlannedCopy.k2192e8955d5e,
      style: ZyraText.body(
        size: 11,
        color: ZyraColors.goldText,
      ).copyWith(letterSpacing: 1, height: 1),
    ),
  );
}
