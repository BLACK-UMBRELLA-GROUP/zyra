import '../dev/zyra_app_copy.dart';
import 'package:flutter/material.dart';

import '../models/zyra_compatibility_area.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';

/// One display-only row. A null band represents a locked area.
class ZyraCompatibilityAreaRow extends StatelessWidget {
  const ZyraCompatibilityAreaRow({
    super.key,
    required this.area,
    required this.band,
    this.availableWidth,
  });

  final ZyraCompatibilityArea area;
  final ZyraCompatibilityBand? band;
  final double? availableWidth;

  @override
  Widget build(BuildContext context) {
    // The reader already knows its width during intrinsic height measurement.
    final width = availableWidth;
    return width == null
        ? LayoutBuilder(
            builder: (context, constraints) =>
                _row(context, constraints.maxWidth),
          )
        : _row(context, width);
  }

  Widget _row(BuildContext context, double width) {
    return Container(
      constraints: const BoxConstraints(minHeight: 30),
      decoration: BoxDecoration(
        border: area.index == 0
            ? null
            : Border(top: BorderSide(color: ZyraColors.divider)),
      ),
      alignment: Alignment.center,
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 10),
              child: ZyraAppText(
                area.label,
                style: ZyraText.mainText().copyWith(letterSpacing: 0),
              ),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width * .48),
            child: _status(context),
          ),
        ],
      ),
    );
  }

  Widget _status(BuildContext context) {
    final value = band;
    if (value == null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.lock_outline,
            size: 13,
            color: ZyraColors.journeyGold,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: ZyraAppText(
              'Locked',
              style: _statusStyle(ZyraColors.mutedText),
            ),
          ),
        ],
      );
    }
    if (value == ZyraCompatibilityBand.notEnoughAnswers) {
      return ZyraAppText(
        value.label,
        textAlign: TextAlign.end,
        style: _statusStyle(
          ZyraColors.mutedText,
        ).copyWith(fontStyle: FontStyle.italic),
      );
    }
    final strong = value == ZyraCompatibilityBand.strong;
    final good = value == ZyraCompatibilityBand.good;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: strong ? ZyraColors.goldTextFill : ZyraColors.ivoryTop,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: strong
              ? ZyraColors.goldTextFill
              : good
              ? ZyraColors.edgeGold
              : ZyraColors.divider,
        ),
      ),
      child: ZyraAppText(
        value.label,
        textAlign: TextAlign.end,
        style: _statusStyle(good ? ZyraColors.goldText : ZyraColors.espresso),
      ),
    );
  }

  TextStyle _statusStyle(Color color) =>
      ZyraText.helper(color: color).copyWith(letterSpacing: 0);
}
