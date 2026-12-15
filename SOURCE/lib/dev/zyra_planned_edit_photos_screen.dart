import 'zyra_language_routes.dart';
import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../widgets/zyra_developer_title.dart';
import '../widgets/zyra_floating_surface.dart';
import '../widgets/zyra_tap_feedback.dart';
import '../widgets/zyra_profiles_components.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/scheduler.dart';
import 'zyra_app_gold_preview.dart';
import 'zyra_local_photo_import.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthChangeEvent, AuthState, Supabase;

import '../models/zyra_profile_photo_geometry.dart';
import '../services/zyra_auth.dart';
import '../services/zyra_account_state.dart';
import '../services/zyra_internal_preview_client.dart';
import '../services/zyra_local_prefs.dart';
import '../services/zyra_photo_service.dart';
import '../services/zyra_profile_photo_processor.dart';
import '../services/zyra_profile_video_service.dart';
import '../state/app_state.dart';
import '../theme/zyra_motion.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_interaction_style.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_confirm_sheet.dart';
import '../widgets/zyra_loading.dart';
import '../widgets/zyra_profile_image.dart';
import '../widgets/zyra_state_widgets.dart';
import '../screens/profile/avatar_adjust_screen.dart';
import '../screens/profile/photo_crop_review_screen.dart';
import '../screens/profile/zyra_photo_batch_flow.dart';
import '../screens/profile/zyra_manage_profile_video.dart';

class EditPhotosScreen extends StatefulWidget {
  const EditPhotosScreen({super.key, this.photoBatchRunner})
    : _preview = false,
      _canAct = null,
      _canRetain = null,
      _initialPhotos = null,
      _gender = null,
      _initialAlignmentX = 0,
      _initialAlignmentY = 0,
      _onPhotosChanged = null,
      _onAvatarChanged = null,
      profileVideo = null,
      initialPage = 0,
      localPhotoImport = null,
      hapticLevel = null,
      embedded = false;

  /// Reuses the member editor with a caller-owned, memory-only photo draft.
  /// This route never becomes a member editor after its admission is revoked.
  /// Public argument names intentionally initialize private mode fields.
  const EditPhotosScreen.preview({
    super.key,
    required bool Function() canAct,
    bool Function()? canRetain,
    required List<String> initialPhotos,
    required String? gender,
    required double initialAlignmentX,
    required double initialAlignmentY,
    required ValueChanged<List<String>> onPhotosChanged,
    required ValueChanged<Offset> onAvatarChanged,
    this.hapticLevel = ZyraInteractionStyle.currentDefaultHapticLevel,
    this.photoBatchRunner,
    this.localPhotoImport,
    this.embedded = true,
    this.profileVideo,
    this.initialPage = 0,
  }) : _preview = true,
       // ignore: prefer_initializing_formals
       _canAct = canAct,
       _canRetain = canRetain ?? canAct,
       // ignore: prefer_initializing_formals
       _initialPhotos = initialPhotos,
       // ignore: prefer_initializing_formals
       _gender = gender,
       // ignore: prefer_initializing_formals
       _initialAlignmentX = initialAlignmentX,
       // ignore: prefer_initializing_formals
       _initialAlignmentY = initialAlignmentY,
       // ignore: prefer_initializing_formals
       _onPhotosChanged = onPhotosChanged,
       // ignore: prefer_initializing_formals
       _onAvatarChanged = onAvatarChanged;

  final bool _preview;
  final bool Function()? _canAct;
  final bool Function()? _canRetain;
  final List<String>? _initialPhotos;
  final String? _gender;
  final double _initialAlignmentX;
  final double _initialAlignmentY;
  final ValueChanged<List<String>>? _onPhotosChanged;
  final ValueChanged<Offset>? _onAvatarChanged;
  final ZyraHapticLevel? hapticLevel;
  final bool embedded;
  final ZyraLocalPhotoImport? localPhotoImport;
  final ({
    ZyraProfileVideoStore store,
    ZyraProfileVideoMedia media,
    bool basic,
    bool Function() canAct,
    VoidCallback onUpgrade,
  })?
  profileVideo;
  final int initialPage;

  @visibleForTesting
  final ZyraPhotoBatchRunner? photoBatchRunner;

  @override
  State<EditPhotosScreen> createState() => _EditPhotosScreenState();
}

const _gettingPhotosLabel = 'Getting your photos…';

class _EditPhotosScreenState extends State<EditPhotosScreen> {
  final _feedbackContextKey = GlobalKey();
  BuildContext get _feedbackContext =>
      _feedbackContextKey.currentContext ?? context;
  ZyraHapticLevel get _feedbackLevel => _previewMode
      ? widget.hapticLevel ?? ZyraInteractionStyle.currentDefaultHapticLevel
      : ZyraInteractionStyle.hapticLevel;

  // Keep the existing six-photo preview validation for retained galleries.
  // New additions in this editor stop at five; no saved photo is discarded.
  static const int _maximumPhotos = 6;
  static const int _maximumNewPhotos = 5;

  final List<String> _photos = [];
  bool _loading = true;
  bool _working = false;
  String? _errorMessage;
  ZyraSourceCopy? _errorCopy;
  String? _errorReference;

  String? get _error => _errorMessage;
  set _error(String? message) {
    _errorMessage = message;
    _errorCopy = null;
    _errorReference = null;
  }

  String _setAppPhotoError(String key) {
    final copy = ZyraSourceCopy(key);
    _error = copy.original;
    _errorCopy = copy;
    return copy.original;
  }

  void _setPhotoFailure(ZyraPhotoFailureKind kind, String message) {
    _errorMessage = message;
    // Every caller supplies the controlled enum/batch failureMessage getter.
    _errorCopy = ZyraSourceCopy(message);
    _errorReference = kind.referenceCode;
  }

  String? _progressValue;
  ZyraSourceCopy? _progressCopy;
  String? get _progressLabel => _progressValue;
  set _progressLabel(String? value) {
    _progressValue = value;
    _progressCopy = null;
  }

  void _setAppPhotoProgress(ZyraSourceCopy? copy) {
    _progressLabel = copy?.original;
    _progressCopy = copy;
  }

  late final PageController _pageController = PageController(
    initialPage: _currentPage,
    viewportFraction: 0.98,
  );
  int _currentPage = 0;
  int _dotsEpoch = 0;
  int _compactSelected = 0;
  bool _compactView = false;

  late final bool _previewMode;
  late final bool _embedded;
  late final bool Function()? _previewOwnerCanAct;
  late final bool Function()? _previewOwnerCanRetain;
  late final ValueChanged<List<String>>? _onPhotosChanged;
  late final ValueChanged<Offset>? _onAvatarChanged;
  late final String? _previewGender;
  bool _previewRevoked = false;
  late final ZyraLocalPhotoImport? _localPhotoImport;
  final _importConsumer = Object();
  late final (String?, int) _ordinaryOwner;
  late final (String?, int) _ordinaryPreferences;
  late final (bool, int) _ordinaryPreviewSession;
  late final (bool, String?) _sdkOwner;
  String? _initialAccessToken;
  StreamSubscription<AuthState>? _authSubscription;
  int _sdkGeneration = 0;
  bool _ordinaryRevoked = false;
  ModalRoute<dynamic>? _ordinaryRoute;
  final ValueNotifier<bool> _ordinaryOwnerAvailable = ValueNotifier(true);
  double _alignmentX = 0;
  double _alignmentY = 0;

  bool get _localPreview => _previewMode || _ordinaryPreviewSession.$1;

  (bool, String?) _readSdkOwner() {
    try {
      return (true, ZyraAuth.currentUser?.id);
    } catch (_) {
      // A local, unconfigured fixture cannot adopt a later SDK principal.
      return (false, null);
    }
  }

  bool get _ordinaryOwnerCurrent =>
      mounted &&
      !_ordinaryRevoked &&
      !_previewMode &&
      !widget._preview &&
      _sdkGeneration == 0 &&
      _sdkOwner == _readSdkOwner() &&
      !ZyraAccountState.isSigningOut &&
      _ordinaryOwner ==
          (ZyraAccountState.userId, ZyraAccountState.generation) &&
      _ordinaryPreferences ==
          (ZyraLocalPrefs.accountOwner, ZyraLocalPrefs.bindingGeneration) &&
      _ordinaryPreviewSession ==
          (
            ZyraInternalPreviewClient.isActive,
            ZyraInternalPreviewClient.previewSession,
          ) &&
      (_ordinaryPreviewSession.$1 ||
          (_sdkOwner.$2 != null && _ordinaryOwner.$1 == _sdkOwner.$2));

  void _watchSdkOwner() {
    _sdkOwner = _readSdkOwner();
    if (!_sdkOwner.$1) return;
    _initialAccessToken =
        Supabase.instance.client.auth.currentSession?.accessToken;
    _authSubscription = ZyraAuth.authStateChanges.listen(
      (state) {
        if (!mounted || _ordinaryRevoked) return;
        if (_sdkOwner != _readSdkOwner() ||
            state.session?.user.id != _sdkOwner.$2 ||
            state.event == AuthChangeEvent.signedIn ||
            state.event == AuthChangeEvent.signedOut ||
            state.event == AuthChangeEvent.passwordRecovery ||
            (state.event == AuthChangeEvent.initialSession &&
                state.session?.accessToken != _initialAccessToken)) {
          ++_sdkGeneration;
          _withdrawOrdinaryOwner();
        }
      },
      onError: (Object error, StackTrace stack) {
        ++_sdkGeneration;
        _withdrawOrdinaryOwner();
      },
    );
  }

  void _ordinaryAccountChanged() {
    if (!_ordinaryOwnerCurrent) _withdrawOrdinaryOwner();
  }

  void _withdrawOrdinaryOwner() {
    if (!mounted || _previewMode || _ordinaryRevoked) return;
    _ordinaryRevoked = true;
    _authSubscription?.cancel().ignore();
    _photos.clear();
    _loading = _working = false;
    _error = _progressLabel = null;
    final binding = WidgetsBinding.instance;
    if (binding.schedulerPhase != SchedulerPhase.persistentCallbacks) {
      _ordinaryOwnerAvailable.value = false;
      setState(() {});
    }
    // Never pop a covering crop, dialog or unrelated route. Remove only this
    // editor's obsolete route; all saved results stay bound to the old owner.
    binding.addPostFrameCallback((_) {
      if (!mounted) return;
      _ordinaryOwnerAvailable.value = false;
      final route = _ordinaryRoute;
      if (route != null && !route.isFirst && route.navigator != null) {
        route.navigator!.removeRoute(route);
      } else {
        setState(() {});
      }
    });
    binding.ensureVisualUpdate();
  }

  bool get _previewLeaseCurrent {
    if (!mounted || _previewRevoked) return false;
    try {
      if (!widget._preview ||
          widget._canAct != _previewOwnerCanAct ||
          widget._canRetain != _previewOwnerCanRetain ||
          _previewOwnerCanRetain?.call() != true ||
          widget._canRetain?.call() != true) {
        _previewRevoked = true;
        return false;
      }
      return true;
    } catch (_) {
      _previewRevoked = true;
      return false;
    }
  }

  bool get _ownerCanAct {
    if (!mounted) return false;
    if (!_previewMode) {
      if (_ordinaryOwnerCurrent) return true;
      _withdrawOrdinaryOwner();
      return false;
    }
    if (!_previewLeaseCurrent) return false;
    try {
      // Coverage denies actions without retiring an otherwise current lease.
      return _previewOwnerCanAct?.call() == true &&
          widget._canAct?.call() == true;
    } catch (_) {
      _previewRevoked = true;
      return false;
    }
  }

  bool get _canUse =>
      _ownerCanAct && (ModalRoute.of(context)?.isCurrent ?? true);

  static bool _localPhotoReference(String value) {
    if (value.startsWith('data:image/')) return value.contains(';base64,');
    final uri = Uri.tryParse(value);
    return value.startsWith('assets/') &&
        uri != null &&
        !uri.hasScheme &&
        !uri.hasAuthority &&
        !uri.hasQuery &&
        !uri.hasFragment &&
        !value.contains('..') &&
        !value.contains('\\');
  }

  void _hideRevokedPreview() {
    ZyraInteractionStyle.cancelSelectionTap();
    if (mounted && _previewMode) setState(() {});
  }

  void _saveAvatar(Offset alignment) {
    if (!_canUse) return;
    if (_previewMode) {
      _publishPreviewAvatar(alignment);
    } else {
      AppState.instance.setAvatarAlignment(x: alignment.dx, y: alignment.dy);
    }
  }

  void _publishPreviewAvatar(Offset alignment) {
    if (!_ownerCanAct) return;
    _alignmentX = alignment.dx.clamp(-1.0, 1.0).toDouble();
    _alignmentY = alignment.dy.clamp(-1.0, 1.0).toDouble();
    _onAvatarChanged!(Offset(_alignmentX, _alignmentY));
  }

  Future<Uint8List> _preparePhoto(String photo) async {
    if (!_previewMode) {
      return ZyraPhotoService.prepareDisplayPhotoForReview(photo);
    }
    if (!_ownerCanAct || !_localPhotoReference(photo)) {
      throw const ZyraProfilePhotoProcessingException(
        'local photo unavailable',
      );
    }
    final Uint8List bytes;
    if (photo.startsWith('data:image/')) {
      bytes = base64Decode(photo.substring(photo.indexOf(',') + 1));
    } else {
      final data = await rootBundle.load(photo);
      if (!_ownerCanAct) {
        throw const ZyraProfilePhotoProcessingException(
          'local photo unavailable',
        );
      }
      bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    }
    return ZyraProfilePhotoProcessor.process(bytes);
  }

  @override
  void initState() {
    super.initState();
    _previewMode = widget._preview;
    _embedded = widget.embedded;
    _previewOwnerCanAct = widget._canAct;
    _previewOwnerCanRetain = widget._canRetain;
    _onPhotosChanged = widget._onPhotosChanged;
    _onAvatarChanged = widget._onAvatarChanged;
    _previewGender = widget._gender;
    _localPhotoImport = _previewMode ? widget.localPhotoImport : null;
    if (_previewMode) {
      final initial = List<String>.unmodifiable(widget._initialPhotos!);
      _previewRevoked =
          initial.length > _maximumPhotos ||
          initial.any((photo) => !_localPhotoReference(photo));
      if (!_previewRevoked) _photos.addAll(initial);
      _currentPage = widget.initialPage.clamp(
        0,
        math.max(0, _photos.length - 1),
      );
      _compactSelected = _currentPage;
      _alignmentX = widget._initialAlignmentX.clamp(-1.0, 1.0).toDouble();
      _alignmentY = widget._initialAlignmentY.clamp(-1.0, 1.0).toDouble();
      _loading = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_resumeLocalImport());
      });
      return;
    }
    _ordinaryOwner = (ZyraAccountState.userId, ZyraAccountState.generation);
    _ordinaryPreferences = (
      ZyraLocalPrefs.accountOwner,
      ZyraLocalPrefs.bindingGeneration,
    );
    _ordinaryPreviewSession = (
      ZyraInternalPreviewClient.isActive,
      ZyraInternalPreviewClient.previewSession,
    );
    _watchSdkOwner();
    AppState.instance.addListener(_ordinaryAccountChanged);
    ZyraInternalPreviewClient.changes.addListener(_ordinaryAccountChanged);
    if (!_ordinaryOwnerCurrent) {
      _withdrawOrdinaryOwner();
      return;
    }
    _photos.addAll(AppState.instance.photos);
    _restore();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_previewMode) {
      _ordinaryRoute = ModalRoute.of(context);
      if (!_ordinaryOwnerCurrent) _withdrawOrdinaryOwner();
    }
  }

  @override
  void didUpdateWidget(covariant EditPhotosScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_previewMode &&
        (!widget._preview ||
            widget._canAct != _previewOwnerCanAct ||
            widget._canRetain != _previewOwnerCanRetain ||
            !identical(widget._onPhotosChanged, _onPhotosChanged) ||
            !identical(widget._onAvatarChanged, _onAvatarChanged) ||
            !identical(widget.localPhotoImport, _localPhotoImport))) {
      _previewRevoked = true;
    } else if (!_previewMode && widget._preview) {
      _withdrawOrdinaryOwner();
    }
  }

  Future<void> _restore() async {
    if (_previewMode || !_ownerCanAct) return;
    if (_photos.isNotEmpty || _localPreview || !ZyraAuth.isSignedIn) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    final restored = await ZyraPhotoService.fetchOwnPhotoProjection(
      expectedUserId: _sdkOwner.$2,
    );
    if (!_ownerCanAct) return;
    setState(() {
      _photos
        ..clear()
        ..addAll(restored.photos);
      _loading = false;
    });
    AppState.instance.setProfilePhotos(
      restored.photos,
      photoOne: restored.photoOne,
    );
  }

  void _apply(List<String> next, {String? photoOne}) {
    if (!_ownerCanAct) return;
    _photos
      ..clear()
      ..addAll(next);
    final last = next.isEmpty ? 0 : next.length - 1;
    final lastGalleryPage = next.isNotEmpty && next.length < _maximumNewPhotos
        ? next.length
        : last;
    _currentPage = _currentPage.clamp(0, lastGalleryPage);
    _compactSelected = _compactSelected.clamp(0, last);
    if (!_previewMode) {
      AppState.instance.setProfilePhotos(next, photoOne: photoOne);
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel().ignore();
    if (!_previewMode) {
      AppState.instance.removeListener(_ordinaryAccountChanged);
      ZyraInternalPreviewClient.changes.removeListener(_ordinaryAccountChanged);
    }
    _ordinaryRevoked = true;
    _ordinaryOwnerAvailable.dispose();
    _initialAccessToken = null;
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    if (!_canUse || _photos.isEmpty) return;
    final target = index.clamp(0, _photos.length - 1);
    setState(() => _currentPage = target);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_canUse || !_pageController.hasClients) return;
      _pageController.animateToPage(
        target,
        duration: ZyraMotion.duration,
        curve: ZyraMotion.curve,
      );
    });
  }

  Future<bool> _commit(List<String> next) async {
    if (_working || !_canUse) {
      _hideRevokedPreview();
      return false;
    }
    if (_previewMode &&
        (next.isEmpty ||
            next.length > _maximumPhotos ||
            next.any((photo) => !_localPhotoReference(photo)))) {
      setState(() => _setAppPhotoError(ZyraPlannedCopy.kb982cee8ffd8));
      return false;
    }
    final previous = List<String>.of(_photos);
    final previousPhotoOne = _previewMode
        ? null
        : AppState.instance.profilePhotoOne;
    setState(() {
      _working = true;
      _error = null;
      _apply(next);
    });

    final saved = _localPreview
        ? true
        : await ZyraPhotoService.syncPhotosConfirmed(
            next,
            expectedUserId: _sdkOwner.$2,
          );
    if (!_canUse) {
      if (!_previewMode && _ordinaryOwnerCurrent) {
        // A covering route must suppress navigation/haptics, not strand the
        // same owner's editor in a busy state. Reconcile this known ACK only;
        // no result can cross the opening account/session boundary.
        setState(() {
          if (!saved) _apply(previous, photoOne: previousPhotoOne);
          _working = false;
          _progressLabel = null;
          if (!saved) {
            _setAppPhotoError(ZyraPlannedCopy.k790f24f0c87f);
          }
        });
      }
      _hideRevokedPreview();
      return false;
    }
    if (!saved) {
      setState(() {
        _apply(previous, photoOne: previousPhotoOne);
        _working = false;
        _setAppPhotoError(ZyraPlannedCopy.k790f24f0c87f);
      });
      return false;
    }
    if (_previewMode) _onPhotosChanged!(List<String>.unmodifiable(next));
    if (!_canUse) {
      _hideRevokedPreview();
      return false;
    }
    setState(() => _working = false);

    return true;
  }

  Future<void> _addPhoto() async {
    if (!_canUse || _working || _photos.length >= _maximumNewPhotos) {
      _hideRevokedPreview();
      return;
    }
    if (!_localPreview && !ZyraAuth.isSignedIn) {
      setState(() => _setAppPhotoError(ZyraPlannedCopy.k2c775f6675d7));
      return;
    }

    final imports = _localPhotoImport;
    if (imports != null && widget.photoBatchRunner == null) {
      final request = imports.begin(
        photos: _photos,
        alignmentX: _alignmentX,
        alignmentY: _alignmentY,
      );
      if (request != null) await _continueLocalImport(request);
      return;
    }

    setState(() {
      _working = true;
      _error = null;
      _setAppPhotoProgress(
        widget.photoBatchRunner == null
            ? const ZyraSourceCopy(ZyraPlannedCopy.kacaa9bfea137)
            : null,
      );
    });
    void updateProgress(String? value) {
      if (_ownerCanAct) setState(() => _progressLabel = value);
    }

    final firstNewIndex = _photos.length;
    final remaining = _maximumNewPhotos - firstNewIndex;
    final result = widget.photoBatchRunner != null
        ? await widget.photoBatchRunner!(context, remaining, updateProgress)
        : await runZyraPhotoBatchFlow(
            context,
            remaining: remaining,
            localPreview: _localPreview,
            onProgress: updateProgress,
            onSourceProgress: (copy) {
              if (_ownerCanAct) setState(() => _setAppPhotoProgress(copy));
            },
            canProceed: () => _ownerCanAct,
            canProceedChanges: _previewMode ? null : _ordinaryOwnerAvailable,
            preview: _previewMode,
            previewGender: _previewGender,
          );
    await _completePhotoAddition(result, remaining, firstNewIndex);
  }

  Future<void> _resumeLocalImport() async {
    if (!_previewMode || !_canUse || _working || _loading) return;
    final request = _localPhotoImport?.pending;
    if (request != null) await _continueLocalImport(request);
  }

  Future<void> _continueLocalImport(ZyraLocalPhotoImportRequest request) async {
    final imports = _localPhotoImport;
    if (imports == null ||
        !_canUse ||
        _working ||
        !imports.claim(request, _importConsumer)) {
      return;
    }
    final sameGallery =
        _photos.length == request.startingPhotos.length &&
        Iterable<int>.generate(
          _photos.length,
        ).every((index) => _photos[index] == request.startingPhotos[index]);
    final sameAvatar =
        _alignmentX == request.alignmentX && _alignmentY == request.alignmentY;
    setState(() {
      _working = true;
      _error = null;
      _setAppPhotoProgress(const ZyraSourceCopy(ZyraPlannedCopy.kacaa9bfea137));
      if (!sameGallery) _apply(request.startingPhotos);
      _alignmentX = request.alignmentX;
      _alignmentY = request.alignmentY;
    });
    // These are this same owner's already-confirmed LOCAL photos, not the
    // new selection. Restore the exact starting gallery only after fresh
    // admission, never through the navigation checkpoint or member storage.
    if (!sameGallery) _onPhotosChanged!(request.startingPhotos);
    if (!_canUse || !imports.isCurrent(request, _importConsumer)) return;
    if (!sameAvatar) {
      _onAvatarChanged!(Offset(request.alignmentX, request.alignmentY));
    }
    final selection = await request.selection;
    if (!mounted || !_canUse || !imports.isCurrent(request, _importConsumer)) {
      // This disposable editor never regains authority. A replacement may
      // claim only the inert import under its own fresh guard.
      if (_ownerCanAct) {
        imports.finish(request, _importConsumer);
        setState(() => _working = false);
      }
      return;
    }
    final result = await runZyraPhotoBatchFlow(
      context,
      remaining: request.remaining,
      localPreview: true,
      preview: true,
      previewGender: _previewGender,
      preparedSelection: selection,
      canProceed: () =>
          _ownerCanAct && imports.isCurrent(request, _importConsumer),
      onProgress: (label) {
        if (_ownerCanAct && imports.isCurrent(request, _importConsumer)) {
          setState(() => _progressLabel = label);
        }
      },
      onSourceProgress: (copy) {
        if (_ownerCanAct && imports.isCurrent(request, _importConsumer)) {
          setState(() => _setAppPhotoProgress(copy));
        }
      },
    );
    if (!_canUse || !imports.isCurrent(request, _importConsumer)) {
      if (_ownerCanAct) {
        imports.finish(request, _importConsumer);
        setState(() {
          _working = false;
          _progressLabel = null;
        });
      }
      return;
    }
    imports.finish(request, _importConsumer);
    await _completePhotoAddition(
      result,
      request.remaining,
      request.startingPhotos.length,
    );
  }

  Future<void> _completePhotoAddition(
    ZyraPhotoBatchResult result,
    int remaining,
    int firstNewIndex,
  ) async {
    if (!_canUse) {
      if (!_previewMode && _ordinaryOwnerCurrent) {
        setState(() {
          _working = false;
          _progressLabel = null;
        });
      }
      _hideRevokedPreview();
      return;
    }
    setState(() {
      _working = false;
      _progressLabel = null;
    });
    switch (result.outcome) {
      case ZyraPhotoBatchOutcome.added:
        if (result.urls.isEmpty || result.urls.length > remaining) {
          setState(() => _setAppPhotoError(ZyraPlannedCopy.kb982cee8ffd8));
          return;
        }
        final committed = await _commit([..._photos, ...result.urls]);
        if (committed && _canUse) {
          setState(() => _compactView = false);
          _goToPage(firstNewIndex);
        }
      case ZyraPhotoBatchOutcome.cancelled:
        return;
      case ZyraPhotoBatchOutcome.error:
        setState(() {
          _setPhotoFailure(
            result.failureKind ?? ZyraPhotoFailureKind.unknown,
            result.failureMessage,
          );
        });
    }
  }

  bool _confirmingRemoval = false;

  Future<void> _removePhoto(int index) async {
    if (!_canUse || _working || index < 0 || index >= _photos.length) {
      _hideRevokedPreview();
      return;
    }
    if (_photos.length == 1) {
      setState(() {
        _setAppPhotoError(ZyraPlannedCopy.kcab46913e6ef);
      });
      return;
    }
    if (_confirmingRemoval) return;
    final gallery = List<String>.of(_photos);
    final account = (ZyraAccountState.userId, ZyraAccountState.generation);
    bool sameGallery() =>
        mounted &&
        !ZyraAccountState.isSigningOut &&
        !_previewRevoked &&
        !_working &&
        account == (ZyraAccountState.userId, ZyraAccountState.generation) &&
        listEquals(gallery, _photos);
    _confirmingRemoval = true;
    bool? confirmed;
    try {
      confirmed = await showZyraConfirm(
        sourceCopy: true,
        context: _feedbackContext,
        icon: Icons.delete_outline,
        title: ZyraPlannedCopy.k51cc78de6eef,
        body: index == 0
            ? ZyraPlannedCopy.k5cd15a914cec
            : ZyraPlannedCopy.kb0d92172643e,
        primaryLabel: ZyraPlannedCopy.kf46512ab2099,
        secondaryLabel: ZyraPlannedCopy.k18d73dbfd623,
        canConfirm: sameGallery,
      );
    } finally {
      _confirmingRemoval = false;
    }
    if (confirmed != true || !sameGallery() || !_canUse) {
      _hideRevokedPreview();
      return;
    }
    final next = gallery..removeAt(index);
    // Gallery writes replace rows in separate requests. A client-side
    // Storage delete can race another editor or break an existing reference.
    final committed = await _commit(next);
    if (committed && _canUse) {
      if (index == 0) _saveAvatar(Offset.zero);
      if (next.isNotEmpty) _goToPage(index.clamp(0, next.length - 1));
    }
  }

  Future<void> _makeMain(int index) async {
    if (!_canUse || _working || index <= 0 || index >= _photos.length) {
      _hideRevokedPreview();
      return;
    }
    final next = List<String>.of(_photos);
    final moved = next.removeAt(index);
    next.insert(0, moved);
    final committed = await _commit(next);
    if (!committed || !_canUse) return;
    _saveAvatar(Offset.zero);
    setState(() {
      _compactSelected = 0;
      _compactView = false;
    });
    _goToPage(0);
  }

  Future<void> _editPhoto(int index) async {
    if (!_canUse || _working || index < 0 || index >= _photos.length) {
      _hideRevokedPreview();
      return;
    }
    final original = _photos[index];
    setState(() {
      _working = true;
      _error = null;
      // Keep feedback while the original is prepared, but do not cover the
      // photo with a verbose temporary status message.
      _progressLabel = '';
    });

    try {
      final source = await _preparePhoto(original);
      if (!mounted || !_canUse) {
        _hideRevokedPreview();
        return;
      }
      setState(() {
        _working = false;
        _progressLabel = null;
      });
      final reviewed = await Navigator.of(context).push<List<Uint8List>>(
        zyraLanguageMaterialRoute(
          sourceContext: context,
          builder: (_) => InheritedTheme.captureAll(
            _feedbackContext,
            PhotoCropReviewScreen(
              photos: [source],
              preview: _previewMode,
              gender: _previewGender,
              canAct: () => _ownerCanAct,
              canActChanges: _previewMode ? null : _ordinaryOwnerAvailable,
            ),
          ),
        ),
      );
      if (reviewed == null || reviewed.isEmpty || !_canUse) {
        _hideRevokedPreview();
        return;
      }

      setState(() {
        _working = true;
        _setAppPhotoProgress(
          ZyraSourceCopy(
            _localPreview
                ? ZyraPlannedCopy.kdbcde0f120ab
                : ZyraPlannedCopy.k32b54eee4dac,
          ),
        );
      });
      final saved = await ZyraPhotoService.saveReviewedPhoto(
        reviewed.single,
        localPreview: _localPreview,
        canProceed: () => _ownerCanAct,
      );
      if (!_canUse) {
        _hideRevokedPreview();
        return;
      }
      setState(() {
        _working = false;
        _progressLabel = null;
      });
      if (saved.outcome != ZyraPhotoOutcome.uploaded || saved.url == null) {
        final kind = saved.failureKind ?? ZyraPhotoFailureKind.unknown;
        setState(() {
          _setPhotoFailure(
            kind,
            saved.preparationFailure?.memberMessage ?? kind.memberMessage,
          );
        });
        return;
      }

      final next = List<String>.of(_photos)..[index] = saved.url!;
      final committed = await _commit(next);
      if (committed && _canUse) {
        if (index == 0) {
          _saveAvatar(Offset.zero);
        }
        _goToPage(index);
      }
    } catch (error) {
      if (!_canUse) {
        _hideRevokedPreview();
        return;
      }
      final kind = ZyraPhotoService.classifyFailure(error);
      setState(() {
        _working = false;
        _progressLabel = null;
        _setPhotoFailure(kind, kind.memberMessage);
      });
    }
  }

  Future<void> _adjustAvatar() async {
    if (!_canUse || _working || _photos.isEmpty) {
      _hideRevokedPreview();
      return;
    }
    final alignment = await Navigator.of(context).push<Offset>(
      zyraLanguageMaterialRoute(
        sourceContext: context,
        builder: (_) => AvatarAdjustScreen(
          photo: _photos.first,
          initialAlignmentX: _previewMode
              ? _alignmentX
              : AppState.instance.avatarAlignmentX,
          initialAlignmentY: _previewMode
              ? _alignmentY
              : AppState.instance.avatarAlignmentY,
          preview: _previewMode,
          gender: _previewGender,
          canAct: () => _ownerCanAct,
          canActChanges: _previewMode ? null : _ordinaryOwnerAvailable,
          hapticLevel: _previewMode ? widget.hapticLevel : null,
        ),
      ),
    );
    if (alignment == null || !_canUse) {
      _hideRevokedPreview();
      return;
    }
    _saveAvatar(alignment);
    if (_canUse) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final dotsEpoch = ++_dotsEpoch;
    bool dotsCurrent() =>
        mounted &&
        dotsEpoch == _dotsEpoch &&
        _canUse &&
        !_working &&
        !_loading &&
        !_compactView;
    if (!_previewMode && !_ownerCanAct) {
      return const SizedBox.expand(key: ValueKey('photos-owner-unavailable'));
    }
    if ((_previewMode && !_previewLeaseCurrent) ||
        widget._preview != _previewMode) {
      return const SizedBox.expand(key: ValueKey('photos-preview-unavailable'));
    }
    final video = widget.profileVideo;
    if (_previewMode && video != null) {
      return _videoGrid(video);
    }
    final page = ZyraTapFeedback(
      level: () => _feedbackLevel,
      canAct: () => mounted,
      child: Builder(
        key: _feedbackContextKey,
        builder: (context) => SafeArea(
          child: Column(
            children: [
              Padding(
                padding: _previewMode
                    ? const EdgeInsets.fromLTRB(20, 16, 20, 8)
                    : const EdgeInsets.fromLTRB(12, 8, 20, 8),
                child: Row(
                  children: [
                    if (!_previewMode)
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                        color: ZyraColors.foreground,
                        tooltip: 'Back',
                        onPressed: ZyraTapFeedback.onTap(
                          context,
                          _working
                              ? null
                              : () {
                                  if (_canUse) Navigator.of(context).pop();
                                },
                        ),
                      ),
                    if (!_previewMode) const SizedBox(width: 4),
                    Expanded(
                      child: ZyraDeveloperTitle(
                        child: ZyraAppText(
                          ZyraPlannedCopy.k5e3147ab51e0,
                          key: const ValueKey('photos-title'),
                          style: ZyraText.heading(size: _previewMode ? 28 : 20),
                        ),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('photos-compact-toggle'),
                      tooltip: _compactView
                          ? zyraAppCopy(context, "Show large photos")
                          : zyraAppCopy(context, "Manage photos"),
                      onPressed: ZyraTapFeedback.onTap(
                        context,
                        _working || _photos.isEmpty
                            ? null
                            : () {
                                if (!_canUse) {
                                  _hideRevokedPreview();
                                  return;
                                }
                                setState(() {
                                  _compactView = !_compactView;
                                  _compactSelected = _currentPage.clamp(
                                    0,
                                    _photos.isEmpty ? 0 : _photos.length - 1,
                                  );
                                });
                              },
                      ),
                      icon: _NineDotGridIcon(
                        active: _compactView,
                        enabled: !_working && _photos.isNotEmpty,
                      ),
                    ),
                  ],
                ),
              ),
              if (!_loading &&
                  !_compactView &&
                  _photos.isNotEmpty &&
                  (_photos.length > 1 || _photos.length < _maximumNewPhotos))
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: ZyraProfilesDots(
                    count:
                        _photos.length +
                        (_photos.length < _maximumNewPhotos ? 1 : 0),
                    index: _currentPage,
                    dotKey: (i) => i == _photos.length
                        ? const ValueKey('photo-add-page-indicator')
                        : ValueKey('photo-page-dot-$i'),
                    targetKey: (i) => ValueKey('photo-page-dot-target-$i'),
                    itemLabel: (i) => i == _photos.length
                        ? zyraAppCopy(context, 'Add photo page')
                        : zyraAppCopy(
                            context,
                            'Photo {0} of {1}',
                            arguments: {
                              '0': zyraAppArgument(context, i + 1),
                              '1': zyraAppArgument(context, _photos.length),
                            },
                          ),
                    canAct: dotsCurrent,
                    onSelected: (i) {
                      if (!dotsCurrent() || !_pageController.hasClients) return;
                      if (MediaQuery.disableAnimationsOf(context)) {
                        _pageController.jumpToPage(i);
                      } else {
                        _pageController.animateToPage(
                          i,
                          duration: ZyraMotion.duration,
                          curve: ZyraMotion.curve,
                        );
                      }
                    },
                  ),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                  child: ZyraErrorBanner(
                    message: _errorCopy?.key ?? _error!,
                    sourceCopy: _errorCopy != null,
                    referenceCode: _errorReference,
                    onDismiss: () {
                      if (_canUse) {
                        setState(() => _error = null);
                      } else {
                        _hideRevokedPreview();
                      }
                    },
                  ),
                ),
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position:
                                Tween<Offset>(
                                  begin: const Offset(0.035, 0),
                                  end: Offset.zero,
                                ).animate(
                                  CurvedAnimation(
                                    parent: animation,
                                    curve: Curves.easeOutCubic,
                                  ),
                                ),
                            child: child,
                          ),
                        ),
                        child: _loading
                            ? const Center(
                                key: ValueKey('photos-loading'),
                                child: ZyraLoading(),
                              )
                            : _photos.isEmpty
                            ? _PhotoEmptyState(
                                key: const ValueKey('photos-empty'),
                                working: _working,
                                onAdd: _addPhoto,
                              )
                            : _compactView
                            ? _CompactPhotoView(
                                key: const ValueKey('photos-compact-view'),
                                photos: _photos,
                                selected: _compactSelected,
                                maximumPhotos: _maximumNewPhotos,
                                working: _working,
                                onSelected: (index) {
                                  if (_canUse) {
                                    setState(() => _compactSelected = index);
                                  } else {
                                    _hideRevokedPreview();
                                  }
                                },
                                onAdd: _addPhoto,
                                onMakeMain: () => _makeMain(_compactSelected),
                              )
                            : _PhotoGallery(
                                key: const ValueKey('photos-large-view'),
                                photos: _photos,
                                controller: _pageController,
                                working: _working,
                                canAdd: _photos.length < _maximumNewPhotos,
                                onAdd: _addPhoto,
                                onChanged: (index) {
                                  if (!_canUse) return;
                                  setState(() {
                                    _currentPage = index;
                                    _compactSelected = index.clamp(
                                      0,
                                      _photos.length - 1,
                                    );
                                  });
                                },
                                onEdit: _editPhoto,
                                onRemove: _removePhoto,
                                onAdjustAvatar: _adjustAvatar,
                                onMakeMain: _makeMain,
                              ),
                      ),
                    ),
                    if (_working && _progressLabel != null)
                      Positioned(
                        left: 20,
                        right: 20,
                        bottom: 20,
                        child: _WorkingPill(
                          label: _progressLabel!,
                          copy: _progressCopy,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (_previewMode && _embedded) {
      return Material(color: Colors.transparent, child: page);
    }
    final gender = _previewMode ? _previewGender : AppState.instance.gender;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: ZyraAppGoldDecoration(
          gradient: ZyraColors.genderGradient(gender),
        ),
        child: page,
      ),
    );
  }

  Widget _videoGrid(
    ({
      ZyraProfileVideoStore store,
      ZyraProfileVideoMedia media,
      bool basic,
      bool Function() canAct,
      VoidCallback onUpgrade,
    })
    video,
  ) {
    final slots = math.max(_maximumNewPhotos, _photos.length);
    final rows = (slots + 2) ~/ 2;
    return Material(
      color: Colors.transparent,
      child: ZyraTapFeedback(
        level: () => _feedbackLevel,
        canAct: () => _ownerCanAct,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: ZyraDeveloperTitle(
                  child: ZyraAppText(
                    ZyraPlannedCopy.k5e3147ab51e0,
                    key: const ValueKey('photos-title'),
                    style: ZyraText.heading(size: 28),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Text(
                  video.basic
                      ? zyraAppCopy(
                          context,
                          "{0} photo spaces available",
                          arguments: {"0": zyraAppArgument(context, 4)},
                        )
                      : zyraAppCopy(
                          context,
                          "{0} photo spaces available · {1} video space",
                          arguments: {
                            "0": zyraAppArgument(context, 4),
                            "1": zyraAppArgument(context, 1),
                          },
                        ),
                  style: ZyraText.subtext(),
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: ZyraErrorBanner(
                    message: _errorCopy?.key ?? _error!,
                    sourceCopy: _errorCopy != null,
                    referenceCode: _errorReference,
                    onDismiss: () {
                      if (_canUse) setState(() => _error = null);
                    },
                  ),
                ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, limits) {
                    final minRow = MediaQuery.textScalerOf(context).scale(114);
                    final rowHeight = math.max(
                      minRow,
                      (limits.maxHeight - 16 - 12 * (rows - 1)) / rows,
                    );
                    final tiles = <Widget>[
                      for (var i = 0; i < slots; i++) _gridPhoto(i),
                      ZyraManageProfileVideo(
                        key: ValueKey((video.store, video.basic)),
                        basic: video.basic,
                        store: video.store,
                        media: video.media,
                        canAct: () => _ownerCanAct && video.canAct(),
                        onUpgrade: () {
                          if (_canUse) video.onUpgrade();
                        },
                      ),
                    ];
                    return SingleChildScrollView(
                      key: const ValueKey('profile-video-photos-grid'),
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                      child: Column(
                        children: [
                          for (var i = 0; i < rows; i++) ...[
                            if (i != 0) const SizedBox(height: 12),
                            SizedBox(
                              height: rowHeight,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(child: tiles[i * 2]),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: i * 2 + 1 < tiles.length
                                        ? tiles[i * 2 + 1]
                                        : const SizedBox(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _gridPhoto(int index) {
    if (index >= _photos.length) {
      return ZyraPhotoGridTile(
        label: 'Add photo',
        onTap: _working ? null : _addPhoto,
        child: const Center(
          child: Icon(Icons.add, size: 34, color: ZyraColors.journeyGold),
        ),
      );
    }
    final main = index == 0;
    return ZyraPhotoGridTile(
      label: main ? zyraAppCopy(context, 'Main photo') : 'Photo ${index + 1}',
      onTap: _working ? null : () => _openPhotoGallery(index),
      border: main
          ? ZyraPhotoGridTileBorder.mainPhoto
          : ZyraPhotoGridTileBorder.standard,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _retainedPhotoImage(_photos[index]),
          if (main)
            Positioned(
              right: 10,
              bottom: 10,
              child: Container(
                width: 26,
                height: 26,
                decoration: const BoxDecoration(
                  color: ZyraColors.goldTextFill,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  size: 14,
                  color: ZyraColors.espresso,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _openPhotoGallery(int index) {
    if (!_canUse) return;
    Navigator.of(context).push<void>(
      zyraLanguageMaterialRoute(
        sourceContext: context,
        builder: (_) => EditPhotosScreen.preview(
          canAct: () => _ownerCanAct,
          initialPhotos: List<String>.of(_photos),
          initialPage: index,
          gender: _previewGender,
          initialAlignmentX: _alignmentX,
          initialAlignmentY: _alignmentY,
          onPhotosChanged: (photos) {
            if (!_ownerCanAct) return;
            setState(() => _apply(photos));
            _onPhotosChanged?.call(photos);
          },
          onAvatarChanged: _publishPreviewAvatar,
          hapticLevel: _feedbackLevel,
          photoBatchRunner: widget.photoBatchRunner,
          localPhotoImport: widget.localPhotoImport,
          embedded: false,
        ),
      ),
    );
  }
}

Widget _retainedPhotoImage(String photo, {bool showLoader = false}) =>
    photo.startsWith('assets/')
    ? Image.asset(
        photo,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) =>
            const ColoredBox(color: ZyraColors.luxuryDarkPurple),
      )
    : ZyraProfileImage(photo, fit: BoxFit.cover, showLoader: showLoader);

class _PhotoGallery extends StatelessWidget {
  const _PhotoGallery({
    super.key,
    required this.photos,
    required this.controller,
    required this.working,
    required this.canAdd,
    required this.onAdd,
    required this.onChanged,
    required this.onEdit,
    required this.onRemove,
    required this.onAdjustAvatar,
    required this.onMakeMain,
  });

  final List<String> photos;
  final PageController controller;
  final bool working;
  final bool canAdd;
  final VoidCallback onAdd;
  final ValueChanged<int> onChanged;
  final ValueChanged<int> onEdit;
  final ValueChanged<int> onRemove;
  final VoidCallback onAdjustAvatar;
  final ValueChanged<int> onMakeMain;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: PageView.builder(
          key: const ValueKey('photos-page-view'),
          controller: controller,
          itemCount: photos.length + (canAdd ? 1 : 0),
          onPageChanged: onChanged,
          itemBuilder: (context, index) => index == photos.length
              ? _AddPhotoPage(
                  key: const ValueKey('photos-add-page'),
                  onAdd: working ? null : onAdd,
                )
              : _LargePhotoCard(
                  key: ValueKey('photo-card-$index-${photos[index]}'),
                  photo: photos[index],
                  index: index,
                  count: photos.length,
                  onEdit: working ? null : () => onEdit(index),
                  onRemove: working ? null : () => onRemove(index),
                  onAdjustAvatar: index == 0 && !working
                      ? onAdjustAvatar
                      : null,
                  onMakeMain: index == 0 || working
                      ? null
                      : () => onMakeMain(index),
                ),
        ),
      ),
      const SizedBox(height: 16),
    ],
  );
}

class _AddPhotoPage extends StatelessWidget {
  const _AddPhotoPage({super.key, required this.onAdd});

  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(6, 3, 6, 0),
    child: Semantics(
      label: zyraAppCopy(context, 'Add a new photo'),
      button: true,
      enabled: onAdd != null,
      onTap: ZyraTapFeedback.onTap(context, onAdd),
      child: ExcludeSemantics(
        child: ZyraFloatingSurface(
          radius: 18,
          child: Material(
            color: ZyraColors.surfaceFill,
            borderRadius: BorderRadius.circular(26),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const ValueKey('photos-add-page-action'),
              onTap: ZyraTapFeedback.onTap(context, onAdd),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: ZyraColors.journeyGold.withValues(alpha: .45),
                  ),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    primary: false,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_rounded,
                              key: const ValueKey('photos-add-page-icon'),
                              size: 64,
                              color: ZyraColors.journeyGold,
                            ),
                            const SizedBox(height: 20),
                            ZyraAppText(
                              'Add a new photo',
                              key: const ValueKey('photos-add-page-title'),
                              textAlign: TextAlign.center,
                              style: ZyraText.heading(
                                size: 20,
                              ).copyWith(height: 1.3),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _LargePhotoCard extends StatefulWidget {
  const _LargePhotoCard({
    super.key,
    required this.photo,
    required this.index,
    required this.count,
    required this.onEdit,
    required this.onRemove,
    required this.onAdjustAvatar,
    required this.onMakeMain,
  });

  final String photo;
  final int index;
  final int count;
  final VoidCallback? onEdit;
  final VoidCallback? onRemove;
  final VoidCallback? onAdjustAvatar;
  final VoidCallback? onMakeMain;

  @override
  State<_LargePhotoCard> createState() => _LargePhotoCardState();
}

class _LargePhotoCardState extends State<_LargePhotoCard> {
  // Leave a deliberate breathing space between the raised photo and its
  // actions. The previous 82px reveal made the delete control look attached
  // to the image rather than like a separate action tray.
  static const double _openDistance = 126;
  double _reveal = 0;

  void _updateReveal(DragUpdateDetails details) {
    setState(() {
      _reveal = (_reveal - details.delta.dy).clamp(0, _openDistance);
    });
  }

  void _settleReveal(DragEndDetails details) {
    final shouldOpen = _reveal > 28 || (details.primaryVelocity ?? 0) < -320;
    setState(() => _reveal = shouldOpen ? _openDistance : 0);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.index == 0
        ? zyraAppCopy(context, 'Main photo. Swipe up for photo actions.')
        : zyraAppCopy(
            context,
            "Photo {0} of {1}. Swipe up for photo actions.",
            arguments: {
              "0": zyraAppArgument(context, widget.index + 1),
              "1": zyraAppArgument(context, widget.count),
            },
          ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(6, 3, 6, 0),
      child: SizedBox.expand(
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Positioned(
              left: 10,
              right: 10,
              bottom: 8,
              height: 54,
              child: _RevealedPhotoActions(
                index: widget.index,
                onEdit: widget.onEdit,
                onRemove: widget.onRemove,
                onAdjustAvatar: widget.onAdjustAvatar,
                onMakeMain: widget.onMakeMain,
              ),
            ),
            // Keep the photo's top edge anchored inside the gallery. Moving
            // the whole card upward pushed its rounded top beyond PageView's
            // clipping boundary; shortening it from the bottom reveals the
            // actions without cutting off the photo frame.
            AnimatedPositioned(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              top: 0,
              left: 0,
              right: 0,
              bottom: _reveal,
              child: GestureDetector(
                key: ValueKey('photo-large-${widget.index}'),
                onVerticalDragUpdate: _updateReveal,
                onVerticalDragEnd: _settleReveal,
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(26),
                  clipBehavior: Clip.antiAlias,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: ZyraColors.surfaceFill,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.16),
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _retainedPhotoImage(widget.photo, showLoader: true),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Color(0x3D000000)],
                              stops: [0.74, 1],
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: IgnorePointer(
                            child: DecoratedBox(
                              key: widget.index == 0
                                  ? const ValueKey(
                                      'main-photo-solid-gold-border',
                                    )
                                  : null,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(26),
                                border: Border.all(
                                  color: widget.index == 0
                                      ? ZyraColors.journeyGold
                                      : ZyraColors.surfaceBorder,
                                  width: widget.index == 0 ? 2 : 0.7,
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
            ),
          ],
        ),
      ),
    ),
  );
}

class _RevealedPhotoActions extends StatelessWidget {
  const _RevealedPhotoActions({
    required this.index,
    required this.onEdit,
    required this.onRemove,
    required this.onAdjustAvatar,
    required this.onMakeMain,
  });

  final int index;
  final VoidCallback? onEdit;
  final VoidCallback? onRemove;
  final VoidCallback? onAdjustAvatar;
  final VoidCallback? onMakeMain;

  @override
  Widget build(BuildContext context) {
    final isMainPhoto = index == 0;

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            key: ValueKey('adjust-photo-$index'),
            onPressed: ZyraTapFeedback.onTap(context, onEdit),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              foregroundColor: ZyraColors.foreground,
              side: BorderSide(color: ZyraColors.surfaceBorder),
              backgroundColor: ZyraColors.surfaceFill,
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.crop_rounded, size: 19),
            label: const ZyraAppText('Adjust'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            key: isMainPhoto
                ? const ValueKey('adjust-main-avatar')
                : ValueKey('make-main-revealed-$index'),
            onPressed: ZyraTapFeedback.onTap(
              context,
              isMainPhoto ? onAdjustAvatar : onMakeMain,
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              foregroundColor: ZyraColors.foreground,
              side: BorderSide(color: ZyraColors.surfaceBorder),
              backgroundColor: ZyraColors.surfaceFill,
              shape: const StadiumBorder(),
            ),
            icon: Icon(
              isMainPhoto
                  ? Icons.account_circle_outlined
                  : Icons.star_outline_rounded,
              size: 20,
            ),
            label: ZyraAppText(isMainPhoto ? "Edit avatar" : "Make main"),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 52,
          height: 52,
          child: Tooltip(
            message: zyraAppCopy(context, 'Delete photo'),
            child: ZyraFloatingSurface(
              radius: 999,
              child: OutlinedButton(
                key: ValueKey('remove-photo-$index'),
                onPressed: ZyraTapFeedback.onTap(context, onRemove),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  foregroundColor: ZyraColors.destructive,
                  side: BorderSide(color: ZyraColors.destructiveBorder),
                  backgroundColor: ZyraColors.destructive.withValues(
                    alpha: 0.08,
                  ),
                  shape: const CircleBorder(),
                ),
                child: const Icon(Icons.delete_outline_rounded, size: 21),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CompactPhotoView extends StatelessWidget {
  const _CompactPhotoView({
    super.key,
    required this.photos,
    required this.selected,
    required this.maximumPhotos,
    required this.working,
    required this.onSelected,
    required this.onAdd,
    required this.onMakeMain,
  });

  final List<String> photos;
  final int selected;
  final int maximumPhotos;
  final bool working;
  final ValueChanged<int> onSelected;
  final VoidCallback onAdd;
  final VoidCallback onMakeMain;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 2),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            photos.length >= maximumPhotos
                ? zyraAppCopy(context, "All photo spaces used")
                : maximumPhotos - photos.length == 1
                ? zyraAppCopy(
                    context,
                    "{0} photo space available",
                    arguments: {
                      "0": zyraAppArgument(
                        context,
                        maximumPhotos - photos.length,
                      ),
                    },
                  )
                : zyraAppCopy(
                    context,
                    "{0} photo spaces available",
                    arguments: {
                      "0": zyraAppArgument(
                        context,
                        maximumPhotos - photos.length,
                      ),
                    },
                  ),
            style: ZyraText.detail(),
          ),
        ),
      ),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              const gap = 12.0;
              final tileWidth = (constraints.maxWidth - gap) / 2;
              final tileHeight = (constraints.maxHeight - (gap * 2)) / 3;
              return SizedBox(
                key: const ValueKey('photos-compact-grid'),
                width: double.infinity,
                child: Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (
                      var index = 0;
                      index <
                          (photos.length > maximumPhotos
                              ? photos.length
                              : maximumPhotos);
                      index++
                    )
                      SizedBox(
                        width: tileWidth,
                        height: tileHeight,
                        child: index >= photos.length
                            ? _CompactAddTile(
                                index: index,
                                onTap: working ? null : onAdd,
                              )
                            : _CompactPhotoTile(
                                photo: photos[index],
                                index: index,
                                selected: index == selected,
                                working: working,
                                onSelected: onSelected,
                              ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: selected == 0
                ? const SizedBox(
                    key: ValueKey('compact-main-status'),
                    height: 48,
                  )
                : SizedBox(
                    key: ValueKey('make-main-$selected'),
                    width: double.infinity,
                    child: ZyraFloatingSurface(
                      radius: 999,
                      child: FilledButton(
                        onPressed: ZyraTapFeedback.onTap(
                          context,
                          working ? null : onMakeMain,
                        ),
                        child: const ZyraAppText('Make main photo'),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    ],
  );
}

class _CompactPhotoTile extends StatelessWidget {
  const _CompactPhotoTile({
    required this.photo,
    required this.index,
    required this.selected,
    required this.working,
    required this.onSelected,
  });

  final String photo;
  final int index;
  final bool selected;
  final bool working;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: index == 0
        ? zyraAppCopy(context, 'Main photo')
        : zyraAppCopy(
            context,
            "Select photo {0}",
            arguments: {"0": zyraAppArgument(context, index + 1)},
          ),
    child: GestureDetector(
      key: ValueKey('compact-photo-$index'),
      behavior: HitTestBehavior.opaque,
      onTap: ZyraTapFeedback.onTap(
        context,
        working ? null : () => onSelected(index),
      ),
      child: Center(
        child: AspectRatio(
          aspectRatio: zyraProfilePhotoAspectRatio,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(17)),
            child: Stack(
              fit: StackFit.expand,
              children: [
                _retainedPhotoImage(photo),
                if (selected)
                  Positioned(
                    right: 7,
                    bottom: 7,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: ZyraColors.journeyGold,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: ZyraColors.luxuryDarkPurple,
                      ),
                    ),
                  ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      key: ValueKey('compact-photo-border-$index'),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(
                          color: index == 0
                              ? ZyraColors.journeyGold
                              : ZyraColors.surfaceBorder,
                          width: index == 0 ? 1.8 : 0.7,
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
    ),
  );
}

class _CompactAddTile extends StatelessWidget {
  const _CompactAddTile({required this.index, required this.onTap});

  final int index;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ZyraFloatingSurface(
    radius: 18,
    child: Material(
      color: ZyraColors.surfaceFill,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        key: ValueKey('compact-add-$index'),
        borderRadius: BorderRadius.circular(17),
        onTap: ZyraTapFeedback.onTap(context, onTap),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: ZyraColors.surfaceBorder),
          ),
          child: const Center(
            child: Icon(
              Icons.add_rounded,
              color: ZyraColors.journeyGold,
              size: 34,
            ),
          ),
        ),
      ),
    ),
  );
}

class _PhotoEmptyState extends StatelessWidget {
  const _PhotoEmptyState({
    super.key,
    required this.working,
    required this.onAdd,
  });

  final bool working;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Center(
    key: const ValueKey('photos-empty-state'),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.photo_library_outlined,
            color: ZyraColors.ink(0.35),
            size: 30,
          ),
          const SizedBox(height: 14),
          ZyraAppText(
            "No photos yet",
            style: ZyraText.smallTitle(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          ZyraAppText(
            "Add your first profile photo to begin.",
            style: ZyraText.helper(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          Opacity(
            opacity: working ? 0.42 : 1,
            child: IgnorePointer(
              ignoring: working,
              child: ZyraAddCircle(
                key: const ValueKey('edit-photos-add'),
                label: null,
                onTap: onAdd,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _NineDotGridIcon extends StatelessWidget {
  const _NineDotGridIcon({required this.active, required this.enabled});

  final bool active;
  final bool enabled;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 18,
    height: 18,
    child: GridView.count(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(3),
      crossAxisCount: 3,
      mainAxisSpacing: 2,
      crossAxisSpacing: 2,
      children: [
        for (var index = 0; index < 9; index++)
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active && enabled
                  ? ZyraColors.journeyGold
                  : ZyraColors.foreground.withValues(
                      alpha: enabled ? 0.72 : 0.24,
                    ),
            ),
          ),
      ],
    ),
  );
}

class _WorkingPill extends StatelessWidget {
  const _WorkingPill({required this.label, this.copy});

  final String label;
  final ZyraSourceCopy? copy;

  @override
  Widget build(BuildContext context) {
    final hasLabel = label.trim().isNotEmpty;
    return Center(
      child: Container(
        padding: hasLabel
            ? const EdgeInsets.symmetric(horizontal: 16, vertical: 10)
            : const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: ZyraColors.surfaceFill,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: ZyraColors.surfaceBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: ZyraLoading(
                key: label == _gettingPhotosLabel
                    ? const ValueKey('photos-picker-working')
                    : null,
              ),
            ),
            if (hasLabel) ...[
              const SizedBox(width: 10),
              Text(copy?.display(context) ?? label, style: ZyraText.helper()),
            ],
          ],
        ),
      ),
    );
  }
}
