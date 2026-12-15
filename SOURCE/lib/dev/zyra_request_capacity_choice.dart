import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../widgets/zyra_developer_title.dart';
import '../widgets/zyra_floating_surface.dart';
import '../widgets/zyra_tap_feedback.dart';
import 'package:flutter/material.dart';

import '../theme/zyra_card_metrics.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';

/// Caller-owned display facts. A portrait, when present, is prepared by the
/// caller; this presenter never looks up a member or loads an image itself.
class ZyraRequestCapacityItem {
  const ZyraRequestCapacityItem({
    required this.id,
    required this.name,
    this.subtitle,
    this.subtitleCopy,
    this.nameCopy,
    this.portrait,
  });

  final String id;
  final String name;
  final ZyraSourceCopy? nameCopy;
  final String? subtitle;
  final ZyraSourceCopy? subtitleCopy;
  final Widget? portrait;
}

/// Passive full-capacity choice. Selection and continuation are callbacks,
/// not authority to end a Journey, accept a request or change membership.
class ZyraRequestCapacityChoice extends StatelessWidget {
  const ZyraRequestCapacityChoice({
    super.key,
    required this.firstName,
    required this.capacity,
    required this.items,
    required this.onSelected,
    required this.onCancel,
    this.selectedId,
    this.onContinue,
    this.holdEnding = false,
    this.acceptedSent = false,
  });

  final String firstName;
  final bool holdEnding, acceptedSent;
  final int capacity;
  final List<ZyraRequestCapacityItem> items;
  final String? selectedId;
  final ValueChanged<String> onSelected;
  final VoidCallback? onContinue;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final canContinue =
        onContinue != null &&
        selectedId != null &&
        items.any((item) => item.id == selectedId);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        key: const ValueKey('request_capacity_choice'),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.maxHeight.isFinite
                ? constraints.maxHeight
                : 0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    value: zyraAppCopy(
                      context,
                      capacity == 1
                          ? '{0} Journey place in use'
                          : '{0} Journey places in use',
                      arguments: {'0': zyraAppArgument(context, capacity)},
                    ),
                    child: ZyraDeveloperTitle(
                      child: Text(
                        acceptedSent
                            ? zyraAppCopy(
                                context,
                                "{0} accepted your request.",
                                arguments: {
                                  "0": zyraAppArgument(context, firstName),
                                },
                              )
                            : zyraAppCopy(
                                context,
                                'Your Journey places are full.',
                              ),
                        style: ZyraText.title(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    acceptedSent
                        ? zyraAppCopy(
                            context,
                            "Your Journey places are full. Choose a Journey to end to begin with {0}, or keep your Journeys and let the request go.",
                            arguments: {
                              "0": zyraAppArgument(context, firstName),
                            },
                          )
                        : holdEnding
                        ? zyraAppCopy(
                            context,
                            "Choose which Journey would end to begin with {0}. Nothing ends until {1} confirms too.",
                            arguments: {
                              "0": zyraAppArgument(context, firstName),
                              "1": zyraAppArgument(context, firstName),
                            },
                          )
                        : zyraAppCopy(
                            context,
                            "Choose a Journey to end before beginning with {0}, or keep your Journeys and leave the request for now.",
                            arguments: {
                              "0": zyraAppArgument(context, firstName),
                            },
                          ),
                    style: ZyraText.helper().copyWith(height: 1.4),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var index = 0; index < items.length; index++) ...[
                      if (index > 0)
                        const SizedBox(height: ZyraCardMetrics.spacing),
                      _CapacityRow(
                        item: items[index],
                        selected: items[index].id == selectedId,
                        onSelected: onSelected,
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ZyraFloatingSurface(
                    radius: 999,
                    child: OutlinedButton(
                      key: const ValueKey('request_capacity_continue'),
                      onPressed: ZyraTapFeedback.onTap(
                        context,
                        canContinue ? onContinue : null,
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 52),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        foregroundColor: ZyraColors.goldText,
                        disabledForegroundColor: ZyraColors.ink(.4),
                        backgroundColor: canContinue
                            ? ZyraColors.journeyGold.withValues(alpha: .08)
                            : Colors.transparent,
                        side: BorderSide(
                          color: canContinue
                              ? ZyraColors.journeyGold.withValues(alpha: .75)
                              : ZyraColors.surfaceBorder,
                        ),
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        acceptedSent
                            ? zyraAppCopy(
                                context,
                                "End & begin with {0}",
                                arguments: {
                                  "0": zyraAppArgument(context, firstName),
                                },
                              )
                            : holdEnding
                            ? zyraAppCopy(context, 'Accept request')
                            : zyraAppCopy(context, 'End & accept request'),
                        textAlign: TextAlign.center,
                        style: ZyraText.button(
                          size: 14,
                          color: canContinue
                              ? ZyraColors.goldText
                              : ZyraColors.secondaryStrong,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      key: const ValueKey('request_capacity_cancel'),
                      onPressed: ZyraTapFeedback.onTap(context, onCancel),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 44),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        foregroundColor: ZyraColors.foregroundSecondary,
                      ),
                      child: ZyraAppText(
                        ZyraPlannedCopy.k22581075c32d,
                        style: ZyraText.button(
                          size: 13,
                          color: ZyraColors.foregroundSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CapacityRow extends StatelessWidget {
  const _CapacityRow({
    required this.item,
    required this.selected,
    required this.onSelected,
  });

  final ZyraRequestCapacityItem item;
  final bool selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final shownName = item.nameCopy?.display(context) ?? item.name;
    final subtitle = (item.subtitleCopy?.display(context) ?? item.subtitle)
        ?.trim();
    final radius = BorderRadius.circular(ZyraCardMetrics.cardRadius);
    void select() => onSelected(item.id);
    return Semantics(
      key: ValueKey('request_capacity_journey_${item.id}'),
      label: shownName,
      value: subtitle,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      onTap: ZyraTapFeedback.onTap(context, select),
      excludeSemantics: true,
      child: ZyraFloatingSurface(
        radius: 20,
        child: Material(
          color: ZyraColors.surfaceFill,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: selected
                  ? ZyraColors.journeyGold
                  : ZyraColors.surfaceBorder,
              width: selected ? 1.4 : .8,
            ),
          ),
          child: InkWell(
            onTap: ZyraTapFeedback.onTap(context, select),
            borderRadius: radius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.all(ZyraCardMetrics.padding),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(
                        ZyraCardMetrics.thumbRadius,
                      ),
                      child: SizedBox(
                        width: ZyraCardMetrics.thumb,
                        height: ZyraCardMetrics.thumb,
                        child:
                            item.portrait ??
                            ColoredBox(
                              color: ZyraColors.ivoryTop,
                              child: Icon(
                                Icons.person_outline,
                                size: 24,
                                color: ZyraColors.ink(.6),
                              ),
                            ),
                      ),
                    ),
                    const SizedBox(width: ZyraCardMetrics.gap),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            shownName,
                            style: ZyraText.smallTitle(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            semanticsLabel: shownName,
                          ),
                          if (subtitle != null && subtitle.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              style: zyraAppReadingStyle(
                                context,
                                ZyraText.helper(),
                                text: subtitle,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      size: 20,
                      color: selected
                          ? ZyraColors.journeyGold
                          : ZyraColors.ink(.5),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
