import '../dev/zyra_app_copy.dart';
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
    this.sourceCopy = false,
  });

  final String label;
  final bool sourceCopy;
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
    final shown = sourceCopy ? zyraAppCopy(context, label) : label;
    final originalStyle = ZyraText.helper(
      color: selected ? ZyraColors.foreground : ZyraColors.secondaryText,
    );
    final style = sourceCopy
        ? zyraAppReadingStyle(context, originalStyle, text: shown)
        : originalStyle;
    return Semantics(
      key: semanticsKey,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      label: semanticLabel ?? shown,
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
                    Text(shown, textAlign: TextAlign.center, softWrap: false),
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
    this.sourceCopy = false,
  });

  final List<String> labels;
  final bool sourceCopy;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final List<Key> segmentKeys;
  final List<int> badges;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width =
          (constraints.maxWidth - 6 * (labels.length - 1)) / labels.length;
      final shownLabels = sourceCopy
          ? [for (final label in labels) zyraAppCopy(context, label)]
          : labels;
      final fits = shownLabels.every((label) {
        final originalStyle = ZyraText.helper();
        final style = sourceCopy
            ? zyraAppReadingStyle(context, originalStyle, text: label)
            : originalStyle;
        final painter = TextPainter(
          text: TextSpan(text: label, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final fits = painter.width + 36 <= width;
        painter.dispose();
        return fits;
      });
      Widget tab(int index) => ZyraRequestTabPill(
        label: labels[index],
        sourceCopy: sourceCopy,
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
