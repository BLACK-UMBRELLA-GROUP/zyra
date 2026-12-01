// LOCK 14 V9 PF-17 / Q249: the default action has ivory chrome and opaque ink.
// Geometry and semantic enabled state remain with the caller.
import 'package:flutter/material.dart';

import 'zyra_colors.dart';

class ZyraButtonStyle {
  ZyraButtonStyle._();

  static const shadows = [
    BoxShadow(
      color: Color.fromRGBO(62, 46, 30, .08),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];

  static Color fill(bool disabled) =>
      ZyraColors.ivoryTop.withValues(alpha: disabled ? .5 : 1);

  static BorderSide border(bool disabled) => BorderSide(
    color: ZyraColors.journeyGold.withValues(alpha: disabled ? .3 : .6),
  );

  static BoxDecoration decoration({
    bool disabled = false,
    double radius = 999,
  }) => BoxDecoration(
    color: fill(disabled),
    borderRadius: BorderRadius.circular(radius),
    border: Border.fromBorderSide(border(disabled)),
    boxShadow: disabled ? const [] : shadows,
  );

  static ButtonStyle defaultStyle(ButtonStyle geometry, {bool apply = true}) =>
      !apply
      ? geometry
      : geometry.copyWith(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => fill(states.contains(WidgetState.disabled)),
          ),
          foregroundColor: const WidgetStatePropertyAll(ZyraColors.espresso),
          side: WidgetStateProperty.resolveWith(
            (states) => border(states.contains(WidgetState.disabled)),
          ),
          elevation: const WidgetStatePropertyAll(0),
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          textStyle: WidgetStateProperty.resolveWith(
            (states) =>
                (geometry.textStyle?.resolve(states) ?? const TextStyle())
                    .copyWith(
                      color: ZyraColors.espresso,
                      fontWeight: FontWeight.w400,
                    ),
          ),
          backgroundBuilder: (context, states, child) {
            // A caller's semantic/brand fill overrides the theme. Its native
            // Material must remain visible instead of inheriting ivory paint.
            final explicitStyle = switch (context.widget) {
              ButtonStyleButton(:final style) => style,
              _ => null,
            };
            final explicitFill = explicitStyle?.backgroundColor?.resolve(
              states,
            );
            if (explicitFill != null &&
                explicitFill != fill(states.contains(WidgetState.disabled))) {
              return child ?? const SizedBox.shrink();
            }
            return DecoratedBox(
              decoration: ShapeDecoration(
                shape:
                    (geometry.shape?.resolve(states) ?? const StadiumBorder())
                        .copyWith(
                          side: states.contains(WidgetState.disabled)
                              ? BorderSide.none
                              : border(false),
                        ),
                // Shadows fill their own interior. Cover that area for enabled
                // controls; disabled controls have one translucent Material
                // fill below this builder and must not be painted twice.
                color: states.contains(WidgetState.disabled)
                    ? null
                    : ZyraColors.ivoryTop,
                shadows: states.contains(WidgetState.disabled)
                    ? const []
                    : shadows,
              ),
              child: child,
            );
          },
        );
}
