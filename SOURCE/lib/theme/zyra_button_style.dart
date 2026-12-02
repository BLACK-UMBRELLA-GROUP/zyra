// LOCK 14 V9 PF-17 / Q249: the default action has ivory chrome and opaque ink.
// Geometry and semantic enabled state remain with the caller.
import 'package:flutter/material.dart';

import 'zyra_colors.dart';
import 'zyra_text.dart';

class ZyraButtonStyle {
  ZyraButtonStyle._();

  static const double mainHeight = 52;
  static const double mainTextSize = 14;
  static const double inCardHeight = 46;
  static const double inCardTextSize = 13;

  /// Shared geometry for ordinary actions. A minimum permits wrapped labels
  /// to grow at the locked text limit without reducing their text setting.
  static ButtonStyle main([ButtonStyle? geometry]) => _job(
    geometry ?? const ButtonStyle(),
    height: mainHeight,
    textSize: mainTextSize,
  );

  static ButtonStyle inCard([ButtonStyle? geometry]) => _job(
    geometry ?? const ButtonStyle(),
    height: inCardHeight,
    textSize: inCardTextSize,
  );

  /// The same job geometry with an existing semantic/outlined treatment.
  static ButtonStyle mainWith(ButtonStyle geometry, {bool apply = true}) =>
      _job(geometry, height: mainHeight, textSize: mainTextSize, apply: apply);

  static ButtonStyle inCardWith(ButtonStyle geometry, {bool apply = true}) =>
      _job(
        geometry,
        height: inCardHeight,
        textSize: inCardTextSize,
        apply: apply,
      );

  static ButtonStyle _job(
    ButtonStyle geometry, {
    required double height,
    required double textSize,
    bool apply = true,
  }) => defaultStyle(
    geometry.copyWith(
      minimumSize: WidgetStateProperty.resolveWith(
        (states) =>
            Size(geometry.minimumSize?.resolve(states)?.width ?? 0, height),
      ),
      textStyle: WidgetStateProperty.resolveWith((states) {
        final app = ZyraText.button(size: textSize);
        return app
            .merge(geometry.textStyle?.resolve(states))
            .copyWith(fontSize: textSize, fontFamily: app.fontFamily);
      }),
    ),
    apply: apply,
  );

  // Q257(1): default actions use the LOCK52 Card shadow.
  static const shadows = ZyraColors.cardShadows;

  static Color fill(bool disabled) =>
      ZyraColors.ivoryTop.withValues(alpha: disabled ? .5 : 1);

  static BorderSide border(bool disabled) => BorderSide(
    color: disabled ? ZyraColors.edgeSoftGold : ZyraColors.edgeGold,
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
          minimumSize:
              geometry.minimumSize ??
              const WidgetStatePropertyAll(Size(0, mainHeight)),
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
          textStyle: WidgetStateProperty.resolveWith((states) {
            final appStyle = ZyraText.button();
            return appStyle
                .merge(geometry.textStyle?.resolve(states))
                .copyWith(
                  fontFamily: appStyle.fontFamily,
                  color: ZyraColors.espresso,
                  fontWeight: FontWeight.w400,
                );
          }),
          backgroundBuilder: (context, states, child) {
            // Disabled Material already owns its translucent fill and edge.
            // Painting that edge again changes the locked alpha.
            if (states.contains(WidgetState.disabled)) {
              return child ?? const SizedBox.shrink();
            }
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
                    (explicitStyle?.shape?.resolve(states) ??
                            geometry.shape?.resolve(states) ??
                            const StadiumBorder())
                        .copyWith(
                          side:
                              explicitStyle?.side?.resolve(states) ??
                              (states.contains(WidgetState.disabled)
                                  ? BorderSide.none
                                  : border(false)),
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
