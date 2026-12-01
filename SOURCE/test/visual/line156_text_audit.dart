import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support/zyra_rendered_text_contrast.dart';
import 'baseline_capture_support.dart';

Future<void> line156Audit(
  BaselineHarness h,
  String state, {
  String outputRoot = 'build/line156/audit',
}) async {
  final old = debugDisableShadows;
  try {
    // A reused Image may still hold the previous request's RawImage while its
    // current provider decodes. Wait for every mounted current provider, just
    // as the original screenshot path does, before auditing its painted frame.
    Object? imageFailure;
    StackTrace? imageStack;
    final images = find.byType(Image).evaluate().toList();
    await h.tester.runAsync(() async {
      try {
        for (final element in images) {
          if (!element.mounted) continue;
          final image = element.widget as Image;
          final stream = image.image.resolve(
            createLocalImageConfiguration(element),
          );
          final ready = Completer<void>();
          final listener = ImageStreamListener(
            (info, _) {
              info.dispose();
              if (!ready.isCompleted) ready.complete();
            },
            onError: (Object error, StackTrace? stack) {
              if (!ready.isCompleted) ready.completeError(error, stack);
            },
          );
          stream.addListener(listener);
          try {
            await ready.future.timeout(const Duration(seconds: 10));
          } finally {
            stream.removeListener(listener);
          }
        }
      } catch (error, stack) {
        imageFailure = error;
        imageStack = stack;
      }
    });
    if (imageFailure != null) {
      Error.throwWithStackTrace(imageFailure!, imageStack!);
    }
    await h.prepareRasterFrame();
    await h.flush(auditText: false);
    await h.tester.pumpAndSettle(const Duration(milliseconds: 100));
    debugDisableShadows = false;
    await h.tester.pump(const Duration(milliseconds: 2600));
    final boundary = h.tester.renderObject<RenderRepaintBoundary>(
      h.key('zyra-founder-baseline-boundary'),
    );
    void repaint(RenderObject node) {
      node.markNeedsPaint();
      node.visitChildren(repaint);
    }

    repaint(boundary);
    await h.tester.pump();
    final result = await auditZyraRenderedText(h.tester, boundary);
    await h.tester.runAsync(() async {
      final file = File(
        '$outputRoot/${state.replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '_')}_${h.logicalSize.width.toInt()}_${h.logicalSize.height.toInt()}_${h.textScale}.json',
      );
      await file.parent.create(recursive: true);
      await file.writeAsString(jsonEncode(result.toJson()));
    });
    expect(result.failures, isEmpty, reason: '$state: ${result.failures}');
  } finally {
    debugDisableShadows = old;
  }
}
