import '../dev/zyra_language_routes.dart';
import '../dev/zyra_app_copy.dart';
import '../dev/zyra_planned_copy_keys.dart';
// Shared scaffold for every onboarding question screen — wires together
// the gradient background, top bar, scrollable content, privacy
// indicator, and FAB per Onboarding Rules & UX §SCREEN ANATOMY.
// Back navigation uses the shared upward cue and a rightward swipe. The
// account-specific flow still owns validation, persistence and navigation.

import 'package:flutter/material.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import 'onboarding_top_bar.dart';
import 'privacy_indicator.dart';
import 'zyra_onboarding_account_exit.dart';
import 'zyra_onboarding_continue_action.dart';
import 'zyra_onboarding_direction_style.dart';

class OnboardingScaffold extends StatelessWidget {
  final ZyraBackgroundVariant background;
  final String chapterName;
  final bool sourceCopy;
  final ZyraSourceCopy? chapterCopy,
      progressCopy,
      questionCopy,
      subtextCopy,
      privacyCopy;
  final double chapterProgress;
  final String? progressLabel;
  final bool chapterComplete;
  final String question;
  final String? subtext;
  final Widget content;

  /// Standalone inputs can opt out of the generic answer card without
  /// changing the question chrome, progress, privacy or navigation.
  final bool frameContent;
  final PrivacyLevel? privacy;
  final String? privacyOverrideText;
  final bool fabActive;
  final VoidCallback? onContinue;
  final bool devPreview;
  final bool showAccountExit;
  final String? accountExitExpectedUserId;
  final Key continueActionKey;

  /// Only optional, post-verification profile chapters supply this action.
  /// Its availability is independent of whether the current answer is valid.
  final VoidCallback? onFinishLater;

  /// Fix (2026-07-18): Onboarding Rules & UX §SCREEN ANATOMY specifies
  /// "No back button — users navigate back by swiping right (iOS
  /// standard gesture)." Every question screen in this app renders
  /// through this shared scaffold using a manual step index rather than
  /// a PageView, so that swipe gesture was never actually implemented —
  /// there was no way to correct an earlier answer across all ~200
  /// onboarding questions. This wires the swipe the spec always called
  /// for, without adding a visible back button (which the spec
  /// explicitly rules out).
  final VoidCallback? onSwipeBack;

  const OnboardingScaffold({
    super.key,
    required this.background,
    required this.chapterName,
    required this.chapterProgress,
    this.progressLabel,
    required this.question,
    required this.content,
    this.frameContent = true,
    required this.fabActive,
    required this.onContinue,
    this.chapterComplete = false,
    this.subtext,
    this.privacy,
    this.privacyOverrideText,
    this.onSwipeBack,
    this.devPreview = false,
    this.showAccountExit = false,
    this.accountExitExpectedUserId,
    this.continueActionKey = const ValueKey('onboarding_continue'),
    this.onFinishLater,
    this.sourceCopy = false,
    this.chapterCopy,
    this.progressCopy,
    this.questionCopy,
    this.subtextCopy,
    this.privacyCopy,
  });

  Widget _sourceText(
    BuildContext context,
    String original,
    ZyraSourceCopy? copy, {
    required TextStyle style,
    TextAlign? textAlign,
  }) {
    if (copy == null) return Text(original, style: style, textAlign: textAlign);
    final shown = copy.display(context);
    return Text(
      shown,
      style: zyraAppReadingStyle(context, style, text: shown),
      textAlign: textAlign == TextAlign.left ? TextAlign.start : textAlign,
    );
  }

  void _showHelpSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ZyraColors.modalSheetSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: zyraLanguageRouteBuilder(
        context,
        (ctx) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sourceText(
                  ctx,
                  (const ZyraSourceCopy(
                    ZyraPlannedCopy.k86d7826cccd1,
                  )).original,
                  sourceCopy
                      ? const ZyraSourceCopy(ZyraPlannedCopy.k86d7826cccd1)
                      : null,
                  style: ZyraText.heading(size: 16),
                ),
                SizedBox(height: 14),
                _sourceText(
                  ctx,
                  question,
                  questionCopy,
                  style: ZyraText.body(size: 14),
                ),
                if (subtext != null) ...[
                  const SizedBox(height: 10),
                  _sourceText(
                    ctx,
                    subtext!,
                    subtextCopy,
                    style: ZyraText.subtext(size: 13),
                  ),
                ],
                if (privacy != null)
                  PrivacyIndicator(
                    level: privacy!,
                    overrideText: privacyOverrideText,
                    sourceCopy: sourceCopy,
                    overrideCopy: privacyCopy,
                  ),
                const SizedBox(height: 18),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const ZyraAppText(ZyraPlannedCopy.k7d9eb7acb13e),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final previewStyle = OnboardingPreviewStyle.effectiveStyleOf(context);
    final compactPreview =
        previewStyle != null &&
        (MediaQuery.sizeOf(context).height < 650 ||
            MediaQuery.textScalerOf(context).scale(1) > 1.2);
    final topBar = OnboardingTopBar(
      chapterName: chapterName,
      sourceCopy: sourceCopy,
      chapterCopy: chapterCopy,
      progressCopy: progressCopy,
      chapterProgress: chapterProgress,
      progressLabel: progressLabel,
      chapterComplete: chapterComplete,
      onHelpTap: () => _showHelpSheet(context),
      previewStyle: previewStyle,
    );
    final questionContent = Expanded(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          compactPreview ? 4 : 24,
          20,
          previewStyle == null ? 90 : 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showAccountExit &&
                !devPreview &&
                accountExitExpectedUserId != null) ...[
              Align(
                alignment: Alignment.centerRight,
                child: ZyraOnboardingAccountExit(
                  expectedUserId: accountExitExpectedUserId!,
                ),
              ),
              const SizedBox(height: 6),
            ],
            if (onFinishLater != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  key: const ValueKey('onboarding_finish_later'),
                  onPressed: onFinishLater,
                  child: ZyraAppText(
                    ZyraPlannedCopy.kebe1b4195ee4,
                    style: ZyraText.subtext(
                      size: 12,
                      color: ZyraColors.goldText,
                    ),
                  ),
                ),
              ),
            if (onSwipeBack != null) ...[
              Align(
                alignment: Alignment.center,
                child: _OnboardingBackCue(
                  onPressed: onSwipeBack!,
                  showLabel: previewStyle == null,
                ),
              ),
              SizedBox(height: compactPreview ? 7 : 14),
            ],
            if (previewStyle != null) ...[
              Align(
                alignment: previewStyle.centered
                    ? Alignment.center
                    : Alignment.centerLeft,
                child: OnboardingPreviewAccent(
                  style: previewStyle,
                  size: compactPreview ? 26 : 46,
                  progress: chapterProgress,
                ),
              ),
              SizedBox(height: compactPreview ? 4 : 14),
            ],
            SizedBox(
              width: double.infinity,
              child: _sourceText(
                context,
                question,
                questionCopy,
                textAlign: previewStyle?.centered == true
                    ? TextAlign.center
                    : TextAlign.left,
                style: ZyraText.pageTitle(),
              ),
            ),
            if (subtext != null) ...[
              SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: _sourceText(
                  context,
                  subtext!,
                  subtextCopy,
                  textAlign: previewStyle?.centered == true
                      ? TextAlign.center
                      : TextAlign.left,
                  style: ZyraText.subtext(),
                ),
              ),
            ],
            SizedBox(height: compactPreview ? 8 : 28),
            if (previewStyle == null || !frameContent)
              content
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: previewStyle.cardDecoration(),
                child: content,
              ),
            if (privacy != null)
              PrivacyIndicator(
                level: privacy!,
                overrideText: privacyOverrideText,
                sourceCopy: sourceCopy,
                overrideCopy: privacyCopy,
              ),
          ],
        ),
      ),
    );
    final arrowMode = ZyraOnboardingArrowScope.enabledOf(context);
    final continueButton = arrowMode
        ? Center(
            child: ZyraOnboardingArrowAction(
              key: continueActionKey,
              active: fabActive,
              onPressed: onContinue,
            ),
          )
        : previewStyle == null
        ? _OnboardingContinueCue(
            actionKey: continueActionKey,
            active: fabActive,
            onPressed: onContinue,
          )
        : SizedBox(
            height: 52,
            child: FilledButton(
              key: continueActionKey,
              onPressed: fabActive ? onContinue : null,
              style: previewStyle.primaryButtonStyle,
              child: ZyraAppText(
                ZyraPlannedCopy.k31fbef162594,
                style: ZyraText.button(),
              ),
            ),
          );
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragEnd: onSwipeBack == null
            ? null
            : (details) {
                final velocity = details.primaryVelocity ?? 0;
                if (velocity > 250) onSwipeBack!(); // rightward swipe
              },
        child: Container(
          decoration: BoxDecoration(
            gradient:
                previewStyle?.backgroundGradient ??
                ZyraColors.backgroundFor(background),
          ),
          child: previewStyle == null
              ? Stack(
                  children: [
                    Column(children: [topBar, questionContent]),
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: MediaQuery.paddingOf(context).bottom + 14,
                      child: continueButton,
                    ),
                  ],
                )
              : Column(
                  children: [
                    topBar,
                    questionContent,
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        8,
                        20,
                        MediaQuery.paddingOf(context).bottom + 14,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: continueButton,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _OnboardingBackCue extends StatelessWidget {
  final VoidCallback onPressed;
  final bool showLabel;

  const _OnboardingBackCue({required this.onPressed, required this.showLabel});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: zyraAppCopy(context, "Previous page"),
      child: InkWell(
        key: const ValueKey('onboarding_back'),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.keyboard_arrow_up_rounded,
                color: ZyraColors.ink(0.70),
                size: 21,
              ),
              if (showLabel)
                ZyraAppText(
                  'Previous page',
                  style: ZyraText.subtext(
                    size: 13,
                    color: ZyraColors.ink(0.54),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingContinueCue extends StatelessWidget {
  final Key actionKey;
  final bool active;
  final VoidCallback? onPressed;

  const _OnboardingContinueCue({
    required this.actionKey,
    required this.active,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? ZyraColors.unlockText : ZyraColors.ink(0.24);
    return Semantics(
      button: true,
      enabled: active,
      label: zyraAppCopy(context, "Continue"),
      child: InkWell(
        key: actionKey,
        onTap: active ? onPressed : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.keyboard_arrow_down_rounded, color: color, size: 25),
              SizedBox(height: 3),
              ZyraAppText(
                ZyraPlannedCopy.k31fbef162594,
                style: ZyraText.helper(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
