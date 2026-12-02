import 'package:flutter/material.dart';

import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import 'zyra_tap_feedback.dart';

/// LOCK 52 §6: the caller keeps selection, route authority and its action.
class ZyraRequestTabPill extends StatelessWidget {
  const ZyraRequestTabPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.tapKey,
    this.selectedFill,
    this.semanticLabel,
    this.semanticValue,
    this.semanticsKey,
    this.child,
    this.bind,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Key? tapKey;
  // Retained for source compatibility; LOCK 52 owns the selected surface.
  final Color? selectedFill;
  final String? semanticLabel;
  final String? semanticValue;
  final Key? semanticsKey;
  final Widget? child;
  final VoidCallback Function(BuildContext, VoidCallback)? bind;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(999);
    final action =
        bind?.call(context, onTap) ?? ZyraTapFeedback.onTap(context, onTap)!;
    final style = ZyraText.helper(
      color: selected ? ZyraColors.foreground : ZyraColors.secondaryText,
    );
    return Semantics(
      key: semanticsKey,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      label: semanticLabel ?? label,
      value: semanticValue,
      onTap: action,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: ZyraColors.raisedShadows,
        ),
        child: Material(
          color: selected ? ZyraColors.solidSurface : ZyraColors.cardSurface,
          borderRadius: radius,
          child: InkWell(
            key: tapKey,
            borderRadius: radius,
            onTap: action,
            child: Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(
                  color: selected ? ZyraColors.edgeGold : ZyraColors.edgeSoft,
                ),
              ),
              alignment: Alignment.center,
              child: DefaultTextStyle(
                style: style,
                child:
                    child ??
                    Text(label, textAlign: TextAlign.center, softWrap: false),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Equal columns where labels fit; otherwise the same pills scroll sideways.
class ZyraRequestTabRow extends StatelessWidget {
  const ZyraRequestTabRow({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    this.segmentKeys = const [],
    this.badges = const [],
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final List<Key> segmentKeys;
  final List<int> badges;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width =
          (constraints.maxWidth - 6 * (labels.length - 1)) / labels.length;
      final fits = labels.every((label) {
        final painter = TextPainter(
          text: TextSpan(text: label, style: ZyraText.helper()),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final fits = painter.width + 36 <= width;
        painter.dispose();
        return fits;
      });
      Widget tab(int index) => ZyraRequestTabPill(
        label: labels[index],
        selected: selectedIndex == index,
        semanticValue: index < badges.length && badges[index] > 0
            ? '${badges[index]} unseen'
            : null,
        tapKey: index < segmentKeys.length ? segmentKeys[index] : null,
        onTap: () => onChanged(index),
      );
      final row = Row(
        mainAxisSize: fits ? MainAxisSize.max : MainAxisSize.min,
        children: [
          for (var index = 0; index < labels.length; index++) ...[
            if (index > 0) const SizedBox(width: 6),
            if (fits) Expanded(child: tab(index)) else tab(index),
          ],
        ],
      );
      return fits
          ? row
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: row,
            );
    },
  );
}
