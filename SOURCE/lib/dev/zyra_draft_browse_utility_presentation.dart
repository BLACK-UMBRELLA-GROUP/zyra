import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../widgets/zyra_profile_name_block.dart';
import '../widgets/zyra_developer_title.dart';
import '../widgets/zyra_floating_surface.dart';
import '../widgets/zyra_tap_feedback.dart';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/seeker_profile.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';

/// Display-only Scan for the protected fictional preview. No camera, member
/// lookup, code parser, credits or completion callback is available here.
class ZyraDraftScanPresentation extends StatelessWidget {
  const ZyraDraftScanPresentation({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final frameSide = math.min(
        constraints.maxWidth * .92,
        constraints.hasBoundedHeight ? constraints.maxHeight * .44 : 280.0,
      );
      return _UtilityViewport(
        viewportKey: const ValueKey('draft_scan_viewport'),
        minHeight: constraints.hasBoundedHeight ? constraints.maxHeight : 0,
        child: Column(
          key: const ValueKey('draft_scan_presentation'),
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _UtilityTitle('Scan', id: 'draft_scan_title'),
                const SizedBox(height: 14),
                ZyraAppText(
                  "Find a profile from a shared ZYRA Code.",
                  style: ZyraText.body(size: 16).copyWith(height: 1.4),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Semantics(
                  label: zyraAppCopy(
                    context,
                    "ZYRA Code scan illustration. Camera is not active.",
                  ),
                  excludeSemantics: true,
                  child: SizedBox.square(
                    key: const ValueKey('draft_scan_frame'),
                    dimension: frameSide,
                    child: CustomPaint(
                      painter: _ScanCorners(ZyraColors.journeyGold),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: ZyraColors.surfaceFill,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.qr_code_2_rounded,
                              size: frameSide * .44,
                              color: ZyraColors.journeyGold,
                            ),
                            const SizedBox(height: 12),
                            ZyraAppText(
                              "ZYRA CODE",
                              style: ZyraText.chapterLabel(
                                color: ZyraColors.goldText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _UnavailableAction(
                  id: 'draft_scan_action',
                  label: 'Scan a ZYRA Code',
                  icon: Icons.qr_code_scanner_rounded,
                ),
                const SizedBox(height: 12),
                ZyraAppText(
                  "Scanning isn’t available yet.",
                  textAlign: TextAlign.center,
                  style: ZyraText.subtext(size: 14).copyWith(height: 1.4),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

/// These labels intentionally mirror the existing report reason picker. This
/// display enum has no backend values or submission/preview-store dependency.
enum ZyraDraftReportReason {
  fakeProfile('Impersonation or fake profile'),
  inappropriateContent('Nudity or sexual content'),
  harassment('Harassment or abusive behaviour'),
  underage('Minor or underage'),
  violence('Violence or disturbing content'),
  privacy('Privacy or personal information'),
  other('Something else');

  const ZyraDraftReportReason(this.label);
  final String label;
}

/// Local reason selection only. The caller supplies the exact public target
/// and guards any optional fictional Hide/Block/Report actions. No real report
/// or simulated moderation record can be created by this presentation.
class ZyraDraftReportPresentation extends StatefulWidget {
  const ZyraDraftReportPresentation({
    super.key,
    this.profile,
    this.ownerIdentity,
    this.canSelect,
    this.onHide,
    this.onBlock,
    this.onSubmit,
  });

  final SeekerProfile? profile;
  final Object? ownerIdentity;
  final bool Function()? canSelect;
  final VoidCallback? onHide;
  final VoidCallback? onBlock;
  final VoidCallback? onSubmit;

  @override
  State<ZyraDraftReportPresentation> createState() =>
      _ZyraDraftReportPresentationState();
}

class _ZyraDraftReportPresentationState
    extends State<ZyraDraftReportPresentation> {
  ZyraDraftReportReason _selected = ZyraDraftReportReason.fakeProfile;
  int _renderEpoch = 0;

  @override
  void didUpdateWidget(covariant ZyraDraftReportPresentation oldWidget) {
    super.didUpdateWidget(oldWidget);
    ++_renderEpoch;
    if (oldWidget.profile?.id != widget.profile?.id ||
        oldWidget.ownerIdentity != widget.ownerIdentity) {
      _selected = ZyraDraftReportReason.fakeProfile;
    }
  }

  bool _current(int epoch) =>
      mounted &&
      epoch == _renderEpoch &&
      widget.profile != null &&
      (widget.canSelect?.call() ?? true);

  VoidCallback? _localAction(VoidCallback? action, int epoch) => action == null
      ? null
      : () {
          if (_current(epoch)) action();
        };

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final profile = widget.profile;
      final epoch = _renderEpoch;
      final height = constraints.hasBoundedHeight ? constraints.maxHeight : 0.0;
      if (profile == null) {
        return _UtilityViewport(
          viewportKey: const ValueKey('draft_report_viewport'),
          minHeight: height,
          child: IntrinsicHeight(
            child: Column(
              key: const ValueKey('draft_report_presentation'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _UtilityTitle('Safety', id: 'draft_report_title'),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ExcludeSemantics(
                            child: Container(
                              key: const ValueKey('draft_safety_monogram'),
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(
                                    0xFFA9792E,
                                  ).withValues(alpha: .7),
                                ),
                              ),
                              child: const Icon(
                                Icons.security,
                                size: 34,
                                color: ZyraColors.journeyGold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          ZyraDeveloperTitle(
                            child: ZyraAppText(
                              ZyraPlannedCopy.k4c1c152617ea,
                              textAlign: TextAlign.center,
                              style: ZyraText.smallTitle(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 22),
                            child: ZyraAppText(
                              ZyraPlannedCopy.k1842fcc85455,
                              textAlign: TextAlign.center,
                              style: ZyraText.subtext(
                                size: 13,
                              ).copyWith(height: 1.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }
      final name = [
        profile.firstName,
        if (profile.surnameLine?.trim().isNotEmpty ?? false)
          profile.surnameLine!.trim(),
      ].join(' ');
      return _UtilityViewport(
        viewportKey: const ValueKey('draft_report_viewport'),
        minHeight: height,
        child: Column(
          key: const ValueKey('draft_report_presentation'),
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _UtilityTitle('Report profile', id: 'draft_report_title'),
                const SizedBox(height: 16),
                Semantics(
                  label: zyraAppCopy(
                    context,
                    "Reporting profile: {0}",
                    arguments: {"0": zyraAppArgument(context, name)},
                  ),
                  child: Column(
                    key: const ValueKey('draft_report_target'),
                    children: [
                      Container(
                        key: const ValueKey('draft_report_photo'),
                        width: 72,
                        height: 72,
                        padding: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(
                              0xFFA9792E,
                            ).withValues(alpha: .7),
                          ),
                        ),
                        child: ClipOval(
                          child: _LocalReportPhoto(
                            profile.photos.isEmpty ? '' : profile.photos.first,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ZyraDeveloperTitle(
                        child: ZyraFittedProfileFirstName(
                          profile.firstName,
                          semanticsLabel: name,
                          textAlign: TextAlign.center,
                          style: ZyraText.heading(
                            size: 20,
                          ).copyWith(fontWeight: FontWeight.w300),
                        ),
                      ),
                      if (profile.surnameLine?.trim().isNotEmpty ?? false)
                        Text(
                          profile.surnameLine!.trim(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          semanticsLabel: '',
                          textAlign: TextAlign.center,
                          style: ZyraText.heading(
                            size: 20,
                          ).copyWith(fontWeight: FontWeight.w300),
                        ),
                      const SizedBox(height: 6),
                      ZyraAppText(
                        ZyraPlannedCopy.keb750b992822,
                        textAlign: TextAlign.center,
                        style: ZyraText.label(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ZyraFloatingSurface(
                  key: const ValueKey('draft_report_reason_card'),
                  radius: 20,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: ZyraColors.surfaceFill,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: ZyraColors.warmOverlay.withValues(alpha: .06),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final reason in ZyraDraftReportReason.values) ...[
                          if (reason != ZyraDraftReportReason.values.first)
                            Divider(
                              height: 1,
                              thickness: 1,
                              color: ZyraColors.warmOverlay.withValues(
                                alpha: .10,
                              ),
                            ),
                          Semantics(
                            selected: _selected == reason,
                            inMutuallyExclusiveGroup: true,
                            child: OutlinedButton(
                              key: ValueKey(
                                'draft_report_reason_${reason.name}',
                              ),
                              onPressed: ZyraTapFeedback.onTap(
                                context,
                                !_current(epoch)
                                    ? null
                                    : () {
                                        if (!_current(epoch)) return;
                                        setState(() => _selected = reason);
                                      },
                                canAct: () => _current(epoch),
                              ),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(44, 44),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                alignment: Alignment.centerLeft,
                                foregroundColor: ZyraColors.foreground,
                                backgroundColor: Colors.transparent,
                                side: BorderSide.none,
                                shape: const RoundedRectangleBorder(),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _selected == reason
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_unchecked,
                                    size: 18,
                                    color: _selected == reason
                                        ? ZyraColors.journeyGold
                                        : ZyraColors.mutedText,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: ZyraAppText(
                                      reason.label,
                                      style: ZyraText.body(
                                        size: 14,
                                      ).copyWith(height: 1.25),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.onSubmit == null)
                  const _UnavailableAction(
                    id: 'draft_report_submit',
                    report: true,
                    label: 'Submit report',
                    icon: Icons.flag_outlined,
                  )
                else
                  OutlinedButton.icon(
                    key: const ValueKey('draft_report_submit'),
                    onPressed: ZyraTapFeedback.onTap(
                      context,
                      _current(epoch)
                          ? _localAction(widget.onSubmit, epoch)
                          : null,
                      canAct: () => _current(epoch),
                    ),
                    icon: const Icon(Icons.flag_outlined),
                    label: const ZyraAppText(ZyraPlannedCopy.kb41fd589ad91),
                  ),
                if (widget.onHide != null || widget.onBlock != null) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      if (widget.onHide != null)
                        TextButton(
                          key: const ValueKey('draft_safety_hide'),
                          onPressed: ZyraTapFeedback.onTap(
                            context,
                            _current(epoch)
                                ? _localAction(widget.onHide, epoch)
                                : null,
                            canAct: () => _current(epoch),
                          ),
                          style: _quietActionStyle,
                          child: const ZyraAppText(
                            ZyraPlannedCopy.k9e6772b99cca,
                          ),
                        ),
                      if (widget.onBlock != null)
                        TextButton(
                          key: const ValueKey('draft_safety_block'),
                          onPressed: ZyraTapFeedback.onTap(
                            context,
                            _current(epoch)
                                ? _localAction(widget.onBlock, epoch)
                                : null,
                            canAct: () => _current(epoch),
                          ),
                          style: _quietActionStyle.copyWith(
                            foregroundColor: const WidgetStatePropertyAll(
                              ZyraColors.dangerTextStrong,
                            ),
                          ),
                          child: const ZyraAppText(
                            ZyraPlannedCopy.kfe810d74e7db,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ],
        ),
      );
    },
  );

  ButtonStyle get _quietActionStyle => TextButton.styleFrom(
    minimumSize: const Size(44, 44),
    foregroundColor: ZyraColors.secondaryText,
    textStyle: ZyraText.body(size: 13),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  );
}

class _UtilityViewport extends StatelessWidget {
  const _UtilityViewport({
    required this.viewportKey,
    required this.minHeight,
    required this.child,
  });

  final Key viewportKey;
  final double minHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) => ZyraShadowScrollView(
    key: viewportKey,
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: child,
    ),
  );
}

class _UtilityTitle extends StatelessWidget {
  const _UtilityTitle(this.title, {required this.id});
  final String title;
  final String id;

  @override
  Widget build(BuildContext context) => ZyraDeveloperTitle(
    child: ZyraAppText(
      title,
      key: ValueKey(id),
      textAlign: TextAlign.left,
      style: ZyraText.pageTitle(),
    ),
  );
}

class _UnavailableAction extends StatelessWidget {
  const _UnavailableAction({
    required this.id,
    required this.label,
    required this.icon,
    this.report = false,
  });

  final bool report;
  final String id;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => ZyraFloatingSurface(
    radius: 999,
    circle: false,
    gold: false,
    child: OutlinedButton(
      key: ValueKey(id),
      onPressed: null,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(44, 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        disabledForegroundColor: report
            ? ZyraColors.foreground
            : ZyraColors.secondaryText,
        backgroundColor: report
            ? ZyraColors.surfaceFill
            : ZyraColors.journeyGold.withValues(alpha: .06),
        side: BorderSide(
          color: report
              ? ZyraColors.surfaceFill
              : ZyraColors.journeyGold.withValues(alpha: .25),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 18,
            color: report
                ? ZyraColors.foreground
                : ZyraColors.journeyGold.withValues(alpha: .6),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: ZyraAppText(
              label,
              textAlign: TextAlign.center,
              style: report
                  ? ZyraText.body(size: 14)
                  : ZyraText.button(size: 14),
            ),
          ),
        ],
      ),
    ),
  );
}

class _LocalReportPhoto extends StatelessWidget {
  const _LocalReportPhoto(this.photo);
  final String photo;

  @override
  Widget build(BuildContext context) {
    const neutral = ColoredBox(
      color: ZyraColors.luxuryDarkPurple,
      child: Icon(Icons.person_outline, size: 28, color: ZyraColors.mutedText),
    );
    // Only the caller's in-memory public sample can render. A URL cannot
    // silently open a network provider or load a real member/cached image.
    if (!photo.startsWith('data:image/')) return neutral;
    try {
      final comma = photo.indexOf(',');
      if (comma < 0) return neutral;
      return Image.memory(
        base64Decode(photo.substring(comma + 1)),
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => neutral,
      );
    } on FormatException {
      return neutral;
    }
  }
}

class _ScanCorners extends CustomPainter {
  const _ScanCorners(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: .85)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final length = size.shortestSide * .14;
    const inset = 2.0;
    for (final corner in [
      (Offset(inset, inset), 1.0, 1.0),
      (Offset(size.width - inset, inset), -1.0, 1.0),
      (Offset(inset, size.height - inset), 1.0, -1.0),
      (Offset(size.width - inset, size.height - inset), -1.0, -1.0),
    ]) {
      final point = corner.$1;
      canvas.drawPath(
        Path()
          ..moveTo(point.dx, point.dy + length * corner.$3)
          ..lineTo(point.dx, point.dy)
          ..lineTo(point.dx + length * corner.$2, point.dy),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ScanCorners oldDelegate) =>
      oldDelegate.color != color;
}
