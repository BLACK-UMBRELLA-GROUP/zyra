import '../../dev/zyra_app_copy.dart';
import '../../dev/zyra_planned_copy_keys.dart';
import '../../widgets/zyra_tap_feedback.dart';
import '../../theme/zyra_interaction_style.dart';
import 'dart:typed_data';

import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter/material.dart';
import '../../dev/zyra_app_gold_preview.dart';

import '../../models/zyra_profile_photo_geometry.dart';
import '../../services/zyra_profile_photo_processor.dart';
import '../../state/app_state.dart';
import '../../theme/zyra_colors.dart';
import '../../theme/zyra_text.dart';
import '../../widgets/zyra_loading.dart';
import '../../widgets/zyra_pull_down_back_scope.dart';

/// ZYRA-owned crop queue for a batch selected from the native
/// photo picker. Nothing leaves this screen until every photo is approved.
class PhotoCropReviewScreen extends StatefulWidget {
  const PhotoCropReviewScreen({
    super.key,
    required this.photos,
    this.preview = false,
    this.gender,
    this.canAct,
    this.canActChanges,
  });

  final List<Uint8List> photos;
  final bool preview;
  final String? gender;
  final bool Function()? canAct;

  /// Presentation-only invalidation; the guard remains authoritative.
  final Listenable? canActChanges;

  @override
  State<PhotoCropReviewScreen> createState() => _PhotoCropReviewScreenState();
}

class _PhotoCropReviewScreenState extends State<PhotoCropReviewScreen> {
  final List<Uint8List> _approved = [];
  late Uint8List _current;
  late CropController _cropController;
  int _index = 0;
  int _editorRevision = 0;
  bool _ready = false;
  bool _cropping = false;
  bool _rotating = false;
  String? _errorValue;
  ZyraSourceCopy? _errorCopy;
  String? get _error => _errorValue;
  set _error(String? value) {
    _errorValue = value;
    _errorCopy = null;
  }

  String _setAppCropError(String key) {
    final copy = ZyraSourceCopy(key);
    _error = copy.original;
    _errorCopy = copy;
    return copy.original;
  }

  late final bool _preview = widget.preview;
  late final bool Function()? _ownerGuard = widget.canAct;
  final Object _returnIdentity = Object();
  bool _revoked = false;
  late final List<Uint8List> _reviewPhotos;
  // The shared pull scope binds this callback for the route's whole lifetime.
  // ignore: prefer_function_declarations_over_variables
  late final VoidCallback _return = () {
    if (_canUse && !_busy) {
      Navigator.of(context).pop();
    } else if (mounted) {
      ZyraInteractionStyle.cancelSelectionTap();
      setState(() {});
    }
  };

  bool get _canUse {
    if (!mounted || _revoked || widget.preview != _preview) return false;
    if (!_preview && _ownerGuard == null && widget.canAct == null) return true;
    try {
      if (_ownerGuard?.call() != true || widget.canAct?.call() != true) {
        _revoked = true;
        return false;
      }
    } catch (_) {
      _revoked = true;
      return false;
    }
    return ModalRoute.of(context)?.isCurrent ?? true;
  }

  bool _checkCurrent() {
    if (_canUse) return true;
    if (mounted) setState(() {});
    ZyraInteractionStyle.cancelSelectionTap();
    return false;
  }

  @override
  void initState() {
    super.initState();
    _reviewPhotos = _preview
        ? List<Uint8List>.unmodifiable(widget.photos.map(Uint8List.fromList))
        : widget.photos;
    _current = _reviewPhotos.first;
    _cropController = CropController();
    widget.canActChanges?.addListener(_ownerChanged);
  }

  void _ownerChanged() {
    if (mounted && !_canUse) setState(() {});
  }

  @override
  void didUpdateWidget(covariant PhotoCropReviewScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.canActChanges, widget.canActChanges)) {
      oldWidget.canActChanges?.removeListener(_ownerChanged);
      widget.canActChanges?.addListener(_ownerChanged);
    }
  }

  @override
  void dispose() {
    widget.canActChanges?.removeListener(_ownerChanged);
    super.dispose();
  }

  bool get _busy => _cropping || _rotating;
  bool get _last => _index == _reviewPhotos.length - 1;

  void _confirmCrop() {
    if (!_checkCurrent() || !_ready || _busy) return;
    setState(() {
      _cropping = true;
      _error = null;
    });
    _cropController.crop();
  }

  void _onCropped(CropResult result) {
    if (!_checkCurrent()) return;
    switch (result) {
      case CropSuccess(:final croppedImage):
        _acceptCrop(croppedImage);
      case CropFailure():
        setState(() {
          _cropping = false;
          _setAppCropError(ZyraPlannedCopy.k29c8b120bf61);
        });
    }
  }

  Future<void> _rotate() async {
    if (!_checkCurrent() || _busy) return;
    setState(() {
      _rotating = true;
      _error = null;
    });
    try {
      final rotated = await ZyraProfilePhotoProcessor.rotateClockwise(_current);
      if (!_checkCurrent()) return;
      setState(() {
        _current = rotated;
        _cropController = CropController();
        _editorRevision++;
        _ready = false;
        _rotating = false;
      });
    } catch (_) {
      if (!_checkCurrent()) return;
      setState(() {
        _rotating = false;
        _setAppCropError(ZyraPlannedCopy.kf23bc9e2c99a);
      });
    }
  }

  void _resetCrop() {
    if (!_checkCurrent() || _busy) return;
    setState(() {
      _cropController = CropController();
      _editorRevision++;
      _ready = false;
      _error = null;
    });
  }

  void _acceptCrop(Uint8List croppedImage) {
    if (!_checkCurrent()) return;
    _approved.add(croppedImage);
    if (_last) {
      Navigator.of(context).pop(List<Uint8List>.unmodifiable(_approved));
      return;
    }
    setState(() {
      _index++;
      _current = _reviewPhotos[_index];
      _cropController = CropController();
      _editorRevision++;
      _ready = false;
      _cropping = false;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (((_preview || _ownerGuard != null || widget.canAct != null) &&
            !_canUse) ||
        widget.preview != _preview) {
      return SizedBox.expand(
        key: ValueKey(
          _preview ? 'crop-preview-unavailable' : 'crop-owner-unavailable',
        ),
      );
    }
    final page = PopScope(
      canPop: !_busy,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
          key: const ValueKey('photo-editor-zyra-background'),
          decoration: _preview
              ? null
              : ZyraAppGoldDecoration(
                  gradient: ZyraColors.genderGradient(AppState.instance.gender),
                ),
          child: SafeArea(
            child: Column(
              children: [
                _Header(
                  index: _index,
                  total: _reviewPhotos.length,
                  enabled: !_busy,
                  preview: _preview,
                  onCancel: _return,
                ),
                Expanded(child: _cropEditor()),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                    child: Text(
                      _errorCopy?.display(context) ?? _error!,
                      textAlign: TextAlign.center,
                      style: ZyraText.subtext(
                        size: 12.5,
                        color: ZyraColors.negativeRed,
                      ),
                    ),
                  ),
                _cropControls(),
              ],
            ),
          ),
        ),
      ),
    );
    if (!_preview) return page;
    return ZyraPullDownBackScope(
      routeIdentity: _returnIdentity,
      onBack: _return,
      enabled: _canUse && !_busy,
      child: page,
    );
  }

  Widget _cropEditor() => Padding(
    key: const ValueKey('crop-editor'),
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 4),
    child: Center(
      child: AspectRatio(
        key: const ValueKey('photo-crop-canvas'),
        aspectRatio: zyraProfilePhotoAspectRatio,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Crop(
            key: ValueKey('crop-$_index-$_editorRevision'),
            image: _current,
            controller: _cropController,
            onCropped: _onCropped,
            aspectRatio: zyraProfilePhotoAspectRatio,
            // Set the crop to the entire viewport before the editor scales
            // the image to cover it. A crop sized to the initially contained
            // image would stay smaller and crop the image a second time.
            initialRectBuilder: InitialRectBuilder.withBuilder(
              (viewport, _) => viewport,
            ),
            interactive: true,
            fixCropRect: true,
            radius: 0,
            baseColor: ZyraColors.luxuryDarkPurple,
            maskColor: Colors.transparent,
            // A fixed crop cannot be resized, so visible corner controls were
            // misleading. Pinch and drag are the only available gestures.
            cornerDotBuilder: (size, _) => SizedBox.square(dimension: size),
            filterQuality: FilterQuality.high,
            progressIndicator: const ZyraLoading(),
            onStatusChanged: (status) {
              if (!mounted || !_canUse) return;
              final ready = status == CropStatus.ready;
              if (_ready != ready) setState(() => _ready = ready);
            },
            overlayBuilder: (_, _) => const _CropGuide(),
          ),
        ),
      ),
    ),
  );

  Widget _cropControls() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const ValueKey('photo-crop-rotate'),
                onPressed: ZyraTapFeedback.onTap(
                  context,
                  _busy ? null : _rotate,
                ),
                icon: const Icon(Icons.rotate_90_degrees_cw_outlined),
                label: const ZyraAppText('Rotate'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                key: const ValueKey('photo-crop-reset'),
                onPressed: ZyraTapFeedback.onTap(
                  context,
                  _busy ? null : _resetCrop,
                ),
                icon: const Icon(Icons.refresh),
                label: const ZyraAppText('Reset'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            key: const ValueKey('photo-crop-confirm'),
            onPressed: ZyraTapFeedback.onTap(
              context,
              !_ready || _busy ? null : _confirmCrop,
            ),
            child: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 1.5),
                  )
                : ZyraAppText(
                    _reviewPhotos.length == 1
                        ? 'Add Photo'
                        : (_last ? 'Finish' : 'Continue'),
                  ),
          ),
        ),
      ],
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({
    required this.index,
    required this.total,
    required this.enabled,
    required this.preview,
    required this.onCancel,
  });

  final int index;
  final int total;
  final bool enabled;
  final bool preview;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) => Padding(
    padding: preview
        ? const EdgeInsets.fromLTRB(20, 16, 20, 8)
        : const EdgeInsets.fromLTRB(8, 6, 20, 8),
    child: Row(
      children: [
        if (!preview)
          IconButton(
            tooltip: 'Cancel photo editing',
            onPressed: ZyraTapFeedback.onTap(
              context,
              enabled ? onCancel : null,
            ),
            icon: const Icon(Icons.close, color: Colors.white),
          ),
        if (!preview) const SizedBox(width: 4),
        Expanded(
          child: ZyraAppText(
            'Crop photo',
            style: ZyraText.heading(
              size: preview ? 28 : 20,
              color: Colors.white,
            ),
          ),
        ),
        ZyraAppText(
          ZyraPlannedCopy.keb91f332fc67,
          arguments: {
            '0': zyraAppArgument(context, index + 1),
            '1': zyraAppArgument(context, total),
          },
          style: ZyraText.subtext(size: 12.5, color: Colors.white70),
        ),
      ],
    ),
  );
}

class _CropGuide extends StatelessWidget {
  const _CropGuide();

  @override
  Widget build(BuildContext context) => CustomPaint(
    key: const ValueKey('photo-crop-guide'),
    painter: _CropGuidePainter(),
    child: const SizedBox.expand(),
  );
}

class _CropGuidePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.30)
      ..strokeWidth = 0.7;
    for (final fraction in const [1 / 3, 2 / 3]) {
      canvas.drawLine(
        Offset(size.width * fraction, 0),
        Offset(size.width * fraction, size.height),
        grid,
      );
      canvas.drawLine(
        Offset(0, size.height * fraction),
        Offset(size.width, size.height * fraction),
        grid,
      );
    }
    final safeHeight = size.width / zyraCompactProfilePhotoAspectRatio;
    final safeTop = (size.height - safeHeight) / 2;
    final guide = Paint()
      ..color = Colors.white.withValues(alpha: 0.24)
      ..strokeWidth = 1;
    for (final y in [safeTop, safeTop + safeHeight]) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), guide);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
