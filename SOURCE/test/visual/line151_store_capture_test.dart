// PF-3: the real protected store route, all 14 locked samples and fonts.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/zyra_rendered_text_contrast.dart';
import '../support/zyra_store_pf7_fixture.dart';
import 'baseline_capture_support.dart';

const _capture =
    bool.fromEnvironment('ZYRA_LINE152_CAPTURE') ||
    bool.fromEnvironment('ZYRA_LINE151_CAPTURE');
const _output = String.fromEnvironment(
  'ZYRA_LINE152_OUTPUT',
  defaultValue: String.fromEnvironment(
    'ZYRA_LINE151_OUTPUT',
    defaultValue: 'build/line152',
  ),
);
const _root = '$_output/store';
Finder _key(String id) => find.byKey(ValueKey(id));

void main() {
  setUpAll(() => baselineSetUp(evidenceRoot: null));
  tearDownAll(baselineTearDown);
  for (final (size, scale) in [
    (const Size(375, 667), 1.0),
    (const Size(375, 667), 1.3),
    (const Size(375, 667), 23 / 17),
    (const Size(430, 932), 1.0),
    (const Size(430, 932), 1.3),
    (const Size(430, 932), 23 / 17),
  ]) {
    testWidgets('PF7 real 14-page store raster at $size/$scale', (t) async {
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final h = BaselineHarness(
        t,
        group: 'line152_store',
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
      final counter = _key('draft_compatibility_store_preview_position');
      final counterWidth = t.getSize(counter).width;
      double? textWidth;
      var tallestActualText = 0.0;
      final measurements = <Map<String, Object?>>[];
      final previousShadows = debugDisableShadows;
      debugDisableShadows = false;
      try {
        for (var page = 0; page < 14; page++) {
          await t.ensureVisible(row);
          await t.pumpAndSettle();
          expect(find.text('${page + 1} / 14'), findsOneWidget);
          final (title, subtitle) = zyraStorePf7Pages[page];
          final titleFinder = page == 0
              ? find.text(title)
              : _key('draft_compatibility_store_example_title_$page');
          final subtitleFinder = page == 0
              ? find.text(subtitle)
              : _key('draft_compatibility_store_example_score_$page');
          expect(t.widget<Text>(titleFinder).data, title);
          expect(t.widget<Text>(subtitleFinder).data, subtitle);
          for (final text in [titleFinder, subtitleFinder]) {
            final widget = t.widget<Text>(text);
            final paragraph = t.renderObject<RenderParagraph>(text);
            expect(widget.maxLines, isNull);
            expect(widget.overflow, isNot(TextOverflow.ellipsis));
            expect(paragraph.didExceedMaxLines, isFalse);
            expect(paragraph.text.toPlainText(), isNot(contains('…')));
          }
          textWidth ??= t.getSize(titleFinder).width;
          expect(t.getSize(titleFinder).width, closeTo(textWidth, .001));
          expect(t.getSize(counter).width, closeTo(counterWidth, .001));
          expect(
            t.widget<Text>(counter).style!.fontFeatures,
            contains(const FontFeature.tabularFigures()),
          );
          final actualTextHeight =
              t.getSize(titleFinder).height + t.getSize(subtitleFinder).height;
          if (actualTextHeight > tallestActualText) {
            tallestActualText = actualTextHeight;
          }
          final height = t.getSize(row).height;
          expect(height, closeTo(fixedHeight, .001));
          final boundary = t.renderObject<RenderRepaintBoundary>(
            _key('zyra-founder-baseline-boundary'),
          );
          final audit = await auditZyraRenderedText(t, boundary);
          final name =
              'pf7_${size.width.toInt()}_${scale.toString().replaceAll('.', '_')}_page${page + 1}';
          final report = File('$_root/audit/$name.json');
          report.parent.createSync(recursive: true);
          report.writeAsStringSync('${jsonEncode(audit.toJson())}\n');
          expect(audit.failures, isEmpty, reason: '$name ${audit.failures}');
          measurements.add({
            'page': page + 1,
            'title': title,
            'subtitle': subtitle,
            'height': height,
            'text_width': textWidth,
            'text_height': actualTextHeight,
            'counter_width': counterWidth,
            'audit_runs': audit.runs,
            'audit_failures': audit.failures.length,
          });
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
              'Exact locked PF7 sample copy at a fixed row height.',
              fileName: '$name.png',
            );
          }
          if (page < 13) {
            await t.tap(_key('draft_compatibility_store_preview_next'));
            await t.pump(const Duration(milliseconds: 80));
            expect(t.getSize(row).height, closeTo(fixedHeight, .001));
            expect(t.getSize(counter).width, closeTo(counterWidth, .001));
            await t.pumpAndSettle();
          }
        }
      } finally {
        debugDisableShadows = previousShadows;
      }
      // The sizing proof uses each actual rendered page, without a parallel
      // test-only renderer. Border + vertical padding contribute 22 points.
      final store = _key('draft_compatibility_store_presentation');
      final stacked = t.getSize(store).width < 340 || scale * 14 > 18;
      final navigationHeight = t
          .getSize(counter)
          .height
          .clamp(44.0, double.infinity);
      final expectedHeight =
          22 +
          (stacked
              ? tallestActualText + 4 + navigationHeight
              : tallestActualText.clamp(navigationHeight, double.infinity));
      expect(fixedHeight, closeTo(expectedHeight, .001));
      expect(
        t
            .renderObject<RenderParagraph>(
              find.descendant(of: counter, matching: find.byType(RichText)),
            )
            .getMaxIntrinsicWidth(double.infinity),
        closeTo(counterWidth, .001),
        reason: 'The final 14 / 14 reserves exactly its actual styled width',
      );
      final report = File(
        '$_root/pf7_${size.width.toInt()}_${scale.toString().replaceAll('.', '_')}_heights.json',
      );
      report.parent.createSync(recursive: true);
      report.writeAsStringSync(
        '${jsonEncode({'width': size.width, 'height': size.height, 'text_scale': scale, 'pages': measurements})}\n',
      );
    });
  }
}
