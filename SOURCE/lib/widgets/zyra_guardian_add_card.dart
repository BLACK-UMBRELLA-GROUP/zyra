import '../dev/zyra_app_copy.dart';
import '../dev/zyra_planned_copy_keys.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/zyra_guardian_capacity.dart';
import '../data/zyra_seeker_plan_limits.dart';
import '../theme/zyra_motion.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import 'zyra_floating_surface.dart';
import 'zyra_press_feedback.dart';

/// LOCK 19 Add a Guardian card, including the V7 Seeker Basic places.
class ZyraGuardianAddCard extends StatelessWidget {
  const ZyraGuardianAddCard({
    super.key,
    this.basicCapacity,
    this.onAdd,
    this.onUpgrade,
    this.allowContentScroll = false,
    this.verifyFirst = false,
  });

  final ZyraGuardianCapacity? basicCapacity;
  final VoidCallback? onAdd;
  final VoidCallback? onUpgrade;
  final bool allowContentScroll;
  final bool verifyFirst;

  @override
  Widget build(BuildContext context) => ZyraFloatingSurface(
    radius: 26,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: ZyraColors.cardSurface,
        border: Border.all(color: ZyraColors.surfaceBorder),
        borderRadius: BorderRadius.circular(26),
      ),
      child: _content(context),
    ),
  );
  Widget _content(BuildContext context) {
    final capacity = basicCapacity;
    final basicUsed = capacity?.basicPlaceUsed;
    final detail = verifyFirst
        ? zyraAppCopy(
            context,
            'Verify your identity first. Guardians only link to verified members.',
          )
        : capacity == null
        ? zyraAppCopy(
            context,
            'Share your ZYRA Code, or scan theirs. You choose who joins.',
          )
        : basicUsed == true
        ? zyraAppCopy(context, ZyraGuardianCapacity.basicLimitMessage)
        : zyraAppCopy(
            context,
            '{0} of {1} Guardians. One Guardian can be on Guardian Basic; the rest need Guardian One.',
            arguments: {
              '0': zyraAppArgument(context, capacity.linkedGuardianCount),
              '1': zyraAppArgument(
                context,
                ZyraSeekerPlanLimits.maxLinkedGuardians,
              ),
            },
          );
    final content = Padding(
      padding: EdgeInsets.all(
        MediaQuery.sizeOf(context).width < 360 &&
                MediaQuery.textScalerOf(context).scale(1) > 1.3
            ? 18
            : 34,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (onAdd case final add?)
            _addButton(context, add)
          else
            Container(
              width: 66,
              height: 66,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ZyraColors.surfaceFill,
              ),
              child: Icon(Icons.add, color: ZyraColors.journeyGold, size: 28),
            ),
          const SizedBox(height: 18),
          ZyraAppText(
            ZyraPlannedCopy.k1b8404f653c2,
            textAlign: TextAlign.center,
            style: ZyraText.bigLine(),
          ),
          const SizedBox(height: 8),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: zyraAppReadingStyle(
              context,
              ZyraText.body(size: 13, color: ZyraColors.ink(.55)),
              text: detail,
            ),
          ),
          if (capacity != null) ...[
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (basicUsed != null) ...[
                  Expanded(
                    child: _place(
                      context,
                      zyraAppCopy(context, basicUsed ? 'Used' : 'Free'),
                      'Guardian Basic place',
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: _place(
                    context,
                    zyraAppArgument(context, capacity.guardianOnePlaces),
                    'Guardian One places',
                  ),
                ),
              ],
            ),
          ],
          if (onUpgrade != null) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: onUpgrade,
              child: ZyraAppText(
                'Seeker One: any {0} Guardians ›',
                arguments: {'0': zyraAppArgument(context, 10)},
                textAlign: TextAlign.center,
                style: ZyraText.body(size: 13, color: ZyraColors.foreground),
              ),
            ),
          ],
        ],
      ),
    );
    if (!allowContentScroll) return content;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        primary: false,
        physics: ZyraMotion.fixedCardScrollPhysics,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: content,
        ),
      ),
    );
  }

  Widget _addButton(BuildContext context, VoidCallback add) =>
      ZyraPressFeedback(
        pressedScale: .96,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color.fromRGBO(62, 46, 30, .12),
                offset: Offset(0, 8),
                blurRadius: 22,
              ),
            ],
          ),
          child: TextButton(
            key: const ValueKey('guardian-card-add-button'),
            onPressed: add,
            style: TextButton.styleFrom(
              fixedSize: const Size.square(104),
              padding: EdgeInsets.zero,
              backgroundColor: ZyraColors.ivoryTop,
              foregroundColor: ZyraColors.journeyGold,
              shape: const CircleBorder(),
              side: BorderSide(
                color: ZyraColors.journeyGold.withValues(alpha: .55),
                width: 1.5,
              ),
            ),
            child: Semantics(
              label: zyraAppCopy(context, 'Add a Guardian'),
              child: const CustomPaint(
                size: Size.square(40),
                painter: _GuardianAddPlus(),
              ),
            ),
          ),
        ),
      );

  Widget _place(BuildContext context, String value, String label) =>
      DecoratedBox(
        decoration: BoxDecoration(
          color: ZyraColors.cardSurface,
          border: Border.all(color: ZyraColors.surfaceBorder),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          child: Column(
            children: [
              Text(
                value,
                style: zyraAppReadingStyle(
                  context,
                  ZyraText.helper(color: ZyraColors.espresso),
                  text: value,
                ),
              ),
              const SizedBox(height: 3),
              ZyraAppText(
                label,
                textAlign: TextAlign.center,
                style: ZyraText.helper(color: ZyraColors.ink(.66)),
              ),
            ],
          ),
        ),
      );
}

class _GuardianAddPlus extends CustomPainter {
  const _GuardianAddPlus();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final arm = size.shortestSide * 7 / 24;
    final stroke = Paint()
      ..color = ZyraColors.journeyGold
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final vertical = Offset(0, arm);
    final horizontal = Offset(arm, 0);
    canvas.drawLine(center - vertical, center + vertical, stroke);
    canvas.drawLine(center - horizontal, center + horizontal, stroke);
  }

  @override
  bool shouldRepaint(covariant _GuardianAddPlus oldDelegate) => false;
}

class ZyraGuardianDashedBorder extends CustomPainter {
  ZyraGuardianDashedBorder(this.radius, this.color);
  final double radius;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final metric in path.computeMetrics()) {
      for (double distance = 0; distance < metric.length; distance += 5) {
        canvas.drawPath(
          metric.extractPath(distance, math.min(distance + 2.5, metric.length)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant ZyraGuardianDashedBorder oldDelegate) =>
      oldDelegate.radius != radius || oldDelegate.color != color;
}
