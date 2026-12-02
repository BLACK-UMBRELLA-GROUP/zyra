// DOC-ZYRA-0566 / LOCK30 V6 / LOCK45 V3: actual retained routes and cap.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:zyra/data/chapter3_categories.dart';
import 'package:zyra/dev/zyra_one_journey_sample_photos.dart';
import 'package:zyra/dev/zyra_planned_compatibility_editors.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_signup_preview.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/models/onboarding_question.dart';
import 'package:zyra/screens/onboarding/traffic_light_question_screen.dart';
import 'package:zyra/theme/zyra_colors.dart';
import 'package:zyra/theme/zyra_text.dart';

import '../support/zyra_rendered_text_contrast.dart';
import 'baseline_capture_support.dart';

const _capture = bool.fromEnvironment('ZYRA_LINE186_CAPTURE');
const _root = 'build/line186/preferences_edit';
Finder _key(String id) => find.byKey(ValueKey(id));

BaselineHarness _h(
  WidgetTester tester,
  String id, {
  Size size = const Size(430, 932),
  double scale = 1,
}) {
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  return BaselineHarness(
    tester,
    group: 'line186_$id',
    outputRoot: '$_root/screens',
    evidenceRoot: '$_root/screens',
    flatOutput: true,
    logicalSize: size,
    textScale: scale,
    safePadding: size.width == 375
        ? const EdgeInsets.only(top: 20)
        : const EdgeInsets.only(top: 59, bottom: 34),
    reduceMotion: true,
  );
}

Future<void> _reveal(BaselineHarness h, String id) async {
  await h.tester.scrollUntilVisible(
    _key(id),
    180,
    scrollable: find
        .descendant(
          of: _key('edit_profile_content_scroll'),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await Scrollable.ensureVisible(h.tester.element(_key(id)), alignment: .5);
  await h.flush();
}

Future<void> _capturePage(BaselineHarness h, String name, String suffix) async {
  if (!_capture) return;
  final previousShadows = debugDisableShadows;
  debugDisableShadows = false;
  await h.prepareRasterFrame();
  final audit = await auditZyraRenderedText(
    h.tester,
    h.tester.renderObject<RenderRepaintBoundary>(
      _key('zyra-founder-baseline-boundary'),
    ),
  );
  debugDisableShadows = previousShadows;
  expect(audit.failures, isEmpty, reason: '$name$suffix rendered text');
  await h.capture(
    'line186',
    name,
    suffix,
    'real retained route',
    fileName: '$name$suffix.png',
  );
  final metricRows = <Map<String, Object?>>[];
  for (final element in find.byType(Text).evaluate()) {
    final widget = element.widget as Text;
    final render = element.findRenderObject();
    if (render is! RenderBox || !render.hasSize) continue;
    final p = render.localToGlobal(Offset.zero);
    metricRows.add({
      'text': widget.data ?? widget.textSpan?.toPlainText(),
      'x': p.dx,
      'y': p.dy,
      'width': render.size.width,
      'height': render.size.height,
      'font_size': widget.style?.fontSize,
      'scale': MediaQuery.textScalerOf(element).scale(1),
    });
  }
  await h.tester.runAsync(() async {
    final record = <String, Object?>{
      'name': name,
      'suffix': suffix,
      'text_metrics': metricRows,
      'logical_size': [h.logicalSize.width, h.logicalSize.height],
      'text_scale': h.textScale,
      'rendered_text_audit': audit.toJson(),
    };
    if (suffix.isEmpty) {
      final master = img.decodePng(
        File(
          '../PRODUCT/APPROVED/DESIGN_RULES/MASTERS/$name.png',
        ).readAsBytesSync(),
      )!;
      final built = img.decodePng(
        File('$_root/screens/$name.png').readAsBytesSync(),
      )!;
      expect([built.width, built.height], [1290, 2796]);
      var different = 0;
      var maxDelta = 0.0;
      for (var y = 0; y < master.height; y++) {
        for (var x = 0; x < master.width; x++) {
          final a = master.getPixel(x, y), b = built.getPixel(x, y);
          final deltas = [
            (a.r - b.r).abs(),
            (a.g - b.g).abs(),
            (a.b - b.b).abs(),
            (a.a - b.a).abs(),
          ];
          if (deltas.any((d) => d != 0)) different++;
          for (final delta in deltas) {
            if (delta > maxDelta) maxDelta = delta.toDouble();
          }
        }
      }
      final pair = img.Image(
        width: master.width * 2,
        height: master.height,
        numChannels: 4,
      );
      img.compositeImage(pair, master);
      img.compositeImage(pair, built, dstX: master.width);
      final path = '$_root/comparisons/${name}__master_left_build_right.png';
      File(path).parent.createSync(recursive: true);
      File(path).writeAsBytesSync(img.encodePng(pair));
      record.addAll({
        'different_pixels': different,
        'different_pixel_fraction': different / (master.width * master.height),
        'maximum_channel_difference': maxDelta,
        'pixel_result': different == 0 ? 'MATCH' : 'DIFFERENT',
        'comparison': path,
      });
    }
    final path = '$_root/metrics/$name$suffix.json';
    File(path).parent.createSync(recursive: true);
    File(path).writeAsStringSync('${jsonEncode(record)}\n');
  });
}

void main() {
  late ZyraOneJourneySamplePhotos photos;
  setUpAll(() async {
    await baselineSetUp(evidenceRoot: null);
    photos = await ZyraOneJourneySamplePhotos.load();
  });
  tearDownAll(baselineTearDown);

  for (final size in [const Size(430, 932), const Size(375, 667)]) {
    for (final scale in [1.0, ZyraText.maximumTextScale]) {
      final suffix = size.width == 430 && scale == 1
          ? ''
          : '__${size.width.toInt()}x${size.height.toInt()}_$scale';
      testWidgets(
        'line186 preferences/edit real routes ${size.width} cap $scale',
        (tester) async {
          final h = _h(tester, suffix, size: size, scale: scale);
          await h.mount(
            tab: 4,
            seekerPhotos: List.filled(4, photos.seekerPhoto),
          );
          await h.tap('concept_edit_profile');
          h.assertPage('edit_profile');
          expect(find.text('YOUR ANSWERS'), findsNothing);
          expect(
            find.text('Your first photo is the one families see first'),
            findsOneWidget,
          );
        final help = find.text('Your first photo is the one families see first');
        expect(tester.getSize(help).width, lessThanOrEqualTo(230));
        expect(tester.widget<Text>(help).style?.fontSize, 13);
        expect(tester.widget<Text>(help).maxLines, isNull);
        expect(tester.widget<Text>(help).overflow, isNot(TextOverflow.ellipsis));
          await _reveal(h, 'edit_profile_about');
          await h.tap('edit_profile_about');
          await tester.enterText(
            _key('signup_about_you'),
            '“I value faith, family and a peaceful home…”',
          );
          tester.testTextInput.hide();
          await h.tap('signup_continue');
          await tester.pumpAndSettle();
          expect(find.byType(ZyraSignupPreview), findsNothing);
          final scroll = tester.state<ScrollableState>(
            find
                .descendant(
                  of: _key('edit_profile_content_scroll'),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          scroll.position.jumpTo(0);
          await h.flush();
          await _capturePage(h, 'dr29_edit_profile__top', suffix);
          scroll.position.jumpTo(scroll.position.maxScrollExtent);
          await h.flush();
          expect(find.text('Male'), findsOneWidget);
          await _capturePage(h, 'dr30_edit_profile__bottom', suffix);
          await _reveal(h, 'compatibility-editor-trafficLights');
          await h.tap('compatibility-editor-trafficLights');
          expect(find.byType(CompatibilityEditorScreen), findsOneWidget);
          expect(_key('partner_preferences_areas_card'), findsOneWidget);
          expect(find.text('QUICK CHECK'), findsNothing);
          expect(find.textContaining('to check'), findsNothing);
          await _capturePage(h, 'dr27_partner_preferences__main', suffix);
          await h.tap('edit-preferences-deen_practice');
          expect(_key('partner_preferences_setup_card'), findsOneWidget);
          expect(_key('partner_preferences_questions_card'), findsOneWidget);
          expect(find.text('FROM YOUR PROFILE SET-UP'), findsOneWidget);
          expect(find.text('PARTNER PREFERENCES'), findsOneWidget);
          await _capturePage(h, 'dr28_partner_preferences__area', suffix);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('line186 preview legacy flags do not reconfirm Chapter3 lights', (
    tester,
  ) async {
    final draft = ZyraCompatibilityDraft.fromSnapshot(gender: 'male');
    final category = chapter3Categories.first;
    final question = draft.preferenceQuestions(category).first;
    final option = question.options.first;
    var confirms = 0;
    ZyraCompatibilityDraft? saved;
    final h = _h(tester, 'legacy');
    await h.mountPresentation(
      checkpoint: ZyraPreviewNavigationCheckpoint(
        guardian: false,
        model: ViewRequestDraftModel(capacity: 3).snapshot(),
        tab: 4,
        pages: const [],
      ),
      backdrop: BoxDecoration(gradient: ZyraColors.brandGradient),
      child: CompatibilityEditorScreen.preview(
        kind: CompatibilityEditorKind.trafficLights,
        initialDraft: draft,
        canAct: () => true,
        quickCheck: ZyraPreferenceQuickCheck(
          items: {(questionId: question.id, optionValue: option)},
          confirm: (_, _) async {
            confirms++;
          },
        ),
        onPersist: (candidate) async {
          saved = candidate;
          return true;
        },
      ),
    );
    expect(find.text('QUICK CHECK'), findsNothing);
    await h.tap('edit-preferences-${category.id}');
    expect(find.textContaining('to check'), findsNothing);
    await h.tap('edit-lights-${question.responseKey}');
    final renderer = tester.widget<TrafficLightQuestionScreen>(
      find.byType(TrafficLightQuestionScreen),
    );
    expect(renderer.optionsToCheck, isEmpty);
    expect(renderer.missingOptions, isEmpty);
    expect(renderer.onReconfirm, isNull);
    for (final value in question.options) {
      final target = _key('preference_${value}_yellow');
      await tester.ensureVisible(target);
      await h.flush();
      await tester.tap(target);
      await h.flush();
    }
    await h.tap('question-save');
    await tester.binding.handlePopRoute();
    await h.flush();
    await h.tap('compatibility-save');
    expect(confirms, 0);
    expect(saved, isNotNull);
    expect(saved!.canonicalAmberOptions, isEmpty);
    expect(saved!.valuesFor(question), {
      for (final value in question.options) value: TrafficLight.yellow,
    });
    expect(tester.takeException(), isNull);
  });
}
