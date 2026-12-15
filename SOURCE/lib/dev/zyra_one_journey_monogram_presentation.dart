import 'zyra_app_copy.dart';
import '../widgets/zyra_developer_title.dart';
// Shared LOCK19 monogram; LOCK8 V7 head/card presentation. No action authority.
import 'package:flutter/material.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_floating_surface.dart';

class ZyraGoldRingMonogram extends StatelessWidget {
  const ZyraGoldRingMonogram({
    super.key,
    required this.name,
    required this.size,
    required this.fontSize,
    this.ringColor,
    this.gradient,
    this.initialColor,
    this.showRing,
    this.ringWidth = 1,
    this.guardianOne,
    this.weight = FontWeight.w200,
    this.textScaler,
    this.child,
    this.artworkOpacity = 1,
  }) : assert(artworkOpacity >= 0 && artworkOpacity <= 1);
  final String name;
  final double size, fontSize;
  final Color? ringColor;

  /// Locked sheet avatars use their own gradient and a white initial. Other
  /// surfaces retain their existing monogram paint when these are omitted.
  final Gradient? gradient;
  final Color? initialColor;
  final bool? showRing;
  final double ringWidth;

  /// A Guardian earns the ring only from a known One entitlement. Null
  /// keeps the shared decorative treatment for other kinds of artwork.
  final bool? guardianOne;
  final FontWeight weight;
  final TextScaler? textScaler;

  /// Optional outline artwork within the same shared ring geometry.
  final Widget? child;

  /// Fades decorative artwork while keeping the default reading initial opaque.
  final double artworkOpacity;
  @override
  Widget build(BuildContext context) {
    final hasGuardianRing = guardianOne == true;
    final plainGuardian = guardianOne == false;
    final initial = guardianOne == null
        ? name.characters.firstOrNull ?? ''
        : name.trim().characters.firstOrNull?.toUpperCase() ?? '?';
    final foreground =
        child ??
        Text(
          initial,
          textScaler: textScaler,
          style:
              ZyraText.heading(
                size: fontSize,
                exempt: true,
                color:
                    initialColor ??
                    (plainGuardian
                        ? ZyraColors.secondaryText
                        : ZyraColors.journeyGold),
              ).copyWith(
                fontWeight: ZyraText.minimumReadingWeight(fontSize, weight),
              ),
        );
    final monogram = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: gradient == null && plainGuardian ? ZyraColors.ivoryTop : null,
        gradient: gradient,
        border: !(showRing ?? !plainGuardian)
            ? null
            : Border.all(
                width: ringWidth,
                color:
                    ringColor ?? const Color(0xFFA9792E).withValues(alpha: .7),
              ),
      ),
      child: artworkOpacity == 1 || child != null ? foreground : null,
    );
    final artwork = plainGuardian && gradient == null
        ? ZyraFloatingSurface(circle: true, child: monogram)
        : monogram;
    final content = artworkOpacity == 1
        ? artwork
        : Stack(
            clipBehavior: Clip.none,
            children: [
              Opacity(opacity: artworkOpacity, child: artwork),
              if (child == null)
                Positioned.fill(child: Center(child: foreground)),
            ],
          );
    return hasGuardianRing
        ? Semantics(
            label: zyraAppCopy(
              context,
              "{0}, Guardian One",
              arguments: {"0": zyraAppArgument(context, name)},
            ),
            image: true,
            excludeSemantics: true,
            child: content,
          )
        : content;
  }
}

class ZyraMonogramHead extends StatelessWidget {
  const ZyraMonogramHead({
    super.key,
    required this.name,
    required this.title,
    required this.eyebrow,
    this.titleCopy,
    this.eyebrowCopy,
    this.monogramKey,
    this.portrait,
  });
  final String name, title, eyebrow;
  final ZyraSourceCopy? titleCopy, eyebrowCopy;
  final Key? monogramKey;
  final Widget? portrait;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      ZyraGoldRingMonogram(
        key: monogramKey,
        name: name,
        size: 96,
        fontSize: 44,
        ringColor: ZyraColors.journeyGold,
        weight: FontWeight.w300,
        textScaler: TextScaler.noScaling,
        child: portrait,
      ),
      const SizedBox(height: 14),
      ZyraDeveloperTitle(
        child: Text(
          titleCopy?.display(context) ?? title,
          textAlign: TextAlign.center,
          style: zyraAppReadingStyle(
            context,
            ZyraText.heading(
              size: 24,
            ).copyWith(fontWeight: FontWeight.w300, height: 1.2),
            text: titleCopy?.display(context) ?? title,
          ),
        ),
      ),
      const SizedBox(height: 8),
      Text(
        eyebrowCopy?.display(context) ?? eyebrow,
        textAlign: TextAlign.center,
        style: zyraAppReadingStyle(
          context,
          ZyraText.label().copyWith(height: 1.45),
          text: eyebrowCopy?.display(context) ?? eyebrow,
        ),
      ),
    ],
  );
}

class ZyraMonogramCard extends StatelessWidget {
  const ZyraMonogramCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 18),
  });
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => ZyraFloatingSurface(
    radius: 20,
    child: Container(
      padding: padding,
      decoration: BoxDecoration(
        color: ZyraColors.surfaceFill,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ZyraColors.surfaceBorder),
      ),
      child: child,
    ),
  );
}
