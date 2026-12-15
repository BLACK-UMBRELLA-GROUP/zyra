import '../../dev/zyra_language_routes.dart';
import '../../dev/zyra_app_copy.dart';
import '../../dev/zyra_planned_copy_keys.dart';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../services/zyra_photo_service.dart';
import 'photo_crop_review_screen.dart';

enum ZyraPhotoBatchOutcome { added, cancelled, error }

class ZyraPhotoBatchResult {
  const ZyraPhotoBatchResult._(
    this.outcome,
    this.urls,
    this.failureKind, [
    this.preparationFailure,
  ]);

  const ZyraPhotoBatchResult.added(List<String> urls)
    : this._(ZyraPhotoBatchOutcome.added, urls, null);
  const ZyraPhotoBatchResult.cancelled()
    : this._(ZyraPhotoBatchOutcome.cancelled, const [], null);
  const ZyraPhotoBatchResult.error([
    ZyraPhotoFailureKind kind = ZyraPhotoFailureKind.unknown,
    ZyraPhotoPreparationFailure? preparationFailure,
  ]) : this._(ZyraPhotoBatchOutcome.error, const [], kind, preparationFailure);

  final ZyraPhotoBatchOutcome outcome;
  final List<String> urls;
  final ZyraPhotoFailureKind? failureKind;
  final ZyraPhotoPreparationFailure? preparationFailure;

  String get failureMessage =>
      preparationFailure?.memberMessage ??
      (failureKind ?? ZyraPhotoFailureKind.unknown).memberMessage;

  String get memberErrorMessage {
    final kind = failureKind ?? ZyraPhotoFailureKind.unknown;
    return '$failureMessage Reference: ${kind.referenceCode}.';
  }
}

typedef ZyraPhotoBatchRunner =
    Future<ZyraPhotoBatchResult> Function(
      BuildContext context,
      int remaining,
      ValueChanged<String?> onProgress,
    );

/// Runs the whole choose-many → crop individually → preview → save sequence.
/// Uploading starts only after the member has approved every crop.
Future<ZyraPhotoBatchResult> runZyraPhotoBatchFlow(
  BuildContext context, {
  required int remaining,
  required bool localPreview,
  required ValueChanged<String?> onProgress,
  ValueChanged<ZyraSourceCopy?>? onSourceProgress,
  bool Function()? canProceed,
  Listenable? canProceedChanges,
  bool preview = false,
  String? previewGender,
  ZyraPhotoSelectionResult? preparedSelection,
}) async {
  void reportProgress(ZyraSourceCopy? copy) {
    if (onSourceProgress case final callback?) {
      callback(copy);
    } else {
      onProgress(copy?.original);
    }
  }

  bool current() {
    if (!context.mounted) return false;
    try {
      return canProceed?.call() ?? !preview;
    } catch (_) {
      return false;
    }
  }

  bool parentCurrent() =>
      current() &&
      (!(preview || canProceed != null) ||
          (ModalRoute.of(context)?.isCurrent ?? true));
  if ((preview && !localPreview) || !parentCurrent()) {
    return const ZyraPhotoBatchResult.cancelled();
  }
  // A same-owner local import may have survived a fresh authorization UI
  // handoff. It still needs this NEW route's current guard and crop approval.
  if (preparedSelection != null && (!preview || !localPreview)) {
    return const ZyraPhotoBatchResult.cancelled();
  }
  final selection =
      preparedSelection ??
      await ZyraPhotoService.pickManyForReview(
        limit: remaining,
        onProgress: (prepared, total) {
          if (current()) {
            reportProgress(
              prepared == 0
                  ? const ZyraSourceCopy(ZyraPlannedCopy.k0941468fb3e5)
                  : ZyraSourceCopy(
                      ZyraPlannedCopy.k8f987e8fd8fe,
                      arguments: {'0': prepared, '1': total},
                    ),
            );
          }
        },
      );
  if (selection.photos.length > remaining ||
      (selection.outcome == ZyraPhotoSelectionOutcome.selected &&
          selection.photos.isEmpty)) {
    return const ZyraPhotoBatchResult.error(ZyraPhotoFailureKind.processing);
  }
  switch (selection.outcome) {
    case ZyraPhotoSelectionOutcome.cancelled:
      if (current()) reportProgress(null);
      return const ZyraPhotoBatchResult.cancelled();
    case ZyraPhotoSelectionOutcome.error:
      if (current()) reportProgress(null);
      return ZyraPhotoBatchResult.error(
        ZyraPhotoFailureKind.processing,
        selection.failure,
      );
    case ZyraPhotoSelectionOutcome.selected:
      break;
  }

  if (!parentCurrent()) {
    return const ZyraPhotoBatchResult.cancelled();
  }
  reportProgress(null);
  // The caller's progress callback can also remove the owning route.
  if (!context.mounted || !parentCurrent()) {
    return const ZyraPhotoBatchResult.cancelled();
  }
  final reviewed = await Navigator.of(context).push<List<Uint8List>>(
    zyraLanguageMaterialRoute(
      sourceContext: context,
      builder: (_) => PhotoCropReviewScreen(
        photos: selection.photos,
        preview: preview,
        gender: previewGender,
        canAct: preview || canProceed != null ? current : null,
        canActChanges: canProceedChanges,
      ),
    ),
  );
  if (reviewed == null || reviewed.isEmpty || !parentCurrent()) {
    return const ZyraPhotoBatchResult.cancelled();
  }

  final saved = <String>[];
  for (var i = 0; i < reviewed.length; i++) {
    if (!current()) return const ZyraPhotoBatchResult.cancelled();
    reportProgress(
      ZyraSourceCopy(
        localPreview
            ? ZyraPlannedCopy.k5615b584c025
            : ZyraPlannedCopy.k9a4acbe0c5d0,
        arguments: {'0': i + 1, '1': reviewed.length},
      ),
    );
    final result = await ZyraPhotoService.saveReviewedPhoto(
      reviewed[i],
      localPreview: localPreview,
      canProceed: canProceed,
    );
    if (!current()) return const ZyraPhotoBatchResult.cancelled();
    if (result.outcome != ZyraPhotoOutcome.uploaded || result.url == null) {
      if (!localPreview) {
        await ZyraPhotoService.discardNewUploads(saved, canProceed: current);
      }
      reportProgress(null);
      return ZyraPhotoBatchResult.error(
        result.failureKind ?? ZyraPhotoFailureKind.unknown,
        result.preparationFailure,
      );
    }
    saved.add(result.url!);
  }
  reportProgress(null);
  return ZyraPhotoBatchResult.added(saved);
}
