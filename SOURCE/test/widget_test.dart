// LOCK 14 V5: APP_COLOURS/RECORD/APP_COLOURS_SPEC_CURRENT_VERSION_V5.md.
// Masters: APP_COLOURS/MASTERS/c11_app_icon_1024.png and c12_splash.png.
// REPLACED 2026-08-01.
//
// This file was still the stock `flutter create` counter template. It
// pumped `const MyApp()` — a class this project has never had, the root
// widget being `ZyraApp` — and asserted a counter incrementing from 0 to
// 1, a screen that has never existed either.
//
// It therefore did not compile, which made `flutter analyze` exit
// non-zero, which meant `flutter analyze && ./run.sh` silently never
// reached ./run.sh. A broken test file was presenting as "the app won't
// start". Scaffolding debris with a real cost.
//
// What replaces it is deliberately NOT a widget test. Pumping ZyraApp
// starts the session router, which reads Supabase — no test harness for
// that exists yet, and a test that needs the network is a test that gets
// deleted the first time it goes red. These are pure assertions over the
// colour system instead: no async, no IO, deterministic.
//
// They guard the Founder's 2026-08-20 direction that ZYRA has one shared
// background theme. Gender remains account data, but no longer selects a
// blue or pink presentation layer. Founder direction 2026-08-24 changed the
// current shared default from ZYRA Purple to Midnight Plum.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'dart:io';

import 'package:zyra/theme/zyra_colors.dart';

void main() {
  group('ZyraColors unified background', () {
    setUp(() => ZyraColors.restoreAppPalette(null));
    test('every gender resolves to the same ZYRA gradient', () {
      for (final gender in ['female', 'male', null, '', 'Female']) {
        expect(ZyraColors.genderGradient(gender), ZyraColors.brandGradient);
      }
    });

    test('every onboarding variant resolves to the same ZYRA gradient', () {
      for (final variant in ZyraBackgroundVariant.values) {
        expect(ZyraColors.backgroundFor(variant), ZyraColors.brandGradient);
      }
    });

    test('the unified gradient uses the locked Ivory endpoints', () {
      final gradient = ZyraColors.brandGradient;
      expect(ZyraColors.currentDefaultPalette, ZyraDevPalette.ivory);
      expect(gradient.colors.first, const Color(0xFFFBF7F0));
      expect(gradient.colors.last, const Color(0xFFEEE6D8));
      expect(gradient.begin, const Alignment(-0.173648, -0.984808));
      expect(gradient.end, const Alignment(0.173648, 0.984808));
    });

    test(
      'retired palette values resolve to Ivory without deleting member choices',
      () {
        ZyraColors.restoreAppPalette('midnightPlum');
        expect(ZyraColors.brandGradient.colors, [
          ZyraColors.ivoryTop,
          ZyraColors.ivoryBottom,
        ]);
        // Unrelated member choices remain opt-in, not silently erased.
        ZyraColors.restoreAppPalette('deepEmerald');
        expect(ZyraColors.devPalette, ZyraDevPalette.ivory);
        ZyraColors.restoreAppPalette(null);
      },
    );

    test('every bottom sheet and popup shares the locked Ivory surface', () {
      expect(ZyraColors.confirmSheetSurface, const Color(0xFFF7F2EA));
      expect(ZyraColors.modalSheetSurface, ZyraColors.confirmSheetSurface);
      expect(ZyraColors.sheetSurface, ZyraColors.modalSheetSurface);
      expect(ZyraColors.waliSheetBg, ZyraColors.modalSheetSurface);
      expect(ZyraColors.sheetGradient.colors, [
        ZyraColors.modalSheetSurface,
        ZyraColors.modalSheetSurface,
      ]);
      expect(ZyraColors.toastSurface, ZyraColors.modalSheetSurface);
      expect(ZyraColors.menuSurface.r, ZyraColors.modalSheetSurface.r);
      expect(ZyraColors.modalSheetSurface.a, 1);
    });

    // Q21 / LOCK 14 V6: only the small-text ink must pass 4.5:1.
    test('foreground, gold and action text retain readable dark contrast', () {
      expect(ZyraColors.dangerText, const Color(0xFFAC453E));
      expect(ZyraColors.destructive, const Color(0xFFB84A42));
      double contrast(Color a, Color b) {
        final x = a.computeLuminance();
        final y = b.computeLuminance();
        return ((x > y ? x : y) + .05) / ((x < y ? x : y) + .05);
      }

      for (final canvas in [
        ...ZyraColors.brandGradient.colors,
        ZyraColors.modalSheetSurface,
      ]) {
        for (final ink in [
          ZyraColors.foreground,
          ZyraColors.foregroundBody,
          ZyraColors.foregroundSecondary,
          ZyraColors.goldText,
          ZyraColors.dangerText,
        ]) {
          expect(
            contrast(Color.alphaBlend(ink, canvas), canvas),
            greaterThanOrEqualTo(4.5),
            reason: '$ink on $canvas must retain text contrast',
          );
        }
      }
      expect(
        contrast(ZyraColors.onAction, ZyraColors.actionFill),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('native launch and adaptive icon use the locked Ivory endpoint', () {
      final config = File('pubspec.yaml').readAsStringSync();
      expect(config, contains('adaptive_icon_background: "#FBF7F0"'));
      expect(config, contains('flutter_native_splash:\n  color: "#FBF7F0"'));
      expect(config, contains('android_12:\n    color: "#FBF7F0"'));
    });
  });
}
