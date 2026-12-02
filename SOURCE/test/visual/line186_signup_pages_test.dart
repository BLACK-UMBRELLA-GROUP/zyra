// LOCK52 §11: real shared signup presenter, scoped page/frame and route proof.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_signup_preview.dart';
import 'package:zyra/dev/zyra_signup_preview_controller.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/theme/zyra_text.dart';

import 'baseline_capture_support.dart';

const _capture = bool.fromEnvironment('ZYRA_LINE186_CAPTURE');
const _nameCaptureOnly = bool.fromEnvironment('ZYRA_LINE186_NAME_CAPTURE_ONLY');
const _evidence = '../PRODUCT/APPROVED/DESIGN_RULES/BUILT/LINE186/signup';
Finder _key(String key) => find.byKey(ValueKey(key));

void main() {
  setUpAll(() => baselineSetUp(evidenceRoot: null));
  tearDownAll(baselineTearDown);

  Future<BaselineHarness> mount(
    WidgetTester tester,
    ZyraSignupPreviewController c, {
    Size size = const Size(430, 932),
    double scale = 1,
    VoidCallback? onPause,
  }) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final h = BaselineHarness(
      tester,
      group: 'line186_signup',
      logicalSize: size,
      textScale: scale,
      safePadding: size.height < 700
          ? const EdgeInsets.only(top: 20)
          : const EdgeInsets.only(top: 59, bottom: 34),
      reduceMotion: true,
    );
    await h.mountPresentation(
      checkpoint: ZyraPreviewNavigationCheckpoint(
        guardian: false,
        model: ViewRequestDraftModel(capacity: 3).snapshot(),
        tab: 0,
        pages: const [],
      ),
      child: Scaffold(
        body: ZyraSignupPreview(
          controller: c,
          canAct: () => true,
          preferencesBuilder: (_) => const SizedBox.shrink(),
          onPause: onPause ?? () {},
          onEnter: () {},
          onShareCode: () {},
          ownCode: '',
          samplePhotos: const [],
        ),
      ),
    );
    return h;
  }

  Future<void> capture(
    WidgetTester tester,
    String name,
    Map<String, Object?> measurements,
  ) async {
    if (!_capture || (_nameCaptureOnly && !name.startsWith('dr21'))) return;
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      _key('zyra-founder-baseline-boundary'),
    );
    final before = debugDisableShadows;
    debugDisableShadows = false;
    try {
      void repaint(RenderObject object) {
        object.markNeedsPaint();
        object.visitChildren(repaint);
      }

      repaint(boundary);
      await tester.pump(const Duration(milliseconds: 2600));
      await tester.runAsync(() async {
        final raster = await boundary.toImage(pixelRatio: 3);
        try {
          final bytes = (await raster.toByteData(
            format: ui.ImageByteFormat.png,
          ))!.buffer.asUint8List();
          final file = File('$_evidence/screens/$name.png');
          await file.parent.create(recursive: true);
          await file.writeAsBytes(bytes);
          final master = File(
            '../PRODUCT/APPROVED/DESIGN_RULES/MASTERS/$name.png',
          );
          if (master.existsSync()) {
            final expected = img.decodePng(await master.readAsBytes())!;
            final actual = img.decodePng(bytes)!;
            final pair = img.Image(
              width: expected.width * 2,
              height: expected.height,
            );
            img.compositeImage(pair, expected);
            img.compositeImage(pair, actual, dstX: expected.width);
            final comparison = File('$_evidence/comparisons/$name.png');
            await comparison.parent.create(recursive: true);
            await comparison.writeAsBytes(img.encodePng(pair));
          }
          await File('$_evidence/screens/$name.json').writeAsString(
            const JsonEncoder.withIndent('  ').convert(measurements),
          );
        } finally {
          raster.dispose();
        }
      });
    } finally {
      debugDisableShadows = before;
    }
  }

  for (final scale in [1.0, ZyraText.maximumTextScale]) {
    for (final size in [const Size(430, 932), const Size(375, 667)]) {
      final label =
          '${size.width.toInt()}x${size.height.toInt()}_text${scale.toStringAsFixed(4)}';
      testWidgets('LOCK52 signup aligned frames, real quiet routes $label', (
        tester,
      ) async {
        final c = ZyraSignupPreviewController();
        addTearDown(c.dispose);
        c.setStep(ZyraSignupStep.name);
        final h = await mount(tester, c, size: size, scale: scale);
        expect(find.text('0/30'), findsOneWidget);
        expect(find.text('0/40'), findsOneWidget);
        final nameTop = tester.getTopLeft(find.text('Your name')).dy;
        final card = find
            .ancestor(
              of: find.text('Your name'),
              matching: find.byType(Container),
            )
            .first;
        final frame = tester.getRect(card);
        final button = tester.getRect(_key('signup_continue'));
        expect(tester.takeException(), isNull);
        await capture(
          tester,
          scale == 1 && size.width == 430 ? 'dr21_signup__name' : 'dr21_$label',
          {
            'titleTop': nameTop,
            'card': frame.toString(),
            'button': button.toString(),
            'scale':
                MediaQuery.textScalerOf(
                  tester.element(find.text('Your name')),
                ).scale(17) /
                17,
          },
        );
        c.setGender('male');
        c.setStep(ZyraSignupStep.gender);
        await tester.pumpAndSettle();
        expect(
          tester.getTopLeft(find.text('Gender')).dy,
          closeTo(nameTop, .01),
        );
        expect(find.text('✓ CHOSEN'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await capture(
          tester,
          scale == 1 && size.width == 430
              ? 'dr22_signup__gender'
              : 'dr22_$label',
          {'titleTop': tester.getTopLeft(find.text('Gender')).dy},
        );
        await h.tap('signup_gender_female');
        await tester.pumpAndSettle();
        expect(c.gender, 'female');
        expect(find.text('✓ CHOSEN'), findsOneWidget);
        c.setStep(ZyraSignupStep.recovery);
        await tester.pumpAndSettle();
        expect(
          tester.getTopLeft(find.text('Can’t sign in?')).dy,
          closeTo(nameTop, .01),
        );
        expect(_key('signup_progress'), findsNothing);
        expect(_key('signup_skip'), findsNothing);
        if (scale == 1 || size.height >= 700) {
          expect(tester.getRect(_key('signup_recovery_contact')), button);
        } else {
          expect(
            tester.getBottomRight(_key('signup_recovery_contact')).dy,
            size.height - 34,
          );
        }
        expect(tester.takeException(), isNull);
        await capture(
          tester,
          scale == 1 && size.width == 430
              ? 'dr24_signup__cant_sign_in'
              : 'dr24_$label',
          {'titleTop': tester.getTopLeft(find.text('Can’t sign in?')).dy},
        );
        await h.tap('signup_recovery_contact');
        await tester.pumpAndSettle();
        expect(
          find.text('Opens the support form — no sign-in needed'),
          findsOneWidget,
        );
        expect(c.hasAccount, isFalse);
        expect(c.step, ZyraSignupStep.recovery);
        await h.tap('signup_back');
        await tester.pumpAndSettle();
        expect(c.step, ZyraSignupStep.welcome);
        ScaffoldMessenger.of(
          tester.element(_key('signup_welcome')),
        ).clearSnackBars();
        await tester.pump(const Duration(seconds: 5));
        c.setStep(ZyraSignupStep.accountReady);
        await tester.pumpAndSettle();
        expect(tester.widget(_key('signup_look_around')), isA<TextButton>());
        expect(
          tester.getTopLeft(_key('signup_look_around')).dy,
          greaterThan(tester.getBottomRight(_key('signup_finish_setup')).dy),
        );
        expect(tester.takeException(), isNull);
        await capture(
          tester,
          scale == 1 && size.width == 430
              ? 'dr23_signup__welcome'
              : 'dr23_$label',
          {},
        );
      });
    }
  }

  for (final size in [const Size(430, 932), const Size(375, 667)]) {
    testWidgets('LOCK52 all affected signup frames at text cap $size', (
      tester,
    ) async {
      for (final step in [
        ZyraSignupStep.role,
        ZyraSignupStep.name,
        ZyraSignupStep.dateOfBirth,
        ZyraSignupStep.gender,
        ZyraSignupStep.location,
        ZyraSignupStep.nationality,
        ZyraSignupStep.ethnicity,
        ZyraSignupStep.photos,
        ZyraSignupStep.relationship,
        ZyraSignupStep.addSeeker,
        ZyraSignupStep.verify,
        ZyraSignupStep.membership,
        ZyraSignupStep.accountReady,
        ZyraSignupStep.aboutYou,
        ZyraSignupStep.addGuardian,
        ZyraSignupStep.allSet,
      ]) {
        final c = ZyraSignupPreviewController();
        c.seedSetup(
          guardian:
              step == ZyraSignupStep.relationship ||
              step == ZyraSignupStep.addSeeker,
          verified: true,
        );
        c.setStep(step);
        await mount(tester, c, size: size, scale: ZyraText.maximumTextScale);
        expect(tester.takeException(), isNull, reason: step.name);
        final action = switch (step) {
          ZyraSignupStep.membership => 'signup_membership_checkout',
          ZyraSignupStep.accountReady => 'signup_finish_setup',
          ZyraSignupStep.verify => 'signup_verify_now',
          ZyraSignupStep.allSet => 'signup_enter',
          _ => 'signup_continue',
        };
        await tester.ensureVisible(_key(action));
        await tester.pumpAndSettle();
        expect(_key(action).hitTestable(), findsOneWidget, reason: step.name);
        expect(tester.takeException(), isNull, reason: step.name);
        await tester.pumpWidget(const SizedBox.shrink());
        c.dispose();
      }
    });
  }

  testWidgets('LOCK52 later actions follow main button for both real steps', (
    tester,
  ) async {
    final c = ZyraSignupPreviewController();
    addTearDown(c.dispose);
    c.setGuardian(true);
    c.setStep(ZyraSignupStep.addSeeker);
    await mount(tester, c);
    expect(
      tester.getTopLeft(_key('signup_seeker_later')).dy,
      greaterThanOrEqualTo(tester.getBottomRight(_key('signup_continue')).dy),
    );
    await tester.tap(_key('signup_seeker_later'));
    await tester.pumpAndSettle();
    expect(c.step, ZyraSignupStep.verify);
    expect(
      tester.getTopLeft(_key('signup_verify_later')).dy,
      greaterThanOrEqualTo(tester.getBottomRight(_key('signup_verify_now')).dy),
    );
    await tester.tap(_key('signup_verify_later'));
    await tester.pumpAndSettle();
    expect(c.verificationDeferred, isTrue);
    expect(c.verified, isFalse);
    expect(
      find.byKey(const ValueKey('signup_verify_deferred_message')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
