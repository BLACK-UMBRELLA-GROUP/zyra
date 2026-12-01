import 'dart:convert';
import 'dart:io';
import 'package:flutter/rendering.dart';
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
