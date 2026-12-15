import '../dev/zyra_app_copy.dart';
import '../dev/zyra_planned_copy_keys.dart';
// Top bar for onboarding question screens.
// Spec: Onboarding Rules & UX §SCREEN ANATOMY — TOP BAR.
// Single row, always present: [progress area, flex-grows] [··· help button]

import 'package:flutter/material.dart';

import 'zyra_wordmark.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import 'zyra_onboarding_direction_style.dart';

class OnboardingTopBar extends StatelessWidget {
  final String chapterName;
  final bool sourceCopy;
  final ZyraSourceCopy? chapterCopy, progressCopy;
  final double chapterProgress; // 0.0 - 1.0, resets each chapter
  final String? progressLabel;
  final bool chapterComplete;
  final VoidCallback onHelpTap;
  final OnboardingPreviewStyle? previewStyle;

  const OnboardingTopBar({
    super.key,
    required this.chapterName,
    required this.chapterProgress,
    this.progressLabel,
    required this.onHelpTap,
    this.chapterComplete = false,
    this.previewStyle,
    this.sourceCopy = false,
    this.chapterCopy,
    this.progressCopy,
  });

  @override
  Widget build(BuildContext context) {
    final shownChapter = chapterCopy?.display(context) ?? chapterName;
    final shownProgress = progressCopy?.display(context) ?? progressLabel;
    final fillColor = chapterComplete
        ? ZyraColors.progressCompleteFill
        : ZyraColors.progressFill;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: sourceCopy
            ? const EdgeInsetsDirectional.fromSTEB(20, 12, 12, 0)
            : const EdgeInsets.fromLTRB(20, 12, 12, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (previewStyle != null) ...[
              Center(
                child: ZyraWordmark(
                  style: ZyraText.wordmark(
                    size: 17,
                    color: ZyraColors.splashWordmark,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          shownChapter.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: chapterCopy == null
                              ? ZyraText.chapterLabel()
                              : zyraAppReadingStyle(
                                  context,
                                  ZyraText.chapterLabel(),
                                  text: shownChapter,
                                ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          shownProgress ??
                              '${(chapterProgress * 100).round()}%',
                          textAlign: TextAlign.end,
                          maxLines: 2,
                          style: progressCopy == null
                              ? ZyraText.chapterLabel()
                              : zyraAppReadingStyle(
                                  context,
                                  ZyraText.chapterLabel(),
                                  text: shownProgress ?? '',
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // ··· bare dots, no circle, no background — opens help sheet
                Semantics(
                  button: true,
                  label: sourceCopy
                      ? zyraAppCopy(context, ZyraPlannedCopy.k86d7826cccd1)
                      : 'Question details',
                  onTap: onHelpTap,
                  child: GestureDetector(
                    excludeFromSemantics: true,
                    onTap: onHelpTap,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text('···', style: ZyraText.body(size: 18)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (previewStyle != null)
              OnboardingPreviewProgress(
                style: previewStyle!,
                progress: chapterProgress,
                semanticValue: shownProgress,
              )
            else
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: SizedBox(
                  height: 1.5,
                  child: LinearProgressIndicator(
                    value: chapterProgress.clamp(0.0, 1.0),
                    semanticsLabel: shownProgress == null
                        ? shownChapter
                        : '$shownChapter, $shownProgress',
                    backgroundColor: ZyraColors.progressTrack,
                    valueColor: AlwaysStoppedAnimation<Color>(fillColor),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
