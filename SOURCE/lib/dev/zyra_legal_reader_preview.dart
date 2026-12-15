import 'zyra_language_routes.dart';
import 'zyra_language_controller.dart';
import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

import '../services/zyra_account_state.dart';
import '../services/zyra_developer_access.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_floating_surface.dart';
import '../widgets/zyra_request_tab_pill.dart';
import '../widgets/zyra_developer_title.dart';
import '../widgets/zyra_guardian_preview_lifetime.dart';
import '../widgets/zyra_tap_feedback.dart';
import 'zyra_help_safety_preview.dart';
import 'zyra_legal_preview_content.dart';
import 'zyra_dev_scenario.dart';
import 'zyra_preview_navigation_checkpoint.dart';

/// Opens a local LOCK 51 reader from an authorised preview surface.
Future<void> openZyraLegalReader(
  BuildContext context,
  ZyraLegalPreviewDocument document, {
  required bool Function() canOpen,
  required bool Function() canRetain,
  bool signup = false,
  VoidCallback? onReturn,
}) async {
  if (!context.mounted) return;
  final origin = ModalRoute.of(context);
  if (origin == null || !origin.isCurrent || !canOpen()) return;
  final accountGeneration = ZyraAccountState.generation;
  final navigator = Navigator.of(context);
  final authority = context
      .findAncestorWidgetOfExactType<ZyraGuardianPreviewRouteBoundary>()
      ?.authority;
  final ownedNavigator = context
      .getInheritedWidgetOfExactType<ZyraDeveloperOwnedNavigatorScope>();
  final bridge = ZyraDeveloperSeekerScope.bridgeOf(context);
  final changes = Listenable.merge([
    ?authority,
    ?ownedNavigator?.bridge,
    if (!identical(bridge, ownedNavigator?.bridge)) ?bridge,
    ZyraDevScenario.instance,
    ZyraDeveloperAccess.authorizationChanges,
    ZyraPreviewRouteObserver.navigationChanges,
  ]);
  bool retained() =>
      context.mounted &&
      origin.isActive &&
      !ZyraAccountState.isSigningOut &&
      accountGeneration == ZyraAccountState.generation &&
      canRetain();

  late final PageRoute<void> route;
  Widget buildReader(BuildContext readerContext) {
    return _LegalRouteBoundary(
      canRetain: retained,
      changes: changes,
      origin: origin,
      child: Scaffold(
        backgroundColor: ZyraColors.ivoryTop,
        body: retained()
            ? ZyraLegalReaderPreview(
                initialDocument: document,
                canAct: retained,
                onContact: () {
                  if (!retained() || !route.isCurrent) return;
                  if (signup) {
                    ScaffoldMessenger.maybeOf(readerContext)?.showSnackBar(
                      const SnackBar(
                        content: ZyraAppText(ZyraPlannedCopy.kd36be94698ef),
                      ),
                    );
                  } else {
                    navigator.push(
                      _legalRoute(
                        readerContext,
                        (context) => _LegalRouteBoundary(
                          canRetain: retained,
                          changes: changes,
                          origin: route,
                          child: _LegalPreviewSupport(canRetain: retained),
                        ),
                      ),
                    );
                  }
                },
              )
            : const SizedBox.shrink(),
      ),
    );
  }

  route = _legalRoute(context, buildReader);
  await navigator.push(route);
  if (retained() && origin.isCurrent) onReturn?.call();
}

PageRoute<void> _legalRoute(BuildContext context, WidgetBuilder builder) =>
    Theme.of(context).platform == TargetPlatform.iOS
    ? zyraLanguageCupertinoRoute<void>(sourceContext: context, builder: builder)
    : zyraLanguageMaterialRoute<void>(sourceContext: context, builder: builder);

/// The reader and its children withdraw with their exact retained owner.
/// Removal is deferred out of navigator notifications and never pops a sibling.
class _LegalRouteBoundary extends StatefulWidget {
  const _LegalRouteBoundary({
    required this.canRetain,
    required this.changes,
    required this.origin,
    required this.child,
  });

  final bool Function() canRetain;
  final Listenable changes;
  final Route<dynamic> origin;
  final Widget child;

  _LegalRouteBoundary wrap(Widget child, Route<dynamic> origin) =>
      _LegalRouteBoundary(
        canRetain: canRetain,
        changes: changes,
        origin: origin,
        child: child,
      );

  @override
  State<_LegalRouteBoundary> createState() => _LegalRouteBoundaryState();
}

class _LegalRouteBoundaryState extends State<_LegalRouteBoundary> {
  ModalRoute<dynamic>? _route;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    widget.changes.addListener(_changed);
    widget.origin.popped.then((_) {
      if (mounted) _withdraw();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    _changed();
  }

  void _changed() {
    if (mounted && !widget.canRetain()) _withdraw();
  }

  void _withdraw() {
    if (_closing) return;
    _closing = true;
    final binding = WidgetsBinding.instance;
    if (binding.schedulerPhase != SchedulerPhase.persistentCallbacks) {
      setState(() {});
    }
    binding.addPostFrameCallback((_) {
      if (!mounted) return;
      final route = _route;
      if (route != null && route.isActive && !route.isFirst) {
        route.navigator?.removeRoute(route);
      }
    });
    binding.ensureVisualUpdate();
  }

  @override
  void dispose() {
    widget.changes.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      !_closing && widget.canRetain() ? widget.child : const SizedBox.shrink();
}

// The reader opens the existing LOCK 37 sample contact presentation. This
// route has no inbox integration and shares the launcher's preview lifetime.
class _LegalPreviewSupport extends StatefulWidget {
  const _LegalPreviewSupport({required this.canRetain});

  final bool Function() canRetain;

  @override
  State<_LegalPreviewSupport> createState() => _LegalPreviewSupportState();
}

class _LegalPreviewSupportState extends State<_LegalPreviewSupport> {
  bool _sent = false;

  bool _canAct() =>
      mounted &&
      widget.canRetain() &&
      ModalRoute.of(context)?.isCurrent == true;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: !widget.canRetain()
        ? const SizedBox.shrink()
        : ZyraHelpSafetyPreview(
            key: ValueKey(_sent),
            screen: _sent
                ? ZyraHelpSafetyScreen.contactSent
                : ZyraHelpSafetyScreen.contact,
            guardian: false,
            firstName: '',
            onContactSent: () {
              if (_canAct()) setState(() => _sent = true);
            },
            onReportDone: _unused,
            onBlockReported: _unused,
            onOpenData: _unused,
            onOpenDelete: _unused,
            onRequestData: _unused,
            onDelete: _unused,
            onClose: _unused,
            onDone: () {
              if (_canAct()) Navigator.of(context).pop();
            },
            onLegal: (_) {},
            onSubscriptions: _unused,
          ),
  );

  static void _unused() {}
}

class ZyraLegalReaderPreview extends StatefulWidget {
  const ZyraLegalReaderPreview({
    super.key,
    required this.initialDocument,
    required this.canAct,
    required this.onContact,
  });

  final ZyraLegalPreviewDocument initialDocument;
  final bool Function() canAct;
  final VoidCallback onContact;

  @override
  State<ZyraLegalReaderPreview> createState() => _ZyraLegalReaderPreviewState();
}

class _ZyraLegalReaderPreviewState extends State<ZyraLegalReaderPreview> {
  final _reading = ScrollController();
  final _chips = ScrollController();
  late ZyraLegalPreviewDocument _document;
  late List<GlobalKey> _sections;
  late List<GlobalKey> _chipPositions;
  int _activeSection = 0;
  int _jumpRevision = 0;
  bool _jumping = false;
  bool _sheetOpen = false;

  ZyraLegalPreviewPage get _page => zyraLegalPreviewPages[_document]!;

  bool _canUseReader() =>
      mounted && widget.canAct() && (ModalRoute.of(context)?.isCurrent ?? true);

  @override
  void initState() {
    super.initState();
    _setDocument(widget.initialDocument);
    _reading.addListener(_readPosition);
  }

  void _setDocument(ZyraLegalPreviewDocument document) {
    _document = document;
    _sections = List.generate(_page.sections.length, (_) => GlobalKey());
    _chipPositions = List.generate(_page.sections.length, (_) => GlobalKey());
    _activeSection = 0;
  }

  void _readNext(ZyraLegalPreviewDocument document) {
    if (!_canUseReader()) return;
    _jumpRevision++;
    _jumping = true;
    if (_reading.hasClients) _reading.jumpTo(0);
    if (_chips.hasClients) _chips.jumpTo(0);
    setState(() => _setDocument(document));
    _jumping = false;
  }

  @override
  void dispose() {
    _reading.dispose();
    _chips.dispose();
    super.dispose();
  }

  double? _offset(GlobalKey key) {
    final render = key.currentContext?.findRenderObject();
    if (render == null || !render.attached) return null;
    return RenderAbstractViewport.maybeOf(
      render,
    )?.getOffsetToReveal(render, 0).offset;
  }

  void _readPosition() {
    if (_jumping || !_reading.hasClients) return;
    final position = _reading.position;
    if (!position.hasContentDimensions) return;
    if (position.maxScrollExtent > 0 && position.extentAfter <= 4) {
      _select(_sections.length - 1);
      return;
    }
    final threshold = position.pixels + 90;
    var active = 0;
    for (var i = 1; i < _sections.length; i++) {
      final start = _offset(_sections[i]);
      if (start == null || start > threshold) break;
      active = i;
    }
    _select(active);
  }

  void _select(int section) {
    if (!mounted || section == _activeSection) return;
    setState(() => _activeSection = section);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_chips.hasClients || _activeSection != section) return;
      final chip = _offset(_chipPositions[section]);
      if (chip == null) return;
      final target = (chip - 60).clamp(0.0, _chips.position.maxScrollExtent);
      _chips.animateTo(
        target,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _jumpToSection(int section) async {
    if (!_canUseReader() || !_reading.hasClients) return;
    final offset = _offset(_sections[section]);
    if (offset == null) return;
    final revision = ++_jumpRevision;
    _jumping = true;
    _select(section);
    await _reading.animateTo(
      (offset - 8).clamp(0.0, _reading.position.maxScrollExtent),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
    if (!mounted || revision != _jumpRevision) return;
    _jumping = false;
    _readPosition();
  }

  Future<void> _showSections() async {
    if (!_canUseReader() || _sheetOpen) return;
    _sheetOpen = true;
    final document = _document;
    final sections = _page.sections;
    final owner = context.findAncestorWidgetOfExactType<_LegalRouteBoundary>();
    final origin = ModalRoute.of(context)!;
    final section = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x611E1610),
      barrierLabel: zyraAppCopy(context, ZyraPlannedCopy.k7d9eb7acb13e),
      useSafeArea: false,
      isScrollControlled: true,
      builder: zyraLanguageRouteBuilder(context, (context) {
        final sheet = LayoutBuilder(
          builder: (context, bounds) => ConstrainedBox(
            constraints: BoxConstraints(maxHeight: bounds.maxHeight * .76),
            child: Material(
              key: const ValueKey('legal_sections_sheet'),
              color: ZyraColors.confirmSheetSurface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(26),
              ),
              clipBehavior: Clip.antiAlias,
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.fromLTRB(17, 10, 17, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 3,
                        decoration: BoxDecoration(
                          color: ZyraColors.divider,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 13, 8, 8),
                      child: _label(
                        ZyraPlannedCopy.k003b771cc3b9,
                        arguments: {
                          '0': zyraAppArgument(context, sections.length),
                        },
                      ),
                    ),
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: sections.length,
                        separatorBuilder: (_, _) =>
                            const Divider(height: 1, color: ZyraColors.divider),
                        itemBuilder: (context, index) => InkWell(
                          key: ValueKey('legal_sheet_section_$index'),
                          onTap: ZyraTapFeedback.onTap(context, () {
                            if (widget.canAct() &&
                                ModalRoute.of(context)?.isCurrent == true) {
                              Navigator.of(context).pop(index);
                            }
                          }, canAct: widget.canAct),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 51),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(4, 12, 4, 12),
                              child: _numbered(index, sections[index].heading),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        return owner?.wrap(sheet, origin) ?? sheet;
      }),
    );
    _sheetOpen = false;
    if (section != null && _canUseReader() && document == _document) {
      await _jumpToSection(section);
    }
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    key: ValueKey('legal_reader_${_document.name}'),
    decoration: BoxDecoration(gradient: ZyraColors.brandGradient),
    child: SafeArea(
      bottom: false,
      minimum: const EdgeInsets.only(top: 50),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _readerTitle(),
                const SizedBox(height: 3),
                ZyraAppText(
                  ZyraPlannedCopy.ka6951068dff8,
                  arguments: {'0': _shownDate(context)},
                  style: ZyraText.helper(color: ZyraColors.secondaryText),
                ),
              ],
            ),
          ),
          _chipRow(),
          Expanded(
            child: SingleChildScrollView(
              key: const ValueKey('legal_reading_scroll'),
              controller: _reading,
              padding: EdgeInsets.fromLTRB(
                22,
                8,
                22,
                math.max(22, MediaQuery.viewPaddingOf(context).bottom),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_page.summary case final summary?)
                    _inShort(summary)
                  else
                    Padding(
                      padding: const EdgeInsets.fromLTRB(2, 4, 2, 0),
                      child: ZyraAppText(
                        _page.lead!,
                        style: ZyraText.mainText().copyWith(height: 1.45),
                      ),
                    ),
                  for (var i = 0; i < _page.sections.length; i++) ...[
                    const SizedBox(height: 26),
                    _section(i, _page.sections[i]),
                  ],
                  const SizedBox(height: 32),
                  _readNextCard(),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 4,
                    children: [
                      ZyraAppText(
                        ZyraPlannedCopy.k37ecd8cbc104,
                        style: ZyraText.detail(
                          color: ZyraColors.secondaryStrong,
                        ),
                      ),
                      Text(
                        _page.webAddress,
                        style: ZyraText.helper(
                          color: ZyraColors.espresso,
                        ).copyWith(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );

  String _shownDate(BuildContext context) {
    final parts = _page.dateParts;
    final region = ZyraLanguageScope.previewOf(context)?.region;
    if (parts == null || region == null) return _page.date;
    return region.date(DateTime(parts.year, parts.month, parts.day));
  }

  Widget _readerTitle() {
    final shownTitle = zyraAppCopy(context, _page.title);
    final style = zyraAppReadingStyle(
      context,
      ZyraText.title().copyWith(letterSpacing: .2, height: 1.15),
      text: shownTitle,
    );
    return LayoutBuilder(
      builder: (context, bounds) {
        final measured = TextPainter(
          text: TextSpan(text: shownTitle, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout(maxWidth: bounds.maxWidth);
        final wrapPhotos =
            _document == ZyraLegalPreviewDocument.photos &&
            measured.didExceedMaxLines;
        measured.dispose();
        final words = shownTitle.split(' ');
        final split = (words.length + 1) ~/ 2;
        return Semantics(
          header: true,
          label: wrapPhotos ? shownTitle : null,
          excludeSemantics: wrapPhotos,
          child: Text(
            wrapPhotos
                ? '${words.take(split).join(' ')}\n${words.skip(split).join(' ')}'
                : shownTitle,
            style: style,
          ),
        );
      },
    );
  }

  Widget _chipRow() => SingleChildScrollView(
    controller: _chips,
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    padding: const EdgeInsets.fromLTRB(21, 2, 21, 16),
    child: Row(
      children: [
        Tooltip(
          message: zyraAppCopy(context, ZyraPlannedCopy.k1fb871c02fb1),
          child: _chip(
            index: null,
            label: const Icon(
              Icons.format_list_bulleted,
              size: 17,
              color: Color(0xFF845F24),
            ),
            onTap: _showSections,
          ),
        ),
        for (var i = 0; i < _page.sections.length; i++) ...[
          const SizedBox(width: 8),
          KeyedSubtree(
            key: _chipPositions[i],
            child: _chip(
              index: i,
              label: ZyraAppText(
                ZyraPlannedCopy.kcd55a9d95751,
                arguments: {
                  '0': zyraAppArgument(context, i + 1),
                  '1': zyraAppCopy(context, _page.sections[i].chip),
                },
                softWrap: false,
                style: ZyraText.helper(
                  color: _activeSection == i
                      ? ZyraColors.espresso
                      : ZyraColors.secondaryText,
                ),
              ),
              onTap: () => _jumpToSection(i),
            ),
          ),
        ],
      ],
    ),
  );

  Widget _chip({
    required int? index,
    required Widget label,
    required VoidCallback onTap,
  }) {
    return ZyraRequestTabPill(
      label: index == null
          ? zyraAppCopy(context, ZyraPlannedCopy.k1fb871c02fb1)
          : zyraAppCopy(
              context,
              ZyraPlannedCopy.kcd55a9d95751,
              arguments: {
                '0': zyraAppArgument(context, index + 1),
                '1': zyraAppCopy(context, _page.sections[index].chip),
              },
            ),
      selected: index == _activeSection,
      tapKey: ValueKey(
        index == null ? 'legal_all_sections' : 'legal_chip_$index',
      ),
      onTap: onTap,
      bind: (context, action) =>
          ZyraTapFeedback.onTap(context, action, canAct: _canUseReader)!,
      child: label,
    );
  }

  Widget _inShort(List<String> points) => _card(
    Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(ZyraPlannedCopy.kdeff8eb79348),
          const SizedBox(height: 7),
          for (final point in points)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.check,
                      size: 16,
                      color: ZyraColors.journeyGold,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: ZyraAppText(
                      point,
                      style: ZyraText.mainText().copyWith(
                        height: 1.5,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );

  Widget _section(int index, ZyraLegalPreviewSection section) => Column(
    key: _sections[index],
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        header: true,
        child: _numbered(index, section.heading, heading: true),
      ),
      Padding(
        padding: const EdgeInsetsDirectional.only(start: 27, top: 7),
        child: ZyraAppText(
          section.body,
          style: ZyraText.mainText(
            color: const Color(0xFF3A302A),
          ).copyWith(height: 1.6, letterSpacing: 0),
        ),
      ),
    ],
  );

  Widget _numbered(int index, String title, {bool heading = false}) => Row(
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      SizedBox(
        width: 27,
        child: ZyraAppText(
          ZyraPlannedCopy.ka00644508de9,
          arguments: {"0": zyraAppArgument(context, index + 1)},
          style: ZyraText.helper(color: ZyraColors.journeyGold),
        ),
      ),
      Expanded(
        child: ZyraAppText(
          title,
          style: (heading ? ZyraText.subheading() : ZyraText.mainText())
              .copyWith(height: 1.35),
        ),
      ),
    ],
  );

  Widget _readNextCard() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label(ZyraPlannedCopy.kb00ed27d14a5, secondary: true),
      const SizedBox(height: 10),
      _card(
        Column(
          children: [
            for (final next in ZyraLegalPreviewDocument.values)
              if (next != _document)
                _nextRow(
                  'legal_next_${next.name}',
                  zyraLegalPreviewPages[next]!.title,
                  () => _readNext(next),
                ),
            _nextRow(
              'legal_contact',
              'Questions? Contact support',
              widget.onContact,
            ),
          ],
        ),
      ),
    ],
  );

  Widget _nextRow(String key, String label, VoidCallback onTap) => InkWell(
    key: ValueKey(key),
    onTap: ZyraTapFeedback.onTap(context, onTap, canAct: _canUseReader),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 51),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 11, 20, 11),
        child: Row(
          children: [
            Expanded(child: ZyraAppText(label, style: ZyraText.mainText())),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, size: 18, color: Color(0xFFAB9E8E)),
          ],
        ),
      ),
    ),
  );

  Widget _card(Widget child) => ZyraFloatingSurface(
    radius: 16,
    child: Material(
      color: ZyraColors.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: ZyraColors.surfaceBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    ),
  );

  Widget _label(
    String copyKey, {
    bool secondary = false,
    Map<String, String> arguments = const {},
  }) => ZyraAppText(
    copyKey,
    arguments: arguments,
    style: ZyraText.label(
      color: secondary ? ZyraColors.secondaryText : const Color(0xFF845F24),
    ),
  );
}
