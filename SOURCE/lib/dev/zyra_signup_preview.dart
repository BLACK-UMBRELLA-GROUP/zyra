import 'zyra_original_text_direction.dart';
import 'zyra_input_reading_metrics.dart';
import 'zyra_preview_context_menu.dart';
import 'zyra_app_copy.dart';
import 'zyra_language_controller.dart';
import 'zyra_reference_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../theme/zyra_button_style.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../widgets/zyra_wordmark.dart';
import 'package:flutter/services.dart';

import '../data/zyra_membership_catalog.dart';
import '../data/zyra_reference_data.dart';
import '../theme/zyra_card_metrics.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_motion.dart';
import '../theme/zyra_preview_spacing.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_developer_title.dart';
import '../widgets/zyra_floating_surface.dart';
import '../widgets/zyra_glass_dialog.dart';
import '../widgets/zyra_purchase_fine_print.dart';
import '../widgets/zyra_profile_image.dart';
import '../widgets/zyra_photo_rules_card.dart';
import '../widgets/zyra_profiles_components.dart';
import '../widgets/zyra_swipe_track.dart';
import '../widgets/zyra_tap_feedback.dart';
import 'zyra_one_journey_monogram_presentation.dart';
import 'zyra_signup_preview_controller.dart';

/// LOCK 34 presentation, backed exclusively by a detached preview controller.
/// The host supplies local sample pictures, guarded navigation and the existing
/// Partner preferences editor. No member signup, identity or store API is used.
class ZyraSignupPreview extends StatefulWidget {
  const ZyraSignupPreview({
    super.key,
    required this.controller,
    required this.canAct,
    required this.preferencesBuilder,
    required this.onPause,
    required this.onEnter,
    required this.samplePhotos,
    required this.ownCode,
    required this.onShareCode,
    this.onVerifyIdentity,
    this.onEditDone,
    this.canRetainLegal,
  });

  final ZyraSignupPreviewController controller;
  final bool Function() canAct;
  final WidgetBuilder preferencesBuilder;
  final VoidCallback onPause, onEnter, onShareCode;
  final VoidCallback? onVerifyIdentity;
  final bool Function()? canRetainLegal;

  /// Reuses the locked About you step pages for caller-owned local edits.
  final VoidCallback? onEditDone;
  final List<String> samplePhotos;
  final String ownCode;

  @override
  State<ZyraSignupPreview> createState() => _ZyraSignupPreviewState();
}

class _ZyraSignupPreviewState extends State<ZyraSignupPreview> {
  final _textControllers = <String, TextEditingController>{};
  final _roleSwipe = ZyraSwipeController();
  final _membershipSwipe = ZyraSwipeController();
  Timer? _splashTimer;
  String _search = '';
  ZyraSignupStep? _lastStep;
  int _stepVisit = 0;

  ZyraSignupPreviewController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    _lastStep = c.step;
    c.addListener(_changed);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scheduleSplash();
  }

  @override
  void didUpdateWidget(covariant ZyraSignupPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != c) {
      oldWidget.controller.removeListener(_changed);
      c.addListener(_changed);
      _lastStep = c.step;
      _stepVisit++;
      _scheduleSplash();
    }
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    c.removeListener(_changed);
    for (final controller in _textControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _changed() {
    if (!mounted) {
      return;
    }
    if (_lastStep != c.step) {
      _search = '';
      _textControllers['search']?.clear();
      _lastStep = c.step;
      _stepVisit++;
      _roleSwipe.cancel();
      _membershipSwipe.cancel();
      _scheduleSplash();
    }
    setState(() {});
  }

  void _scheduleSplash() {
    _splashTimer?.cancel();
    if (c.step != ZyraSignupStep.splash) {
      return;
    }
    final opening = c;
    _splashTimer = Timer(
      ZyraMotion.reduceMotion(context)
          ? Duration.zero
          : const Duration(seconds: 1),
      () {
        if (mounted &&
            identical(opening, c) &&
            widget.canAct() &&
            c.step == ZyraSignupStep.splash) {
          c.finishSplash();
        }
      },
    );
  }

  VoidCallback _action(VoidCallback callback, {bool currentVisit = false}) {
    final opening = c;
    final step = c.step;
    final visit = _stepVisit;
    return ZyraTapFeedback.onTap(context, () {
      if (mounted &&
          identical(opening, c) &&
          c.step == step &&
          (!currentVisit || _stepVisit == visit) &&
          widget.canAct()) {
        callback();
      }
    })!;
  }

  ValueChanged<T> _change<T>(ValueChanged<T> callback) {
    final opening = c;
    final step = c.step;
    return (value) {
      if (mounted &&
          identical(opening, c) &&
          c.step == step &&
          widget.canAct()) {
        callback(value);
      }
    };
  }

  TextEditingController _text(String id, String value) {
    final controller = _textControllers.putIfAbsent(
      id,
      () => TextEditingController(text: value),
    );
    if (controller.text != value) {
      controller.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
    return controller;
  }

  void _pause() {
    c.pauseSetup();
    widget.onPause();
  }

  @override
  Widget build(BuildContext context) {
    if (c.step == ZyraSignupStep.preferences) {
      return KeyedSubtree(
        key: const ValueKey('signup_preferences'),
        child: widget.preferencesBuilder(context),
      );
    }
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final readingSample = zyraAppCopy(context, 'Continue');
    final expandedReading =
        ZyraLanguageScope.maybeOf(context) != null &&
        (zyraAppReadingStyle(
                  context,
                  ZyraText.body(size: 14),
                  text: readingSample,
                ).height ??
                1) >=
            2.5;
    final compactEnlarged =
        (MediaQuery.sizeOf(context).height < 700 ||
            expandedReading ||
            (ZyraLanguageScope.maybeOf(context) != null && textScale > 1.2)) &&
        (textScale > 1.2 ||
            expandedReading ||
            c.step == ZyraSignupStep.accountReady) &&
        c.step != ZyraSignupStep.splash &&
        c.step != ZyraSignupStep.welcome &&
        c.step != ZyraSignupStep.recovery;
    final content = switch (c.step) {
      ZyraSignupStep.splash => _splash(),
      ZyraSignupStep.welcome => _welcome(),
      ZyraSignupStep.recovery => _recovery(),
      ZyraSignupStep.role => _role(),
      ZyraSignupStep.gender => _gender(),
      ZyraSignupStep.membership => _membership(scrollable: compactEnlarged),
      ZyraSignupStep.accountReady => _ready(),
      _ => _step(),
    };
    return ColoredBox(
      color: ZyraColors.ivoryTop,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: ZyraColors.brandGradient),
        child: SafeArea(
          minimum: const EdgeInsets.only(top: 62, bottom: 34),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ZyraPreviewSpacing.pageMargin,
            ),
            child: compactEnlarged
                ? LayoutBuilder(
                    builder: (context, box) => SingleChildScrollView(
                      key: const ValueKey('signup_accessible_scroll'),
                      child: c.step == ZyraSignupStep.accountReady ||
                              c.step == ZyraSignupStep.membership
                          ? ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: textScale > 1.2
                                    ? math.max(box.maxHeight, 600 * textScale)
                                    : box.maxHeight,
                              ),
                              child: content,
                            )
                          : SizedBox(
                              width: box.maxWidth,
                              height: math.max(
                                box.maxHeight,
                                600 * textScale,
                              ),
                              child: content,
                            ),
                    ),
                  )
                : content,
          ),
        ),
      ),
    );
  }

  Widget _brand({bool line = false}) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ZyraWordmark(
        style: ZyraText.wordmark(size: 54).copyWith(letterSpacing: 14),
      ),
      const SizedBox(height: 8),
      ZyraAppText(
        ZyraPlannedCopy.k422890cf92ab,
        style: ZyraText.subtext(size: ZyraText.taglineSize(context)),
      ),
      if (line) ...[
        const SizedBox(height: 22),
        SizedBox(
          width: 210,
          child: Divider(height: 1, color: ZyraColors.surfaceBorder),
        ),
      ],
    ],
  );

  Widget _splash() =>
      Center(key: const ValueKey('signup_splash'), child: _brand(line: true));

  Widget _welcome() {
    final appleFirst = Theme.of(context).platform != TargetPlatform.android;
    Widget signIn(bool apple, double availableWidth) => _button(
      id: apple ? 'signup_apple' : 'signup_google',
      label: apple ? 'Continue with Apple' : 'Continue with Google',
      dark: true,
      availableWidth: availableWidth,
      leading: apple
          ? const Icon(Icons.apple, color: ZyraColors.ivoryTop, size: 20)
          : Text('G', style: ZyraText.button(color: ZyraColors.ivoryTop)),
      onPressed: () => c.chooseProvider(apple ? 'Apple' : 'Google'),
    );
    return LayoutBuilder(
      builder: (context, viewport) => ZyraShadowScrollView(
        key: const ValueKey('signup_welcome_scroll'),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: viewport.maxHeight),
          child: IntrinsicHeight(
            child: Column(
              key: const ValueKey('signup_welcome'),
              children: [
                Expanded(child: Center(child: _brand())),
                signIn(appleFirst, viewport.maxWidth),
                const SizedBox(height: 12),
                signIn(!appleFirst, viewport.maxWidth),
                const SizedBox(height: 8),
                TextButton(
                  key: const ValueKey('signup_open_recovery'),
                  onPressed: _action(c.openRecovery, currentVisit: true),
                  style: TextButton.styleFrom(
                    foregroundColor: ZyraColors.goldText,
                    textStyle: ZyraText.body(size: 14),
                  ),
                  child: const ZyraAppText(ZyraPlannedCopy.k7b3d5b8aca14),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _backButton() => SizedBox(
    width: 34,
    child: IconButton(
      key: const ValueKey('signup_back'),
      padding: EdgeInsets.zero,
      alignment: Alignment.centerLeft,
      tooltip: zyraAppCopy(context, 'Back'),
      onPressed: _action(
        c.back,
        currentVisit: c.step == ZyraSignupStep.recovery,
      ),
      icon: const Icon(
        Icons.chevron_left,
        color: ZyraColors.goldText,
        size: 27,
      ),
    ),
  );

  Widget _recovery() => Column(
    key: const ValueKey('signup_recovery'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _header(),
      const SizedBox(height: 20),
      Expanded(
        child: _card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _title(
                'Can’t sign in?',
                'If you can still use your Apple or Google account, sign in '
                    'with it on any phone — your ZYRA account comes with you.',
              ),
              const SizedBox(height: 22),
              ZyraAppText(
                ZyraPlannedCopy.kdeba0793fe99,
                style: ZyraText.label(),
              ),
              const Divider(height: 12),
              _recoveryStep(
                1,
                'Contact support',
                'Tell us your name and the email on your old Apple '
                    'or Google account.',
              ),
              const Divider(height: 16),
              _recoveryStep(
                2,
                'We check it’s you',
                'A member of the ZYRA team checks your details by '
                    'email. This can take a few days.',
              ),
            ],
          ),
          center: false,
          scrollKey: const ValueKey('signup_recovery_scroll'),
        ),
      ),
      const SizedBox(height: 12),
      _button(
        id: 'signup_recovery_contact',
        label: 'Contact support',
        currentVisit: true,
        onPressed: () => _showSourceNotice(
          const ZyraSourceCopy(ZyraPlannedCopy.ka6cdb5b1ec3f),
        ),
      ),
    ],
  );

  Widget _recoveryStep(int number, String title, String copy) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: ZyraColors.journeyGold.withValues(alpha: .6),
            ),
          ),
          alignment: Alignment.center,
          child: ZyraAppText(
            ZyraPlannedCopy.ka00644508de9,
            arguments: {"0": zyraAppArgument(context, number)},
            style: ZyraText.body(size: 12, color: ZyraColors.goldText),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ZyraAppText(title, style: ZyraText.mainText()),
              const SizedBox(height: 5),
              ZyraAppText(
                copy,
                style: ZyraText.helper().copyWith(height: 1.45),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _header() => SizedBox(
    height: 36,
    child: c.step == ZyraSignupStep.recovery
        ? Row(children: [_backButton()])
        : Row(
            children: [
              if (c.canGoBack) _backButton() else const SizedBox(width: 34),
              Expanded(
                child: ZyraDeveloperTitle(
                  longPress: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Semantics(
                      label: zyraAppCopy(context, 'Sign up progress'),
                      value:
                          '${zyraAppArgument(context, (c.progress * 100).round())}%',
                      child: LinearProgressIndicator(
                        key: const ValueKey('signup_progress'),
                        value: c.progress,
                        minHeight: 2,
                        borderRadius: BorderRadius.circular(2),
                        color: ZyraColors.journeyGold,
                        backgroundColor: ZyraColors.divider,
                      ),
                    ),
                  ),
                ),
              ),
              if (c.step != ZyraSignupStep.accountReady) ...[
                const SizedBox(width: 12),
                TextButton(
                  key: const ValueKey('signup_skip'),
                  onPressed: _action(() {
                    if (c.step == ZyraSignupStep.allSet) {
                      if (c.enterZyra()) {
                        widget.onEnter();
                      }
                    } else {
                      c.skip();
                    }
                  }),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(46, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    foregroundColor: ZyraColors.secondaryText,
                    side: BorderSide(color: ZyraColors.surfaceBorder),
                    shape: const StadiumBorder(),
                    textStyle: ZyraText.body(size: 11),
                  ),
                  child: const ZyraAppText(ZyraPlannedCopy.k28d03596d24e),
                ),
              ],
            ],
          ),
  );

  Widget _title(
    String title, [
    String? detail,
    Map<String, Object?> detailArguments = const {},
  ]) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ZyraAppText(title, style: ZyraText.pageTitle()),
      if (detail != null) ...[
        const SizedBox(height: 7),
        _sourceText(
          ZyraSourceCopy.capture(detail, arguments: detailArguments),
          ZyraText.helper().copyWith(height: 1.45),
        ),
      ],
    ],
  );

  Widget _card(Widget child, {bool center = true, Key? scrollKey}) =>
      ZyraFloatingSurface(
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: ZyraColors.cardSurface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: ZyraColors.surfaceBorder),
          ),
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              key: scrollKey,
              physics: ZyraMotion.fixedCardScrollPhysics,
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: box.hasBoundedHeight
                      ? math.max(0, box.maxHeight - 40)
                      : 0,
                ),
                child: center ? Center(child: child) : child,
              ),
            ),
          ),
        ),
      );

  Widget _sourceText(
    ZyraSourceCopy copy,
    TextStyle style, {
    TextAlign? textAlign,
  }) {
    final shown = copy.display(context);
    return Text(
      shown,
      textAlign: textAlign,
      style: zyraAppReadingStyle(context, style, text: shown),
    );
  }

  Widget _button({
    required String id,
    required String label,
    required VoidCallback? onPressed,
    Map<String, Object?> labelArguments = const {},
    bool dark = false,
    bool outlined = false,
    bool currentVisit = false,
    Widget? leading,
    double? availableWidth,
  }) {
    Widget sizedButton(BuildContext context, double width) {
      final shown = ZyraSourceCopy.capture(
        label,
        arguments: labelArguments,
      ).display(context);
      final height = dark ? 54.0 : ZyraButtonStyle.mainHeight;
      final textSize = outlined
          ? 14.0
          : dark
          ? 16.0
          : ZyraButtonStyle.mainTextSize;
      final readingStyle = zyraAppReadingStyle(
        context,
        ZyraText.button(size: textSize),
        text: shown,
      );
      final painter =
          TextPainter(
            text: TextSpan(
              text: shown,
              style: DefaultTextStyle.of(context).style.merge(readingStyle),
            ),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(
            maxWidth: math.max(
              1,
              width - 24 - (leading == null ? 0 : 27),
            ),
          );
      final contentHeight = painter.height;
      painter.dispose();
      final filledGeometry = FilledButton.styleFrom(
        backgroundColor: dark ? ZyraColors.espresso : ZyraColors.ivoryTop,
        foregroundColor: dark ? ZyraColors.ivoryTop : ZyraColors.onAction,
        disabledBackgroundColor: ZyraColors.ivoryTop.withValues(alpha: .42),
        disabledForegroundColor: ZyraColors.secondaryStrong,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        side: BorderSide.none,
        shape: const StadiumBorder(),
        minimumSize: Size(0, height),
        textStyle: ZyraText.button(size: textSize),
      );
      final button = SizedBox(
        width: double.infinity,
        height: math.max(
          math.max(
            height,
            height *
                MediaQuery.textScalerOf(context).scale(textSize) /
                textSize,
          ),
          contentHeight + 24,
        ),
        child: outlined
            ? OutlinedButton(
                key: ValueKey(id),
                onPressed: onPressed == null
                    ? null
                    : _action(onPressed, currentVisit: currentVisit),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: ZyraColors.onAction,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  side: BorderSide(
                    color: ZyraColors.warmOverlay.withValues(alpha: .25),
                  ),
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  shown,
                  textAlign: TextAlign.center,
                  style: readingStyle,
                ),
              )
            : FilledButton(
                key: ValueKey(id),
                onPressed: onPressed == null
                    ? null
                    : _action(onPressed, currentVisit: currentVisit),
                style: dark
                    ? filledGeometry
                    : ZyraButtonStyle.main(filledGeometry),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (leading != null) ...[leading, const SizedBox(width: 7)],
                    Flexible(
                      child: Text(
                        shown,
                        textAlign: TextAlign.center,
                        style: readingStyle,
                      ),
                    ),
                  ],
                ),
              ),
      );
      return outlined || !dark
          ? button
          : ZyraFloatingSurface(radius: 999, child: button);
    }

    // Welcome already has the width above its IntrinsicHeight. Reuse it so
    // that measuring the column never queries a LayoutBuilder intrinsically.
    return availableWidth == null
        ? LayoutBuilder(
            builder: (context, constraints) =>
                sizedButton(context, constraints.maxWidth),
          )
        : Builder(builder: (context) => sizedButton(context, availableWidth));
  }

  Widget _quietAction({
    required String id,
    required String label,
    required VoidCallback onPressed,
    Color color = ZyraColors.goldText,
  }) => TextButton(
    key: ValueKey(id),
    onPressed: _action(onPressed),
    style: TextButton.styleFrom(
      foregroundColor: color,
      minimumSize: const Size.fromHeight(44),
      padding: const EdgeInsets.symmetric(vertical: 6),
      textStyle: ZyraText.helper(),
    ),
    child: ZyraAppText(label),
  );

  Widget _later() => Padding(
    padding: const EdgeInsets.only(top: 7),
    child: TextButton(
      key: const ValueKey('signup_finish_later'),
      onPressed: _action(_pause),
      style: TextButton.styleFrom(
        foregroundColor: ZyraColors.goldText,
        textStyle: ZyraText.body(size: 13),
        minimumSize: const Size.fromHeight(32),
        padding: const EdgeInsets.symmetric(vertical: 6),
      ),
      child: const ZyraAppText(ZyraPlannedCopy.k69e0818a95ac),
    ),
  );

  Widget _dots({required bool membership}) {
    final swipe = membership ? _membershipSwipe : _roleSwipe;
    return ZyraProfilesDots(
      count: 2,
      index: membership ? (c.membershipBasic ? 0 : 1) : (c.guardian ? 1 : 0),
      activeWidth: 28,
      size: 6,
      dotKey: (index) =>
          ValueKey('signup_${membership ? 'plan' : 'role'}_dot_$index'),
      itemLabel: (index) => membership
          ? (index == 0
                ? zyraAppCopy(context, 'Seeker Basic')
                : zyraAppCopy(context, 'Seeker One'))
          : (index == 0
                ? zyraAppCopy(context, 'Seeker')
                : zyraAppCopy(context, 'Guardian')),
      canAct: widget.canAct,
      canSelect: () => !swipe.isMoving,
      onSelected: swipe.animateTo,
      exposeSemanticAction: true,
    );
  }

  Widget _role() => Column(
    key: const ValueKey('signup_role'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _header(),
      const SizedBox(height: 41),
      _title(
        'How will you use ZYRA?',
        'Swipe to the one that fits you. You can add the other role later.',
      ),
      const SizedBox(height: 18),
      _dots(membership: false),
      const SizedBox(height: 3),
      Expanded(
        child: ZyraSwipeTrack(
          controller: _roleSwipe,
          index: c.guardian ? 1 : 0,
          itemCount: 2,
          canAct: widget.canAct,
          onSettled: _change<int>((index) => c.setGuardian(index == 1)),
          itemBuilder: (context, index) => _choiceCard(
            monogram: index == 0 ? 'S' : 'G',
            title: index == 0 ? 'Seeker' : 'Guardian',
            eyebrow: index == 0
                ? 'LOOKING FOR A SPOUSE'
                : 'SUPPORTING A FAMILY MEMBER',
            lines: index == 0
                ? const [
                    ZyraSourceCopy('Build your profile and photos'),
                    ZyraSourceCopy('Send and receive Journey requests'),
                    ZyraSourceCopy('Bring your Guardians into each Journey'),
                  ]
                : const [
                    ZyraSourceCopy('Link to your Seeker with their ZYRA Code'),
                    ZyraSourceCopy('See their Journeys as they allow'),
                    ZyraSourceCopy('Lead Family Review as Main Guardian'),
                  ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      _button(id: 'signup_continue', label: 'Continue', onPressed: c.advance),
    ],
  );

  Widget _choiceCard({
    required String monogram,
    required String title,
    required String eyebrow,
    required List<ZyraSourceCopy> lines,
    ZyraSourceCopy? price,
  }) => LayoutBuilder(
    builder: (context, box) => _card(
      Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ZyraGoldRingMonogram(
                    name: monogram,
                    size: 76,
                    fontSize: monogram.length > 1 ? 14 : 32,
                    child: monogram.length > 1
                        ? ZyraAppText(
                            monogram,
                            style: ZyraText.body(
                              size: 14,
                              color: ZyraColors.goldText,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ZyraAppText(title, style: ZyraText.smallTitle()),
                        const SizedBox(height: 3),
                        ZyraAppText(eyebrow, style: ZyraText.label()),
                      ],
                    ),
                  ),
                ],
              ),
              if (price != null) ...[
                const SizedBox(height: 20),
                _sourceText(price, ZyraText.helper(color: ZyraColors.goldText)),
              ],
            ],
          ),
          Column(
            children: [
              for (final line in lines)
                Container(
                  constraints: const BoxConstraints(minHeight: 52),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: ZyraColors.divider)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.check, color: ZyraColors.goldText, size: 15),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _sourceText(line, ZyraText.body(size: 14)),
                      ),
                    ],
                  ),
                ),
              SizedBox(
                height: math.max(
                  40,
                  box.hasBoundedHeight
                      ? box.maxHeight * (price == null ? .255 : .225)
                      : 0,
                ),
              ),
            ],
          ),
        ],
      ),
      center: false,
    ),
  );

  void _holdMembership() {
    showZyraGlassNotice(
      context: context,
      icon: Icons.info_outline,
      title: 'Not available in this build',
      body: ZyraMembershipCatalog.availability,
      buttonLabel: 'Back to cards',
    );
  }

  void _showSourceNotice(ZyraSourceCopy copy) {
    if (!widget.canAct()) return;
    ScaffoldMessenger.maybeOf(
      context,
    )?.showSnackBar(SnackBar(content: _sourceText(copy, const TextStyle())));
  }

  void _showPreviewNotice(String message) {
    if (!widget.canAct()) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: zyraAppReadingStyle(context, const TextStyle(), text: message),
        ),
      ),
    );
  }

  Widget _membership({required bool scrollable}) => Column(
    key: const ValueKey('signup_membership'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _header(),
      const SizedBox(height: 41),
      _title(
        'Choose your membership',
        'Swipe to the one you want. Change any time in Membership.',
      ),
      const SizedBox(height: 18),
      _dots(membership: true),
      const SizedBox(height: 3),
      // In the accessible outer scroll, the plan and fine print must be
      // allowed to take their full text height. Keep the normal bounded track.
      if (scrollable)
        _membershipPlans()
      else
        Expanded(child: _membershipPlans()),
      const SizedBox(height: 8),
      ZyraPurchaseFinePrint(
        offer: c.membershipBasic
            ? ZyraPurchaseOffer.seekerBasic
            : ZyraPurchaseOffer.seekerOne,
        onNotice: _showPreviewNotice,
        onSourceNotice: _showSourceNotice,
        canAct: widget.canAct,
        canRetainLegal: () =>
            mounted &&
            (widget.canRetainLegal?.call() ?? widget.canAct()) &&
            c.step == ZyraSignupStep.membership,
        signupLegal: true,
      ),
      const SizedBox(height: 8),
      _button(
        id: 'signup_membership_checkout',
        label: c.membershipBasic
            ? 'Pay £{0} for Seeker Basic'
            : 'Start {0} days free, then £{1} a month',
        labelArguments: c.membershipBasic
            ? const {
                '0': ZyraPoundsArgument(
                  ZyraMembershipCatalog.basicJoiningPence,
                ),
              }
            : const {
                '0': 14,
                '1': ZyraPoundsArgument(
                  ZyraMembershipCatalog.seekerOneMonthlyPence,
                ),
              },
        onPressed: c.verified
            ? c.membershipBasic
                  ? _holdMembership
                  : () => _showSourceNotice(
                      const ZyraSourceCopy(ZyraPlannedCopy.k93193c4de133),
                    )
            : null,
      ),
    ],
  );

  Widget _membershipPlans() => ZyraSwipeTrack(
    controller: _membershipSwipe,
    sizeToVisibleCards: true,
    index: c.membershipBasic ? 0 : 1,
    itemCount: 2,
    canAct: widget.canAct,
    onSettled: _change<int>((index) => c.setMembershipBasic(index == 0)),
    itemBuilder: (context, index) => _choiceCard(
      monogram: index == 0 ? 'BASIC' : 'ONE',
      title: index == 0 ? 'Seeker Basic' : 'Seeker One',
      eyebrow: index == 0 ? 'START SIMPLE' : 'EVERYTHING ZYRA OFFERS',
      price: index == 0
          ? const ZyraSourceCopy(
              '£{0} once',
              arguments: {
                '0': ZyraPoundsArgument(
                  ZyraMembershipCatalog.basicJoiningPence,
                ),
              },
            )
          : const ZyraSourceCopy(
              '{0} days free, then £{1} a month',
              arguments: {
                '0': 14,
                '1': ZyraPoundsArgument(
                  ZyraMembershipCatalog.seekerOneMonthlyPence,
                ),
              },
            ),
      lines: index == 0
          ? const [
              ZyraSourceCopy('{0} Journey place', arguments: {'0': 1}),
              ZyraSourceCopy(
                '{0} profiles every {1} hours',
                arguments: {'0': 25, '1': 4},
              ),
              ZyraSourceCopy(
                '{0} Guardians, {1} on the free place',
                arguments: {'0': 10, '1': 1},
              ),
            ]
          : const [
              ZyraSourceCopy('{0} Journey places', arguments: {'0': 3}),
              ZyraSourceCopy('Unlimited profiles and all filters'),
              ZyraSourceCopy(
                '{0} Guardians on any plan',
                arguments: {'0': 10},
              ),
            ],
    ),
  );

  Widget _gender() => Column(
    key: const ValueKey('signup_gender'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _header(),
      const SizedBox(height: 41),
      _title('Gender', 'This decides which profiles you see.'),
      const SizedBox(height: 20),
      for (final (index, label) in ['Male', 'Female'].indexed) ...[
        if (index > 0) const SizedBox(height: 14),
        Expanded(child: _genderCard(label)),
      ],
      const SizedBox(height: 12),
      _button(
        id: 'signup_continue',
        label: 'Continue',
        onPressed: c.canContinue ? c.advance : null,
      ),
    ],
  );

  Widget _genderCard(String label) {
    final selected = c.gender == label.toLowerCase();
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: zyraAppCopy(context, label),
      child: ZyraFloatingSurface(
        child: Material(
          color: ZyraColors.cardSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(
              color: selected
                  ? ZyraColors.journeyGold
                  : ZyraColors.surfaceBorder,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: InkWell(
            key: ValueKey('signup_gender_${label.toLowerCase()}'),
            borderRadius: BorderRadius.circular(22),
            onTap: _action(() => c.setGender(label.toLowerCase())),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ZyraGoldRingMonogram(
                    name: label,
                    size: 84,
                    fontSize: 36,
                    gradient: selected
                        ? LinearGradient(
                            colors: [
                              ZyraColors.journeyGold.withValues(alpha: .12),
                              ZyraColors.journeyGold.withValues(alpha: .12),
                            ],
                          )
                        : null,
                  ),
                  const SizedBox(height: 16),
                  ZyraAppText(label, style: ZyraText.bigLine()),
                  if (selected) ...[
                    const SizedBox(height: 8),
                    ZyraAppText(
                      ZyraPlannedCopy.k3f286281590c,
                      style: ZyraText.label(color: ZyraColors.goldText),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _step() {
    final allSet = c.step == ZyraSignupStep.allSet;
    final verify = c.step == ZyraSignupStep.verify;
    return Column(
      key: ValueKey('signup_${c.step.name}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.onEditDone == null) _header(),
        const SizedBox(height: 20),
        Expanded(child: _card(_stepContent(), center: allSet)),
        const SizedBox(height: 12),
        _button(
          id: allSet
              ? 'signup_enter'
              : verify
              ? 'signup_verify_now'
              : 'signup_continue',
          label: widget.onEditDone != null
              ? 'Done'
              : allSet
              ? 'Enter ZYRA'
              : verify
              ? (c.verificationDeferred ? 'Continue' : 'Verify now')
              : 'Continue',
          onPressed: !c.canContinue
              ? null
              : widget.onEditDone ??
                    (allSet
                        ? () {
                            if (c.enterZyra()) {
                              widget.onEnter();
                            }
                          }
                        : c.advance),
        ),
        if (widget.onEditDone == null && c.step == ZyraSignupStep.addSeeker)
          _quietAction(
            id: 'signup_seeker_later',
            label: 'Do this later',
            onPressed: c.skip,
          ),
        if (widget.onEditDone == null && verify && !c.verificationDeferred)
          _quietAction(
            id: 'signup_verify_later',
            label: 'Do this later',
            onPressed: c.verifyLater,
          ),
        if (c.isSetup && !allSet && widget.onEditDone == null) _later(),
      ],
    );
  }

  Widget _stepContent() => switch (c.step) {
    ZyraSignupStep.name => _name(),
    ZyraSignupStep.dateOfBirth => _dateOfBirth(),
    ZyraSignupStep.location ||
    ZyraSignupStep.nationality ||
    ZyraSignupStep.ethnicity => _searchPage(),
    ZyraSignupStep.photos => _photos(),
    ZyraSignupStep.relationship => _relationship(),
    ZyraSignupStep.addSeeker => _addSeeker(),
    ZyraSignupStep.verify => _verify(),
    ZyraSignupStep.aboutYou => _about(),
    ZyraSignupStep.addGuardian => _addGuardian(),
    ZyraSignupStep.allSet => _allSet(),
    _ => const SizedBox.shrink(),
  };

  Widget _input({
    required String id,
    required String value,
    required String hint,
    required ValueChanged<String> onChanged,
    int? limit,
    String? error,
    TextInputType? keyboardType,
    int lines = 1,
    bool numeric = false,
    bool countFromZero = false,
  }) {
    final shownHint = numeric || id == 'seeker_code'
        ? hint
        : zyraAppCopy(context, hint);
    return TextField(
      contextMenuBuilder: zyraPreviewTextFieldContextMenu(context),
      key: ValueKey('signup_$id'),
      controller: _text(id, value),
      onChanged: _change(onChanged),
      enabled: widget.canAct(),
      keyboardType: keyboardType,
      maxLines: lines,
      textInputAction: lines == 1
          ? TextInputAction.next
          : TextInputAction.newline,
      textCapitalization: numeric
          ? TextCapitalization.none
          : TextCapitalization.sentences,
      inputFormatters: [
        if (numeric) FilteringTextInputFormatter.digitsOnly,
        if (limit != null) LengthLimitingTextInputFormatter(limit),
      ],
      style: zyraAppReadingStyle(context, ZyraText.subheading(), text: value),
      strutStyle: numeric || id == 'seeker_code'
          ? null
          : zyraInputStrut(context, value),
      textDirection: ZyraLanguageScope.maybeOf(context) == null
          ? null
          : numeric || id == 'seeker_code'
          ? TextDirection.ltr
          : value.isEmpty
          ? null
          : zyraOriginalTextDirection(context, value),
      textAlign: numeric || id == 'seeker_code'
          ? TextAlign.start
          : zyraOriginalTextAlign(context, TextAlign.start) ?? TextAlign.start,
      cursorColor: ZyraColors.journeyGold,
      decoration: InputDecoration(
        hintText: shownHint,
        hintStyle: zyraAppReadingStyle(
          context,
          ZyraText.subheading(color: ZyraColors.secondaryText),
          text: shownHint,
        ),
        suffixIconConstraints: const BoxConstraints(minHeight: 24),
        suffixIcon:
            limit != null &&
                !numeric &&
                lines == 1 &&
                (countFromZero || limit - value.characters.length <= 5)
            ? Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Text(
                  '${zyraAppArgument(context, value.characters.length)}/${zyraAppArgument(context, limit)}',
                  textDirection: ZyraLanguageScope.maybeOf(context) == null
                      ? null
                      : TextDirection.ltr,
                  style: ZyraText.subtext(
                    size: 12,
                    color: value.characters.length == limit
                        ? ZyraColors.goldText
                        : ZyraColors.secondaryText,
                  ),
                ),
              )
            : null,
        filled: error != null,
        fillColor: ZyraColors.dangerText.withValues(alpha: .045),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ZyraCardMetrics.innerRadius),
          borderSide: BorderSide(
            color: error != null
                ? ZyraColors.dangerText
                : ZyraColors.surfaceBorder,
            width: error != null ? 1.5 : 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ZyraCardMetrics.innerRadius),
          borderSide: BorderSide(
            color: error != null
                ? ZyraColors.dangerText
                : ZyraColors.surfaceBorder,
            width: error != null ? 1.5 : 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ZyraCardMetrics.innerRadius),
          borderSide: BorderSide(
            color: error != null
                ? ZyraColors.dangerText
                : ZyraColors.journeyGold,
            width: error != null ? 1.5 : 1,
          ),
        ),
      ),
    );
  }

  Widget _name() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      _title(
        'Your name',
        "Filled in from your {0} account. Check it’s right; you can change it.",
        {'0': c.provider},
      ),
      const SizedBox(height: 20),
      _input(
        id: 'first_name',
        value: c.firstName,
        hint: 'First name',
        limit: 30,
        keyboardType: TextInputType.name,
        countFromZero: widget.onEditDone == null,
        onChanged: c.setFirstName,
      ),
      const SizedBox(height: 12),
      _input(
        id: 'surname',
        value: c.surname,
        hint: 'Surname',
        limit: 40,
        keyboardType: TextInputType.name,
        countFromZero: widget.onEditDone == null,
        onChanged: c.setSurname,
      ),
    ],
  );

  Widget _dateOfBirth() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      _title(
        'Date of birth',
        'ZYRA is for adults aged {0} and over. Your identity check confirms it later.',
        {'0': 18},
      ),
      const SizedBox(height: 20),
      Row(
        children: [
          Expanded(
            flex: 5,
            child: _input(
              id: 'day',
              value: c.day,
              hint: 'DD',
              limit: 2,
              numeric: true,
              keyboardType: TextInputType.number,
              onChanged: c.setDay,
              error: c.under18 || c.invalidCalendarDate || c.dayError != null
                  ? c.dateError
                  : null,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 5,
            child: _input(
              id: 'month',
              value: c.month,
              hint: 'MM',
              limit: 2,
              numeric: true,
              keyboardType: TextInputType.number,
              onChanged: c.setMonth,
              error: c.under18 || c.invalidCalendarDate || c.monthError != null
                  ? c.dateError
                  : null,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 7,
            child: _input(
              id: 'year',
              value: c.year,
              hint: 'YYYY',
              limit: 4,
              numeric: true,
              keyboardType: TextInputType.number,
              onChanged: c.setYear,
              error: c.under18 || c.invalidCalendarDate || c.yearError != null
                  ? c.dateError
                  : null,
            ),
          ),
        ],
      ),
      if (c.dateError != null) ...[
        const SizedBox(height: 10),
        ZyraAppText(
          c.dateError!,
          style: ZyraText.subtext(size: 12, color: ZyraColors.dangerText),
        ),
      ] else if (c.age != null) ...[
        const SizedBox(height: 10),
        ZyraAppText(
          '{0} years old',
          arguments: {'0': zyraAppArgument(context, c.age)},
          style: ZyraText.subtext(size: 13, color: ZyraColors.goldText),
        ),
      ],
    ],
  );

  Widget _searchPage() {
    final location = c.step == ZyraSignupStep.location;
    final ethnicity = c.step == ZyraSignupStep.ethnicity;
    final sampleChoices = location
        ? const [
            'London',
            'Birmingham',
            'Manchester',
            'Leeds',
            'Bradford',
            'Leicester',
          ]
        : ethnicity
        ? const [
            'Pakistani',
            'Bangladeshi',
            'Indian',
            'Arab',
            'Somali',
            'Nigerian',
            'British',
          ]
        : const [
            'British',
            'Pakistani',
            'Bangladeshi',
            'Indian',
            'Somali',
            'Nigerian',
          ];
    final choices = {
      ...sampleChoices,
      if (!location) ...(ethnicity ? zyraEthnicityNames : zyraNationalityNames),
    };
    final kind = ethnicity
        ? ZyraReferenceCopyKind.ethnicity
        : ZyraReferenceCopyKind.nationality;
    String display(String value) =>
        location ? value : zyraReferenceCopy(context, kind, value);
    final results = choices
        .where(
          (item) =>
              item.toLowerCase().contains(_search.toLowerCase()) ||
              display(item).toLowerCase().contains(_search.toLowerCase()),
        )
        .take(6)
        .toList();
    final selected = ethnicity
        ? c.ethnicities.toList()
        : [
            if (location ? c.location != null : c.nationality != null)
              (location ? c.location! : c.nationality!),
          ];
    void choose(String value) {
      if (ethnicity) {
        c.toggleEthnicity(value);
      } else if (location) {
        c.setLocation('$value, United Kingdom');
      } else {
        c.setNationality(value);
      }
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _title(
          location
              ? 'Where do you live?'
              : ethnicity
              ? 'Ethnicity'
              : 'Nationality',
          location
              ? 'Your town or city shows on your profile.'
              : ethnicity
              ? 'Choose all that apply. Shown on your profile.'
              : 'Shown on your profile.',
        ),
        const SizedBox(height: 18),
        _input(
          id: 'search',
          value: _search,
          hint: ethnicity
              ? 'Type to search, choose all that apply'
              : 'Type to search',
          onChanged: (value) => setState(() => _search = value),
        ),
        if (selected.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 7,
            runSpacing: 6,
            children: [
              for (final value in selected)
                ActionChip(
                  key: ValueKey('signup_remove_$value'),
                  label: Text(
                    '${display(value)} ×',
                    style: zyraAppReadingStyle(
                      context,
                      ZyraText.body(size: 12, color: ZyraColors.goldText),
                      text: display(value),
                    ),
                  ),
                  backgroundColor: ZyraColors.journeyGold.withValues(
                    alpha: .07,
                  ),
                  side: BorderSide(color: ZyraColors.journeyGold),
                  shape: const StadiumBorder(),
                  onPressed: _action(() {
                    if (ethnicity) {
                      c.toggleEthnicity(value);
                    } else if (location) {
                      c.setLocation(null);
                    } else {
                      c.setNationality(null);
                    }
                  }),
                ),
            ],
          ),
        ],
        const SizedBox(height: 8),
        if (results.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: ZyraAppText(
              ZyraPlannedCopy.k7d270eb84396,
              style: ZyraText.body(size: 14),
            ),
          )
        else
          for (final value in results)
            Container(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: ZyraColors.divider)),
              ),
              child: InkWell(
                key: ValueKey('signup_choice_$value'),
                onTap: _action(() => choose(value)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          display(value),
                          style: zyraAppReadingStyle(
                            context,
                            ZyraText.body(size: 14),
                            text: display(value),
                          ),
                        ),
                      ),
                      if (selected.contains(value) ||
                          (location &&
                              c.location?.startsWith('$value,') == true))
                        Icon(Icons.check, size: 15, color: ZyraColors.goldText),
                    ],
                  ),
                ),
              ),
            ),
      ],
    );
  }

  Widget _photos() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _title(
        'Add your photos',
        'Add at least one. Your first photo is your profile picture everywhere.',
      ),
      const SizedBox(height: 20),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 9,
          mainAxisSpacing: 10,
          childAspectRatio: .75,
        ),
        itemCount: 6,
        itemBuilder: (context, index) {
          final filled = index < c.photos.length;
          return Semantics(
            button: true,
            label: filled
                ? zyraAppCopy(
                    context,
                    'Remove photo {0}',
                    arguments: {'0': zyraAppArgument(context, index + 1)},
                  )
                : zyraAppCopy(
                    context,
                    'Add photo {0}',
                    arguments: {'0': zyraAppArgument(context, index + 1)},
                  ),
            child: InkWell(
              key: ValueKey('signup_photo_$index'),
              borderRadius: BorderRadius.circular(16),
              onTap: _action(() {
                if (filled) {
                  c.removePhoto(index);
                } else if (widget.samplePhotos.isNotEmpty) {
                  c.addPhoto(
                    widget.samplePhotos[c.photos.length %
                        widget.samplePhotos.length],
                  );
                }
              }),
              child: filled
                  ? Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: index == 0
                              ? ZyraColors.journeyGold
                              : ZyraColors.surfaceBorder,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: ZyraProfileImage(c.photos[index]),
                    )
                  : CustomPaint(
                      painter: _DashedPhotoBorder(),
                      child: Center(
                        child: Icon(
                          Icons.add,
                          size: 22,
                          color: ZyraColors.journeyGold,
                        ),
                      ),
                    ),
            ),
          );
        },
      ),
      const SizedBox(height: 14),
      const ZyraPhotoRulesCard(),
    ],
  );

  Widget _relationship() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _title(
        'Who are you\nto your Seeker?',
        'This shows on your Guardian card.',
      ),
      const SizedBox(height: 20),
      Wrap(
        spacing: 8,
        runSpacing: 10,
        children: [
          for (final label in [
            'Father',
            'Mother',
            'Brother',
            'Sister',
            'Uncle',
            'Aunt',
            'Other',
          ])
            ZyraFloatingSurface(
              radius: 999,
              child: ChoiceChip(
                key: ValueKey('signup_relationship_$label'),
                label: Text(
                  zyraAppCopy(context, label),
                  style: ZyraText.body(
                    size: 14,
                    color: c.relationship == label
                        ? ZyraColors.goldText
                        : ZyraColors.espresso,
                  ),
                ),
                selected: c.relationship == label,
                showCheckmark: false,
                backgroundColor: ZyraColors.cardSurface,
                selectedColor: ZyraColors.journeyGold.withValues(alpha: .06),
                side: BorderSide(
                  color: c.relationship == label
                      ? ZyraColors.journeyGold
                      : ZyraColors.surfaceBorder,
                ),
                shape: const StadiumBorder(),
                onSelected: _change<bool>((_) => c.setRelationship(label)),
              ),
            ),
        ],
      ),
    ],
  );

  Widget _addSeeker() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _title(
        'Add your Seeker',
        'Enter the ZYRA Code your Seeker shares with you. They still choose whether to link.',
      ),
      const SizedBox(height: 20),
      _input(
        id: 'seeker_code',
        value: c.seekerCode,
        hint: 'ZYRA–XXXX–XXXX–XXXX–XXXX–XXXX',
        onChanged: c.setSeekerCode,
        error: c.seekerCode.isNotEmpty && c.pendingSeekerName == null
            ? 'Invalid code. Please try again.'
            : null,
      ),
      if (c.seekerCode.isNotEmpty && c.pendingSeekerName == null) ...[
        const SizedBox(height: 8),
        ZyraAppText(
          'Invalid code. Please try again.',
          style: ZyraText.subtext(size: 12, color: ZyraColors.dangerText),
        ),
      ],
    ],
  );

  Widget _verify() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      _title(
        'Verify your identity',
        'Every member is checked so families can trust who they meet. It takes about {0} minutes.',
        {'0': 2},
      ),
      Column(
        children: [
          for (final (index, line) in [
            'A photo of your passport or driving licence',
            'A short selfie video, so we know it’s really you',
            'We confirm your name and that you’re 18 or over',
          ].indexed)
            Container(
              constraints: const BoxConstraints(minHeight: 74),
              padding: const EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: ZyraColors.divider)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: ZyraColors.journeyGold.withValues(alpha: .6),
                      ),
                    ),
                    child: ZyraAppText(
                      ZyraPlannedCopy.ka00644508de9,
                      arguments: {"0": zyraAppArgument(context, index + 1)},
                      style: ZyraText.body(color: ZyraColors.goldText),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: ZyraAppText(line, style: ZyraText.body(size: 14)),
                  ),
                ],
              ),
            ),
        ],
      ),
      Column(
        children: [
          if (c.verificationDeferred)
            ZyraAppText(
              key: const ValueKey('signup_verify_deferred_message'),
              ZyraPlannedCopy.k2ad05a0637c2,
              style: ZyraText.helper(),
              textAlign: TextAlign.center,
            ),
        ],
      ),
    ],
  );

  Widget _ready() => Column(
    key: const ValueKey('signup_account_ready'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(),
          const SizedBox(height: 26),
          Center(
            child: ZyraGoldRingMonogram(
              name: c.firstName.isEmpty ? 'Z' : c.firstName,
              size: 84,
              fontSize: 36,
            ),
          ),
          const SizedBox(height: 18),
          ZyraAppText(
            c.firstName.isEmpty ? 'Welcome to ZYRA' : 'Welcome, {0}',
            arguments: c.firstName.isEmpty ? const {} : {'0': c.firstName},
            textAlign: TextAlign.center,
            style: ZyraText.pageTitle(),
          ),
          const SizedBox(height: 8),
          ZyraAppText(
            ZyraPlannedCopy.k8b155a152a2f,
            textAlign: TextAlign.center,
            style: ZyraText.helper(),
          ),
          const SizedBox(height: 20),
          ZyraFloatingSurface(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: ZyraColors.cardSurface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: ZyraColors.surfaceBorder),
              ),
              child: Column(
                children: [
                  _checklist(
                    'Identity check',
                    c.verified ? 'Done' : 'Needed to see profiles',
                    done: c.verified,
                  ),
                  if (c.guardian)
                    _checklist(
                      'Your Seeker linked',
                      c.linkedSeekerName == null ? 'Add their code' : 'Done',
                      done: c.linkedSeekerName != null,
                    )
                  else ...[
                    _checklist(
                      'Photos',
                      c.photos.isNotEmpty ? 'Done' : 'Add a photo',
                      done: c.photos.isNotEmpty,
                    ),
                    _checklist(
                      'Partner preferences',
                      'Set any time in Profile',
                    ),
                    _checklist(
                      'Guardians',
                      'Optional · add any time',
                      last: true,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _button(
            id: 'signup_finish_setup',
            label: 'Finish setting up',
            onPressed: c.resumeSetup,
          ),
          const SizedBox(height: 10),
          _quietAction(
            id: 'signup_look_around',
            label: 'Look around first',
            onPressed: _pause,
            color: ZyraColors.espresso,
          ),
          const SizedBox(height: 12),
          ZyraAppText(
            ZyraPlannedCopy.kf898a65b4386,
            textAlign: TextAlign.center,
            style: ZyraText.helper(),
          ),
        ],
      ),
    ],
  );

  Widget _checklist(
    String title,
    String detail, {
    bool done = false,
    bool last = false,
  }) => Container(
    constraints: const BoxConstraints(minHeight: 52),
    decoration: BoxDecoration(
      border: last
          ? null
          : Border(bottom: BorderSide(color: ZyraColors.divider)),
    ),
    padding: const EdgeInsets.symmetric(vertical: 13),
    child: LayoutBuilder(
      builder: (context, box) {
        final shownTitle = zyraAppCopy(context, title);
        final titleStyle = DefaultTextStyle.of(context).style.merge(
          zyraAppReadingStyle(context, ZyraText.mainText(), text: shownTitle),
        );
        final titleMeasure = TextPainter(
          text: TextSpan(text: shownTitle, style: titleStyle),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final titleWidth = math.min(
          titleMeasure.width,
          (box.maxWidth - 42) / 2,
        );
        titleMeasure.dispose();
        return Row(
          children: [
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? ZyraColors.positiveGreen : null,
                border: done
                    ? null
                    : Border.all(
                        color: ZyraColors.warmOverlay.withValues(alpha: .3),
                      ),
              ),
              child: done
                  ? const Icon(
                      Icons.check,
                      color: ZyraColors.ivoryTop,
                      size: 13,
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: titleWidth,
              child: Text(shownTitle, style: titleStyle),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: ZyraAppText(
                  detail,
                  textAlign: TextAlign.end,
                  style: ZyraText.helper(
                    color: done
                        ? ZyraColors.secondaryText
                        : ZyraColors.goldText,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );

  Widget _about() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _title(
        'A few words about you',
        'Families read this first. Keep it simple and true.',
      ),
      const SizedBox(height: 20),
      _input(
        id: 'about_you',
        value: c.aboutYou,
        hint: 'For example: what matters to you, your work, your family.',
        onChanged: c.setAboutYou,
        limit: 300,
        lines: 6,
        keyboardType: TextInputType.multiline,
      ),
      const SizedBox(height: 5),
      Text(
        '${zyraAppArgument(context, c.aboutYou.characters.length)}/${zyraAppArgument(context, 300)}',
        textAlign: TextAlign.end,
        style: ZyraText.subtext(
          size: 12,
          color: c.aboutYou.characters.length == 300
              ? ZyraColors.goldText
              : null,
        ),
      ),
    ],
  );

  String get _displayCode {
    final groups = widget.ownCode.split('-');
    if (groups.length == 6 && groups.first == 'ZYRA') {
      return '${groups.take(4).join(' · ')}\n${groups.skip(4).join(' · ')}';
    }
    return widget.ownCode.replaceAll('-', ' · ');
  }

  Widget _addGuardian() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _title(
        'Add a Guardian',
        c.verified
            ? 'A parent or family member who walks the Journey with you. Share your ZYRA Code with them; you still choose who links.'
            : 'Guardians only link to verified members. Verify your identity first; it takes about {0} minutes.',
        c.verified ? const {} : const {'0': 2},
      ),
      const SizedBox(height: 20),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: ZyraColors.surfaceBorder),
        ),
        child: c.verified
            ? Column(
                children: [
                  ZyraAppText(
                    ZyraPlannedCopy.k2adaebc21788,
                    style: ZyraText.chapterLabel(color: ZyraColors.goldText),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _displayCode,
                    textAlign: TextAlign.center,
                    style: ZyraText.helper().copyWith(letterSpacing: 1.8),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    key: const ValueKey('signup_share_code'),
                    onPressed: _action(widget.onShareCode),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ZyraColors.goldText,
                      side: BorderSide(color: ZyraColors.journeyGold),
                      shape: const StadiumBorder(),
                    ),
                    child: ZyraAppText(
                      ZyraPlannedCopy.kb02094c88228,
                      style: ZyraText.button(
                        size: 13,
                        color: ZyraColors.goldText,
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: ZyraColors.journeyGold),
                    ),
                    child: Icon(
                      Icons.shield_outlined,
                      color: ZyraColors.journeyGold,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ZyraAppText(
                    ZyraPlannedCopy.kd2d6121bc0a9,
                    style: ZyraText.chapterLabel(color: ZyraColors.goldText),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    key: const ValueKey('signup_guardian_verify_now'),
                    onPressed: _action(
                      widget.onVerifyIdentity ??
                          () => c.setStep(ZyraSignupStep.verify),
                    ),
                    child: ZyraAppText(
                      ZyraPlannedCopy.kdb383efba6ae,
                      style: ZyraText.button(
                        size: 13,
                        color: ZyraColors.goldText,
                      ),
                    ),
                  ),
                ],
              ),
      ),
      const SizedBox(height: 18),
      ZyraAppText(
        c.verified
            ? 'You can also do this later from the Guardian tab.'
            : 'Once you’re verified, add a Guardian from the Guardian tab.',
        textAlign: TextAlign.center,
        style: ZyraText.helper(),
      ),
    ],
  );

  Widget _allSet() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 84,
        height: 84,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: ZyraColors.positiveGreen.withValues(alpha: .12),
        ),
        child: Icon(Icons.check, size: 43, color: ZyraColors.positiveGreen),
      ),
      const SizedBox(height: 30),
      ZyraAppText(ZyraPlannedCopy.kf195f8e22631, style: ZyraText.pageTitle()),
      const SizedBox(height: 12),
      ZyraAppText(
        ZyraPlannedCopy.k3f845942288e,
        textAlign: TextAlign.center,
        style: ZyraText.helper().copyWith(height: 1.45),
      ),
    ],
  );
}

class _DashedPhotoBorder extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(.5),
          const Radius.circular(16),
        ),
      );
    final paint = Paint()
      ..color = ZyraColors.journeyGold.withValues(alpha: .5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final metric in path.computeMetrics()) {
      for (double distance = 0; distance < metric.length; distance += 5) {
        canvas.drawPath(
          metric.extractPath(distance, math.min(distance + 2, metric.length)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedPhotoBorder oldDelegate) => false;
}
