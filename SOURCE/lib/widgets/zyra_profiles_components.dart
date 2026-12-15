import '../dev/zyra_app_copy.dart';
import 'zyra_floating_surface.dart';
import '../theme/zyra_button_style.dart';
// Shared current Profiles presentation. No account, permission or navigation authority.
import 'zyra_tap_feedback.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import 'zyra_invitation_label.dart';
import 'zyra_press_feedback.dart';

class ZyraProfilesDetailsContent extends StatelessWidget {
  const ZyraProfilesDetailsContent({
    super.key,
    this.surfaceKey,
    this.scrollKey,
    this.borderRadius,
    required this.children,
  });
  final Key? surfaceKey, scrollKey;
  final BorderRadius? borderRadius;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    key: surfaceKey,
    decoration: BoxDecoration(
      color: ZyraColors.cardSurface,
      borderRadius: borderRadius,
      border: Border.all(color: ZyraColors.surfaceBorder),
      boxShadow: ZyraColors.cardShadows,
    ),
    child: LayoutBuilder(
      builder: (context, constraints) => ZyraShadowScrollView(
        key: scrollKey,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
              child: Column(mainAxisSize: MainAxisSize.min, children: children),
            ),
          ),
        ),
      ),
    ),
  );
}

TextStyle zyraProfilesActionStyle({Color? color}) => ZyraText.button(
  size: 14,
  color: color,
).copyWith(fontWeight: FontWeight.w400, height: 1.25, letterSpacing: .1);

Widget zyraProfilesPill({
  required Key key,
  required String label,
  required VoidCallback? onTap,
  String? semanticLabel,
  IconData? icon,
  double iconSize = 20,
  bool primary = false,
  bool defaultAppearance = false,
  bool previewEnabledAppearance = false,
  bool? invitationSent,
  double minimumHeight = 48,
}) => Builder(
  builder: (context) => Semantics(
    button: true,
    enabled: onTap != null,
    label:
        semanticLabel ??
        (invitationSent == true
            ? zyraAppCopy(
                context,
                "{0}. Tap to cancel invitation",
                arguments: {'0': label},
              )
            : label),
    onTap: ZyraTapFeedback.onTap(context, onTap),
    excludeSemantics: true,
    child: ZyraPressFeedback(
      enabled: primary && onTap != null,
      child: _ProfilesPillSurface(
        defaultAppearance:
            defaultAppearance || (primary && invitationSent != true),
        disabled: onTap == null,
        child: Material(
          color: defaultAppearance || (primary && invitationSent != true)
              ? ZyraButtonStyle.fill(onTap == null)
              : ZyraColors.surfaceFill,
          borderRadius: BorderRadius.circular(999),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: defaultAppearance || (primary && invitationSent != true)
                    ? ZyraButtonStyle.border(onTap == null).color
                    : primary
                    ? ZyraColors.journeyGold.withValues(
                        alpha: invitationSent == true ? .85 : .55,
                      )
                    : ZyraColors.surfaceBorder,
              ),
            ),
            child: InkWell(
              key: key,
              onTap: ZyraTapFeedback.onTap(context, onTap),
              excludeFromSemantics: true,
              borderRadius: BorderRadius.circular(999),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: 48,
                  minHeight: minimumHeight,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: icon == null ? 10 : 8,
                    vertical: 8,
                  ),
                  child: Center(
                    child: icon == null
                        ? invitationSent != null
                              ? ZyraInvitationLabel(
                                  label: label,
                                  sent: invitationSent,
                                  style: zyraProfilesActionStyle(
                                    color: ZyraColors.espresso,
                                  ),
                                )
                              : Text(
                                  label,
                                  textAlign: TextAlign.center,
                                  style:
                                      defaultAppearance ||
                                          (primary && invitationSent != true)
                                      ? zyraProfilesActionStyle(
                                          color: ZyraColors.espresso,
                                        )
                                      : primary
                                      ? zyraProfilesActionStyle(
                                          color: ZyraColors.ink(
                                            onTap == null &&
                                                    !previewEnabledAppearance
                                                ? .34
                                                : .90,
                                          ),
                                        )
                                      : ZyraText.button(
                                          size: 13,
                                          color: ZyraColors.ink(
                                            onTap == null &&
                                                    !previewEnabledAppearance
                                                ? .34
                                                : .90,
                                          ),
                                        ),
                                )
                        : Icon(
                            icon,
                            size: iconSize,
                            color: onTap == null && !previewEnabledAppearance
                                ? ZyraColors.ink(.34)
                                : ZyraColors.journeyGold,
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

/// PF-17 shares opaque labels and fades disabled chrome only.
class _ProfilesPillSurface extends StatelessWidget {
  const _ProfilesPillSurface({
    required this.defaultAppearance,
    required this.disabled,
    required this.child,
  });
  final bool defaultAppearance, disabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Keep this wrapper and its child path stable when an invitation changes
    // state. Replacing the wrapper would discard the label's outgoing frame.
    // Sent controls retain the existing nested floating-surface suppression.
    final nestedSurface =
        context.findAncestorWidgetOfExactType<ZyraFloatingSurface>() != null;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        boxShadow: defaultAppearance
            ? disabled
                  ? const []
                  : ZyraButtonStyle.shadows
            : nestedSurface
            ? const []
            : ZyraFloatingSurface.standardShadows,
      ),
      child: child,
    );
  }
}

class ZyraProfilesBottomRow extends StatelessWidget {
  const ZyraProfilesBottomRow({
    super.key,
    required this.previous,
    required this.action,
    required this.next,
  });
  final Widget previous, action, next;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(width: 50, child: previous),
      const SizedBox(width: 8),
      Expanded(child: action),
      const SizedBox(width: 8),
      SizedBox(width: 72, child: next),
    ],
  );
}

/// LOCK 7 presentation only. Owners retain all request and navigation authority.
class ZyraProfilesRequestRow extends StatelessWidget {
  const ZyraProfilesRequestRow({
    super.key,
    required this.actionKey,
    required this.label,
    required this.labels,
    required this.sent,
    required this.onPrevious,
    required this.onRequest,
    required this.onNext,
    this.semanticLabel,
    this.previousLabel = 'Previous profile · no decision',
    this.nextLabel = 'Next profile · no decision',
    this.previousKey = const ValueKey('concept_previous_profile'),
    this.nextKey = const ValueKey('concept_next_profile'),
  });

  final Key actionKey;
  final String label;
  final List<String> labels;
  final String? semanticLabel;
  final String previousLabel, nextLabel;
  final Key previousKey, nextKey;
  final bool sent;
  final VoidCallback? onPrevious, onRequest, onNext;

  static const arrowWidth = 68.0;

  static double heightFor(
    BuildContext context,
    double width,
    List<String> labels,
  ) {
    var height = 56.0;
    for (final label in labels) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: zyraProfilesActionStyle()),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: math.max(1, width - 2 * arrowWidth));
      height = math.max(height, painter.height + 18);
      painter.dispose();
    }
    return height;
  }

  Widget _button({
    required Key key,
    required String label,
    required VoidCallback? onTap,
    required Widget child,
    bool primary = false,
  }) => Builder(
    builder: (context) => Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      onTap: ZyraTapFeedback.onTap(context, onTap),
      excludeSemantics: true,
      child: ZyraPressFeedback(
        enabled: primary && onTap != null,
        child: InkWell(
          key: key,
          onTap: ZyraTapFeedback.onTap(context, onTap),
          excludeFromSemantics: true,
          child: Center(child: child),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SizedBox(
      height: heightFor(context, constraints.maxWidth, labels),
      child: ZyraFloatingSurface(
        radius: 999,
        circle: false,
        gold: false,
        child: Material(
          key: const ValueKey('concept_request_row_surface'),
          color: ZyraColors.surfaceFill,
          borderRadius: BorderRadius.circular(999),
          clipBehavior: Clip.antiAlias,
          child: Container(
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: ZyraColors.journeyGold.withValues(alpha: sent ? 1 : .6),
              ),
            ),
            child: Stack(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: arrowWidth,
                      child: _button(
                        key: previousKey,
                        label: previousLabel,
                        onTap: onPrevious,
                        child: Icon(
                          Icons.chevron_left,
                          size: 24,
                          color: onPrevious == null
                              ? ZyraColors.ink(.28)
                              : ZyraColors.journeyGold,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _button(
                        key: actionKey,
                        label: semanticLabel ?? label,
                        onTap: onRequest,
                        primary: true,
                        child: ZyraInvitationLabel(
                          label: label,
                          sent: sent,
                          style: zyraProfilesActionStyle(
                            color: ZyraColors.espresso,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: arrowWidth,
                      child: _button(
                        key: nextKey,
                        label: nextLabel,
                        onTap: onNext,
                        child: Icon(
                          Icons.chevron_right,
                          size: 24,
                          color: onNext == null
                              ? ZyraColors.ink(.28)
                              : ZyraColors.journeyGold,
                        ),
                      ),
                    ),
                  ],
                ),
                for (final left in [true, false])
                  Positioned(
                    left: left ? arrowWidth : null,
                    right: left ? null : arrowWidth,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: SizedBox(
                        width: 1,
                        height: 28,
                        child: ColoredBox(color: ZyraColors.surfaceBorder),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// LOCK18 V2 page marks: 30x6 active pill, 6x6 dots and a six-point gap.
/// Callers supply item selection and its admission guard; this owns no authority.
class ZyraProfilesDots extends StatelessWidget {
  const ZyraProfilesDots({
    super.key,
    required this.count,
    required this.index,
    required this.dotKey,
    this.activeWidth = 30,
    this.activeColor,
    this.inactiveColor,
    this.size = 6,
    this.lift = 0,
    this.targetHeight = 24,
    this.onSelected,
    this.canAct,
    this.canSelect,
    this.itemLabel,
    this.targetKey,
    this.exposeSemanticAction = false,
  });
  final int count, index;
  final Key Function(int) dotKey;
  final double activeWidth, size, lift, targetHeight;
  final Color? activeColor, inactiveColor;
  final ValueChanged<int>? onSelected;
  final bool Function()? canAct;
  final bool Function()? canSelect;
  final String Function(int)? itemLabel;
  final Key Function(int)? targetKey;
  final bool exposeSemanticAction;
  @override
  Widget build(BuildContext context) {
    final select = onSelected;
    final admitted = canAct;
    final feedback = context
        .dependOnInheritedWidgetOfExactType<ZyraTapFeedback>();
    var revoked = false;
    bool current() {
      if (revoked) return false;
      if (!context.mounted ||
          !identical(context.widget, this) ||
          (admitted != null && !admitted()) ||
          (feedback != null && !feedback.canAct())) {
        revoked = true;
        return false;
      }
      return true;
    }

    Widget dot(int i) {
      final feedbackAction = select == null
          ? null
          : ZyraTapFeedback.onTap(context, () => select(i), canAct: current);
      void action() {
        if (canSelect?.call() ?? true) feedbackAction?.call();
      }

      return Semantics(
        button: select != null,
        selected: i == index,
        label:
            itemLabel?.call(i) ??
            zyraAppCopy(
              context,
              "Page {0} of {1}",
              arguments: {
                '0': zyraAppArgument(context, i + 1),
                '1': zyraAppArgument(context, count),
              },
            ),
        excludeSemantics: true,
        onTap: exposeSemanticAction && feedbackAction != null ? action : null,
        child: FocusableActionDetector(
          enabled: feedbackAction != null,
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          },
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                action();
                return null;
              },
            ),
          },
          child: GestureDetector(
            key: targetKey?.call(i),
            behavior: HitTestBehavior.opaque,
            onTap: feedbackAction != null ? action : null,
            child: Container(
              height: targetHeight,
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Center(
                child: Transform.translate(
                  offset: Offset(0, lift),
                  child: AnimatedContainer(
                    key: dotKey(i),
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    width: i == index ? activeWidth : size,
                    height: size,
                    decoration: BoxDecoration(
                      color: i == index
                          ? activeColor ?? ZyraColors.journeyGold
                          : inactiveColor ?? ZyraColors.ink(.35),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final dots = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [for (var i = 0; i < count; i++) dot(i)],
    );
    return select == null
        ? IgnorePointer(child: ExcludeSemantics(child: dots))
        : dots;
  }
}
