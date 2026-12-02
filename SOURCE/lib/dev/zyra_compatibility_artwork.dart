import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_profile_image.dart';

/// Caller-admitted, reduced-disclosure Guardian identity. No person is loaded
/// or invented by the shared compatibility presentation.
class ZyraCompatibilityGuardian {
  const ZyraCompatibilityGuardian({
    required this.initial,
    required this.surname,
    required this.relation,
    this.main = false,
  });

  final String initial, surname, relation;
  final bool main;
}

class ZyraCompatibilityPortrait extends StatelessWidget {
  const ZyraCompatibilityPortrait({
    super.key,
    required this.size,
    this.photo,
    this.initial = '',
    this.blurred = false,
  });

  final double size;
  final String? photo;
  final String initial;
  final bool blurred;

  Widget _photo() {
    final image = photo!.startsWith('assets/')
        ? Image.asset(
            photo!,
            width: size,
            height: size,
            fit: BoxFit.cover,
            alignment: const Alignment(0, -.7),
          )
        : ZyraProfileImage(
            photo!,
            width: size,
            height: size,
            alignment: const Alignment(0, -.7),
          );
    if (!blurred) return image;
    return ImageFiltered(
      key: const ValueKey('compatibility_unverified_person_photo'),
      imageFilter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
      child: image,
    );
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ZyraColors.cardSurface,
        border: Border.all(
          color: const Color(0xFFA9792E).withValues(alpha: .75),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: ZyraColors.espresso.withValues(alpha: .12),
            offset: const Offset(0, 6),
            blurRadius: 14.72,
          ),
        ],
      ),
      child: ClipOval(
        child: photo == null || photo!.isEmpty
            ? Center(
                child: Text(
                  initial,
                  style: ZyraText.heading(size: size * .4, exempt: true),
                ),
              )
            : _photo(),
      ),
    ),
  );
}

class ZyraCompatibilityDots extends StatelessWidget {
  const ZyraCompatibilityDots({super.key});

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: SizedBox(height: 2, child: CustomPaint(painter: _Dots())),
  );
}

class _Dots extends CustomPainter {
  const _Dots();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFA9792E).withValues(alpha: .7)
      ..strokeWidth = 2;
    for (var x = 0.0; x < size.width; x += 11) {
      canvas.drawLine(
        Offset(x, 1),
        Offset((x + 6).clamp(0, size.width), 1),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _Dots oldDelegate) => false;
}
