// PF-1/PF-3: actual app-root paint and current eight-page catalogue geometry.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_draft_compatibility_store_presentation.dart';
import 'package:zyra/main.dart' show ZyraApp;
import 'package:zyra/screens/welcome_screen.dart';
import 'package:zyra/services/zyra_app_lock.dart';
import 'package:zyra/services/zyra_developer_access.dart';
import 'package:zyra/theme/zyra_colors.dart';
import 'package:zyra/theme/zyra_text.dart';

const _capture = bool.fromEnvironment('ZYRA_LINE151_CAPTURE');
const _root = 'build/line151/launch_store';
const _boundary = ValueKey('line151-actual-root');
Finder _key(String id) => find.byKey(ValueKey(id));

Future<void> _expectIvoryRaster(WidgetTester t, String name) async {
  final boundary = t.renderObject<RenderRepaintBoundary>(find.byKey(_boundary));
  await t.runAsync(() async {
    final raster = await boundary.toImage(pixelRatio: 1);
    try {
      final data = await raster.toByteData(format: ui.ImageByteFormat.rawRgba);
      final bytes = data!.buffer.asUint8List();
      int? mismatch;
      for (var i = 0; i < bytes.length; i += 4) {
        if (bytes[i] != 251 ||
            bytes[i + 1] != 247 ||
            bytes[i + 2] != 240 ||
            bytes[i + 3] != 255) {
          mismatch = i ~/ 4;
          break;
        }
      }
      expect(
        mismatch,
        isNull,
        reason: '$name must be solid #FBF7F0; first different pixel $mismatch',
      );
      if (_capture) {
        final png = await raster.toByteData(format: ui.ImageByteFormat.png);
        final file = File('$_root/$name.png');
        file.parent.createSync(recursive: true);
        file.writeAsBytesSync(png!.buffer.asUint8List());
      }
    } finally {
      raster.dispose();
    }
  });
}

void main() {
  setUp(() {
    ZyraText.useTestFontStubs = true;
    ZyraDeveloperAccess.resetAuthorizationForTesting();
    ZyraAppLock.instance.clearForSignOut();
    ZyraColors.restoreCurrentAppPalette();
  });
  tearDown(() {
    ZyraAppLock.instance.handleLifecycle(AppLifecycleState.resumed);
    ZyraText.useTestFontStubs = false;
    ZyraDeveloperAccess.resetAuthorizationForTesting();
  });

  test('native iOS and Android launch canvases use approved plain ivory', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final generator = pubspec
        .split('flutter_native_splash:\n')
        .last
        .split('\n# For information')
        .first;
    expect(generator, contains('color: "#FBF7F0"'));
    expect(generator, contains('color_dark: "#FBF7F0"'));
    expect(
      RegExp(r'^\s+image(?:_dark)?:', multiLine: true).hasMatch(generator),
      isFalse,
    );
    final ios = File(
      'ios/Runner/Base.lproj/LaunchScreen.storyboard',
    ).readAsStringSync();
    expect(ios, isNot(contains('<imageView')));
    expect(ios, isNot(contains('<label')));
    final channels = RegExp(
      r'<color key="backgroundColor" red="([0-9.]+)" green="([0-9.]+)" blue="([0-9.]+)" alpha="1"',
    ).firstMatch(ios)!;
    for (final (index, expected) in [(1, 251), (2, 247), (3, 240)]) {
      expect(double.parse(channels[index]!) * 255, closeTo(expected, .00001));
    }
    final colors = File(
      'android/app/src/main/res/values/colors.xml',
    ).readAsStringSync();
    expect(colors, contains('<color name="zyra_launch_ivory">#FBF7F0</color>'));
    for (final drawable in ['drawable', 'drawable-v21']) {
      final launch = File(
        'android/app/src/main/res/$drawable/launch_background.xml',
      ).readAsStringSync();
      expect(launch, contains('@color/zyra_launch_ivory'));
      expect(launch, isNot(contains('<bitmap')));
    }
    for (final values in [
      'values',
      'values-night',
      'values-v31',
      'values-night-v31',
    ]) {
      final styles = File(
        'android/app/src/main/res/$values/styles.xml',
      ).readAsStringSync();
      expect(
        styles,
        contains(
          '<item name="android:windowBackground">@color/zyra_launch_ivory</item>',
        ),
      );
      if (values.endsWith('v31')) {
        expect(
          styles,
          contains(
            '<item name="android:windowSplashScreenBackground">@color/zyra_launch_ivory</item>',
          ),
        );
        expect(
          styles,
          contains(
            '<item name="android:windowSplashScreenAnimatedIcon">@android:color/transparent</item>',
          ),
        );
      }
    }
  });

  testWidgets('genuine ZyraApp first raster and inactive cover have no text', (
    t,
  ) async {
    t.view.physicalSize = const Size(375, 667);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(const RepaintBoundary(key: _boundary, child: ZyraApp()));
    expect(_key('zyra-first-frame-ivory'), findsOneWidget);
    await _expectIvoryRaster(t, 'pf1_first_root_frame');
    await t.pump();
    expect(_key('zyra-first-frame-ivory'), findsNothing);
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('Connecting Through Trust'), findsOneWidget);
    expect(t.takeException(), isNull);

    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pump();
    final cover = _key('zyra-switcher-ivory');
    expect(cover, findsOneWidget);
    expect(
      find.descendant(of: cover, matching: find.byType(Text)),
      findsNothing,
    );
    expect(find.byType(WelcomeScreen), findsOneWidget);
    await _expectIvoryRaster(t, 'pf1_inactive_root_snapshot');
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    expect(cover, findsNothing);
    expect(find.byType(WelcomeScreen), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump();
    expect(t.takeException(), isNull);
  });

  for (final width in [375.0, 430.0]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('all eight included pages keep height at $width scale $scale', (
        t,
      ) async {
        t.view.physicalSize = Size(width, 932);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        await t.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: MediaQuery(
                data: MediaQueryData(
                  size: Size(width, 932),
                  textScaler: TextScaler.linear(scale),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(20),
                  child: ZyraDraftCompatibilityStorePresentation(balance: 1),
                ),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        final row = _key('draft_compatibility_store_preview');
        final initial = t.getSize(row).height;
        final heights = <double>[];
        for (var page = 0; page < 8; page++) {
          expect(find.text('${page + 1} / 8'), findsOneWidget);
          heights.add(t.getSize(row).height);
          expect(heights.last, closeTo(initial, .001));
          if (page < 7) {
            final next = _key('draft_compatibility_store_preview_next');
            await t.ensureVisible(next);
            await t.tap(next);
            await t.pump(const Duration(milliseconds: 80));
            expect(
              t.getSize(row).height,
              closeTo(initial, .001),
              reason: 'Mid-swipe geometry stays fixed',
            );
            await t.pumpAndSettle();
          }
          expect(t.takeException(), isNull);
        }
        if (_capture) {
          final file = File(
            '$_root/pf3_${width.toInt()}_${scale.toString().replaceAll('.', '_')}.json',
          );
          file.parent.createSync(recursive: true);
          file.writeAsStringSync(
            '${jsonEncode({'width': width, 'text_scale': scale, 'heights': heights})}\n',
          );
        }
        await t.pumpWidget(const SizedBox.shrink());
        await t.pump();
      });
    }
  }
}
