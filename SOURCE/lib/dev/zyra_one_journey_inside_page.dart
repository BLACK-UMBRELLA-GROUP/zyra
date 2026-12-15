import 'zyra_preview_context_menu.dart';
import 'zyra_inside_case_copy_keys.dart';
import 'zyra_named_journey_copy_keys.dart';
import 'zyra_original_text_direction.dart';
import 'zyra_input_reading_metrics.dart';
import 'zyra_named_copy_keys.dart';
import 'zyra_app_language.dart';
import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
// LOCK 53 / DOC-ZYRA-0588. Fictional preview presentation; authority stays
// with the admitted host and the attempt-bound local state.
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/zyra_compatibility_area.dart';
import '../theme/zyra_button_style.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_floating_surface.dart';
import '../widgets/zyra_seeker_avatar.dart';
import 'zyra_compatibility_demo.dart';
import 'zyra_one_journey_inside_content.dart';
import 'zyra_one_journey_inside_state.dart';
import 'zyra_language_controller.dart';
import 'zyra_translatable_text.dart';

part 'zyra_one_journey_inside_guardian.dart';

class ZyraInsideGuardian {
  const ZyraInsideGuardian({
    required this.name,
    required this.relationship,
    this.isMain = false,
    this.canRead = true,
    this.viewer = false,
  });
  final String name, relationship;
  final bool isMain, canRead, viewer;
}

class ZyraInsideMessage {
  const ZyraInsideMessage({
    required this.text,
    required this.mine,
    required this.time,
    this.author,
  });
  final String text, time;
  final String? author;
  final bool mine;
}

class ZyraOneJourneyInsidePage extends StatefulWidget {
  const ZyraOneJourneyInsidePage({
    super.key,
    required this.state,
    required this.onLeave,
    required this.onOptions,
    required this.onCompatibility,
    required this.onBio,
    required this.onMakeMain,
    required this.onInvite,
    required this.onChanged,
    required this.onSend,
    this.ownMainName = 'Hassan',
    this.peerMainName = 'Y. Khan',
    this.ownPhoto,
    this.peerPhoto,
    this.ownOne = true,
    this.peerOne = true,
    this.ownGuardians = const [],
    this.peerGuardians = const [],
    this.messages = const [],
    this.conversationSeen = false,
    this.showTitle = false,
    this.arabicOnly = false,
    this.compatibilityScore = 87,
    this.canInteract,
    this.canPresentOwnedSheet,
    this.canPresentOwnedConfirm,
    this.ownCompatibilityUnlocked = false,
    this.guardian = false,
    this.guardianMain = false,
    this.guardianBasic = false,
    this.guardianChat = false,
    this.ownName = 'Adam',
    this.ownPhotoSource,
    this.ownPhotoAlignment = Offset.zero,
    this.onCircle,
    this.endedSummary,
    this.guardianScoreAvailable = false,
    this.guardianCompatibilityActionKey,
    this.guardianOwnMainAuthor = true,
    this.guardianAnswerAuthorName = 'Hassan',
    this.onTitlePresented,
    this.onCompatibilityFromSheet,
    this.onCircleFromSheet,
  });
  final ZyraJourneyInsideState state;
  final VoidCallback onLeave,
      onOptions,
      onCompatibility,
      onBio,
      onMakeMain,
      onInvite,
      onChanged;
  final ValueChanged<String> onSend;
  final String ownMainName, peerMainName;
  final ImageProvider? ownPhoto, peerPhoto;
  final bool ownOne, peerOne, conversationSeen, showTitle, arabicOnly;
  final int compatibilityScore;
  final bool ownCompatibilityUnlocked;
  final bool guardian, guardianMain, guardianBasic, guardianChat;
  final String ownName;
  final String? ownPhotoSource;
  final Offset ownPhotoAlignment;
  final VoidCallback? onCircle;
  final bool guardianScoreAvailable, guardianOwnMainAuthor;
  final String guardianAnswerAuthorName;
  final String? guardianCompatibilityActionKey;
  final VoidCallback? onTitlePresented;
  final void Function(bool Function() isCurrentSheet)? onCompatibilityFromSheet,
      onCircleFromSheet;
  final ({
    String endedBy,
    String reason,
    String dates,
    int stage,
    String stageName,
  })?
  endedSummary;
  final bool Function()? canInteract,
      canPresentOwnedSheet,
      canPresentOwnedConfirm;
  final List<ZyraInsideGuardian> ownGuardians, peerGuardians;
  final List<ZyraInsideMessage> messages;
  @override
  State<ZyraOneJourneyInsidePage> createState() => _InsidePageState();
}

class _InsidePageState extends State<ZyraOneJourneyInsidePage> {
  final _answer = TextEditingController();
  final _message = TextEditingController();
  Timer? _titleTimer, _clockTimer;
  ModalRoute<void>? _readerRoute;
  bool _readerDismissScheduled = false;
  bool get _readerAuthority =>
      mounted && (widget.canPresentOwnedSheet?.call() ?? s.active);
  void _dismissReader() {
    final route = _readerRoute;
    if (route == null || _readerDismissScheduled) return;
    _readerDismissScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _readerDismissScheduled = false;
      if (route.isActive) route.navigator?.removeRoute(route);
      if (identical(_readerRoute, route)) _readerRoute = null;
    });
  }

  @override
  void didUpdateWidget(covariant ZyraOneJourneyInsidePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _startTitleIfNeeded();
    if (_readerRoute != null && !_readerAuthority) _dismissReader();
    if (!identical(oldWidget.state, widget.state) ||
        oldWidget.guardianMain != widget.guardianMain ||
        oldWidget.guardian != widget.guardian ||
        (!widget.state.active && !_readerAuthority)) {
      _guardianReading = null;
      _answerIdentity = null;
      _answer.clear();
      _message.clear();
    }
  }

  int? _guardianReading;
  bool _guardianOptions = false;
  bool _title = false;
  bool _titleStarted = false;
  String? _answerIdentity;
  ZyraJourneyInsideState get s => widget.state;
  String get name => s.peerName;
  bool get canInteract =>
      mounted &&
      s.active &&
      _readerRoute?.isActive != true &&
      (widget.canInteract?.call() ?? true);
  String get stageTitle => switch (s.stage) {
    1 => 'Salam Exchange',
    2 => s.bio ? 'Journey Bio' : 'Compatibility Reveal',
    3 => 'Meet the Guardians',
    4 => 'Faith & Values',
    5 => 'Building a Life',
    6 => 'Navigating Life',
    7 => 'Family Compatibility',
    _ => 'Open Conversation',
  };
  static const gold = Color(0xFF845F24);
  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (canInteract && s.tick()) widget.onChanged();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _startTitleIfNeeded();
  }

  void _startTitleIfNeeded() {
    if (widget.showTitle &&
        !_titleStarted &&
        s.active &&
        (widget.canInteract?.call() ?? true) &&
        (widget.guardian || !MediaQuery.disableAnimationsOf(context))) {
      _titleStarted = true;
      _title = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && s.active) widget.onTitlePresented?.call();
      });
      _titleTimer = Timer(const Duration(milliseconds: 1800), () {
        if (mounted) setState(() => _title = false);
      });
    }
  }

  @override
  void dispose() {
    _dismissReader();
    _titleTimer?.cancel();
    _clockTimer?.cancel();
    _answer.dispose();
    _message.dispose();
    super.dispose();
  }

  void updatePresentation(VoidCallback action) => setState(action);

  void act(bool Function() action) {
    if (canInteract && action()) widget.onChanged();
  }

  bool get arabicGreetingOnly {
    final language = ZyraLanguageScope.maybeOf(context)?.language;
    return language == null
        ? widget.arabicOnly
        : language == ZyraAppLanguage.arabic;
  }

  Widget text(
    String value,
    TextStyle style, {
    TextAlign align = TextAlign.center,
  }) => Builder(
    // A reader sheet can rebuild while its originating page is deactivating.
    // Resolve inherited presentation state from this rendered text's context.
    builder: (textContext) => Text(
      value,
      style: zyraAppReadingStyle(textContext, style, text: value),
      textAlign: switch (align) {
        TextAlign.left => TextAlign.start,
        TextAlign.right => TextAlign.end,
        _ => align,
      },
    ),
  );
  Widget cap(
    String value, {
    bool location = false,
    TextAlign align = TextAlign.center,
  }) => text(
    value,
    ZyraText.label(color: location ? gold : ZyraColors.secondaryText),
    align: align,
  );
  Widget heading(String value) =>
      text(value, ZyraText.bigLine().copyWith(height: 1.2));
  Widget help(String value, {double top = 10}) => Padding(
    padding: EdgeInsets.only(top: top),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 312),
        child: text(value, ZyraText.helper().copyWith(height: 1.5)),
      ),
    ),
  );
  Widget panel(
    List<Widget> children, {
    EdgeInsetsGeometry padding = const EdgeInsets.fromLTRB(16, 12, 16, 6),
  }) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: ZyraColors.highlightSurface,
      border: Border.all(color: ZyraColors.edgeSoftGold),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
  Widget row(
    String value, {
    IconData icon = Icons.shield_outlined,
    String? status,
    bool divider = true,
  }) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (divider) const Divider(height: 1, color: Color(0x0F3E2E1E)),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Icon(icon, size: 18, color: const Color(0xFFA9792E)),
            const SizedBox(width: 11),
            Expanded(
              child: text(value, ZyraText.mainText(), align: TextAlign.start),
            ),
            if (status != null && status.isNotEmpty) ...[
              const SizedBox(width: 8),
              Flexible(
                child: text(status, ZyraText.helper(), align: TextAlign.end),
              ),
            ],
          ],
        ),
      ),
    ],
  );
  Widget button(
    String label,
    bool Function()? action, {
    String key = 'inside_primary',
  }) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      key: ValueKey(key),
      style: ZyraButtonStyle.main(),
      onPressed: action == null || s.onHold ? null : () => act(action),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: zyraAppReadingStyle(context, const TextStyle(), text: label),
      ),
    ),
  );
  Widget link(String label, VoidCallback action, {String? key}) => TextButton(
    key: key == null ? null : ValueKey(key),
    onPressed: () {
      if (canInteract) action();
    },
    style: TextButton.styleFrom(
      foregroundColor: gold,
      textStyle: ZyraText.mainText(),
    ),
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: zyraAppReadingStyle(context, const TextStyle(), text: label),
    ),
  );
  Widget circle(
    IconData icon,
    VoidCallback? action,
    String label, {
    double size = 38,
    String? key,
  }) => SizedBox(
    width: size,
    height: size,
    child: IconButton(
      key: key == null ? null : ValueKey(key),
      tooltip: label,
      padding: EdgeInsets.zero,
      onPressed: action == null
          ? null
          : () {
              if (canInteract) action();
            },
      style: IconButton.styleFrom(
        backgroundColor: const Color(0xB3FFFDF8),
        side: const BorderSide(color: Color(0x59A9792E)),
      ),
      icon: Icon(icon, color: gold, size: 20),
    ),
  );
  Widget portrait(ImageProvider? image, double size, bool one) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(one ? 3 : 0),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: one ? Border.all(color: ZyraColors.edgeGold, width: 1.5) : null,
    ),
    child: ZyraSeekerAvatar(
      photo: identical(image, widget.ownPhoto)
          ? widget.ownPhotoSource ?? _photoSource(image)
          : _photoSource(image),
      size: size - (one ? 6 : 0),
      alignmentX: identical(image, widget.ownPhoto)
          ? widget.ownPhotoAlignment.dx
          : 0,
      alignmentY: identical(image, widget.ownPhoto)
          ? widget.ownPhotoAlignment.dy
          : 0,
    ),
  );
  String? _photoSource(ImageProvider? image) => switch (image) {
    AssetImage(:final assetName) => assetName,
    MemoryImage(:final bytes) =>
      'data:image/jpeg;base64,${base64Encode(bytes)}',
    NetworkImage(:final url) => url,
    _ => null,
  };

  Widget person(
    String label,
    ImageProvider? image,
    bool one,
    bool done,
    String status, {
    double size = 66,
    double width = 112,
    bool shield = false,
  }) => SizedBox(
    width: width,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            portrait(image, size, one),
            if (done)
              Positioned(
                right: -1,
                bottom: -1,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: const Color(0xFFA9792E),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFF8F1E4),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    shield ? Icons.shield_outlined : Icons.check,
                    size: 13,
                    color: Color(0xFFFBF7F0),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 9),
        text(label, ZyraText.mainText()),
        const SizedBox(height: 2),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 17),
          child: text(
            status.isEmpty ? status : zyraAppCopy(context, status),
            ZyraText.label(
              color: done ? gold : ZyraColors.secondaryText,
            ).copyWith(letterSpacing: 0),
          ),
        ),
      ],
    ),
  );
  Widget pair() {
    final question = s.stage >= 4;
    final review = s.questionMode == ZyraJourneyQuestionMode.familyReview;
    final ownDone = s.onHold
        ? s.ownMainPresent
        : s.stage == 1
        ? s.sentSalam
        : s.stage == 2
        ? (s.bio
              ? s.bioShared
              : s.compatibilityChosen ||
                    widget.guardian && widget.guardianScoreAvailable)
        : s.stage == 3
        ? true
        : s.sealed;
    final peerDone = s.onHold
        ? s.peerMainPresent
        : s.stage == 1
        ? s.peerSentSalam
        : s.stage == 2
        ? (s.bio
              ? s.peerBioShared
              : s.peerCompatibilityChosen ||
                    widget.guardian && widget.guardianScoreAvailable)
        : s.stage == 3
        ? true
        : s.peerSealed;
    String status(bool done) =>
        widget.guardian && s.isQuestionStage && s.answersOpened
        ? 'Answers shared'
        : widget.guardian &&
              s.isQuestionStage &&
              s.questionMode == ZyraJourneyQuestionMode.intro
        ? s.stage == 7
              ? 'Answering'
              : 'Writing'
        : s.onHold || s.stage == 3
        ? (done ? 'Main Guardian here' : 'No Main Guardian')
        : s.stage == 1
        ? (done
              ? 'Salam sent'
              : s.sentSalam
              ? 'Not yet'
              : '')
        : s.stage == 2
        ? (done
              ? s.bio
                    ? 'Bio shared'
                    : 'Chosen'
              : ownDone
              ? 'Not yet'
              : '')
        : s.questionMode == ZyraJourneyQuestionMode.intro
        ? ''
        : review
        ? 'Answers shared'
        : done
        ? 'Answers sealed'
        : 'Still writing';
    if (s.stage == 2 && !s.bio && !s.onHold) {
      final open = widget.guardian
          ? widget.guardianScoreAvailable
          : ownDone && peerDone;
      final seen = open || !widget.guardian && widget.ownCompatibilityUnlocked;
      Widget connector(bool chosen) => Flexible(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 44),
          child: Padding(
            padding: const EdgeInsets.only(top: 57),
            child: SizedBox(
              width: double.infinity,
              height: 2,
              child: CustomPaint(
                painter: _InsideConnectorPainter(solid: chosen),
              ),
            ),
          ),
        ),
      );
      Widget who(bool mine) => Padding(
        padding: const EdgeInsets.only(top: 25),
        child: person(
          mine
              ? widget.guardian
                    ? widget.ownName
                    : zyraAppCopy(context, ZyraPlannedCopy.k08b041935798)
              : name,
          mine ? widget.ownPhoto : widget.peerPhoto,
          mine ? widget.ownOne : widget.peerOne,
          (mine ? ownDone : peerDone) && !open,
          open ? '' : status(mine ? ownDone : peerDone),
          width: 84,
        ),
      );
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            who(true),
            connector(ownDone),
            SizedBox(
              width: 116,
              height: 116,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (seen)
                    SizedBox(
                      width: 109,
                      height: 109,
                      child: CircularProgressIndicator(
                        value: widget.compatibilityScore / 100,
                        strokeWidth: 9,
                        strokeCap: StrokeCap.round,
                        backgroundColor: const Color(0x2EA9792E),
                        color: const Color(0xFFC08A3A),
                      ),
                    )
                  else
                    const Positioned.fill(
                      child: CustomPaint(painter: _InsideLockRingPainter()),
                    ),
                  seen
                      ? TweenAnimationBuilder<double>(
                          tween: Tween(
                            begin:
                                (widget.ownCompatibilityUnlocked ||
                                    MediaQuery.disableAnimationsOf(context))
                                ? widget.compatibilityScore.toDouble()
                                : 0,
                            end: widget.compatibilityScore.toDouble(),
                          ),
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 1300),
                          builder: (_, value, _) => text(
                            '${zyraAppArgument(context, value.round())}%',
                            ZyraText.title(),
                          ),
                        )
                      : const Icon(Icons.lock_outline, color: gold, size: 28),
                ],
              ),
            ),
            connector(peerDone),
            who(false),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          person(
            widget.guardian
                ? widget.ownName
                : zyraAppCopy(context, ZyraPlannedCopy.k08b041935798),
            widget.ownPhoto,
            widget.ownOne,
            widget.endedSummary == null && ownDone,
            widget.endedSummary?.endedBy == widget.ownName
                ? 'Ended it'
                : widget.endedSummary != null
                ? ''
                : status(ownDone),
            size: question || s.onHold || s.stage == 3 ? 66 : 88,
            shield: s.onHold || s.stage == 3,
          ),
          SizedBox(
            width: 40,
            height: question || s.onHold || s.stage == 3 ? 66 : 88,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: -8,
                  right: -8,
                  child: Container(height: 1, color: const Color(0x80A9792E)),
                ),
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ownDone && peerDone
                        ? const Color(0xFFA9792E)
                        : const Color(0xFFF8F1E4),
                    border: Border.all(
                      color: const Color(0xFFA9792E),
                      width: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          person(
            name,
            widget.peerPhoto,
            widget.peerOne,
            widget.endedSummary == null && peerDone,
            widget.endedSummary?.endedBy == name
                ? 'Ended it'
                : widget.endedSummary != null
                ? ''
                : status(peerDone),
            size: question || s.onHold || s.stage == 3 ? 66 : 88,
            shield: s.onHold || s.stage == 3,
          ),
        ],
      ),
    );
  }

  Widget bar() => Row(
    children: List.generate(
      8,
      (i) => Expanded(
        child: Container(
          height: 4,
          margin: EdgeInsetsDirectional.only(end: i == 7 ? 0 : 3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: widget.endedSummary == null && i < s.stage
                ? const Color(0xFFC08A3A)
                : const Color(0x1F3E2E1E),
          ),
        ),
      ),
    ),
  );
  Widget stageLine() => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(
      children: [
        cap(
          '${zyraAppCopy(context, ZyraPlannedCopy.k6e1cfbcabdff, arguments: {'0': zyraAppArgument(context, s.stage), '1': zyraAppArgument(context, 8)}).toUpperCase()} · ${widget.endedSummary != null ? zyraAppCopy(context, ZyraPlannedCopy.k0418e0c6a134) : zyraAppCopy(context, stageTitle).toUpperCase()}${s.onHold ? ' · ${zyraAppCopy(context, ZyraNamedCopy.k451d500e89c1)}' : ''}',
          location: true,
        ),
        const SizedBox(height: 9),
        FractionallySizedBox(widthFactor: .62, child: bar()),
      ],
    ),
  );
  Widget outlinedInitial(String value, {double size = 34}) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: ZyraColors.solidSurface,
      border: Border.all(color: ZyraColors.edgeGold),
    ),
    child: text(value.isEmpty ? '?' : value[0], ZyraText.mainText(color: gold)),
  );

  Widget salamBackChip() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(
      color: ZyraColors.solidSurface,
      border: Border.all(color: ZyraColors.edgeGold),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.check, color: Color(0xFFA9792E), size: 13),
        const SizedBox(width: 4),
        text(
          zyraAppCopy(context, ZyraPlannedCopy.kea4df6d0cddf),
          ZyraText.detail(color: gold),
        ),
      ],
    ),
  );

  Widget guardianRow(ZyraInsideGuardian g, {bool replied = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        outlinedInitial(g.name),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              text(
                widget.guardian && g.viewer
                    ? zyraAppCopy(
                        context,
                        ZyraInsideCaseCopy.kc9ab46e6db3f,
                        arguments: {'0': zyraAppArgument(context, g.name)},
                      )
                    : g.name,
                ZyraText.mainText(),
                align: TextAlign.start,
              ),
              text(
                g.isMain
                    ? zyraAppCopy(
                        context,
                        ZyraInsideCaseCopy.kd1f96e49109d,
                        arguments: {
                          '0': zyraAppArgument(context, g.relationship),
                        },
                      )
                    : g.relationship,
                ZyraText.detail(),
                align: TextAlign.start,
              ),
            ],
          ),
        ),
        if (g.isMain) ...[
          const SizedBox(width: 8),
          if (replied)
            salamBackChip()
          else
            const Icon(
              Icons.shield_outlined,
              color: Color(0xFFA9792E),
              size: 18,
            ),
        ],
      ],
    ),
  );

  Widget guardianPanel(
    String title,
    List<ZyraInsideGuardian> people, {
    bool replied = false,
    String? note,
  }) => panel([
    Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(child: cap(title, align: TextAlign.start)),
        if (note != null && note.isNotEmpty) ...[
          const SizedBox(width: 8),
          text(note, ZyraText.detail()),
        ],
      ],
    ),
    for (var i = 0; i < people.length; i++) ...[
      if (i > 0) const Divider(height: 1, color: Color(0x143E2E1E)),
      guardianRow(people[i], replied: replied),
    ],
  ], padding: const EdgeInsets.fromLTRB(16, 8, 16, 2));

  Widget strongestAreasPanel() {
    if (!widget.ownOne && !widget.ownCompatibilityUnlocked) {
      return panel([
        Row(
          children: [
            const Icon(Icons.lock_outline, color: Color(0xFFA9792E), size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: text(
                zyraAppCopy(
                  context,
                  ZyraInsideCaseCopy.k498560887d5f,
                  arguments: {
                    '0': zyraAppArgument(context, 12),
                    '1': zyraAppArgument(context, name),
                  },
                ),
                ZyraText.helper(),
                align: TextAlign.start,
              ),
            ),
          ],
        ),
      ], padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14));
    }
    final bands = ZyraCompatibilityDemo.bandsFor(s.peerId);
    final areas = ZyraCompatibilityArea.values
        .where((area) => bands[area] == ZyraCompatibilityBand.strong)
        .take(3)
        .toList();
    return panel([
      cap(
        zyraAppCopy(context, ZyraPlannedCopy.kd7031ab8005e),
        align: TextAlign.start,
      ),
      for (var i = 0; i < areas.length; i++) ...[
        if (i > 0) const Divider(height: 1, color: Color(0x0F3E2E1E)),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: text(
                  zyraAppCopy(context, areas[i].label),
                  ZyraText.mainText(),
                  align: TextAlign.start,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFC08A3A),
                  border: Border.all(color: const Color(0xFFC08A3A)),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: text(
                  zyraAppCopy(context, ZyraCompatibilityBand.strong.label),
                  ZyraText.detail(color: ZyraColors.espresso),
                ),
              ),
            ],
          ),
        ),
      ],
    ]);
  }

  Widget compatibilityPreviewRow(
    String label,
    IconData icon, {
    bool first = false,
    bool locked = false,
  }) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (!first) const Divider(height: 1, color: Color(0x0F3E2E1E)),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFA9792E), size: 18),
            const SizedBox(width: 11),
            Expanded(
              child: text(label, ZyraText.mainText(), align: TextAlign.start),
            ),
            if (locked) ...[
              const SizedBox(width: 6),
              const Icon(
                Icons.lock_outline,
                color: Color(0xFFA9792E),
                size: 13,
              ),
              const SizedBox(width: 4),
              text(
                zyraAppCopy(context, ZyraPlannedCopy.k2c8421e40ac3),
                ZyraText.detail(),
              ),
            ],
          ],
        ),
      ),
    ],
  );

  List<Widget> thresholdBody() {
    if (s.stage == 1) {
      final both = s.sentSalam && s.peerSentSalam;
      return [
        heading(
          both
              ? zyraAppCopy(context, ZyraPlannedCopy.k2109dd3d3e05)
              : s.sentSalam
              ? zyraAppCopy(
                  context,
                  ZyraPlannedCopy.k161f9757209f,
                  arguments: {'0': name},
                )
              : zyraAppCopy(context, ZyraPlannedCopy.k8abf24298e55),
        ),
        help(
          both
              ? zyraAppCopy(
                  context,
                  ZyraPlannedCopy.k5524140a3c00,
                  arguments: {'0': name},
                )
              : s.sentSalam
              ? zyraAppCopy(
                  context,
                  ZyraPlannedCopy.ka3cffe5fa258,
                  arguments: {'0': name},
                )
              : zyraAppCopy(
                  context,
                  ZyraPlannedCopy.kc8b5afdea290,
                  arguments: {'0': name},
                ),
        ),
        const SizedBox(height: 22),
        greeting(false, sent: s.sentSalam),
        if (s.peerSentSalam) ...[
          const SizedBox(height: 8),
          greeting(true, sent: true),
        ],
      ];
    }
    if (s.stage == 2 && !s.bio) {
      final open = s.compatibilityChosen && s.peerCompatibilityChosen;
      final seen = open || widget.ownCompatibilityUnlocked;
      return [
        heading(
          open
              ? zyraAppCopy(
                  context,
                  ZyraPlannedCopy.k347e12983789,
                  arguments: {'0': zyraAppArgument(context, name)},
                )
              : widget.ownCompatibilityUnlocked
              ? s.compatibilityChosen
                    ? zyraAppCopy(context, ZyraPlannedCopy.k6cfe236e1cb8)
                    : zyraAppCopy(context, ZyraInsideCaseCopy.k7ab88657b4e7)
              : s.compatibilityChosen
              ? zyraAppCopy(context, ZyraPlannedCopy.k6cfe236e1cb8)
              : zyraAppCopy(context, ZyraPlannedCopy.k352cc124a025),
        ),
        if (open) ...[
          const SizedBox(height: 6),
          cap(zyraAppCopy(context, ZyraPlannedCopy.k10a80d3e8695)),
        ] else
          help(
            widget.ownCompatibilityUnlocked
                ? s.compatibilityChosen
                      ? zyraAppCopy(
                          context,
                          ZyraInsideCaseCopy.kde21639ddd74,
                          arguments: {'0': zyraAppArgument(context, name)},
                        )
                      : zyraAppCopy(
                          context,
                          ZyraInsideCaseCopy.k95df252bd33d,
                          arguments: {'0': zyraAppArgument(context, name)},
                        )
                : s.compatibilityChosen
                ? zyraAppCopy(
                    context,
                    ZyraPlannedCopy.k8d95a90a26db,
                    arguments: {'0': zyraAppArgument(context, name)},
                  )
                : s.peerCompatibilityChosen
                ? zyraAppCopy(
                    context,
                    ZyraInsideCaseCopy.k7c061c3543fa,
                    arguments: {'0': zyraAppArgument(context, name)},
                  )
                : zyraAppCopy(context, ZyraPlannedCopy.kcdf345b4b26c),
          ),
        const SizedBox(height: 22),
        if (seen)
          strongestAreasPanel()
        else
          panel([
            cap(
              zyraAppCopy(context, ZyraPlannedCopy.kaa3fc1ce360b),
              align: TextAlign.start,
            ),
            compatibilityPreviewRow(
              zyraAppCopy(context, ZyraPlannedCopy.kaa350abd4b81),
              Icons.balance,
              first: true,
            ),
            compatibilityPreviewRow(
              zyraAppCopy(context, ZyraPlannedCopy.ke1976a98d701),
              Icons.auto_graph,
              locked: !widget.ownOne && !widget.ownCompatibilityUnlocked,
            ),
            compatibilityPreviewRow(
              zyraAppCopy(
                context,
                ZyraInsideCaseCopy.kbce18334829f,
                arguments: {'0': zyraAppArgument(context, 12)},
              ),
              Icons.list_alt,
              locked: !widget.ownOne && !widget.ownCompatibilityUnlocked,
            ),
          ]),
        if (seen)
          link(
            zyraAppCopy(context, ZyraPlannedCopy.k70ebffd589a4),
            widget.onCompatibility,
            key: 'inside_compatibility',
          ),
      ];
    }
    if (s.stage == 2) {
      final open = s.bioShared && s.peerBioShared;
      return [
        heading(
          open
              ? s.bioContinued && s.peerBioContinued
                    ? zyraAppCopy(context, ZyraPlannedCopy.k57e7272d21bf)
                    : s.bioContinued
                    ? zyraAppCopy(
                        context,
                        ZyraPlannedCopy.k180eef590f75,
                        arguments: {'0': zyraAppArgument(context, name)},
                      )
                    : zyraAppCopy(context, ZyraPlannedCopy.k0163ddd17171)
              : s.bioShared
              ? zyraAppCopy(context, ZyraPlannedCopy.k5198afaf0389)
              : zyraAppCopy(context, ZyraPlannedCopy.ka22141c24c70),
        ),
        help(
          open
              ? s.bioContinued && s.peerBioContinued
                    ? zyraAppCopy(context, ZyraPlannedCopy.k502ed63ea802)
                    : s.bioContinued
                    ? zyraAppCopy(
                        context,
                        ZyraPlannedCopy.k6ba2ea6b8606,
                        arguments: {'0': zyraAppArgument(context, name)},
                      )
                    : zyraAppCopy(
                        context,
                        ZyraPlannedCopy.k4eb26a1b2af5,
                        arguments: {'0': zyraAppArgument(context, name)},
                      )
              : s.bioShared
              ? zyraAppCopy(
                  context,
                  ZyraPlannedCopy.k7ded274b9fb4,
                  arguments: {'0': zyraAppArgument(context, name)},
                )
              : zyraAppCopy(context, ZyraPlannedCopy.kfafa47e79e9b),
        ),
        SizedBox(height: open ? 6 : 22),
        if (open) ...[
          cap(
            zyraAppCopy(
              context,
              ZyraInsideCaseCopy.kaaf4a4ac0b00,
              arguments: {'0': zyraAppArgument(context, name)},
            ).toUpperCase(),
          ),
          const SizedBox(height: 12),
          text(
            '“I value faith, family and a peaceful home. I am looking for a marriage built on kindness, honesty and teamwork.”',
            ZyraText.smallTitle().copyWith(height: 1.5),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Center(
              child: OutlinedButton(
                key: const ValueKey('inside_bio'),
                onPressed: () {
                  if (canInteract) widget.onBio();
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  foregroundColor: gold,
                  side: BorderSide(color: ZyraColors.edgeGold),
                  textStyle: ZyraText.mainText(color: gold),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: ZyraAppText(
                        ZyraPlannedCopy.kcef1c6f40bf6,
                        arguments: {"0": zyraAppArgument(context, name)},
                        style: ZyraText.mainText(
                          color: gold,
                        ).copyWith(letterSpacing: 0),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.arrow_forward, size: 15),
                  ],
                ),
              ),
            ),
          ),
        ] else
          panel([
            cap(
              zyraAppCopy(context, ZyraPlannedCopy.k2cb5eba5be43),
              align: TextAlign.start,
            ),
            row(
              zyraAppCopy(context, ZyraPlannedCopy.k3517fdff15fc),
              icon: Icons.subject,
              divider: false,
            ),
            row(
              zyraAppCopy(context, ZyraPlannedCopy.k0f1e3f61231c),
              icon: Icons.diversity_3,
            ),
            row(
              zyraAppCopy(context, ZyraPlannedCopy.k7b41c105929d),
              icon: Icons.home_outlined,
            ),
            row(
              zyraAppCopy(context, ZyraPlannedCopy.k2c3c8c30d98f),
              icon: Icons.photo_camera_outlined,
            ),
          ]),
      ];
    }
    return [
      heading(
        s.guardianWaitComplete
            ? s.ownFamilyReplied && s.peerFamilyReplied
                  ? zyraAppCopy(context, ZyraPlannedCopy.k862ff9c4f52b)
                  : zyraAppCopy(
                      context,
                      ZyraInsideCaseCopy.kd338522f57c5,
                      arguments: {'0': zyraAppArgument(context, 48)},
                    )
            : s.peerFamilyReplied
            ? zyraAppCopy(
                context,
                ZyraInsideCaseCopy.kbbaf99338d2b,
                arguments: {'0': zyraAppArgument(context, widget.peerMainName)},
              )
            : s.guardianSalamSent
            ? zyraAppCopy(
                context,
                ZyraPlannedCopy.k13c151f82bf3,
                arguments: {'0': zyraAppArgument(context, name)},
              )
            : zyraAppCopy(context, ZyraPlannedCopy.kad0b05cc335a),
      ),
      help(
        s.guardianWaitComplete
            ? s.ownFamilyReplied && s.peerFamilyReplied
                  ? zyraAppCopy(context, ZyraPlannedCopy.kc4cf8dead701)
                  : zyraAppCopy(context, ZyraPlannedCopy.k897607875663)
            : s.peerFamilyReplied
            ? zyraAppCopy(
                context,
                ZyraInsideCaseCopy.kf0fbac1a03fc,
                arguments: {'0': zyraAppArgument(context, 48)},
              )
            : s.guardianSalamSent
            ? zyraAppCopy(
                context,
                ZyraInsideCaseCopy.ke4b984421c72,
                arguments: {'0': zyraAppArgument(context, 48)},
              )
            : zyraAppCopy(
                context,
                ZyraInsideCaseCopy.k6cb817253fa2,
                arguments: {
                  '0': zyraAppArgument(context, name),
                  '1': zyraAppArgument(context, 48),
                },
              ),
      ),
      const SizedBox(height: 20),
      guardianPanel(
        zyraAppCopy(context, ZyraPlannedCopy.ka2a12f5d2c1f),
        widget.ownGuardians,
        replied: s.ownFamilyReplied,
        note: s.peerFamilyReplied
            ? zyraAppCopy(
                context,
                ZyraPlannedCopy.kc2ad39b8fb46,
                arguments: {'0': zyraAppArgument(context, name)},
              )
            : null,
      ),
      const SizedBox(height: 10),
      guardianPanel(
        zyraAppCopy(
          context,
          ZyraInsideCaseCopy.kbb732cfb3c50,
          arguments: {'0': zyraAppArgument(context, name)},
        ).toUpperCase(),
        widget.peerGuardians,
        replied: s.peerFamilyReplied,
        note: s.guardianSalamSent
            ? zyraAppCopy(context, ZyraPlannedCopy.k810e8a13834a)
            : null,
      ),
    ];
  }

  Widget greeting(bool reply, {required bool sent}) => Align(
    alignment: !sent
        ? Alignment.center
        : reply
        ? AlignmentDirectional.centerStart
        : AlignmentDirectional.centerEnd,
    child: FractionallySizedBox(
      widthFactor: .94,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: reply
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.end,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 13),
            decoration: BoxDecoration(
              color: ZyraColors.highlightSurface,
              border: Border.all(color: ZyraColors.edgeSoftGold),
              borderRadius: BorderRadiusDirectional.only(
                topStart: const Radius.circular(22),
                topEnd: const Radius.circular(22),
                bottomStart: Radius.circular(sent && reply ? 7 : 22),
                bottomEnd: Radius.circular(sent && !reply ? 7 : 22),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  reply
                      ? 'وعليكم السلام ورحمة الله وبركاته'
                      : 'السلام عليكم ورحمة الله وبركاته',
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Geeza Pro',
                    fontSize: 22,
                    height: 1.7,
                    color: Color(0xFF2B2420),
                  ),
                ),
                if (!arabicGreetingOnly)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: text(
                      reply
                          ? zyraAppCopy(context, ZyraPlannedCopy.k4ad033cb0f9e)
                          : zyraAppCopy(context, ZyraPlannedCopy.k284ff0b8e7a6),
                      ZyraText.mainText().copyWith(height: 1.4),
                    ),
                  ),
              ],
            ),
          ),
          if (sent)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: text(
                reply
                    ? name
                    : widget.guardian
                    ? widget.ownName
                    : zyraAppCopy(context, ZyraPlannedCopy.k08b041935798),
                ZyraText.detail(),
              ),
            ),
        ],
      ),
    ),
  );
  Widget thresholdButton() {
    if (s.stage == 1) {
      return button(
        s.sentSalam && s.peerSentSalam
            ? zyraAppCopy(context, ZyraPlannedCopy.k35c67f1b0349)
            : s.sentSalam
            ? zyraAppCopy(
                context,
                ZyraPlannedCopy.k758c485c3d2c,
                arguments: {'0': name},
              )
            : zyraAppCopy(context, ZyraPlannedCopy.k909a5a0efb0c),
        s.sentSalam
            ? s.peerSentSalam
                  ? s.continueStage
                  : null
            : s.sendSalam,
      );
    }
    if (s.stage == 2 && !s.bio) {
      return button(
        s.compatibilityChosen && s.peerCompatibilityChosen
            ? zyraAppCopy(context, ZyraPlannedCopy.kbb5ea732d913)
            : s.compatibilityChosen
            ? zyraAppCopy(
                context,
                ZyraPlannedCopy.k758c485c3d2c,
                arguments: {'0': name},
              )
            : zyraAppCopy(context, ZyraPlannedCopy.k5ee3693ca771),
        s.compatibilityChosen
            ? s.peerCompatibilityChosen
                  ? s.continueStage
                  : null
            : s.revealCompatibility,
      );
    }
    if (s.stage == 2) {
      return button(
        s.bioShared && s.peerBioShared
            ? s.bioContinued && !s.peerBioContinued
                  ? zyraAppCopy(
                      context,
                      ZyraPlannedCopy.k7e8b9d4e7d81,
                      arguments: {'0': name},
                    )
                  : zyraAppCopy(context, ZyraPlannedCopy.kf700a438be7a)
            : s.bioShared
            ? zyraAppCopy(
                context,
                ZyraPlannedCopy.k758c485c3d2c,
                arguments: {'0': name},
              )
            : zyraAppCopy(context, ZyraPlannedCopy.k2d9a8d423283),
        s.bioShared
            ? s.peerBioShared
                  ? s.bioContinued && !s.peerBioContinued
                        ? null
                        : s.bioContinued
                        ? s.continueStage
                        : s.continueBio
                  : null
            : s.shareBio,
      );
    }
    return button(
      s.guardianWaitComplete
          ? zyraAppCopy(context, ZyraPlannedCopy.keb4c1a5e5101)
          : s.guardianSalamSent
          ? zyraAppCopy(
              context,
              ZyraPlannedCopy.k5e45a05179fb,
              arguments: {'0': zyraAppArgument(context, s.hoursLeft)},
            )
          : zyraAppCopy(
              context,
              ZyraPlannedCopy.kc6ae1465736e,
              arguments: {'0': name},
            ),
      s.guardianWaitComplete
          ? s.continueStage
          : s.guardianSalamSent
          ? null
          : s.sendGuardianSalam,
    );
  }

  // All question prompts and topics come from the fixed LOCK53 collection.
  // Keep member answers, sample Bios and names outside the catalogue.
  String _questionCopy(
    ZyraInsideQuestion question, {
    String child = 'daughter',
  }) {
    assert(child == 'son' || child == 'daughter' || child == 'son or daughter');
    return zyraAppCopy(context, question.questionText(child: child));
  }

  Widget questionReviewRow(int i) {
    final qs = widget.guardian
        ? ZyraInsideContent.familyResponses
        : ZyraInsideContent.questions(s.stage);
    final answers = widget.guardian ? s.guardianAnswers : s.answers;
    return InkWell(
      key: ValueKey('${widget.guardian ? 'guardian_' : ''}inside_edit_$i'),
      onTap: () => act(
        () => widget.guardian ? s.goToGuardianQuestion(i) : s.goToQuestion(i),
      ),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          border: i == 0
              ? null
              : const Border(top: BorderSide(color: Color(0x0F3E2E1E))),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: ZyraColors.edgeGold),
              ),
              child: text(
                zyraAppArgument(context, i + 1),
                ZyraText.detail(color: gold),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  text(
                    zyraAppCopy(context, qs[i].topic),
                    ZyraText.mainText(),
                    align: TextAlign.start,
                  ),
                  Text(
                    answers[i].trim().isEmpty
                        ? zyraAppCopy(context, ZyraInsideCaseCopy.k327b8912132a)
                        : answers[i],
                    textDirection: answers[i].trim().isEmpty
                        ? null
                        : zyraOriginalTextDirection(context, answers[i]),
                    textAlign: zyraOriginalTextAlign(
                      context,
                      TextAlign.start,
                      inheritWhenUnscoped: true,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ZyraText.detail(),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 18, color: Color(0x593E2E1E)),
          ],
        ),
      ),
    );
  }

  Widget questionReview() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      heading(zyraAppCopy(context, ZyraPlannedCopy.k626ae9d7dca3)),
      help(
        widget.guardian
            ? zyraAppCopy(
                context,
                ZyraPlannedCopy.k687afbe48b5a,
                arguments: {
                  '0': zyraAppArgument(context, widget.ownName),
                  '1': zyraAppArgument(context, name),
                  '2': zyraAppArgument(context, name),
                },
              )
            : s.stage == 7
            ? zyraAppCopy(
                context,
                ZyraPlannedCopy.ke38f05036bb0,
                arguments: {'0': zyraAppArgument(context, name)},
              )
            : zyraAppCopy(
                context,
                ZyraPlannedCopy.k959735586970,
                arguments: {'0': zyraAppArgument(context, name)},
              ),
        top: 6,
      ),
      const SizedBox(height: 12),
      Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: ZyraColors.highlightSurface,
            border: Border.all(color: ZyraColors.edgeSoftGold),
            borderRadius: BorderRadius.circular(20),
          ),
          child: LayoutBuilder(
            builder: (context, box) {
              final scaler = MediaQuery.textScalerOf(context);
              final minimumRowHeight = math.max(
                44.0,
                scaler.scale(14) * 1.5 + scaler.scale(12) * 1.5 + 12,
              );
              if (box.maxHeight >= s.questionCount * minimumRowHeight) {
                return Column(
                  children: [
                    for (var i = 0; i < s.questionCount; i++)
                      Expanded(child: questionReviewRow(i)),
                  ],
                );
              }
              return SingleChildScrollView(
                child: Column(
                  children: [
                    for (var i = 0; i < s.questionCount; i++)
                      questionReviewRow(i),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    ],
  );

  List<Widget> questionBody() {
    final mode = s.questionMode;
    final qs = ZyraInsideContent.questions(s.stage);
    final family = s.stage == 7;
    if (mode == ZyraJourneyQuestionMode.intro) {
      return [
        heading(
          zyraAppCopy(
            context,
            ZyraInsideCaseCopy.k76d1d6166217,
            arguments: {
              '0': zyraAppArgument(context, zyraAppCopy(context, stageTitle)),
            },
          ),
        ),
        help(
          family
              ? zyraAppCopy(
                  context,
                  ZyraInsideCaseCopy.k472843de6b70,
                  arguments: {
                    '0': zyraAppArgument(
                      context,
                      zyraAppCopy(
                        context,
                        ZyraInsideContent.guidingPrompt(s.stage),
                      ),
                    ),
                    '1': zyraAppArgument(context, name),
                  },
                )
              : qs.length == 8
              ? zyraAppCopy(
                  context,
                  ZyraInsideCaseCopy.kaf8df69da84f,
                  arguments: {
                    '0': zyraAppArgument(
                      context,
                      zyraAppCopy(
                        context,
                        ZyraInsideContent.guidingPrompt(s.stage),
                      ),
                    ),
                  },
                )
              : zyraAppCopy(
                  context,
                  ZyraInsideCaseCopy.kddd384039fa4,
                  arguments: {
                    '0': zyraAppArgument(
                      context,
                      zyraAppCopy(
                        context,
                        ZyraInsideContent.guidingPrompt(s.stage),
                      ),
                    ),
                  },
                ),
        ),
        const SizedBox(height: 20),
        panel([
          cap(
            zyraAppCopy(context, ZyraPlannedCopy.k478416a3e54f),
            align: TextAlign.start,
          ),
          row(
            family
                ? zyraAppCopy(
                    context,
                    ZyraInsideCaseCopy.k45ca50d9e529,
                    arguments: {
                      '0': zyraAppArgument(context, 4),
                      '1': zyraAppArgument(context, name),
                    },
                  )
                : zyraAppCopy(
                    context,
                    ZyraPlannedCopy.k6821c0e82b07,
                    arguments: {'0': zyraAppArgument(context, qs.length)},
                  ),
            icon: Icons.subject,
            divider: false,
          ),
          if (family) ...[
            row(
              zyraAppCopy(
                context,
                ZyraInsideCaseCopy.k561b0821dbb7,
                arguments: {
                  '0': zyraAppArgument(context, name),
                  '1': zyraAppArgument(context, 4),
                },
              ),
              icon: Icons.send_outlined,
            ),
            row(
              zyraAppCopy(
                context,
                ZyraPlannedCopy.ke33953601094,
                arguments: {'0': zyraAppArgument(context, name)},
              ),
              icon: Icons.diversity_3,
            ),
          ],
          row(
            family
                ? zyraAppCopy(context, ZyraPlannedCopy.k917068d4c445)
                : zyraAppCopy(context, ZyraPlannedCopy.k534c50d232c1),
            icon: Icons.lock_outline,
          ),
          if (!family)
            row(
              zyraAppCopy(context, ZyraPlannedCopy.kc042dd1e9261),
              icon: Icons.people_outline,
            ),
          row(
            zyraAppCopy(
              context,
              ZyraInsideCaseCopy.ke9455d66ffaa,
              arguments: {'0': zyraAppArgument(context, 48)},
            ),
          ),
        ]),
      ];
    }
    if (mode == ZyraJourneyQuestionMode.sealed) {
      return [
        heading(zyraAppCopy(context, ZyraPlannedCopy.k122c916f48a3)),
        help(
          family
              ? zyraAppCopy(
                  context,
                  ZyraPlannedCopy.k0970bda683e1,
                  arguments: {'0': zyraAppArgument(context, name)},
                )
              : zyraAppCopy(
                  context,
                  ZyraPlannedCopy.k770d294e470c,
                  arguments: {'0': zyraAppArgument(context, name)},
                ),
        ),
        if (family) ...[
          const SizedBox(height: 20),
          panel([
            cap(
              zyraAppCopy(context, ZyraPlannedCopy.k05c49d11085a),
              align: TextAlign.start,
            ),
            row(
              zyraAppCopy(context, ZyraPlannedCopy.k08b041935798),
              icon: Icons.person_outline,
              status: zyraAppCopy(context, ZyraPlannedCopy.kbbb86506271c),
              divider: false,
            ),
            row(
              name,
              icon: Icons.person_outline,
              status: s.peerSealed
                  ? zyraAppCopy(context, ZyraPlannedCopy.kbbb86506271c)
                  : zyraAppCopy(context, ZyraPlannedCopy.k870a40a28846),
            ),
            row(
              zyraAppCopy(
                context,
                ZyraPlannedCopy.kf0a019aa9821,
                arguments: {'0': zyraAppArgument(context, widget.ownMainName)},
              ),
              status: s.ownMainSealed
                  ? zyraAppCopy(context, ZyraPlannedCopy.kbbb86506271c)
                  : zyraAppCopy(context, ZyraPlannedCopy.k870a40a28846),
            ),
            row(
              zyraAppCopy(
                context,
                ZyraPlannedCopy.k5e1be32449c9,
                arguments: {
                  '0': zyraAppArgument(context, widget.peerMainName),
                  '1': zyraAppArgument(context, name),
                },
              ),
              status: s.peerMainSealed
                  ? zyraAppCopy(context, ZyraPlannedCopy.kbbb86506271c)
                  : zyraAppCopy(context, ZyraPlannedCopy.k870a40a28846),
            ),
          ]),
        ],
      ];
    }
    if (mode == ZyraJourneyQuestionMode.opened) {
      final i = s.openedAnswerIndex;
      final second = family && i >= 4;
      final q = second ? ZyraInsideContent.familyResponses[i - 4] : qs[i];
      return [
        cap(
          zyraAppCopy(
            context,
            ZyraInsideCaseCopy.k27cf576245ee,
            arguments: {
              '0': zyraAppArgument(
                context,
                family
                    ? second
                          ? zyraAppCopy(
                              context,
                              ZyraInsideCaseCopy.k5467ada75d36,
                            )
                          : zyraAppCopy(
                              context,
                              ZyraInsideCaseCopy.kd7f81b566e47,
                            )
                    : zyraAppCopy(context, ZyraInsideCaseCopy.kd6c33eedba47),
              ),
              '1': zyraAppArgument(context, i + 1),
              '2': zyraAppArgument(context, family ? 8 : qs.length),
            },
          ),
          location: true,
        ),
        const SizedBox(height: 8),
        text(
          _questionCopy(q, child: family ? 'son or daughter' : 'daughter'),
          ZyraText.smallTitle().copyWith(height: 1.3),
        ),
        const SizedBox(height: 14),
        answerPanel(
          second
              ? zyraAppCopy(
                  context,
                  ZyraInsideCaseCopy.k76326d80de91,
                  arguments: {
                    '0': zyraAppArgument(context, widget.peerMainName),
                    '1': zyraAppArgument(context, name),
                  },
                ).toUpperCase()
              : zyraAppCopy(context, ZyraPlannedCopy.ka0d4a6737a54),
          second ? q.mySample : s.answers[i],
        ),
        const SizedBox(height: 8),
        answerPanel(
          second
              ? zyraAppCopy(
                  context,
                  ZyraInsideCaseCopy.kdea143eefb6a,
                  arguments: {
                    '0': zyraAppArgument(context, widget.ownMainName),
                  },
                ).toUpperCase()
              : name.toUpperCase(),
          q.peerSample,
        ),
        const SizedBox(height: 14),
        cap(
          zyraAppCopy(
            context,
            ZyraInsideCaseCopy.kc441aa778a31,
            arguments: {
              '0': zyraAppArgument(
                context,
                second ? widget.peerMainName : name,
              ),
            },
          ).toUpperCase(),
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, box) {
            final items = <(ZyraJourneyPrivateNote, String, Color)>[
              (
                ZyraJourneyPrivateNote.reassured,
                'Reassured me',
                const Color(0xFF3F8F5B),
              ),
              (
                ZyraJourneyPrivateNote.discussFurther,
                'Discuss further',
                const Color(0xFFC08A3A),
              ),
              (
                ZyraJourneyPrivateNote.concerns,
                'Concerns me',
                const Color(0xFFB84A42),
              ),
            ];
            Widget noteButton((ZyraJourneyPrivateNote, String, Color) item) {
              final (id, label, color) = item;
              final selected = s.privateNotes[i] == id;
              return OutlinedButton(
                onPressed: () => act(() => s.setPrivateNote(id)),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  backgroundColor: selected
                      ? ZyraColors.bigCardSurface
                      : ZyraColors.highlightSurface,
                  side: BorderSide(
                    color: selected
                        ? const Color(0xFFA9792E)
                        : ZyraColors.edgeFirm,
                    width: selected ? 1.5 : 1,
                  ),
                  foregroundColor: ZyraColors.espresso,
                  textStyle: ZyraText.detail(),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: ZyraAppText(label, textAlign: TextAlign.center),
                    ),
                  ],
                ),
              );
            }

            if (box.maxWidth < 370 &&
                MediaQuery.textScalerOf(context).scale(12) > 13) {
              return Wrap(
                alignment: WrapAlignment.center,
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final item in items)
                    SizedBox(
                      width: (box.maxWidth - 6) / 2,
                      child: noteButton(item),
                    ),
                ],
              );
            }
            return Row(
              children: [
                for (var n = 0; n < items.length; n++) ...[
                  if (n > 0) const SizedBox(width: 6),
                  Expanded(child: noteButton(items[n])),
                ],
              ],
            );
          },
        ),
      ];
    }
    final next = ZyraInsideContent.nextStageName(s.stage);
    return [
      heading(
        s.reviewComplete
            ? s.reviewExpired
                  ? zyraAppCopy(
                      context,
                      ZyraInsideCaseCopy.kd338522f57c5,
                      arguments: {'0': zyraAppArgument(context, 48)},
                    )
                  : zyraAppCopy(context, ZyraPlannedCopy.kae7203334964)
            : s.familyPaused
            ? zyraAppCopy(context, ZyraPlannedCopy.k9b8f1002cf73)
            : zyraAppCopy(context, ZyraPlannedCopy.k8d94fe08cd8d),
      ),
      help(
        s.reviewComplete
            ? zyraAppCopy(
                context,
                ZyraInsideCaseCopy.k3815c9fbf0f7,
                arguments: {
                  '0': zyraAppArgument(context, zyraAppCopy(context, next)),
                },
              )
            : s.familyPaused
            ? zyraAppCopy(
                context,
                ZyraInsideCaseCopy.k24a6a6fe242a,
                arguments: {
                  '0': zyraAppArgument(context, zyraAppCopy(context, next)),
                  '1': zyraAppArgument(
                    context,
                    zyraAppCopy(context, stageTitle),
                  ),
                  '2': zyraAppArgument(context, 48),
                },
              )
            : zyraAppCopy(
                context,
                ZyraInsideCaseCopy.k38041f695d7b,
                arguments: {
                  '0': zyraAppArgument(context, 48),
                  '1': zyraAppArgument(context, zyraAppCopy(context, next)),
                },
              ),
      ),
      const SizedBox(height: 20),
      panel([
        cap(
          zyraAppCopy(context, ZyraPlannedCopy.k4e3cc0182ffe),
          align: TextAlign.start,
        ),
        row(
          s.reviewComplete
              ? zyraAppCopy(context, ZyraPlannedCopy.k73e01b91e228)
              : s.familyPaused
              ? zyraAppCopy(context, ZyraPlannedCopy.ke159b06187d3)
              : zyraAppCopy(
                  context,
                  ZyraPlannedCopy.kdf0767f604cf,
                  arguments: {'0': zyraAppArgument(context, s.hoursLeft)},
                ),
          icon: Icons.history,
          divider: false,
        ),
        row(
          zyraAppCopy(
            context,
            ZyraPlannedCopy.kf0a019aa9821,
            arguments: {'0': zyraAppArgument(context, widget.ownMainName)},
          ),
          status: s.reviewComplete
              ? zyraAppCopy(context, ZyraPlannedCopy.kfad6057bb540)
              : s.familyPaused
              ? ''
              : zyraAppCopy(context, ZyraPlannedCopy.kf25c17d74655),
        ),
        row(
          zyraAppCopy(
            context,
            ZyraPlannedCopy.k5e1be32449c9,
            arguments: {
              '0': zyraAppArgument(context, widget.peerMainName),
              '1': zyraAppArgument(context, name),
            },
          ),
          status: s.reviewComplete
              ? zyraAppCopy(context, ZyraPlannedCopy.kfad6057bb540)
              : s.familyPaused
              ? ''
              : zyraAppCopy(context, ZyraPlannedCopy.kf25c17d74655),
        ),
      ]),
      link(
        zyraAppCopy(context, ZyraPlannedCopy.k6a7352558ebb),
        () => act(s.readAnswersAgain),
        key: 'inside_read_again',
      ),
    ];
  }

  Widget _memberText(String original, TextStyle style, Object identity) {
    final state = s, stage = s.stage, guardian = widget.guardian;
    final opened = widget.guardian ? _guardianReading : s.openedAnswerIndex;
    final scope = ZyraLanguageScope.previewOf(context);
    bool current() =>
        mounted &&
        identical(s, state) &&
        s.stage == stage &&
        widget.guardian == guardian &&
        (widget.guardian ? _guardianReading : s.openedAnswerIndex) == opened &&
        canInteract;
    return ZyraMemberText(
      original: original,
      style: style,
      identity: (state, guardian, stage, opened, identity),
      scope: scope,
      canTranslate: current,
      textAlign: TextAlign.start,
    );
  }

  Widget answerPanel(String who, String answer) => panel([
    cap(who, align: TextAlign.start),
    const SizedBox(height: 4),
    _memberText(answer, ZyraText.mainText().copyWith(height: 1.5), (
      'answer',
      who,
    )),
    const SizedBox(height: 6),
  ]);
  Widget questionWriting(double height) {
    final i = widget.guardian ? s.guardianQuestionIndex : s.questionIndex;
    final answers = widget.guardian ? s.guardianAnswers : s.answers;
    final count = widget.guardian ? 4 : s.questionCount;
    final identity = '${s.peerId}/${widget.guardian ? 'guardian' : s.stage}/$i';
    if (_answerIdentity != identity) {
      _answerIdentity = identity;
      _answer.text = answers[i];
    }
    final caption = widget.guardian
        ? zyraAppCopy(
            context,
            ZyraInsideCaseCopy.k8c2fcc6a95e4,
            arguments: {
              '0': zyraAppArgument(context, name.toUpperCase()),
              '1': zyraAppArgument(context, i + 1),
              '2': zyraAppArgument(context, count),
            },
          )
        : s.stage == 7
        ? zyraAppCopy(
            context,
            ZyraInsideCaseCopy.k51b86c9fb3ca,
            arguments: {
              '0': zyraAppArgument(context, name.toUpperCase()),
              '1': zyraAppArgument(context, i + 1),
              '2': zyraAppArgument(context, count),
            },
          )
        : zyraAppCopy(
            context,
            ZyraInsideCaseCopy.k43d7012914c3,
            arguments: {
              '0': zyraAppArgument(context, i + 1),
              '1': zyraAppArgument(context, count),
            },
          );
    final prompt = widget.guardian
        ? _questionCopy(ZyraInsideContent.familyResponses[i], child: 'son')
        : _questionCopy(ZyraInsideContent.questions(s.stage)[i]);
    final edge = OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(color: ZyraColors.edgeSoftGold),
    );
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                cap(caption, location: true),
                const SizedBox(height: 10),
                text(prompt, ZyraText.smallTitle().copyWith(height: 1.3)),
                const SizedBox(height: 16),
                Expanded(
                  // The fixed intrinsic height belongs to the field, never to
                  // its text. Actual layout allocates the remaining space;
                  // long answers scroll inside instead of enlarging the page.
                  child: SizedBox(
                    height: 120,
                    child: TextField(
                      contextMenuBuilder: zyraPreviewTextFieldContextMenu(
                        context,
                      ),
                      key: ValueKey(
                        widget.guardian
                            ? 'guardian_inside_answer_$i'
                            : 'inside_answer_${s.stage}_$i',
                      ),
                      controller: _answer,
                      maxLength: 400,
                      maxLengthEnforcement: MaxLengthEnforcement.enforced,
                      maxLines: null,
                      expands: true,
                      textAlignVertical: TextAlignVertical.top,
                      style: zyraAppReadingStyle(
                        context,
                        ZyraText.subheading().copyWith(height: 1.5),
                        text: _answer.text,
                      ),
                      strutStyle: zyraInputStrut(context, _answer.text),
                      textDirection: _answer.text.isEmpty
                          ? null
                          : zyraOriginalTextDirection(context, _answer.text),
                      decoration: InputDecoration(
                        hintText: zyraAppCopy(
                          context,
                          ZyraPlannedCopy.k2c82d66bf91b,
                        ),
                        hintStyle: zyraInputHintStyle(
                          context,
                          zyraAppCopy(context, ZyraPlannedCopy.k2c82d66bf91b),
                        ),
                        filled: true,
                        fillColor: ZyraColors.highlightSurface,
                        contentPadding: const EdgeInsets.fromLTRB(
                          16,
                          14,
                          16,
                          14,
                        ),
                        counterText: '',
                        border: edge,
                        enabledBorder: edge,
                        focusedBorder: edge.copyWith(
                          borderSide: BorderSide(
                            color: ZyraColors.edgeGold,
                            width: 2,
                          ),
                        ),
                      ),
                      onChanged: (value) => act(
                        () => widget.guardian
                            ? s.answerGuardianQuestion(value)
                            : s.answerQuestion(value),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: text(
                        widget.guardian
                            ? zyraAppCopy(
                                context,
                                ZyraPlannedCopy.kbfb7a9652ef3,
                              )
                            : zyraAppCopy(
                                context,
                                ZyraPlannedCopy.k4cbdeedc15cf,
                              ),
                        ZyraText.detail(),
                        align: TextAlign.start,
                      ),
                    ),
                    const SizedBox(width: 10),
                    text(
                      zyraAppCopy(
                        context,
                        ZyraInsideCaseCopy.keb91f332fc67,
                        arguments: {
                          '0': zyraAppArgument(
                            context,
                            answers[i].characters.length,
                          ),
                          '1': zyraAppArgument(context, 400),
                        },
                      ),
                      ZyraText.detail(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget questionButton() {
    switch (s.questionMode) {
      case ZyraJourneyQuestionMode.intro:
        return button(
          zyraAppCopy(context, ZyraPlannedCopy.kfb018832659c),
          s.beginQuestions,
        );
      case ZyraJourneyQuestionMode.writing:
        return Row(
          children: [
            circle(
              Icons.arrow_back,
              () => act(s.previousQuestion),
              zyraAppCopy(context, ZyraInsideCaseCopy.kd237e091b80c),
              size: 52,
              key: 'inside_question_back',
            ),
            const SizedBox(width: 10),
            Expanded(
              child: button(
                s.editingFromReview
                    ? zyraAppCopy(context, ZyraPlannedCopy.k819ab9d8adb4)
                    : s.questionIndex == s.questionCount - 1
                    ? zyraAppCopy(context, ZyraInsideCaseCopy.k43637d05a081)
                    : zyraAppCopy(
                        context,
                        ZyraPlannedCopy.k9e8eae63274a,
                        arguments: {
                          '0': zyraAppArgument(context, s.questionIndex + 2),
                          '1': zyraAppArgument(context, s.questionCount),
                        },
                      ),
                s.answers[s.questionIndex].trim().isEmpty
                    ? null
                    : s.nextQuestion,
              ),
            ),
          ],
        );
      case ZyraJourneyQuestionMode.review:
        return button(
          s.answers.every((a) => a.trim().isNotEmpty)
              ? zyraAppCopy(context, ZyraPlannedCopy.k989cd26c1a7e)
              : zyraAppCopy(
                  context,
                  ZyraInsideCaseCopy.k82efeb9a49a3,
                  arguments: {'0': zyraAppArgument(context, s.questionCount)},
                ),
          s.answers.every((a) => a.trim().isNotEmpty) ? s.sealAnswers : null,
        );
      case ZyraJourneyQuestionMode.sealed:
        return button(
          s.stage == 7
              ? zyraAppCopy(context, ZyraPlannedCopy.kc18e18fb4d84)
              : zyraAppCopy(
                  context,
                  ZyraPlannedCopy.k758c485c3d2c,
                  arguments: {'0': zyraAppArgument(context, name)},
                ),
          null,
        );
      case ZyraJourneyQuestionMode.opened:
        final count = s.stage == 7 ? 8 : s.questionCount;
        return Row(
          children: [
            if (s.openedAnswerIndex == 0 && !s.rereading)
              const SizedBox(width: 62)
            else ...[
              circle(
                Icons.arrow_back,
                () => act(
                  s.openedAnswerIndex == 0 && s.rereading
                      ? s.backToFamilyReview
                      : s.previousOpenedAnswer,
                ),
                zyraAppCopy(context, ZyraInsideCaseCopy.k06f24f0fdb67),
                size: 52,
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: button(
                s.openedAnswerIndex < count - 1
                    ? zyraAppCopy(
                        context,
                        ZyraPlannedCopy.k1738cdbf3280,
                        arguments: {
                          '0': zyraAppArgument(
                            context,
                            s.openedAnswerIndex + 2,
                          ),
                          '1': zyraAppArgument(context, count),
                        },
                      )
                    : s.rereading
                    ? zyraAppCopy(context, ZyraInsideCaseCopy.k084ea12f1987)
                    : s.chapterClosed
                    ? zyraAppCopy(
                        context,
                        ZyraPlannedCopy.kb6e50163a2eb,
                        arguments: {'0': zyraAppArgument(context, name)},
                      )
                    : zyraAppCopy(context, ZyraPlannedCopy.kfe291a420f2a),
                s.openedAnswerIndex < count - 1
                    ? s.nextOpenedAnswer
                    : s.rereading
                    ? s.backToFamilyReview
                    : s.chapterClosed
                    ? null
                    : s.closeChapter,
              ),
            ),
          ],
        );
      case ZyraJourneyQuestionMode.familyReview:
        return button(
          s.reviewComplete
              ? zyraAppCopy(
                  context,
                  ZyraInsideCaseCopy.kdd1a44e4fce2,
                  arguments: {
                    '0': zyraAppArgument(
                      context,
                      zyraAppCopy(
                        context,
                        ZyraInsideContent.nextStageName(s.stage),
                      ),
                    ),
                  },
                )
              : s.familyPaused
              ? zyraAppCopy(context, ZyraPlannedCopy.k921ef74cf465)
              : zyraAppCopy(
                  context,
                  ZyraPlannedCopy.k5e45a05179fb,
                  arguments: {'0': zyraAppArgument(context, s.hoursLeft)},
                ),
          s.reviewComplete ? s.continueStage : null,
        );
    }
  }

  List<ZyraInsideGuardian> get availableOwnGuardians =>
      widget.ownGuardians.where((g) => !g.isMain).toList();

  List<Widget> holdBody() {
    final yours = !s.ownMainPresent;
    final people = (yours ? widget.ownGuardians : widget.peerGuardians).where(
      (g) => !g.isMain,
    );
    return [
      heading(
        yours
            ? zyraAppCopy(context, ZyraPlannedCopy.k653f1dcc286b)
            : zyraAppCopy(
                context,
                ZyraPlannedCopy.k09df2f7becde,
                arguments: {'0': zyraAppArgument(context, name)},
              ),
      ),
      help(
        yours
            ? zyraAppCopy(
                context,
                ZyraPlannedCopy.k12be44d30638,
                arguments: {'0': zyraAppArgument(context, name)},
              )
            : zyraAppCopy(
                context,
                ZyraPlannedCopy.k01efe2970d33,
                arguments: {
                  '0': zyraAppArgument(context, name),
                  '1': zyraAppArgument(context, name),
                },
              ),
      ),
      const SizedBox(height: 20),
      panel([
        cap(
          yours
              ? zyraAppCopy(context, ZyraPlannedCopy.ka2a12f5d2c1f)
              : zyraAppCopy(
                  context,
                  ZyraInsideCaseCopy.kbb732cfb3c50,
                  arguments: {'0': zyraAppArgument(context, name)},
                ).toUpperCase(),
          align: TextAlign.start,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            children: [
              const SizedBox(
                width: 34,
                height: 34,
                child: CustomPaint(
                  painter: _InsideLockRingPainter(strokeWidth: 1.5),
                  child: Icon(
                    Icons.shield_outlined,
                    color: Color(0xFFA9792E),
                    size: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: text(
                  zyraAppCopy(context, ZyraPlannedCopy.ka047367030df),
                  ZyraText.mainText(color: gold),
                  align: TextAlign.start,
                ),
              ),
            ],
          ),
        ),
        for (final g in people) ...[
          const Divider(height: 1, color: Color(0x143E2E1E)),
          guardianRow(
            ZyraInsideGuardian(
              name: g.name,
              relationship: yours
                  ? zyraAppCopy(
                      context,
                      ZyraInsideCaseCopy.k5af80fc9e09e,
                      arguments: {
                        '0': zyraAppArgument(context, g.relationship),
                      },
                    )
                  : g.relationship,
            ),
          ),
        ],
        if (yours) ...[
          const Divider(height: 1, color: Color(0x143E2E1E)),
          InkWell(
            onTap: () {
              if (canInteract) widget.onInvite();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ZyraColors.solidSurface,
                      border: Border.all(color: ZyraColors.edgeSoftGold),
                    ),
                    child: const Icon(
                      Icons.person_add_outlined,
                      color: Color(0xFFA9792E),
                      size: 17,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: text(
                      zyraAppCopy(context, ZyraPlannedCopy.k34646efd26d9),
                      ZyraText.mainText(),
                      align: TextAlign.start,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: Color(0x593E2E1E),
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ],
      ], padding: const EdgeInsets.fromLTRB(16, 8, 16, 2)),
    ];
  }

  Future<void> readers() async {
    if (!canInteract || s.onHold && !widget.guardian) return;
    final people = [
      ...widget.ownGuardians.map((g) => (g, true)),
      ...widget.peerGuardians.map((g) => (g, false)),
    ].where((item) => item.$1.isMain || item.$1.canRead).toList();
    final languageScope = ZyraLanguageScope.previewOf(context);
    final sourceDirection = Directionality.of(context);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x611E1610),
      elevation: 0,
      builder: (context) {
        final route = ModalRoute.of<void>(context);
        if (!identical(_readerRoute, route)) {
          _readerRoute = route;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() {});
          });
        }
        if (!_readerAuthority) {
          _dismissReader();
          return const SizedBox.shrink();
        }
        return zyraCarryLanguage(
          languageScope,
          sourceDirection,
          StatefulBuilder(
            builder: (context, sheetSetState) => Material(
              type: MaterialType.transparency,
              child: Container(
                decoration: BoxDecoration(
                  color: ZyraColors.sheetSurface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(26),
                  ),
                  boxShadow: ZyraColors.sheetShadows,
                ),
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.only(bottom: 26),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: const Color(0x2E3E2E1E),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (widget.guardian && _guardianOptions) ...[
                          text(
                            zyraAppCopy(
                              context,
                              ZyraPlannedCopy.k1adfc1754b48,
                              arguments: {
                                '0': zyraAppArgument(context, widget.ownName),
                                '1': zyraAppArgument(context, name),
                              },
                            ),
                            ZyraText.smallTitle(),
                            align: TextAlign.start,
                          ),
                          const SizedBox(height: 14),
                          ZyraFloatingSurface(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              decoration: BoxDecoration(
                                color: ZyraColors.cardSurface,
                                border: Border.all(color: ZyraColors.edgeSoft),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Column(
                                children: [
                                  if (widget.guardianScoreAvailable)
                                    Material(
                                      type: MaterialType.transparency,
                                      child: ListTile(
                                        key: const ValueKey(
                                          'guardian_inside_compatibility',
                                        ),
                                        contentPadding: EdgeInsets.zero,
                                        horizontalTitleGap: 12,
                                        titleTextStyle: ZyraText.mainText(),
                                        trailing: const Icon(
                                          Icons.chevron_right,
                                          size: 18,
                                          color: gold,
                                        ),
                                        leading: const Icon(
                                          Icons.auto_graph,
                                          color: gold,
                                          size: 18,
                                        ),
                                        title: const ZyraAppText(
                                          ZyraPlannedCopy.k501f6ef42d73,
                                        ),
                                        onTap: () {
                                          if (!_readerAuthority ||
                                              route?.isCurrent != true) {
                                            return;
                                          }
                                          final open =
                                              widget.onCompatibilityFromSheet;
                                          if (open == null) {
                                            widget.onCompatibility();
                                          } else {
                                            open(
                                              () =>
                                                  mounted &&
                                                  identical(
                                                    _readerRoute,
                                                    route,
                                                  ) &&
                                                  route?.isCurrent == true &&
                                                  _readerAuthority,
                                            );
                                          }
                                          if (route?.isCurrent == true) {
                                            route?.navigator?.pop();
                                          }
                                        },
                                      ),
                                    ),
                                  Material(
                                    type: MaterialType.transparency,
                                    child: ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      horizontalTitleGap: 12,
                                      titleTextStyle: ZyraText.mainText(),
                                      trailing: const Icon(
                                        Icons.chevron_right,
                                        size: 18,
                                        color: gold,
                                      ),
                                      leading: const Icon(
                                        Icons.forum_outlined,
                                        color: gold,
                                        size: 18,
                                      ),
                                      title: const ZyraAppText(
                                        ZyraPlannedCopy.ka5136a0c1558,
                                      ),
                                      onTap: () {
                                        if (_readerAuthority &&
                                            route?.isCurrent == true) {
                                          final open = widget.onCircleFromSheet;
                                          if (open == null) {
                                            widget.onCircle?.call();
                                          } else {
                                            open(
                                              () =>
                                                  mounted &&
                                                  identical(
                                                    _readerRoute,
                                                    route,
                                                  ) &&
                                                  route?.isCurrent == true &&
                                                  _readerAuthority,
                                            );
                                          }
                                          if (route?.isCurrent == true) {
                                            route?.navigator?.pop();
                                          }
                                        }
                                      },
                                    ),
                                  ),
                                  Material(
                                    type: MaterialType.transparency,
                                    child: ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      horizontalTitleGap: 12,
                                      titleTextStyle: ZyraText.mainText(),
                                      trailing: const Icon(
                                        Icons.chevron_right,
                                        size: 18,
                                        color: gold,
                                      ),
                                      leading: const Icon(
                                        Icons.shield_outlined,
                                        color: gold,
                                        size: 18,
                                      ),
                                      title: const ZyraAppText(
                                        ZyraPlannedCopy.kc3ac8ed6b645,
                                      ),
                                      onTap: () {
                                        if (_readerAuthority) {
                                          sheetSetState(
                                            () => _guardianOptions = false,
                                          );
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          text(
                            zyraAppCopy(
                              context,
                              ZyraPlannedCopy.k10533435e0c7,
                              arguments: {
                                '0': zyraAppArgument(context, widget.ownName),
                                '1': zyraAppArgument(context, name),
                              },
                            ),
                            ZyraText.helper(),
                          ),
                        ] else ...[
                          text(
                            widget.guardian
                                ? zyraAppCopy(
                                    context,
                                    ZyraPlannedCopy.kc3ac8ed6b645,
                                  )
                                : zyraAppCopy(
                                    context,
                                    ZyraPlannedCopy.k7e4a3808e8b0,
                                  ),
                            ZyraText.smallTitle(),
                            align: TextAlign.start,
                          ),
                          const SizedBox(height: 6),
                          text(
                            widget.guardian
                                ? zyraAppCopy(
                                    context,
                                    ZyraPlannedCopy.k4bef572fb88e,
                                    arguments: {
                                      '0': zyraAppArgument(
                                        context,
                                        widget.ownName,
                                      ),
                                      '1': zyraAppArgument(context, name),
                                    },
                                  )
                                : zyraAppCopy(
                                    context,
                                    ZyraPlannedCopy.kc5c19c39079e,
                                    arguments: {
                                      '0': zyraAppArgument(context, name),
                                    },
                                  ),
                            ZyraText.helper().copyWith(height: 1.5),
                            align: TextAlign.start,
                          ),
                          const SizedBox(height: 12),
                          ZyraFloatingSurface(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              decoration: BoxDecoration(
                                color: ZyraColors.cardSurface,
                                border: Border.all(color: ZyraColors.edgeSoft),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (var i = 0; i < people.length; i++) ...[
                                    if (i > 0)
                                      const Divider(
                                        height: 1,
                                        color: Color(0x0F3E2E1E),
                                      ),
                                    Builder(
                                      builder: (context) {
                                        final (g, own) = people[i];
                                        final role = g.isMain
                                            ? (own
                                                  ? widget.guardian
                                                        ? zyraAppCopy(
                                                            context,
                                                            ZyraPlannedCopy
                                                                .k042a93f743a7,
                                                            arguments: {
                                                              '0': zyraAppArgument(
                                                                context,
                                                                widget.ownName,
                                                              ),
                                                            },
                                                          )
                                                        : zyraAppCopy(
                                                            context,
                                                            ZyraPlannedCopy
                                                                .k43e4d07748a0,
                                                          )
                                                  : zyraAppCopy(
                                                      context,
                                                      ZyraPlannedCopy
                                                          .k042a93f743a7,
                                                      arguments: {
                                                        '0': zyraAppArgument(
                                                          context,
                                                          name,
                                                        ),
                                                      },
                                                    ))
                                            : (own
                                                  ? widget.guardian
                                                        ? zyraAppCopy(
                                                            context,
                                                            ZyraInsideCaseCopy
                                                                .k43f05473e2eb,
                                                            arguments: {
                                                              '0': zyraAppArgument(
                                                                context,
                                                                widget.ownName,
                                                              ),
                                                              '1': zyraAppArgument(
                                                                context,
                                                                g.relationship,
                                                              ),
                                                            },
                                                          )
                                                        : zyraAppCopy(
                                                            context,
                                                            ZyraInsideCaseCopy
                                                                .keb5163a33d61,
                                                            arguments: {
                                                              '0': zyraAppArgument(
                                                                context,
                                                                g.relationship,
                                                              ),
                                                            },
                                                          )
                                                  : zyraAppCopy(
                                                      context,
                                                      ZyraInsideCaseCopy
                                                          .k43f05473e2eb,
                                                      arguments: {
                                                        '0': zyraAppArgument(
                                                          context,
                                                          name,
                                                        ),
                                                        '1': zyraAppArgument(
                                                          context,
                                                          g.relationship,
                                                        ),
                                                      },
                                                    ));
                                        final roleText = text(
                                          role,
                                          ZyraText.helper().copyWith(
                                            letterSpacing: 0,
                                          ),
                                          align: TextAlign.end,
                                        );
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 11,
                                          ),
                                          child: Row(
                                            children: [
                                              outlinedInitial(g.name),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: text(
                                                  own
                                                      ? widget.guardian &&
                                                                g.viewer
                                                            ? zyraAppCopy(
                                                                context,
                                                                ZyraInsideCaseCopy
                                                                    .kc9ab46e6db3f,
                                                                arguments: {
                                                                  '0': zyraAppArgument(
                                                                    context,
                                                                    g.name
                                                                        .split(
                                                                          ' ',
                                                                        )
                                                                        .first,
                                                                  ),
                                                                },
                                                              )
                                                            : g.name
                                                                  .split(' ')
                                                                  .first
                                                      : g.name,
                                                  ZyraText.mainText(),
                                                  align: TextAlign.start,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              if (MediaQuery.textScalerOf(
                                                    context,
                                                  ).scale(13) >
                                                  13)
                                                Flexible(child: roleText)
                                              else
                                                roleText,
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        FilledButton(
                          style: ZyraButtonStyle.main(),
                          onPressed: () {
                            if (_readerAuthority &&
                                identical(_readerRoute, route) &&
                                route?.isCurrent == true) {
                              route?.navigator?.pop();
                            }
                          },
                          child: Text(
                            widget.guardian && _guardianOptions
                                ? zyraAppCopy(
                                    context,
                                    ZyraPlannedCopy.k7d9eb7acb13e,
                                  )
                                : zyraAppCopy(
                                    context,
                                    ZyraPlannedCopy.k11a6767d5674,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    _readerRoute = null;
  }

  Widget conversation() {
    final more = [
      ...widget.ownGuardians,
      ...widget.peerGuardians,
    ].where((g) => !g.isMain && g.canRead).length;
    final header = <Widget>[
      const SizedBox(height: 4),
      Row(
        children: [
          portrait(widget.peerPhoto, 44, false),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                text(name, ZyraText.smallTitle(), align: TextAlign.start),
                text(
                  zyraAppCopy(
                    context,
                    ZyraInsideCaseCopy.ka6a72f245e4b,
                    arguments: {
                      '0': zyraAppArgument(context, 8),
                      '1': zyraAppArgument(context, 8),
                    },
                  ).toUpperCase(),
                  ZyraText.label(color: gold),
                  align: TextAlign.start,
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      bar(),
      const SizedBox(height: 12),
      OutlinedButton(
        key: const ValueKey('inside_who_can_read'),
        onPressed: readers,
        style: OutlinedButton.styleFrom(
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          side: BorderSide(color: ZyraColors.edgeSoftGold),
          backgroundColor: ZyraColors.highlightSurface,
          textStyle: ZyraText.detail().copyWith(letterSpacing: 0),
        ),
        child: Row(
          children: [
            const Icon(Icons.shield_outlined, size: 14, color: gold),
            const SizedBox(width: 6),
            Expanded(
              child: text(
                more > 0
                    ? zyraAppCopy(
                        context,
                        ZyraInsideCaseCopy.k5156d99d0b84,
                        arguments: {
                          '0': zyraAppArgument(context, widget.ownMainName),
                          '1': zyraAppArgument(context, widget.peerMainName),
                          '2': zyraAppArgument(context, more),
                        },
                      )
                    : zyraAppCopy(
                        context,
                        ZyraInsideCaseCopy.kff5508415f54,
                        arguments: {
                          '0': zyraAppArgument(context, widget.ownMainName),
                          '1': zyraAppArgument(context, widget.peerMainName),
                        },
                      ),
                ZyraText.detail().copyWith(letterSpacing: 0),
              ),
            ),
            const Icon(Icons.chevron_right, size: 14, color: gold),
          ],
        ),
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            ZyraLanguageScope.maybeOf(context) != null &&
            constraints.maxHeight < 400;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!compact) ...[
              ...header,
              Expanded(
                child: widget.messages.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            heading(
                              zyraAppCopy(
                                context,
                                ZyraPlannedCopy.k3955cc884f97,
                              ),
                            ),
                            help(
                              zyraAppCopy(
                                context,
                                ZyraPlannedCopy.k37817f7e325f,
                              ),
                            ),
                          ],
                        ),
                      )
                    : LayoutBuilder(
                        builder: (context, box) => SingleChildScrollView(
                          key: const ValueKey('inside_conversation_scroll'),
                          reverse: true,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: box.maxHeight - 20,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                cap(
                                  zyraAppCopy(
                                    context,
                                    ZyraPlannedCopy.kb52b8796992c,
                                  ),
                                ),
                                for (var i = 0; i < widget.messages.length; i++)
                                  messageBubble(
                                    widget.messages[i],
                                    seen:
                                        widget.conversationSeen &&
                                        widget.messages[i].mine &&
                                        !widget.messages
                                            .skip(i + 1)
                                            .any((m) => m.mine),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
              ),
            ] else
              Expanded(
                child: SingleChildScrollView(
                  key: const ValueKey('inside_compact_conversation_scroll'),
                  reverse: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ...header,
                      const SizedBox(height: 10),
                      if (widget.messages.isEmpty) ...[
                        heading(
                          zyraAppCopy(context, ZyraPlannedCopy.k3955cc884f97),
                        ),
                        help(
                          zyraAppCopy(context, ZyraPlannedCopy.k37817f7e325f),
                        ),
                      ] else ...[
                        cap(
                          zyraAppCopy(context, ZyraPlannedCopy.kb52b8796992c),
                        ),
                        for (var i = 0; i < widget.messages.length; i++)
                          messageBubble(
                            widget.messages[i],
                            seen:
                                widget.conversationSeen &&
                                widget.messages[i].mine &&
                                !widget.messages
                                    .skip(i + 1)
                                    .any((message) => message.mine),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _message,
                    builder: (context, editing, _) => TextField(
                      contextMenuBuilder: zyraPreviewTextFieldContextMenu(
                        context,
                      ),
                      key: const ValueKey('inside_message'),
                      controller: _message,
                      style: zyraAppReadingStyle(
                        context,
                        ZyraText.mainText(),
                        text: editing.text,
                      ),
                      strutStyle: zyraInputStrut(context, editing.text),
                      textDirection: editing.text.isEmpty
                          ? null
                          : zyraOriginalTextDirection(context, editing.text),
                      textAlign:
                          zyraOriginalTextAlign(context, TextAlign.start) ??
                          TextAlign.start,
                      decoration: InputDecoration(
                        hintText: zyraAppCopy(
                          context,
                          ZyraPlannedCopy.kb3f3f741e08b,
                          arguments: {'0': zyraAppArgument(context, name)},
                        ),
                        hintStyle: zyraInputHintStyle(
                          context,
                          zyraAppCopy(
                            context,
                            ZyraPlannedCopy.kb3f3f741e08b,
                            arguments: {'0': zyraAppArgument(context, name)},
                          ),
                        ),
                        filled: true,
                        fillColor: ZyraColors.highlightSurface,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(999),
                          borderSide: BorderSide(
                            color: ZyraColors.edgeSoftGold,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(999),
                          borderSide: BorderSide(
                            color: ZyraColors.edgeSoftGold,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(999),
                          borderSide: BorderSide(color: ZyraColors.edgeGold),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                circle(
                  Icons.send,
                  () {
                    final value = _message.text.trim();
                    if (canInteract && !s.onHold && value.isNotEmpty) {
                      widget.onSend(value);
                      _message.clear();
                    }
                  },
                  zyraAppCopy(context, ZyraInsideCaseCopy.kf6f4688ff23d),
                  size: 48,
                  key: 'inside_send',
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget messageBubble(ZyraInsideMessage m, {required bool seen}) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Column(
      crossAxisAlignment: m.mine
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, box) => Align(
            alignment: m.mine
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth * .8),
              child: IntrinsicWidth(
                child: ZyraFloatingSurface(
                  radius: 16,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 9, 14, 7),
                    decoration: BoxDecoration(
                      color: m.mine
                          ? ZyraColors.highlightSurface
                          : ZyraColors.cardSurface,
                      border: Border.all(
                        color: m.mine
                            ? ZyraColors.edgeSoftGold
                            : ZyraColors.edgeSoft,
                      ),
                      borderRadius: BorderRadiusDirectional.only(
                        topStart: const Radius.circular(16),
                        topEnd: const Radius.circular(16),
                        bottomStart: Radius.circular(m.mine ? 16 : 6),
                        bottomEnd: Radius.circular(m.mine ? 6 : 16),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _memberText(
                          m.text,
                          ZyraText.mainText().copyWith(height: 1.45),
                          ('message', widget.messages.indexOf(m)),
                        ),
                        const SizedBox(height: 3),
                        text(
                          m.time,
                          ZyraText.label().copyWith(letterSpacing: 0),
                          align: TextAlign.end,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (seen)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: text(
              zyraAppCopy(context, ZyraPlannedCopy.k8894cf30aed0),
              ZyraText.label().copyWith(letterSpacing: 0),
            ),
          ),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      textScaler: ZyraText.limitScaler(MediaQuery.textScalerOf(context)),
    ),
    child: ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final coveredByReader =
            _readerRoute?.isCurrent == true && _readerAuthority;
        final coveredHold =
            s.onHold && widget.canPresentOwnedConfirm?.call() == true;
        if (_readerRoute != null && !_readerAuthority) _dismissReader();
        if (!s.active && !coveredByReader && !coveredHold) {
          return const SizedBox.shrink();
        }
        if (widget.guardian) {
          return Stack(
            children: [
              guardianScene(context),
              if (_title) Positioned.fill(child: _guardianTitleCard(context)),
            ],
          );
        }
        final writing =
            s.stage >= 4 &&
            s.stage <= 7 &&
            s.questionMode == ZyraJourneyQuestionMode.writing;
        final noPair =
            s.stage >= 4 &&
            s.stage <= 7 &&
            [
              ZyraJourneyQuestionMode.writing,
              ZyraJourneyQuestionMode.review,
              ZyraJourneyQuestionMode.opened,
            ].contains(s.questionMode);
        final question = s.stage >= 4 && s.stage <= 7;
        final reviewing =
            question && s.questionMode == ZyraJourneyQuestionMode.review;
        final topAligned = question && (writing || reviewing);
        final note = s.onHold
            ? ''
            : question
            ? s.questionMode == ZyraJourneyQuestionMode.opened
                  ? s.stage == 7
                        ? zyraAppCopy(
                            context,
                            ZyraPlannedCopy.ka2c6868154cf,
                            arguments: {'0': name},
                          )
                        : zyraAppCopy(
                            context,
                            ZyraPlannedCopy.k8c9ee61fc55e,
                            arguments: {'0': name},
                          )
                  : ''
            : s.stage == 2 &&
                  !s.bio &&
                  s.compatibilityChosen &&
                  s.peerCompatibilityChosen
            ? zyraAppCopy(context, ZyraPlannedCopy.k7c33e3aed949)
            : zyraAppCopy(
                context,
                ZyraPlannedCopy.kd526d4c33417,
                arguments: {'0': widget.ownMainName},
              );
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 330),
          builder: (context, value, child) =>
              Opacity(opacity: value, child: child),
          child: DecoratedBox(
            key: const ValueKey('inside_journey_scene'),
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topCenter,
                radius: 1.2,
                colors: [
                  Color(0xFFFFFBF3),
                  Color(0xFFF8F1E4),
                  Color(0xFFF1E7D6),
                ],
                stops: [0, .46, 1],
              ),
            ),
            child: Stack(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    math.max(54, MediaQuery.paddingOf(context).top),
                    20,
                    math.max(
                      s.stage == 8 && !s.onHold ? 20 : 26,
                      MediaQuery.paddingOf(context).bottom,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 40,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            circle(
                              Icons.close,
                              widget.onLeave,
                              zyraAppCopy(context, ZyraNamedCopy.kd7cd20f41f79),
                              key: 'inside_leave',
                            ),
                            IconButton(
                              key: const ValueKey('inside_options'),
                              tooltip: zyraAppCopy(
                                context,
                                ZyraNamedCopy.kb2eeefa00b9a,
                              ),
                              onPressed: () {
                                if (canInteract) widget.onOptions();
                              },
                              icon: const Icon(Icons.more_horiz, color: gold),
                            ),
                          ],
                        ),
                      ),
                      if (s.stage == 8 && !s.onHold)
                        Expanded(child: conversation())
                      else ...[
                        if (!noPair || s.onHold) pair(),
                        stageLine(),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: noPair ? 18 : 14,
                            ),
                            child: writing && !s.onHold
                                ? questionWriting(0)
                                : reviewing && !s.onHold
                                ? questionReview()
                                : LayoutBuilder(
                                    builder: (context, box) =>
                                        SingleChildScrollView(
                                          child: ConstrainedBox(
                                            constraints: BoxConstraints(
                                              minHeight: box.maxHeight,
                                            ),
                                            child: Column(
                                              mainAxisAlignment: topAligned
                                                  ? MainAxisAlignment.start
                                                  : MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.stretch,
                                              children: s.onHold
                                                  ? holdBody()
                                                  : question
                                                  ? questionBody()
                                                  : thresholdBody(),
                                            ),
                                          ),
                                        ),
                                  ),
                          ),
                        ),
                        if (s.onHold)
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              key: const ValueKey('inside_make_main'),
                              style: ZyraButtonStyle.main(),
                              onPressed: s.ownMainPresent
                                  ? null
                                  : () {
                                      if (canInteract) {
                                        if (availableOwnGuardians.isEmpty) {
                                          widget.onInvite();
                                        } else {
                                          widget.onMakeMain();
                                        }
                                      }
                                    },
                              child: ZyraAppText(
                                s.ownMainPresent
                                    ? ZyraPlannedCopy.kc5826b5c6288
                                    : availableOwnGuardians.isEmpty
                                    ? ZyraPlannedCopy.kc8b367105982
                                    : ZyraPlannedCopy.kb5e8e427b722,
                                arguments: s.ownMainPresent
                                    ? {'0': name}
                                    : availableOwnGuardians.isEmpty
                                    ? const {}
                                    : {
                                        '0': availableOwnGuardians.first.name
                                            .split(' ')
                                            .first,
                                      },
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                        else if (question)
                          questionButton()
                        else
                          thresholdButton(),
                        if (note.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  question &&
                                          s.questionMode ==
                                              ZyraJourneyQuestionMode.opened
                                      ? Icons.lock_outline
                                      : Icons.shield_outlined,
                                  size: 14,
                                  color: gold,
                                ),
                                const SizedBox(width: 7),
                                Flexible(child: text(note, ZyraText.detail())),
                              ],
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
                if (_title && !MediaQuery.disableAnimationsOf(context))
                  Positioned.fill(
                    child: IgnorePointer(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 1, end: 0),
                        duration: const Duration(milliseconds: 1800),
                        curve: const Interval(.75, 1, curve: Curves.easeOut),
                        builder: (context, value, child) =>
                            Opacity(opacity: value, child: child),
                        child: ColoredBox(
                          color: const Color(0xFFF8F1E4),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                text(
                                  zyraAppCopy(
                                    context,
                                    ZyraPlannedCopy.k72c62e85a5f1,
                                    arguments: {
                                      '0': zyraAppArgument(context, name),
                                    },
                                  ),
                                  ZyraText.title(),
                                ),
                                help(
                                  zyraAppCopy(
                                    context,
                                    ZyraPlannedCopy.kf937790259c3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _InsideConnectorPainter extends CustomPainter {
  const _InsideConnectorPainter({required this.solid});
  final bool solid;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = solid ? const Color(0xFFC08A3A) : const Color(0xB3A9792E)
      ..strokeWidth = size.height;
    if (solid) {
      canvas.drawLine(
        Offset(0, size.height / 2),
        Offset(size.width, size.height / 2),
        paint,
      );
    } else {
      for (var x = 0.0; x < size.width; x += 11) {
        canvas.drawLine(
          Offset(x, size.height / 2),
          Offset(math.min(x + 6, size.width), size.height / 2),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_InsideConnectorPainter oldDelegate) =>
      oldDelegate.solid != solid;
}

class _InsideLockRingPainter extends CustomPainter {
  const _InsideLockRingPainter({this.strokeWidth = 2});
  final double strokeWidth;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xB3A9792E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final bounds = (Offset.zero & size).deflate(strokeWidth / 2);
    final radius = math.min(bounds.width, bounds.height) / 2;
    final step = 8 / radius;
    for (var angle = 0.0; angle < math.pi * 2; angle += step) {
      canvas.drawArc(bounds, angle, 4 / radius, false, paint);
    }
  }

  @override
  bool shouldRepaint(_InsideLockRingPainter oldDelegate) =>
      oldDelegate.strokeWidth != strokeWidth;
}
