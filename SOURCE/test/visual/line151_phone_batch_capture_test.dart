// Phone batch 1: real admitted preview routes, bundled photos and fonts.
// The root first-frame test and real iPhone cold-start proof are separate.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_draft_compatibility_presentation.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/theme/zyra_colors.dart';
import 'package:zyra/widgets/zyra_profile_details_page.dart';

import '../support/zyra_rendered_text_contrast.dart';
import 'baseline_capture_support.dart';

const _output = String.fromEnvironment(
  'ZYRA_LINE151_OUTPUT',
  defaultValue: 'build/line151',
);
const _capture = bool.fromEnvironment('ZYRA_LINE151_CAPTURE');
Finder _key(String id) => find.byKey(ValueKey(id));

ZyraPreviewNavigationCheckpoint _checkpoint(
  String page, {
  bool basic = false,
  int balance = 1,
}) => ZyraPreviewNavigationCheckpoint(
  guardian: false,
  model: ViewRequestDraftModel(capacity: basic ? 1 : 3).snapshot(),
  tab: 0,
  pages: page.isEmpty ? const [] : [page],
  personId: 'draft-sara',
  seekerMembership: basic ? 'Seeker Basic' : 'Seeker One',
  compatibilityBalance: balance,
);

Map<String, double> _rect(Rect rect) => {
  'left': rect.left,
  'top': rect.top,
  'width': rect.width,
  'height': rect.height,
};

void _expectContainerToken(WidgetTester tester, Finder finder) {
  expect(finder, findsOneWidget);
  final decoration = tester.widget<Container>(finder).decoration;
  expect(decoration, isA<BoxDecoration>());
  expect((decoration! as BoxDecoration).color, ZyraColors.cardSurface);
}

void _expectLockedTokens(WidgetTester tester) {
  _expectContainerToken(tester, _key('draft_compatibility_card'));
  final card = tester.widget<Container>(_key('draft_compatibility_card'));
  expect((card.decoration! as BoxDecoration).boxShadow, ZyraColors.cardShadows);
  for (final label in [
    'Overall + 12 areas',
    'Uses 1 Unlock',
    'Stays open for Sara',
  ]) {
    final fact = find
        .ancestor(of: find.text(label), matching: find.byType(Container))
        .first;
    _expectContainerToken(tester, fact);
  }
}

void _expectRevealedTokens(WidgetTester tester) {
  final readerSurface = tester.widget<DecoratedBox>(
    find
        .descendant(
          of: _key('draft_compatibility_score_reader'),
          matching: find.byType(DecoratedBox),
        )
        .first,
  );
  final decoration = readerSurface.decoration as BoxDecoration;
  expect(decoration.color, ZyraColors.cardSurface);
  expect(decoration.boxShadow, ZyraColors.cardShadows);
  _expectContainerToken(tester, _key('draft_compatibility_guardian'));
  _expectContainerToken(tester, _key('draft_compatibility_strongest_areas'));
}

Future<void> _frame(BaselineHarness h, String name) async {
  final tester = h.tester;
  final previousShadows = debugDisableShadows;
  try {
    debugDisableShadows = false;
    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pumpAndSettle();
    await h.prepareRasterFrame();
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      _key('zyra-founder-baseline-boundary'),
    );
    // Revealing mounts a fresh lazy PageView and its two photo images. Use
    // the existing corpus driver's real-image readiness step inside the
    // auditor's unchanged source-scene preparation boundary as well.
    final result = await auditZyraRenderedText(
      tester,
      boundary,
      prepareBeforeCapture: h.prepareRasterFrame,
    );
    final geometry = <String, Object?>{};
    for (final id in [
      'draft_compatibility_card',
      'draft_compatibility_actions',
      'draft_compatibility_split_pill',
      'draft_compatibility_reveal',
      'draft_compatibility_locked_halo',
      'draft_compatibility_score_reader',
      'draft_compatibility_guardian',
      'draft_compatibility_strongest_areas',
      'profile-detail-main-guardian-row',
      'profile-detail-compatibility-row',
    ]) {
      final finder = _key(id);
      if (finder.evaluate().length == 1) {
        geometry[id] = _rect(tester.getRect(finder));
      }
    }
    final title = find.text('Compatibility score');
    if (title.evaluate().length == 1) {
      geometry['page_title'] = _rect(tester.getRect(title));
    }
    await tester.runAsync(() async {
      final report = File('$_output/audit/$name.json');
      await report.parent.create(recursive: true);
      await report.writeAsString(
        jsonEncode({
          'name': name,
          'source': 'Actual admitted Founder preview shell route',
          'logical_size': [h.logicalSize.width, h.logicalSize.height],
          'device_pixel_ratio': h.devicePixelRatio,
          'text_scale': h.textScale,
          'pages': h.latest.pages,
          'plan': h.latest.seekerMembership,
          'geometry': geometry,
          'audit': result.toJson(),
        }),
      );
    });
    expect(result.failures, isEmpty, reason: '$name ${result.failures}');
    expect(result.runs, greaterThan(0), reason: '$name must measure text');
    expect(result.paintedPixels, greaterThan(0));
    if (_capture) {
      // Raster probes restore their original scene. Repaint it before saving.
      void repaint(RenderObject node) {
        node.visitChildren(repaint);
        node.markNeedsPaint();
      }

      repaint(boundary);
      await tester.pump();
      await h.capture(
        'phone_batch_1',
        name,
        'settled',
        'Actual admitted shell route; strict rendered-text audit, real shadows, bundled stand-in photos.',
        fileName: '$name.png',
      );
    }
  } finally {
    debugDisableShadows = previousShadows;
  }
}

Future<void> _allVisibleText(BaselineHarness h, String name) async {
  await _frame(h, name);
  final scrollables = h.tester.stateList<ScrollableState>(
    find
        .byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              (widget.axisDirection == AxisDirection.down ||
                  widget.axisDirection == AxisDirection.up),
        )
        .hitTestable(),
  );
  var scroller = 0;
  for (final scrollable in scrollables.toList(growable: false)) {
    final position = scrollable.position;
    if (position.maxScrollExtent <= .5) continue;
    final original = position.pixels;
    final increment = position.viewportDimension * .7;
    expect(increment, greaterThan(0));
    var step = 0;
    while (position.pixels < position.maxScrollExtent - .5 && step < 30) {
      position.jumpTo(
        (position.pixels + increment).clamp(0, position.maxScrollExtent),
      );
      await h.tester.pumpAndSettle();
      await _frame(h, '${name}_scroll${scroller}_$step');
      step++;
    }
    expect(
      position.pixels,
      closeTo(position.maxScrollExtent, .5),
      reason: '$name must reach the end of every vertical reading area',
    );
    position.jumpTo(original);
    await h.tester.pumpAndSettle();
    scroller++;
  }
}

void main() {
  setUpAll(() => baselineSetUp(evidenceRoot: null));
  tearDownAll(baselineTearDown);

  for (final (size, scale) in [
    (const Size(430, 932), 1.0),
    (const Size(375, 667), 1.3),
    (const Size(375, 667), 1.0),
    (const Size(430, 932), 1.3),
  ]) {
    final suffix = '${size.width.toInt()}_${(scale * 10).round()}';
    BaselineHarness harness(WidgetTester tester) {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      return BaselineHarness(
        tester,
        group: 'line151_$suffix',
        logicalSize: size,
        textScale: scale,
        safePadding: size.width == 375
            ? const EdgeInsets.only(top: 20)
            : const EdgeInsets.only(top: 59, bottom: 34),
        flatOutput: true,
        reduceMotion: true,
        outputRoot: '$_output/screens',
        evidenceRoot: '$_output/screens',
      );
    }

    testWidgets('PF4 and PF6 actual x01 x01b ct01 at $suffix', (tester) async {
      final h = harness(tester);
      await h.mount(checkpoint: _checkpoint('compatibility'));
      h.assertPage('compatibility');
      expect(find.text('READY TO REVEAL'), findsOneWidget);
      expect(find.text('+ 6 more areas'), findsOneWidget);
      expect(find.text('Overall + 12 areas'), findsOneWidget);
      expect(find.textContaining('%'), findsNothing);
      _expectLockedTokens(tester);
      await _allVisibleText(h, 'x01_$suffix');

      await h.tap('draft_compatibility_reveal');
      final presentation = tester.widget<ZyraDraftCompatibilityPresentation>(
        find.byType(ZyraDraftCompatibilityPresentation),
      );
      expect(presentation.revealed, isTrue);
      expect(presentation.balance, 0);
      expect(find.text('OVERALL COMPATIBILITY'), findsOneWidget);
      for (final name in ['Y. Ahmed', 'K. Ahmed', 'O. Ahmed']) {
        expect(find.text(name), findsOneWidget);
      }
      expect(find.textContaining('Demo'), findsNothing);
      expect(find.textContaining('Sample'), findsNothing);
      _expectRevealedTokens(tester);
      await _allVisibleText(h, 'ct01_$suffix');

      await h.mount(
        checkpoint: _checkpoint('compatibility', basic: true, balance: 0),
        initialSeekerBasic: true,
      );
      // Initial role setup restores the admitted sample wallet. Select the
      // named zero fixture through its existing guarded control, as x01b's
      // established LOCK22 fixture does; a checkpoint is not wallet authority.
      await h.controls();
      await h.tap('draft_compatibility_unlock_0');
      await h.closeControls();
      h.assertPage('compatibility');
      expect(
        tester
            .widget<ZyraDraftCompatibilityPresentation>(
              find.byType(ZyraDraftCompatibilityPresentation),
            )
            .balance,
        0,
      );
      expect(
        tester
            .widget<FilledButton>(_key('draft_compatibility_reveal'))
            .onPressed,
        isNull,
      );
      expect(find.textContaining('%'), findsNothing);
      _expectLockedTokens(tester);
      await _allVisibleText(h, 'x01b_$suffix');
      expect(tester.takeException(), isNull);
    });

    // The two master-sized extremes cover the changed shared rows. Ordinary
    // PF5 tests separately retain photo and compatibility action checks.
    if ((size.width == 430 && scale == 1) ||
        (size.width == 375 && scale == 1.3)) {
      testWidgets('PF5 actual Profiles and full profile rows at $suffix', (
        tester,
      ) async {
        final h = harness(tester);
        for (final page in ['', 'profile']) {
          await h.mount(checkpoint: _checkpoint(page));
          expect(find.byType(ZyraProfileDetailsPage), findsOneWidget);
          expect(_key('profile-detail-main-guardian-row'), findsOneWidget);
          expect(_key('profile-detail-compatibility-row'), findsOneWidget);
          expect(find.text('Verified'), findsNothing);
          await _allVisibleText(
            h,
            '${page.isEmpty ? 'profiles_rows' : 'full_profile_rows'}_$suffix',
          );
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
