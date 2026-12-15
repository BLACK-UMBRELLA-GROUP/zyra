import 'zyra_preview_context_menu.dart';
import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../theme/zyra_button_style.dart';
import '../widgets/zyra_floating_surface.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/zyra_code_format.dart';
import '../models/zyra_code_link.dart';
import '../widgets/zyra_known_person_code_content.dart';
import '../widgets/zyra_request_tab_pill.dart';
import '../widgets/zyra_tab_title.dart';
import '../widgets/zyra_developer_title.dart';

import '../theme/zyra_motion.dart';
import '../theme/zyra_card_metrics.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_interaction_style.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_tap_feedback.dart';
import 'zyra_draft_local_code_aliases.dart';

@immutable
class ZyraLocalCodeIdentity {
  const ZyraLocalCodeIdentity(this.firstName, this.role);
  final String firstName;
  final String role;
}

@immutable
class ZyraLocalCodeLinkEntry {
  const ZyraLocalCodeLinkEntry(this.code, {this.person, this.error});

  final String code;
  final ZyraLocalCodeIdentity? person;
  final String? error;
}

typedef ZyraLocalCaptureBuilder =
    Widget Function(
      BuildContext context,
      bool Function() canCapture,
      ValueChanged<String> onCode,
      VoidCallback onManualEntry,
      ValueChanged<bool> onRunningChanged,
    );

/// Shared LOCK 9 presentation. Hosts own account admission and any RPC.
/// A local host resolves only its explicit fictional aliases and simulates
/// Send; it cannot fall through to the member host.
class ZyraLocalCodePage extends StatefulWidget {
  const ZyraLocalCodePage({
    super.key,
    required this.mode,
    required this.canAct,
    required this.ownerKey,
    this.lookupCode,
    this.guardedLookupCode,
    this.canInteract,
    this.interactionEpoch,
    this.personalCode,
    this.personalCodeQr,
    this.linkEntry,
    this.onCopy,
    this.onRotate,
    this.onMemberSend,
    this.onLocalSend,
    this.foundExtra,
    this.onMemberScanAction,
    this.manualAlias,
    this.isLocal = true,
    this.copyLabel = 'Copy code',
    this.myCodeStatus,
    this.onLegacyInvite,
    this.simulatedCamera = false,
    this.onShare,
    this.extra,
    this.captureBuilder,
    this.cameraEnabled = true,
  }) : assert((lookupCode == null) != (guardedLookupCode == null));
  final ZyraLocalCodeContext mode;
  final bool Function() canAct;
  final bool Function()? canInteract;
  final Object Function()? interactionEpoch;
  final Object ownerKey;
  final Future<ZyraLocalCodeIdentity?> Function(String)? lookupCode;
  final Future<ZyraLocalCodeIdentity?> Function(
    String code,
    bool Function() isCurrent,
  )?
  guardedLookupCode;
  final String? personalCode;
  final String? personalCodeQr;
  final ZyraLocalCodeLinkEntry? linkEntry;
  final VoidCallback? onCopy, onRotate;
  final ValueChanged<BuildContext>? onShare;
  final bool isLocal, cameraEnabled;
  final String copyLabel;
  final Widget? myCodeStatus;
  final ValueChanged<String?>? onLegacyInvite;
  final bool simulatedCamera;
  final String? Function(String)? manualAlias;
  final Future<String?> Function(
    String code,
    ZyraLocalCodeIdentity person,
    bool Function() isCurrent,
  )?
  onMemberSend;
  final bool Function()? onLocalSend;
  final Widget Function(bool Function() isCurrent)? foundExtra;
  final Widget Function(
    String code,
    ZyraLocalCodeIdentity person,
    bool Function() isCurrent,
  )?
  onMemberScanAction;
  final Widget? extra;
  final ZyraLocalCaptureBuilder? captureBuilder;

  @override
  State<ZyraLocalCodePage> createState() => _ZyraLocalCodePageState();
}

enum _CameraMode { off, starting, live, refused }

class _ZyraLocalCodePageState extends State<ZyraLocalCodePage>
    with WidgetsBindingObserver {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  final _resultKey = GlobalKey();
  final _errorKey = GlobalKey();
  final _legacyKey = GlobalKey();
  ZyraLocalCodeIdentity? _person;
  String? _errorValue;
  ZyraSourceCopy? _errorCopy;
  String? get _error => _errorValue;
  set _error(String? value) {
    _errorValue = value;
    _errorCopy = null;
  }

  ({String? code})? _legacyOffer;
  bool _theirCode = false, _invalidScan = false, _scannedEntry = false;
  Timer? _invalidScanTimer;
  bool _busy = false, _sent = false, _closed = false;
  bool _sending = false;
  bool _expired = false;
  Timer? _requestExpiry;
  static const _requestLifetime = Duration(days: 14);
  _CameraMode _camera = _CameraMode.off;
  bool get _cameraLive => _camera == _CameraMode.live;
  int _revision = 0, _cameraRevision = 0;
  Object? _seenEpoch;
  AppLifecycleState? _lifecycle;
  bool get _entryVisible =>
      _theirCode || widget.mode == ZyraLocalCodeContext.scan;
  bool get _canOfferLegacy =>
      !widget.isLocal &&
      widget.mode != ZyraLocalCodeContext.scan &&
      widget.onLegacyInvite != null;
  String get _expectedRole =>
      widget.mode == ZyraLocalCodeContext.addGuardian ? 'Guardian' : 'Seeker';
  String get _unavailableCodeMessage => widget.mode == ZyraLocalCodeContext.scan
      ? 'That code is not available.'
      : 'Invalid code. Please try again.';

  bool _ownerAllows() {
    if (!mounted || _closed) return false;
    try {
      if (widget.canAct()) return true;
    } catch (_) {
      /* A failed local guard never admits a live fallback. */
    }
    _closed = true;
    _invalidate();
    return false;
  }

  Object? _epoch() {
    try {
      return widget.interactionEpoch?.call();
    } catch (_) {
      _closed = true;
      _invalidate();
      return null;
    }
  }

  bool _current([Object? epoch]) {
    if (!_ownerAllows()) return false;
    try {
      return (epoch == null || epoch == _epoch()) &&
          (widget.canInteract?.call() ?? true) &&
          (ModalRoute.of(context)?.isCurrent ?? true) &&
          (_lifecycle == null || _lifecycle == AppLifecycleState.resumed);
    } catch (_) {
      return false;
    }
  }

  void _invalidate() {
    _stopCapture();
    _resetEntry();
  }

  void _resetEntry() {
    ++_revision;
    _person = null;
    _busy = false;
    _sending = false;
    _clearRequest();
    _error = null;
    _legacyOffer = null;
  }

  @override
  void initState() {
    super.initState();
    _lifecycle = WidgetsBinding.instance.lifecycleState;
    _seenEpoch = _epoch();
    WidgetsBinding.instance.addObserver(this);
    _applyLinkEntry();
  }

  @override
  void didUpdateWidget(covariant ZyraLocalCodePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ownerKey != widget.ownerKey ||
        oldWidget.mode != widget.mode) {
      _closed = true;
      _invalidate();
      return;
    }
    if (_seenEpoch != _epoch()) {
      _seenEpoch = _epoch();
      _invalidate();
    }
    if (oldWidget.linkEntry != widget.linkEntry) _applyLinkEntry();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) _invalidate();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycle = state;
    if (mounted && state != AppLifecycleState.resumed) {
      if (state == AppLifecycleState.inactive) {
        // A first-use permission prompt is inactive-only. Keep its capture
        // session, while retiring any lookup/result callbacks from before it.
        setState(() {
          if (_cameraLive) _camera = _CameraMode.starting;
          _resetEntry();
        });
      } else {
        setState(_invalidate);
      }
    }
  }

  @override
  void dispose() {
    ++_revision;
    ++_cameraRevision;
    WidgetsBinding.instance.removeObserver(this);
    _requestExpiry?.cancel();
    _invalidScanTimer?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _changed(String _) {
    if (!_current()) return;
    setState(() {
      _scannedEntry = false;
      _resetEntry();
    });
  }

  void _applyLinkEntry() {
    final linkEntry = widget.linkEntry;
    if (linkEntry == null || !_ownerAllows()) return;
    final entry = ZyraCodeFormat.scanEntry(linkEntry.code);
    if (entry == null) return;
    _invalidate();
    _theirCode = true;
    _scannedEntry = true;
    _controller.text = entry;
    _person = widget.isLocal ? null : _acceptedIdentity(linkEntry.person);
    if (_person == null) {
      _error = linkEntry.error ?? _unavailableCodeMessage;
      // Arbitrary link/callback errors stay original; only the controlled
      // fallback getter carries a source-owned lookup key.
      if (linkEntry.error == null) {
        _errorCopy = ZyraSourceCopy(_unavailableCodeMessage);
      }
    }
    _reveal();
  }

  ZyraLocalCodeIdentity? _acceptedIdentity(ZyraLocalCodeIdentity? person) {
    if (person == null ||
        person.firstName.trim().isEmpty ||
        person.role != _expectedRole) {
      return null;
    }
    return ZyraLocalCodeIdentity(person.firstName.trim(), _expectedRole);
  }

  Future<void> _checkLocal() async {
    if (!_current() || !_entryVisible || _busy) return;
    final entry = _controller.text;
    final mayOfferLegacy = _canOfferLegacy && !_scannedEntry;
    setState(_resetEntry);
    if (entry.length != 20) {
      final legacy = mayOfferLegacy ? ZyraCodeFormat.legacyInvite(entry) : null;
      if (legacy != null) {
        setState(() => _legacyOffer = (code: legacy));
        _focus.unfocus();
        _reveal();
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: ZyraAppText(
            ZyraPlannedCopy.k204651c35a52,
            arguments: {'0': zyraAppArgument(context, 20)},
          ),
        ),
      );
      return;
    }
    final epoch = _epoch();
    final revision = _revision;
    final route = ModalRoute.of(context);
    bool entryIsCurrent() =>
        mounted &&
        revision == _revision &&
        _entryVisible &&
        _controller.text == entry &&
        (route?.isCurrent ?? widget.isLocal) &&
        _current(epoch);
    // Timeout closes this lease immediately, even if the underlying RPC
    // eventually answers. The current entry can still show the timeout.
    var leaseOpen = true;
    bool isCurrent() => leaseOpen && entryIsCurrent();
    final canonical = widget.isLocal
        ? ZyraLocalCodeAliases.canonical(widget.mode, entry)
        : ZyraCodeFormat.grouped(entry);
    setState(() => _busy = true);
    ZyraLocalCodeIdentity? person;
    String? failure;
    ZyraSourceCopy? failureCopy;
    try {
      if (canonical != null && isCurrent()) {
        final lookup = widget.guardedLookupCode;
        person =
            await (lookup != null
                    ? lookup(canonical, isCurrent)
                    : widget.lookupCode!(canonical))
                .timeout(
                  const Duration(seconds: 10),
                  onTimeout: () {
                    leaseOpen = false;
                    throw TimeoutException('Code check timed out');
                  },
                );
      }
    } on ZyraCodeCheckFailure catch (e) {
      failure = e.message;
    } catch (_) {
      failureCopy = const ZyraSourceCopy(ZyraPlannedCopy.kd092169f125f);
      failure = failureCopy.original;
    } finally {
      leaseOpen = false;
    }
    if (!mounted || revision != _revision) return;
    if (!entryIsCurrent()) {
      setState(_invalidate);
      return;
    }
    setState(() {
      _busy = false;
      _person = _acceptedIdentity(person);
      if (_person == null) {
        if (failure == null && person == null && mayOfferLegacy) {
          _legacyOffer = (code: null);
        }
        _error = failure ?? _unavailableCodeMessage;
        _errorCopy = failure == null
            ? ZyraSourceCopy(_unavailableCodeMessage)
            : failureCopy;
      }
    });
    _focus.unfocus();
    _reveal();
  }

  void _reveal() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final target =
        _legacyKey.currentContext ??
        _errorKey.currentContext ??
        _resultKey.currentContext;
    if (_current() && target != null) {
      Scrollable.ensureVisible(
        target,
        alignment: 1,
        duration: ZyraMotion.scrollDuration(context),
        curve: ZyraMotion.curve,
      );
    }
  });

  void _clearRequest() {
    _requestExpiry?.cancel();
    _requestExpiry = null;
    _sent = false;
    _expired = false;
  }

  Future<void> _send(int revision, Object? epoch) async {
    bool current() => _current(epoch) && revision == _revision;
    final person = _person;
    if (!_entryVisible || !current() || person == null || _sent || _busy) {
      return;
    }
    if (!widget.isLocal) {
      final send = widget.onMemberSend;
      if (send == null) return;
      setState(() {
        _busy = true;
        _sending = true;
        _error = null;
      });
      String? error;
      try {
        error = await send(
          ZyraCodeFormat.grouped(_controller.text),
          person,
          current,
        );
      } catch (_) {
        error = "That request didn't go through. Please try again.";
      }
      if (!mounted || revision != _revision) return;
      if (!current()) {
        setState(() {
          _busy = false;
          _sending = false;
        });
        return;
      }
      setState(() {
        _busy = false;
        _sending = false;
        _sent = error == null;
        _error = error;
      });
    } else {
      if (!(widget.onLocalSend?.call() ?? true)) return;
      setState(() => _sent = true);
      _requestExpiry = Timer(_requestLifetime, () {
        if (mounted && _sent) setState(() => _expired = true);
      });
    }
    _reveal();
  }

  void _stopCapture() {
    ++_cameraRevision;
    _camera = _CameraMode.off;
    _invalidScan = false;
    _invalidScanTimer?.cancel();
  }

  void _rejectScan() {
    if (_invalidScan) return;
    setState(() => _invalidScan = true);
    _invalidScanTimer = Timer(const Duration(seconds: 2), () {
      if (mounted && _invalidScan) setState(() => _invalidScan = false);
    });
  }

  Widget? _capture() {
    if (_camera == _CameraMode.off || _camera == _CameraMode.refused) {
      return null;
    }
    final revision = _cameraRevision;
    final epoch = _epoch();
    bool current() =>
        _entryVisible &&
        _current(epoch) &&
        revision == _cameraRevision &&
        _camera != _CameraMode.off &&
        _camera != _CameraMode.refused;
    void rejected() {
      if (current()) _rejectScan();
    }

    void detected(String raw) {
      if (!current()) return;
      final entry = ZyraCodeFormat.scanEntry(parseZyraCodeLink(raw) ?? raw);
      if (entry == null) {
        rejected();
        return;
      }
      setState(() {
        _invalidate();
        _scannedEntry = true;
        _controller.text = entry;
      });
      _checkLocal();
    }

    void manual() {
      if (!current()) return;
      setState(_stopCapture);
      _focus.requestFocus();
    }

    void runningChanged(bool running) {
      final mode = running ? _CameraMode.live : _CameraMode.refused;
      if (!current() || mode == _camera) return;
      setState(() => _camera = mode);
    }

    return KeyedSubtree(
      key: ValueKey(revision),
      child:
          widget.captureBuilder?.call(
            context,
            current,
            detected,
            manual,
            runningChanged,
          ) ??
          ZyraCodeCapture(
            canCapture: current,
            onCode: detected,
            onManualEntry: manual,
            framed: true,
            onRunningChanged: runningChanged,
            onRejected: rejected,
          ),
    );
  }

  VoidCallback _bound(VoidCallback action) {
    final revision = _revision;
    final epoch = _epoch();
    return () {
      if (_current(epoch) && revision == _revision) {
        action();
      } else {
        ZyraInteractionStyle.cancelSelectionTap();
      }
    };
  }

  void _selectTab(bool theirCode) {
    if (_theirCode == theirCode) return;
    _focus.unfocus();
    setState(() {
      _theirCode = theirCode;
      _stopCapture();
      if (_busy && !_sending) {
        _resetEntry();
      } else {
        if (!_sending) ++_revision;
        _legacyOffer = null;
      }
    });
  }

  Widget _myCode() {
    final code = widget.personalCode;
    final compact = MediaQuery.sizeOf(context).height <= 667;
    final grouped = code == null
        ? null
        : Text(
            code.replaceAll('-', ' · '),
            textAlign: TextAlign.center,
            semanticsLabel: code,
            style: ZyraText.helper(
              color: ZyraColors.foreground,
            ).copyWith(letterSpacing: 1.6),
          );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (code != null) ...[
          Center(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ZyraColors.cardSurface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: ZyraColors.surfaceBorder),
                boxShadow: ZyraColors.cardShadows,
              ),
              child: QrImageView(
                key: const ValueKey('zyra-qr'),
                data: widget.personalCodeQr ?? code,
                size: 196,
                padding: const EdgeInsets.all(16),
                semanticsLabel: 'Your ZYRA Code as a QR code',
              ),
            ),
          ),
          SizedBox(height: compact ? 12 : 18),
          if (compact && MediaQuery.textScalerOf(context).scale(1) <= 1.15)
            FittedBox(fit: BoxFit.scaleDown, child: grouped)
          else
            grouped!,
          const SizedBox(height: 6),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: const _CodeHelper(
                'They can send a request. You still choose whether to link.',
              ),
            ),
          ),
          const SizedBox(height: 18),
          Builder(
            builder: (context) => _CodeAction(
              key: const ValueKey('local-code-share'),
              label: 'Share my code',
              onTap: widget.onShare == null
                  ? null
                  : _bound(() => widget.onShare!(context)),
            ),
          ),
          const SizedBox(height: 8),
          _CodeAction(
            key: const ValueKey('local-code-copy'),
            label: widget.copyLabel,
            onTap: widget.onCopy == null ? null : _bound(widget.onCopy!),
            gold: false,
          ),
          SizedBox(height: compact ? 6 : 12),
          TextButton(
            key: const ValueKey('zyra-code-rotate'),
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 44),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: widget.onRotate == null
                ? null
                : ZyraTapFeedback.onTap(context, _bound(widget.onRotate!)),
            child: ZyraAppText(
              ZyraPlannedCopy.k42cc251ca8e5,
              style: ZyraText.helper(),
            ),
          ),
        ],
        ?widget.myCodeStatus,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_ownerAllows()) return const SizedBox.shrink();
    final scan = widget.mode == ZyraLocalCodeContext.scan;
    final person = _person;
    final title = scan
        ? 'Scan'
        : widget.mode == ZyraLocalCodeContext.addGuardian
        ? 'Add a Guardian'
        : 'Add a Seeker';
    final header = <Widget>[
      ZyraDeveloperTitle(
        enabled: widget.isLocal || widget.mode == ZyraLocalCodeContext.scan,
        child: ZyraTabTitle(title, developerTitle: false),
      ),
      const SizedBox(height: 5),
      ZyraAppText(
        scan
            ? 'Scan or enter their ZYRA Code to find their profile.'
            : 'A code only sends a request. You choose who joins.',
        style: ZyraText.helper(),
      ),
      const SizedBox(height: 12),
      if (!scan) ...[
        Row(
          children: [
            Expanded(
              child: ZyraRequestTabPill(
                label: 'My code',
                selected: !_theirCode,
                tapKey: const ValueKey('zyra-my-code-tab'),
                onTap: _bound(() => _selectTab(false)),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: ZyraRequestTabPill(
                label: 'Their code',
                selected: _theirCode,
                tapKey: const ValueKey('zyra-their-code-tab'),
                onTap: _bound(() => _selectTab(true)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    ];
    final their = _entryVisible;
    return SafeArea(
      child: CustomScrollView(
        physics: const ScrollPhysics(),
        key: ValueKey(('local-code-scroll', their)),
        clipBehavior: Clip.none,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(21, 16, 21, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: header,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 21),
            sliver: SliverLayoutBuilder(
              builder: (context, box) => SliverToBoxAdapter(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(
                      0,
                      box.viewportMainAxisExtent -
                          box.precedingScrollExtent -
                          20,
                    ),
                  ),
                  child: _fillCard(
                    their ? _theirEntry(scan, person) : _myCode(),
                    their: their,
                  ),
                ),
              ),
            ),
          ),
          if (widget.extra case final extra?)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 21),
              sliver: SliverToBoxAdapter(child: extra),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }

  // The finite viewport is owned by the caller. A full-height card can
  // still grow when the keyboard, large type, or a result requires scrolling.
  Widget _fillCard(Widget child, {required bool their}) => _CodeGlass(
    key: const ValueKey('zyra-code-main-card'),
    radius: ZyraCardMetrics.requestRadius,
    padding: their
        ? const EdgeInsets.fromLTRB(16, 20, 16, 20)
        : EdgeInsets.symmetric(
            horizontal: 18,
            vertical: MediaQuery.sizeOf(context).height <= 667 ? 16 : 22,
          ),
    child: Center(child: child),
  );

  Widget _theirEntry(bool scan, ZyraLocalCodeIdentity? person) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Center(
        child: LayoutBuilder(
          builder: (context, constraints) => _CodeCameraFrame(
            side: math.min(
              math.max(
                160,
                250 / MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.5),
              ),
              constraints.maxWidth,
            ),
            capture: _capture(),
            live: _cameraLive,
            refused: _camera == _CameraMode.refused || !widget.cameraEnabled,
            invalid: _invalidScan,
            onTap:
                !widget.cameraEnabled ||
                    (_camera != _CameraMode.off &&
                        _camera != _CameraMode.refused)
                ? null
                : _bound(
                    () => setState(() {
                      ++_cameraRevision;
                      _camera = widget.simulatedCamera
                          ? _CameraMode.refused
                          : _CameraMode.starting;
                    }),
                  ),
          ),
        ),
      ),
      if (_cameraLive) ...[
        const SizedBox(height: 10),
        ZyraAppText(
          ZyraPlannedCopy.k29b724be0982,
          key: const ValueKey('local-code-camera-caption'),
          textAlign: TextAlign.center,
          style: ZyraText.detail(),
        ),
      ],
      const SizedBox(height: 18),
      const _CodeDivider('OR ENTER IT'),
      const SizedBox(height: 9),
      _CodeBoxes(
        controller: _controller,
        focus: _focus,
        alias:
            widget.manualAlias ??
            (widget.isLocal
                ? (raw) => ZyraLocalCodeAliases.entry(widget.mode, raw)
                : null),
        onChanged: _changed,
        allowLegacyInvite: _canOfferLegacy,
        onCheck: _bound(_checkLocal),
        onFocus: _bound(_focus.requestFocus),
      ),
      const SizedBox(height: 12),
      _CodeAction(
        key: const ValueKey('local-code-check'),
        label: _busy ? 'Checking…' : 'Check code',
        onTap: _busy ? null : _bound(_checkLocal),
      ),
      if (_legacyOffer case final offer? when _canOfferLegacy)
        Align(
          key: _legacyKey,
          alignment: Alignment.center,
          child: TextButton(
            onPressed: ZyraTapFeedback.onTap(
              context,
              _bound(() {
                if (_entryVisible && _legacyOffer == offer) {
                  widget.onLegacyInvite?.call(offer.code);
                }
              }),
            ),
            child: Text('Check an older invite code', style: ZyraText.helper()),
          ),
        ),
      if (person != null) ...[
        const SizedBox(height: 16),
        _CodeGlass(
          key: _resultKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          ZyraColors.avatarSand,
                          ZyraColors.avatarDeepSand,
                        ],
                      ),
                    ),
                    child: Text(
                      person.firstName.substring(0, 1).toUpperCase(),
                      style: ZyraText.body(
                        size: 20,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(person.firstName, style: ZyraText.smallTitle()),
                        const SizedBox(height: 3),
                        ZyraAppText(
                          person.role == 'Guardian'
                              ? ZyraPlannedCopy.k48e0f7de9fb9
                              : ZyraPlannedCopy.kc73da0506210,
                          style: ZyraText.helper(),
                        ),
                        if (_sent) ...[
                          const SizedBox(height: 4),
                          ZyraAppText(
                            _expired
                                ? ZyraPlannedCopy.k14ca1a51993b
                                : ZyraPlannedCopy.ka73f99f6bfc8,
                            arguments: {'0': zyraAppArgument(context, 14)},
                            style: ZyraText.helper(color: ZyraColors.goldText),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (!scan) ...[
                const SizedBox(height: 12),
                if (_sent && !_expired)
                  ZyraAppText(
                    widget.isLocal
                        ? (widget.mode == ZyraLocalCodeContext.addGuardian
                              ? ZyraPlannedCopy.k490f8f582000
                              : ZyraPlannedCopy.kfde51d924031)
                        : (widget.mode == ZyraLocalCodeContext.addGuardian
                              ? ZyraPlannedCopy.k39b25a4e0f1c
                              : ZyraPlannedCopy.kb871ed90bb21),
                    arguments: {
                      '0': person.firstName,
                      '1': zyraAppArgument(context, 14),
                    },
                    style: ZyraText.mainText(
                      color: ZyraColors.secondaryText,
                    ).copyWith(height: 1.5),
                  )
                else if (!_sent) ...[
                  if (widget.foundExtra case final extra?) ...[
                    Builder(
                      builder: (context) {
                        final epoch = _epoch();
                        final revision = _revision;
                        return extra(
                          () =>
                              _entryVisible &&
                              _current(epoch) &&
                              revision == _revision &&
                              !_busy,
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                  _CodeAction(
                    key: const ValueKey('local-code-send'),
                    label: 'Send request',
                    onTap: _busy
                        ? null
                        : _bound(() => _send(_revision, _epoch())),
                  ),
                ],
              ] else if (widget.onMemberScanAction case final action?) ...[
                const SizedBox(height: 12),
                Builder(
                  builder: (context) {
                    final epoch = _epoch();
                    final revision = _revision;
                    return action(
                      ZyraCodeFormat.grouped(_controller.text),
                      person,
                      () => _current(epoch) && revision == _revision,
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ],
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            _errorCopy?.display(context) ?? _error!,
            key: _errorKey,
            style: ZyraText.helper(),
          ),
        ),
    ],
  );
}

class _LocalCodeFormatter extends TextInputFormatter {
  const _LocalCodeFormatter(this.alias, {required this.allowLegacyInvite});
  final String? Function(String)? alias;
  final bool allowLegacyInvite;
  static final _nonAsciiAlphanumeric = RegExp(r'[^A-Za-z0-9]');
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final known =
        alias?.call(newValue.text) ?? ZyraCodeFormat.manualEntry(newValue.text);
    if (known != null) {
      return TextEditingValue(
        text: known,
        selection: TextSelection.collapsed(offset: known.length),
      );
    }
    if (newValue.text.contains(RegExp(r'[:/\\]'))) return oldValue;
    final clean = newValue.text.toUpperCase().replaceAll(
      RegExp('[^A-Z0-9]'),
      '',
    );
    if (clean.length > 20 ||
        (allowLegacyInvite &&
            clean.length < 20 &&
            _nonAsciiAlphanumeric.hasMatch(newValue.text.trim()))) {
      return oldValue;
    }
    return TextEditingValue(
      text: clean,
      selection: TextSelection.collapsed(offset: clean.length),
    );
  }
}

class _CodeBoxes extends StatefulWidget {
  const _CodeBoxes({
    required this.controller,
    required this.focus,
    required this.alias,
    required this.onChanged,
    required this.allowLegacyInvite,
    required this.onCheck,
    required this.onFocus,
  });
  final TextEditingController controller;
  final FocusNode focus;
  final String? Function(String)? alias;
  final ValueChanged<String> onChanged;
  final bool allowLegacyInvite;
  final VoidCallback onCheck, onFocus;

  @override
  State<_CodeBoxes> createState() => _CodeBoxesState();
}

class _CodeBoxesState extends State<_CodeBoxes> {
  final _scroll = ScrollController();
  final _groups = List.generate(5, (_) => GlobalKey());
  Object? _lastReveal;
  int _revealRevision = 0;

  @override
  void dispose() {
    ++_revealRevision;
    _scroll.dispose();
    super.dispose();
  }

  void _revealCurrent(double groupWidth, double viewportWidth) {
    final controller = widget.controller;
    final value = controller.value;
    final reveal = (
      value,
      groupWidth,
      viewportWidth,
      Directionality.of(context),
    );
    if (_lastReveal == reveal) return;
    _lastReveal = reveal;
    final revision = ++_revealRevision;
    final caret = value.selection.extentOffset < 0
        ? value.text.length
        : value.selection.extentOffset;
    final group = (caret ~/ 4).clamp(0, 4);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          revision != _revealRevision ||
          !identical(controller, widget.controller) ||
          !_scroll.hasClients) {
        return;
      }
      final object = _groups[group].currentContext?.findRenderObject();
      if (object == null || !object.attached) return;
      unawaited(_scroll.position.ensureVisible(object, alignment: .5));
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final onCheck = widget.onCheck;
    return Semantics(
      label: zyraAppCopy(
        context,
        'ZYRA Code, {0} characters',
        arguments: {'0': zyraAppArgument(context, 20)},
      ),
      textField: true,
      child: Stack(
        children: [
          Opacity(
            opacity: 0,
            child: SizedBox(
              height: 56,
              child: TextField(
                contextMenuBuilder: zyraPreviewTextFieldContextMenu(context),
                style: ZyraText.subheading(),
                key: const ValueKey('local-code-field'),
                controller: controller,
                focusNode: widget.focus,
                inputFormatters: [
                  _LocalCodeFormatter(
                    widget.alias,
                    allowLegacyInvite: widget.allowLegacyInvite,
                  ),
                ],
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.done,
                autocorrect: false,
                enableSuggestions: false,
                onChanged: widget.onChanged,
                onSubmitted: (_) => onCheck(),
                decoration: const InputDecoration(border: InputBorder.none),
              ),
            ),
          ),
          ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: ZyraTapFeedback.onTap(context, widget.onFocus),
              child: ListenableBuilder(
                listenable: controller,
                builder: (context, _) => LayoutBuilder(
                  builder: (context, bounds) {
                    final style = ZyraText.subheading().copyWith(
                      letterSpacing: 1.3,
                    );
                    final prefixStyle = ZyraText.label(
                      color: ZyraColors.goldText,
                    );
                    double width(String value, TextStyle textStyle) {
                      var effective = DefaultTextStyle.of(
                        context,
                      ).style.merge(textStyle);
                      if (MediaQuery.boldTextOf(context)) {
                        effective = effective.copyWith(
                          fontWeight: FontWeight.bold,
                        );
                      }
                      final painter = TextPainter(
                        text: TextSpan(text: value, style: effective),
                        textDirection: Directionality.of(context),
                        textScaler: MediaQuery.textScalerOf(context),
                      )..layout();
                      final result = painter.width;
                      painter.dispose();
                      return result;
                    }

                    final values = List.generate(
                      5,
                      (i) => controller.text.length <= i * 4
                          ? '····'
                          : controller.text.substring(
                              i * 4,
                              math.min(i * 4 + 4, controller.text.length),
                            ),
                    );
                    final viewportWidth = math.max(
                      1.0,
                      bounds.maxWidth - width('ZYRA', prefixStyle) - 10,
                    );
                    final availableWidth = math.max(
                      1.0,
                      (viewportWidth - 24) / 5,
                    );
                    final minimumWidth = values
                        .map((value) => width(value, style) + 8)
                        .reduce(math.max);
                    final scrolling = minimumWidth > availableWidth;
                    final groupWidth = math.max(availableWidth, minimumWidth);
                    if (scrolling) {
                      _revealCurrent(groupWidth, viewportWidth);
                    } else {
                      _lastReveal = null;
                      ++_revealRevision;
                    }
                    final groups = Row(
                      children: [
                        for (var i = 0; i < 5; i++) ...[
                          if (i != 0) const SizedBox(width: 6),
                          SizedBox(
                            key: _groups[i],
                            width: groupWidth,
                            child: ZyraFloatingSurface(
                              radius: 12,
                              child: Container(
                                key: ValueKey('local-code-box-$i'),
                                height: 56,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: ZyraColors.surfaceFill,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color:
                                        controller.text.length < 20 &&
                                            controller.text.length ~/ 4 == i
                                        ? ZyraColors.journeyGold
                                        : ZyraColors.warmOverlay.withValues(
                                            alpha: .15,
                                          ),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  child: Text(
                                    values[i],
                                    softWrap: false,
                                    style: style.copyWith(
                                      color: controller.text.length <= i * 4
                                          ? ZyraColors.ink(.6)
                                          : style.color,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    );
                    return Row(
                      children: [
                        Text('ZYRA', style: prefixStyle),
                        const SizedBox(width: 10),
                        Expanded(
                          child: scrolling
                              ? SingleChildScrollView(
                                  key: const ValueKey(
                                    'local-code-groups-scroll',
                                  ),
                                  controller: _scroll,
                                  scrollDirection: Axis.horizontal,
                                  child: groups,
                                )
                              : groups,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CodeAction extends StatelessWidget {
  const _CodeAction({
    super.key,
    required this.label,
    required this.onTap,
    this.gold = true,
  });
  final String label;
  final VoidCallback? onTap;
  final bool gold;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(gold ? 999 : 15),
      boxShadow: gold
          ? onTap == null
                ? const []
                : ZyraButtonStyle.shadows
          : ZyraColors.cardShadows,
    ),
    child: Material(
      color: gold
          ? ZyraButtonStyle.fill(onTap == null)
          : ZyraColors.surfaceFill,
      borderRadius: BorderRadius.circular(gold ? 999 : 15),
      child: InkWell(
        enableFeedback: false,
        onTap: ZyraTapFeedback.onTap(context, onTap),
        borderRadius: BorderRadius.circular(gold ? 999 : 15),
        child: Container(
          constraints: BoxConstraints(minHeight: gold ? 52 : 46),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(gold ? 999 : 15),
            border: gold
                ? Border.fromBorderSide(ZyraButtonStyle.border(onTap == null))
                : Border.all(
                    color: ZyraColors.warmOverlay.withValues(alpha: .17),
                  ),
          ),
          alignment: Alignment.center,
          child: ZyraAppText(
            label,
            textAlign: TextAlign.center,
            style: gold
                ? ZyraText.button(size: 14, color: ZyraColors.espresso)
                : ZyraText.button(size: 13, color: ZyraColors.foreground),
          ),
        ),
      ),
    ),
  );
}

class _CodeGlass extends StatelessWidget {
  const _CodeGlass({
    super.key,
    required this.child,
    this.radius = 22,
    this.padding = const EdgeInsets.all(16),
  });
  final Widget child;
  final double radius;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => ZyraFloatingSurface(
    radius: radius,
    child: Container(
      padding: padding,
      decoration: BoxDecoration(
        color: ZyraColors.cardSurface,
        border: Border.all(color: ZyraColors.surfaceBorder),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    ),
  );
}

class _CodeDivider extends StatelessWidget {
  const _CodeDivider(this.label);
  final String label;
  @override
  Widget build(BuildContext context) {
    final text = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: ZyraAppText(
        label,
        textAlign: TextAlign.center,
        style: ZyraText.label(),
      ),
    );
    return Row(
      children: [
        Expanded(
          child: Divider(color: ZyraColors.warmOverlay.withValues(alpha: .13)),
        ),
        if (MediaQuery.textScalerOf(context).scale(10) > 15)
          Flexible(flex: 4, child: text)
        else
          text,
        Expanded(
          child: Divider(color: ZyraColors.warmOverlay.withValues(alpha: .13)),
        ),
      ],
    );
  }
}

class _CodeCameraFrame extends StatefulWidget {
  const _CodeCameraFrame({
    required this.side,
    required this.onTap,
    required this.live,
    required this.refused,
    required this.invalid,
    this.capture,
  });
  final double side;
  final VoidCallback? onTap;
  final Widget? capture;
  final bool live, refused, invalid;
  @override
  State<_CodeCameraFrame> createState() => _CodeCameraFrameState();
}

class _CodeCameraFrameState extends State<_CodeCameraFrame> {
  Timer? _timer;
  double _phase = 0;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final quiet =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context) ||
        !TickerMode.valuesOf(context).enabled;
    _timer?.cancel();
    if (quiet) {
      _phase = 0;
      return;
    }
    _timer = Timer.periodic(const Duration(milliseconds: 80), (_) {
      if (!mounted ||
          !widget.live ||
          !(ModalRoute.of(context)?.isCurrent ?? true) ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }
      setState(() => _phase = (_phase + .01) % 1);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    key: const ValueKey('local-code-camera'),
    label: zyraAppCopy(context, 'ZYRA Code camera frame'),
    button: widget.onTap != null,
    child: GestureDetector(
      onTap: ZyraTapFeedback.onTap(context, widget.onTap),
      child: SizedBox.square(
        dimension: widget.side,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: ColoredBox(
            color: widget.live ? const Color(0xFF1C1712) : ZyraColors.ivoryTop,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (widget.capture != null) widget.capture!,
                if (!widget.live)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                          width: math.max(1, widget.side - 36),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!widget.refused) ...[
                                const Icon(
                                  Icons.photo_camera,
                                  color: ZyraColors.journeyGold,
                                  size: 30,
                                ),
                                const SizedBox(height: 10),
                              ],
                              _CodeHelper(
                                widget.refused
                                    ? 'Camera is off — enter the code below'
                                    : 'Tap to scan their code',
                                color: widget.refused
                                    ? null
                                    : ZyraColors.strongSecondaryText,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                if (widget.invalid)
                  Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: ZyraColors.ivoryTop,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        child: _CodeHelper("This isn't a ZYRA Code"),
                      ),
                    ),
                  ),
                IgnorePointer(
                  child: CustomPaint(
                    painter: _CodeCorners(ZyraColors.journeyGold),
                  ),
                ),
                if (widget.live)
                  Positioned(
                    key: const ValueKey('local-code-scan-line'),
                    top:
                        37 +
                        (widget.side - 74) *
                            (1 - math.cos(_phase * math.pi * 2)) /
                            2,
                    left: 30,
                    right: 30,
                    child: Container(
                      height: 2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            ZyraColors.journeyGold.withValues(alpha: 0),
                            ZyraColors.journeyGold.withValues(alpha: .7),
                            ZyraColors.journeyGold.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _CodeCorners extends CustomPainter {
  const _CodeCorners(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    const inset = 15.0, length = 36.0, radius = 14.0;
    for (int i = 0; i < 4; i++) {
      canvas.save();
      canvas.translate(i.isOdd ? size.width : 0, i >= 2 ? size.height : 0);
      canvas.scale(i.isOdd ? -1 : 1, i >= 2 ? -1 : 1);
      canvas.drawPath(
        Path()
          ..moveTo(inset, inset + length)
          ..lineTo(inset, inset + radius)
          ..quadraticBezierTo(inset, inset, inset + radius, inset)
          ..lineTo(inset + length, inset),
        p,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_CodeCorners oldDelegate) => oldDelegate.color != color;
}

class _CodeHelper extends StatelessWidget {
  const _CodeHelper(this.label, {this.color});
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) => ZyraAppText(
    label,
    textAlign: TextAlign.center,
    style: ZyraText.helper(color: color),
  );
}
