// DOC-ZYRA-0607: actual retained editors, local sample storage, no masters.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/data/chapter3_categories.dart';
import 'package:zyra/dev/zyra_planned_compatibility_editors.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_request_account_session.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/models/onboarding_question.dart';
import 'package:zyra/screens/onboarding/generic_select_question_screen.dart';
import 'package:zyra/screens/onboarding/traffic_light_question_screen.dart';

import '../support/zyra_rendered_text_contrast.dart';
import 'baseline_capture_support.dart';

const _capture = bool.fromEnvironment('ZYRA_LINE197_CAPTURE');
const _root = 'build/line197';
const _questions = [
  1,
  3,
  6,
  16,
  26,
  28,
  30,
  35,
  37,
  38,
  43,
  46,
  47,
  48,
  52,
  53,
  54,
  55,
  61,
  63,
  64,
  70,
  73,
  75,
  84,
  90,
];
const _longest = {37, 54, 64};
Finder _key(String value) => find.byKey(ValueKey(value));

void _repaint(RenderObject object) {
  object.visitChildren(_repaint);
  object.markNeedsPaint();
}

Future<void> _record(
  BaselineHarness h,
  String name, {
  bool audit = false,
}) async {
  final previous = debugDisableShadows;
  try {
    debugDisableShadows = false;
    await h.tester.pump(const Duration(milliseconds: 2600));
    await h.prepareRasterFrame();
    final boundary = h.tester.renderObject<RenderRepaintBoundary>(
      _key('zyra-founder-baseline-boundary'),
    );
    if (audit) {
      _repaint(boundary);
      await h.tester.pump();
      final result = await auditZyraRenderedText(h.tester, boundary);
      await h.tester.runAsync(() async {
        final file = File('$_root/audit/$name.json');
        await file.parent.create(recursive: true);
        await file.writeAsString(jsonEncode(result.toJson()));
      });
      expect(result.failures, isEmpty, reason: name);
    }
    _repaint(boundary);
    await h.tester.pump();
    if (_capture) {
      await h.capture(
        'question_wording',
        name,
        'current',
        'category/question editor',
        fileName: '$name.png',
      );
    }
    expect(h.tester.takeException(), isNull, reason: name);
  } finally {
    debugDisableShadows = previous;
  }
}

Future<void> _tapVisible(BaselineHarness h, String id) async {
  final finder = _key(id);
  if (finder.evaluate().isEmpty ||
      !finder.hitTestable().evaluate().isNotEmpty) {
    final scroll = find.byType(Scrollable).last;
    await h.tester.scrollUntilVisible(finder, 160, scrollable: scroll);
  }
  await h.tester.ensureVisible(finder);
  await h.flush();
  await h.tap(id);
}

BaselineHarness _harness(WidgetTester tester, Size size, double scale) =>
    BaselineHarness(
      tester,
      group: 'line197_${size.width.toInt()}_$scale',
      outputRoot: '$_root/screens',
      evidenceRoot: '$_root/screens',
      flatOutput: true,
      logicalSize: size,
      textScale: scale,
      devicePixelRatio: 3,
      reduceMotion: true,
      safePadding: size.width == 375
          ? const EdgeInsets.only(top: 20)
          : const EdgeInsets.only(top: 59, bottom: 34),
    );

Future<void> _mount(
  BaselineHarness h,
  ZyraRequestCompatibilityRepository repository,
  CompatibilityEditorKind kind,
  String identity,
) async {
  final owner = repository.currentUserId!;
  final snapshot = await repository.load(owner);
  await h.mountPresentation(
    child: CompatibilityEditorScreen.preview(
      key: ValueKey(identity),
      kind: kind,
      initialDraft: ZyraCompatibilityDraft.fromPreviewSnapshot(
        gender: 'male',
        snapshot: snapshot,
      ),
      canAct: () => true,
      onPersist: (draft) => repository.save(owner, draft),
      onPreviewReturn: (_) {},
    ),
    checkpoint: ZyraPreviewNavigationCheckpoint(
      guardian: false,
      model: ViewRequestDraftModel(capacity: 3).snapshot(),
      tab: 4,
      pages: const [],
    ),
  );
}

void main() {
  setUpAll(() => baselineSetUp(evidenceRoot: null));
  tearDownAll(baselineTearDown);
  testWidgets('line197 normal preview entry saves new partner wording', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final h = _harness(tester, const Size(430, 932), 1);
    final category = chapter3Categories.firstWhere(
      (c) => c.questions.any((q) => q.id == 'ch3_q54'),
    );
    final question = category.questions.firstWhere((q) => q.id == 'ch3_q54');
    await h.mount(tab: 4);
    await h.tap('concept_edit_profile');
    await _tapVisible(h, 'compatibility-editor-trafficLights');
    await _tapVisible(h, 'edit-preferences-${category.id}');
    await _tapVisible(h, 'edit-lights-${question.responseKey}');
    final option = question.options[1];
    final light = _key('preference_${option}_yellow');
    await tester.ensureVisible(light);
    await h.flush();
    await tester.tap(light);
    await h.flush();
    await _record(h, 'normal_entry_q54_partner_430x932_1.0', audit: true);
    // This established editor requires an explicit choice for every answer
    // before Use this answer is enabled; no value is inferred for a new row.
    for (final answer in question.options) {
      final choice = _key('preference_${answer}_yellow');
      await tester.ensureVisible(choice);
      await h.flush();
      await tester.tap(choice);
      await h.flush();
    }
    await h.tap('question-save');
    await tester.binding.handlePopRoute();
    await h.flush();
    await h.tap('compatibility-save');
    await _tapVisible(h, 'compatibility-editor-trafficLights');
    await _tapVisible(h, 'edit-preferences-${category.id}');
    await _tapVisible(h, 'edit-lights-${question.responseKey}');
    expect(
      tester
          .widget<TrafficLightQuestionScreen>(
            find.byType(TrafficLightQuestionScreen),
          )
          .initialValues[option],
      TrafficLight.yellow,
    );
  });
  for (final size in [const Size(430, 932), const Size(375, 667)]) {
    for (final scale in [1.0, 2.0]) {
      final setting = '${size.width.toInt()}x${size.height.toInt()}_$scale';
      testWidgets('line197 all 26 answer editors at $setting', (tester) async {
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final h = _harness(tester, size, scale);
        final repository = ZyraRequestCompatibilityRepository(
          canAct: () => true,
        );
        for (final id in _questions) {
          final qid = 'ch3_q$id';
          final category = chapter3Categories.firstWhere(
            (c) => c.questions.any((q) => q.id == qid),
          );
          final question = category.questions.firstWhere(
            (q) => q.id == qid && q.visibleFor('male'),
          );
          final kind = [
            CompatibilityEditorKind.aboutYou,
            CompatibilityEditorKind.lifestyle,
            CompatibilityEditorKind.marriagePreferences,
          ].firstWhere((k) => k.categoryIds.contains(category.id));
          await _mount(h, repository, kind, '$qid-$setting');
          await _tapVisible(h, 'edit-category-${category.id}');
          await _tapVisible(h, 'edit-answer-${question.responseKey}');
          final renderer = tester.widget<GenericSelectQuestionScreen>(
            find.byType(GenericSelectQuestionScreen),
          );
          expect(renderer.prompt, question.prompt);
          expect(renderer.options, question.options);
          expect(renderer.selectionType, question.selectionType);
          await _record(
            h,
            '${qid}_answer_$setting',
            audit: _longest.contains(id),
          );
          for (final option in question.options) {
            final text = find.text(option);
            await tester.ensureVisible(text);
            await h.flush();
            expect(text.hitTestable(), findsOneWidget, reason: '$qid: $option');
            final paragraph = tester.renderObject<RenderParagraph>(text);
            expect(
              paragraph.didExceedMaxLines,
              isFalse,
              reason: '$qid: $option',
            );
            expect(paragraph.size.width, lessThanOrEqualTo(size.width - 40));
          }
          if (_longest.contains(id)) {
            await _record(h, '${qid}_answer_end_$setting', audit: true);
          }
          final firstChoice = id == 37
              ? question.options[1]
              : question.options.first;
          await tester.ensureVisible(find.text(firstChoice));
          await h.flush();
          await tester.tap(find.text(firstChoice));
          await h.flush();
          if (id == 37) {
            await tester.ensureVisible(find.text(question.options[2]));
            await tester.tap(find.text(question.options[2]));
            await h.flush();
            await _record(h, '${qid}_answer_selected_$setting', audit: true);
          }
          await h.tap('question-save');
          await tester.binding.handlePopRoute();
          await h.flush();
          await h.tap('compatibility-save');
          final saved = await repository.load(repository.currentUserId!);
          expect(
            saved!.ch3Answers[qid],
            id == 37
                ? question.options.skip(1).take(2).toList()
                : question.options.first,
          );
        }
      });

      testWidgets('line197 partner editors at $setting', (tester) async {
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final h = _harness(tester, size, scale);
        final repository = ZyraRequestCompatibilityRepository(
          canAct: () => true,
        );
        for (final id in [37, 54, 64]) {
          final qid = 'ch3_q$id';
          final category = chapter3Categories.firstWhere(
            (c) => c.questions.any((q) => q.id == qid),
          );
          final question = category.questions.firstWhere((q) => q.id == qid);
          await _mount(
            h,
            repository,
            CompatibilityEditorKind.trafficLights,
            'partner-$qid-$setting',
          );
          await _tapVisible(h, 'edit-preferences-${category.id}');
          await _tapVisible(h, 'edit-lights-${question.responseKey}');
          final renderer = tester.widget<TrafficLightQuestionScreen>(
            find.byType(TrafficLightQuestionScreen),
          );
          expect(find.text(question.prompt), findsWidgets);
          expect(renderer.options, question.options);
          expect(renderer.initialValues, isEmpty);
          await _record(h, '${qid}_partner_$setting', audit: true);
          for (final option in question.options) {
            final light = _key('preference_${option}_yellow');
            await tester.ensureVisible(light);
            await h.flush();
            expect(
              light.hitTestable(),
              findsOneWidget,
              reason: '$qid: $option',
            );
          }
          await _record(h, '${qid}_partner_end_$setting', audit: true);
          await tester.binding.handlePopRoute();
          await h.flush();
          await tester.binding.handlePopRoute();
          await h.flush();
        }
      });
    }
  }
}
