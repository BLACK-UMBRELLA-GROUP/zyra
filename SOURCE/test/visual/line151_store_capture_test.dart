// PF-3: the real protected store route, all eight existing samples and fonts.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/zyra_rendered_text_contrast.dart';
import 'baseline_capture_support.dart';

const _capture = bool.fromEnvironment('ZYRA_LINE151_CAPTURE');
const _output = String.fromEnvironment(
  'ZYRA_LINE151_OUTPUT',
  defaultValue: 'build/line151',
);
const _root = '$_output/store';
Finder _key(String id) => find.byKey(ValueKey(id));

void main() {
  setUpAll(() => baselineSetUp(evidenceRoot: null));
  tearDownAll(baselineTearDown);
  for (final (size, scale) in [
    (const Size(375, 667), 1.0),
    (const Size(375, 667), 1.3),
    (const Size(430, 932), 1.0),
    (const Size(430, 932), 1.3),
  ]) {
    testWidgets('PF3 real eight-page store raster at $size/$scale', (t) async {
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final h = BaselineHarness(
        t,
        group: 'line151_store',
        logicalSize: size,
        textScale: scale,
        safePadding: size.width == 375
            ? const EdgeInsets.only(top: 20)
            : const EdgeInsets.only(top: 59, bottom: 34),
        outputRoot: '$_root/screens',
        evidenceRoot: '$_root/screens',
        flatOutput: true,
      );
      await h.mount(tab: 4, pages: ['compatibility_store']);
      final row = _key('draft_compatibility_store_preview');
      expect(row, findsOneWidget);
      final fixedHeight = t.getSize(row).height;
      final measurements = <Map<String, Object?>>[];
      final previousShadows = debugDisableShadows;
      debugDisableShadows = false;
      try {
        for (var page = 0; page < 8; page++) {
          await t.ensureVisible(row);
          await t.pumpAndSettle();
          expect(find.text('${page + 1} / 8'), findsOneWidget);
          final height = t.getSize(row).height;
          expect(height, closeTo(fixedHeight, .001));
          final boundary = t.renderObject<RenderRepaintBoundary>(
            _key('zyra-founder-baseline-boundary'),
          );
          final audit = await auditZyraRenderedText(t, boundary);
          final name =
              'pf3_${size.width.toInt()}_${scale.toString().replaceAll('.', '_')}_page${page + 1}';
          final report = File('$_root/audit/$name.json');
          report.parent.createSync(recursive: true);
          report.writeAsStringSync('${jsonEncode(audit.toJson())}\n');
          expect(audit.failures, isEmpty, reason: '$name ${audit.failures}');
          measurements.add({'page': page + 1, 'height': height});
          if (_capture) {
            void repaint(RenderObject node) {
              node.markNeedsPaint();
              node.visitChildren(repaint);
            }

            repaint(boundary);
            await t.pump();
            await h.capture(
              'store',
              name,
              'phone',
              'Exact existing sample copy at a fixed row height.',
              fileName: '$name.png',
            );
          }
          if (page < 7) {
            await h.tap('draft_compatibility_store_preview_next');
          }
        }
      } finally {
        debugDisableShadows = previousShadows;
      }
      final report = File(
        '$_root/pf3_${size.width.toInt()}_${scale.toString().replaceAll('.', '_')}_heights.json',
      );
      report.parent.createSync(recursive: true);
      report.writeAsStringSync(
        '${jsonEncode({'width': size.width, 'height': size.height, 'text_scale': scale, 'pages': measurements})}\n',
      );
    });
  }
}
