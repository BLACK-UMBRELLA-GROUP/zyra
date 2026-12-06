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

  Widget text(
    String value,
    TextStyle style, {
    TextAlign align = TextAlign.center,
  }) => Text(value, style: style, textAlign: align);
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
              child: text(value, ZyraText.mainText(), align: TextAlign.left),
            ),
            if (status != null && status.isNotEmpty) ...[
              const SizedBox(width: 8),
              Flexible(
                child: text(status, ZyraText.helper(), align: TextAlign.right),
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
      child: Text(label, textAlign: TextAlign.center),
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
    child: Text(label, textAlign: TextAlign.center),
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
            status,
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
                    : 'You'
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
                          builder: (_, value, _) =>
                              text('${value.round()}%', ZyraText.title()),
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
            widget.guardian ? widget.ownName : 'You',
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
          margin: EdgeInsets.only(right: i == 7 ? 0 : 3),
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
          'STAGE ${s.stage} OF 8 · ${widget.endedSummary != null ? 'JOURNEY ENDED' : stageTitle.toUpperCase()}${s.onHold ? ' · ON HOLD' : ''}',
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
        text('Salam back', ZyraText.detail(color: gold)),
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
                '${g.name}${widget.guardian && g.viewer ? ' (you)' : ''}',
                ZyraText.mainText(),
                align: TextAlign.left,
              ),
              text(
                '${g.relationship}${g.isMain ? ' · Main Guardian' : ''}',
                ZyraText.detail(),
                align: TextAlign.left,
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
        Expanded(child: cap(title, align: TextAlign.left)),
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
                'The 12 areas open with Seeker One, or with an Unlock for $name.',
                ZyraText.helper(),
                align: TextAlign.left,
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
      cap('STRONGEST AREAS', align: TextAlign.left),
      for (var i = 0; i < areas.length; i++) ...[
        if (i > 0) const Divider(height: 1, color: Color(0x0F3E2E1E)),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: text(
                  areas[i].label,
                  ZyraText.mainText(),
                  align: TextAlign.left,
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
                  ZyraCompatibilityBand.strong.label,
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
              child: text(label, ZyraText.mainText(), align: TextAlign.left),
            ),
            if (locked) ...[
              const SizedBox(width: 6),
              const Icon(
                Icons.lock_outline,
                color: Color(0xFFA9792E),
                size: 13,
              ),
              const SizedBox(width: 4),
              text('Seeker One', ZyraText.detail()),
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
              ? 'Salam exchanged.'
              : s.sentSalam
              ? 'Your Salam is with $name.'
              : 'Begin with Salam.',
        ),
        help(
          both
              ? 'You and $name have greeted each other. Compatibility is next.'
              : s.sentSalam
              ? 'When $name sends hers, you both move on to Compatibility.'
              : 'Send $name your greeting. When you have both sent Salam, your Journey moves on to Compatibility.',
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
              ? 'You and $name'
              : widget.ownCompatibilityUnlocked
              ? s.compatibilityChosen
                    ? 'You’ve chosen to reveal.'
                    : 'You’ve already seen your score.'
              : s.compatibilityChosen
              ? 'You’ve chosen to reveal.'
              : 'See how you match.',
        ),
        if (open) ...[
          const SizedBox(height: 6),
          cap('OVERALL COMPATIBILITY'),
        ] else
          help(
            widget.ownCompatibilityUnlocked
                ? s.compatibilityChosen
                      ? 'When $name chooses too, she sees your score as well.'
                      : 'Your Unlock lets you see it. $name sees it only when you both choose to reveal.'
                : s.compatibilityChosen
                ? 'When $name chooses too, your score appears for both of you.'
                : s.peerCompatibilityChosen
                ? '$name has chosen to reveal. Choose too, and your score appears for both of you.'
                : 'You each choose to reveal. Your score appears for both of you only when you have both chosen.',
          ),
        const SizedBox(height: 22),
        if (seen)
          strongestAreasPanel()
        else
          panel([
            cap('WHAT YOU’LL BOTH SEE', align: TextAlign.left),
            compatibilityPreviewRow(
              'Your overall score',
              Icons.balance,
              first: true,
            ),
            compatibilityPreviewRow(
              'Your strongest areas',
              Icons.auto_graph,
              locked: !widget.ownOne && !widget.ownCompatibilityUnlocked,
            ),
            compatibilityPreviewRow(
              'All 12 areas, side by side',
              Icons.list_alt,
              locked: !widget.ownOne && !widget.ownCompatibilityUnlocked,
            ),
          ]),
        if (seen)
          link(
            'See every area ›',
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
                    ? 'You’re both ready.'
                    : s.bioContinued
                    ? 'Waiting for $name.'
                    : 'Your Journey Bios are open.'
              : s.bioShared
              ? 'You’ve shared your Journey Bio.'
              : 'Share your Journey Bios.',
        ),
        help(
          open
              ? s.bioContinued && s.peerBioContinued
                    ? 'Meet the Guardians is next.'
                    : s.bioContinued
                    ? 'When $name continues too, you both move on to Meet the Guardians.'
                    : 'Read $name’s Bio. When you are both ready, you continue to Meet the Guardians.'
              : s.bioShared
              ? 'When $name shares hers, you can read each other’s.'
              : 'You each choose to share. You read each other’s Bio only when you have both chosen.',
        ),
        SizedBox(height: open ? 6 : 22),
        if (open) ...[
          cap('${name.toUpperCase()}’S JOURNEY BIO'),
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
                      child: Text(
                        'Read $name’s Bio',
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
            cap('WHAT’S IN A JOURNEY BIO', align: TextAlign.left),
            row('Work and education', icon: Icons.subject, divider: false),
            row('Family and marriage', icon: Icons.diversity_3),
            row('Practical life', icon: Icons.home_outlined),
            row('Photos and video', icon: Icons.photo_camera_outlined),
          ]),
      ];
    }
    return [
      heading(
        s.guardianWaitComplete
            ? s.ownFamilyReplied && s.peerFamilyReplied
                  ? 'Both families have exchanged Salam.'
                  : 'The 48 hours have passed.'
            : s.peerFamilyReplied
            ? '${widget.peerMainName} sent Salam back.'
            : s.guardianSalamSent
            ? 'Your Salam is with $name’s Guardians.'
            : 'Meet each other’s Guardians.',
      ),
      help(
        s.guardianWaitComplete
            ? s.ownFamilyReplied && s.peerFamilyReplied
                  ? 'Faith & Values is next.'
                  : 'Sending Salam back is a Guardian’s choice. Your Journey moves on as normal.'
            : s.peerFamilyReplied
            ? 'Your Journey moves on when both families have replied, or when the 48 hours end.'
            : s.guardianSalamSent
            ? 'They have 48 hours to send Salam back, if they wish. After that, your Journey moves on.'
            : 'Send your Salam to $name’s Guardians. They have 48 hours to send Salam back, if they wish.',
      ),
      const SizedBox(height: 20),
      guardianPanel(
        'YOUR GUARDIANS',
        widget.ownGuardians,
        replied: s.ownFamilyReplied,
        note: s.peerFamilyReplied ? '$name sent Salam' : null,
      ),
      const SizedBox(height: 10),
      guardianPanel(
        '${name.toUpperCase()}’S GUARDIANS',
        widget.peerGuardians,
        replied: s.peerFamilyReplied,
        note: s.guardianSalamSent ? 'Your Salam sent' : null,
      ),
    ];
  }

  Widget greeting(bool reply, {required bool sent}) => Align(
    alignment: !sent
        ? Alignment.center
        : reply
        ? Alignment.centerLeft
        : Alignment.centerRight,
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
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(22),
                topRight: const Radius.circular(22),
                bottomLeft: Radius.circular(sent && reply ? 7 : 22),
                bottomRight: Radius.circular(sent && !reply ? 7 : 22),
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
                if (!widget.arabicOnly)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: text(
                      reply
                          ? 'Wa alaikum assalam wa rahmatullahi wa barakatuh'
                          : 'Assalamu alaikum wa rahmatullahi wa barakatuh',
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
                    : 'You',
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
            ? 'Continue to Compatibility'
            : s.sentSalam
            ? 'Waiting for $name'
            : 'Send Salam',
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
            ? 'Continue to Journey Bio'
            : s.compatibilityChosen
            ? 'Waiting for $name'
            : 'Reveal compatibility',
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
                  ? 'Waiting for $name to continue'
                  : 'Continue to Meet the Guardians'
            : s.bioShared
            ? 'Waiting for $name'
            : 'Share my Journey Bio',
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
          ? 'Continue to Faith & Values'
          : s.guardianSalamSent
          ? 'Moves on in ${s.hoursLeft} hours'
          : 'Send Salam to $name’s Guardians',
      s.guardianWaitComplete
          ? s.continueStage
          : s.guardianSalamSent
          ? null
          : s.sendGuardianSalam,
    );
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
              child: text('${i + 1}', ZyraText.detail(color: gold)),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  text(qs[i].topic, ZyraText.mainText(), align: TextAlign.left),
                  Text(
                    answers[i].trim().isEmpty ? 'Not answered yet' : answers[i],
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
      heading('Read yours once more.'),
      help(
        widget.guardian
            ? 'Sealed answers wait for ${widget.ownName}, $name and $name’s family. You all open them together.'
            : s.stage == 7
            ? 'Sealed answers wait for $name and both families. You all open them together.'
            : 'Sealed answers wait for $name. You open them together.',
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
        heading('$stageTitle.'),
        help(
          '“${ZyraInsideContent.guidingPrompt(s.stage)}” ${family
              ? 'Four questions from $name’s family'
              : qs.length == 8
              ? 'Eight questions'
              : 'Seven questions'}, each answered in your own words.',
        ),
        const SizedBox(height: 20),
        panel([
          cap('HOW THIS STAGE WORKS', align: TextAlign.left),
          row(
            family
                ? 'You answer 4 questions from $name’s family'
                : 'You each answer ${qs.length} questions, privately',
            icon: Icons.subject,
            divider: false,
          ),
          if (family) ...[
            row(
              '$name’s family answers 4 questions from you',
              icon: Icons.send_outlined,
            ),
            row('$name and your family do the same', icon: Icons.diversity_3),
          ],
          row(
            family
                ? 'Everything stays sealed until all four have finished'
                : 'Your answers stay sealed until you have both finished',
            icon: Icons.lock_outline,
          ),
          if (!family)
            row('You open them together', icon: Icons.people_outline),
          row('Then your families have 48 hours to review'),
        ]),
      ];
    }
    if (mode == ZyraJourneyQuestionMode.sealed) {
      return [
        heading('Your answers are sealed.'),
        help(
          family
              ? 'Everyone opens them together once $name and both Main Guardians have finished. There is no clock on this.'
              : '$name is still writing. You open them together when she finishes. There is no clock on this.',
        ),
        if (family) ...[
          const SizedBox(height: 20),
          panel([
            cap('WHO HAS FINISHED', align: TextAlign.left),
            row(
              'You',
              icon: Icons.person_outline,
              status: 'Sealed',
              divider: false,
            ),
            row(
              name,
              icon: Icons.person_outline,
              status: s.peerSealed ? 'Sealed' : 'Still writing',
            ),
            row(
              '${widget.ownMainName} · your Main Guardian',
              status: s.ownMainSealed ? 'Sealed' : 'Still writing',
            ),
            row(
              '${widget.peerMainName} · $name’s Main Guardian',
              status: s.peerMainSealed ? 'Sealed' : 'Still writing',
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
          '${family
              ? second
                    ? 'YOU BOTH ASKED THE FAMILIES'
                    : 'THE FAMILIES ASKED YOU BOTH'
              : 'OPENED TOGETHER'} · ${i + 1} OF ${family ? 8 : qs.length}',
          location: true,
        ),
        const SizedBox(height: 8),
        text(
          q.questionText(child: family ? 'son or daughter' : 'daughter'),
          ZyraText.smallTitle().copyWith(height: 1.3),
        ),
        const SizedBox(height: 14),
        answerPanel(
          second
              ? '${widget.peerMainName.toUpperCase()} · ${name.toUpperCase()}’S FAMILY'
              : 'YOU',
          second ? q.mySample : s.answers[i],
        ),
        const SizedBox(height: 8),
        answerPanel(
          second
              ? '${widget.ownMainName.toUpperCase()} · YOUR FAMILY'
              : name.toUpperCase(),
          q.peerSample,
        ),
        const SizedBox(height: 14),
        cap(
          '${second ? widget.peerMainName.toUpperCase() : name.toUpperCase()}’S ANSWER · YOUR PRIVATE NOTE',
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
                    Flexible(child: Text(label, textAlign: TextAlign.center)),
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
                  ? 'The 48 hours have passed.'
                  : 'Your families have reviewed.'
            : s.familyPaused
            ? 'Your families are taking more time.'
            : 'Family Review.',
      ),
      help(
        s.reviewComplete
            ? '$next is next.'
            : s.familyPaused
            ? 'A Main Guardian has paused the move to $next. You stay on $stageTitle. When your families have spoken, the review reopens for a fresh 48 hours.'
            : 'Your Main Guardians have 48 hours to continue or pause. If no one pauses, your Journey moves on to $next.',
      ),
      const SizedBox(height: 20),
      panel([
        cap('FAMILY REVIEW', align: TextAlign.left),
        row(
          s.reviewComplete
              ? 'Review complete'
              : s.familyPaused
              ? 'Paused'
              : '${s.hoursLeft} hours left',
          icon: Icons.history,
          divider: false,
        ),
        row(
          '${widget.ownMainName} · your Main Guardian',
          status: s.reviewComplete
              ? 'Reviewed'
              : s.familyPaused
              ? ''
              : 'Reviewing',
        ),
        row(
          '${widget.peerMainName} · $name’s Main Guardian',
          status: s.reviewComplete
              ? 'Reviewed'
              : s.familyPaused
              ? ''
              : 'Reviewing',
        ),
      ]),
      link(
        'Read your answers again ›',
        () => act(s.readAnswersAgain),
        key: 'inside_read_again',
      ),
    ];
  }

  Widget answerPanel(String who, String answer) => panel([
    cap(who, align: TextAlign.left),
    const SizedBox(height: 4),
    text(
      answer,
      ZyraText.mainText().copyWith(height: 1.5),
      align: TextAlign.left,
    ),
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
    final caption =
        '${widget.guardian
            ? 'FROM ${name.toUpperCase()} · '
            : s.stage == 7
            ? 'FROM ${name.toUpperCase()}’S FAMILY · '
            : ''}QUESTION ${i + 1} OF $count';
    final prompt = widget.guardian
        ? ZyraInsideContent.familyResponses[i].questionText(child: 'son')
        : ZyraInsideContent.questions(s.stage)[i].questionText();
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
                      style: ZyraText.subheading().copyWith(height: 1.5),
                      decoration: InputDecoration(
                        hintText: 'In your own words…',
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
                            ? 'Sealed until all four have finished.'
                            : 'You are answering privately.',
                        ZyraText.detail(),
                        align: TextAlign.left,
                      ),
                    ),
                    const SizedBox(width: 10),
                    text(
                      '${answers[i].characters.length} / 400',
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
        return button('Begin the questions', s.beginQuestions);
      case ZyraJourneyQuestionMode.writing:
        return Row(
          children: [
            circle(
              Icons.arrow_back,
              () => act(s.previousQuestion),
              'Previous question',
              size: 52,
              key: 'inside_question_back',
            ),
            const SizedBox(width: 10),
            Expanded(
              child: button(
                s.editingFromReview
                    ? 'Save answer'
                    : s.questionIndex == s.questionCount - 1
                    ? 'Review my answers'
                    : 'Next · Question ${s.questionIndex + 2} of ${s.questionCount}',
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
              ? 'Seal my answers'
              : 'Answer all ${s.questionCount} to seal',
          s.answers.every((a) => a.trim().isNotEmpty) ? s.sealAnswers : null,
        );
      case ZyraJourneyQuestionMode.sealed:
        return button(
          s.stage == 7 ? 'Waiting for everyone' : 'Waiting for $name',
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
                'Previous answer',
                size: 52,
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: button(
                s.openedAnswerIndex < count - 1
                    ? 'Next · ${s.openedAnswerIndex + 2} of $count'
                    : s.rereading
                    ? 'Back to Family Review'
                    : s.chapterClosed
                    ? 'Waiting for $name to close it too'
                    : 'Close this chapter',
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
              ? 'Continue to ${ZyraInsideContent.nextStageName(s.stage)}'
              : s.familyPaused
              ? 'Family Review paused'
              : 'Moves on in ${s.hoursLeft} hours',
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
            ? 'Choose a Main Guardian to continue.'
            : 'Waiting for $name’s Main Guardian.',
      ),
      help(
        yours
            ? 'Your Journey with $name is on hold. Nothing moves on until you have a Main Guardian. You can still end the Journey.'
            : 'This Journey is on hold until $name has a Main Guardian. $name has been asked to choose one. You can still end the Journey.',
      ),
      const SizedBox(height: 20),
      panel([
        cap(
          yours ? 'YOUR GUARDIANS' : '${name.toUpperCase()}’S GUARDIANS',
          align: TextAlign.left,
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
                  'No Main Guardian',
                  ZyraText.mainText(color: gold),
                  align: TextAlign.left,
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
              relationship:
                  '${g.relationship}${yours ? ' · Additional Guardian' : ''}',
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
                      'Invite a new Guardian',
                      ZyraText.mainText(),
                      align: TextAlign.left,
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
        return StatefulBuilder(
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
                          '${widget.ownName}’s Journey with $name',
                          ZyraText.smallTitle(),
                          align: TextAlign.left,
                        ),
                        const SizedBox(height: 14),
                        ZyraFloatingSurface(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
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
                                      title: const Text('Compatibility score'),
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
                                    title: const Text(
                                      'Talk about it in the Guardian Circle',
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
                                    title: const Text(
                                      'Who can see this Journey',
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
                          'Only ${widget.ownName} or $name can end this Journey.',
                          ZyraText.helper(),
                        ),
                      ] else ...[
                        text(
                          widget.guardian
                              ? 'Who can see this Journey'
                              : 'Who can read this conversation',
                          ZyraText.smallTitle(),
                          align: TextAlign.left,
                        ),
                        const SizedBox(height: 6),
                        text(
                          widget.guardian
                              ? 'Main Guardians always can. Other Guardians can when ${widget.ownName} or $name allow them.'
                              : 'Your Main Guardians always can. Other Guardians can when you or $name allow them.',
                          ZyraText.helper().copyWith(height: 1.5),
                          align: TextAlign.left,
                        ),
                        const SizedBox(height: 12),
                        ZyraFloatingSurface(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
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
                                                      ? '${widget.ownName}’s Main Guardian'
                                                      : 'Your Main Guardian'
                                                : '$name’s Main Guardian')
                                          : '${own
                                                ? widget.guardian
                                                      ? '${widget.ownName}’s Guardian'
                                                      : 'Your Guardian'
                                                : '$name’s Guardian'} · ${g.relationship}';
                                      final roleText = text(
                                        role,
                                        ZyraText.helper().copyWith(
                                          letterSpacing: 0,
                                        ),
                                        align: TextAlign.right,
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
                                                    ? '${g.name.split(' ').first}${widget.guardian && g.viewer ? ' (you)' : ''}'
                                                    : g.name,
                                                ZyraText.mainText(),
                                                align: TextAlign.left,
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
                              ? 'Close'
                              : 'Done',
                        ),
                      ),
                    ],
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 4),
        Row(
          children: [
            portrait(widget.peerPhoto, 44, false),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  text(name, ZyraText.smallTitle(), align: TextAlign.left),
                  text(
                    'STAGE 8 OF 8 · OPEN CONVERSATION',
                    ZyraText.label(color: gold),
                    align: TextAlign.left,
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
                  '${widget.ownMainName}${more > 0 ? ', ' : ' and '}${widget.peerMainName}${more > 0 ? ' and $more more' : ''} can read this conversation',
                  ZyraText.detail().copyWith(letterSpacing: 0),
                ),
              ),
              const Icon(Icons.chevron_right, size: 14, color: gold),
            ],
          ),
        ),
        Expanded(
          child: widget.messages.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      heading('Your conversation is open.'),
                      help(
                        'Your families have reviewed every stage. Talk freely, and take your time.',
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
                          cap('CONVERSATION STARTED · TODAY'),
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
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('inside_message'),
                controller: _message,
                style: ZyraText.mainText(),
                decoration: InputDecoration(
                  hintText: 'Message $name',
                  filled: true,
                  fillColor: ZyraColors.highlightSurface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide(color: ZyraColors.edgeSoftGold),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide(color: ZyraColors.edgeSoftGold),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide(color: ZyraColors.edgeGold),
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
              'Send',
              size: 48,
              key: 'inside_send',
            ),
          ],
        ),
      ],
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
            alignment: m.mine ? Alignment.centerRight : Alignment.centerLeft,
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
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(m.mine ? 16 : 6),
                        bottomRight: Radius.circular(m.mine ? 6 : 16),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        text(
                          m.text,
                          ZyraText.mainText().copyWith(height: 1.45),
                          align: TextAlign.left,
                        ),
                        const SizedBox(height: 3),
                        text(
                          m.time,
                          ZyraText.label().copyWith(letterSpacing: 0),
                          align: TextAlign.right,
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
            child: text('Seen', ZyraText.label().copyWith(letterSpacing: 0)),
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
                        ? 'Your notes are private. These answers are shared with $name and both families.'
                        : 'Your notes are private. Your answers are shared with $name and your Guardians.'
                  : ''
            : s.stage == 2 &&
                  !s.bio &&
                  s.compatibilityChosen &&
                  s.peerCompatibilityChosen
            ? 'Your Guardians can see this score too.'
            : '${widget.ownMainName}, your Main Guardian, is with you on this Journey.';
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
                              'Leave Journey',
                              key: 'inside_leave',
                            ),
                            IconButton(
                              key: const ValueKey('inside_options'),
                              tooltip: 'Journey options',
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
                              child: Text(
                                s.ownMainPresent
                                    ? 'Waiting for $name’s Main Guardian'
                                    : availableOwnGuardians.isEmpty
                                    ? 'Invite a Guardian'
                                    : 'Make ${availableOwnGuardians.first.name.split(' ').first} my Main Guardian',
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
                                  'Your Journey with $name',
                                  ZyraText.title(),
                                ),
                                help('Eight stages, taken together.'),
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
