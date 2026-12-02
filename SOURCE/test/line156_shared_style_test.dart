import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/models/seeker_profile.dart';
import 'package:zyra/theme/zyra_button_style.dart';
import 'package:zyra/theme/zyra_colors.dart';
import 'package:zyra/theme/zyra_text.dart';
import 'package:zyra/widgets/zyra_one_pill.dart';
import 'package:zyra/widgets/zyra_floating_surface.dart';
import 'package:zyra/widgets/zyra_profile_details_page.dart';
import 'package:zyra/widgets/zyra_profiles_components.dart';

const _person = SeekerProfile(
  id: 'line156-person',
  firstName: 'Amira',
  surnameLine: 'Rahman',
  age: 28,
  city: 'Manchester',
  gender: 'female',
  photos: [],
  seekerPlan: ZyraPlan.one,
  publicNationality: 'British',
  publicEthnicity: 'Arab',
  mainGuardianRelationship: 'Father',
);

void main() {
  setUp(() => ZyraText.useTestFontStubs = true);
  tearDown(() => ZyraText.useTestFontStubs = false);

  test('PF17 native styles retain geometry and opaque disabled espresso', () {
    final geometry = FilledButton.styleFrom(
      minimumSize: const Size(123, 52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      backgroundColor: ZyraColors.goldTextFill,
      disabledForegroundColor: Colors.transparent,
    );
    final style = ZyraButtonStyle.defaultStyle(geometry);
    for (final disabled in [false, true]) {
      final states = <WidgetState>{if (disabled) WidgetState.disabled};
      expect(
        style.backgroundColor!.resolve(states),
        ZyraColors.ivoryTop.withValues(alpha: disabled ? .5 : 1),
      );
      expect(style.foregroundColor!.resolve(states), ZyraColors.espresso);
      expect(
        style.side!.resolve(states)!.color,
        ZyraColors.journeyGold.withValues(alpha: disabled ? .35 : .7),
      );
      expect(style.side!.resolve(states)!.width, 1);
      expect(style.elevation!.resolve(states), 0);
      expect(style.minimumSize!.resolve(states), const Size(123, 52));
      expect(style.shape!.resolve(states), geometry.shape!.resolve(states));
      expect(style.padding!.resolve(states), geometry.padding!.resolve(states));
    }
    expect(ZyraButtonStyle.decoration(disabled: true).boxShadow, isEmpty);
    expect(ZyraButtonStyle.decoration().boxShadow, ZyraButtonStyle.shadows);
    expect(
      ZyraButtonStyle.defaultStyle(geometry, apply: false),
      same(geometry),
    );
  });

  for (final kind in ['TextButton', 'FilledButton']) {
    testWidgets('PF17 $kind paints flat ivory and one disabled fill layer', (
      tester,
    ) async {
      const boundaryKey = ValueKey('line156-native-paint');
      const buttonKey = ValueKey('line156-native-button');
      int? enabledInkPixels;
      for (final enabled in [true, false]) {
        final style = ZyraButtonStyle.defaultStyle(
          TextButton.styleFrom(
            fixedSize: const Size(300, 52),
            padding: EdgeInsets.zero,
            shape: const StadiumBorder(),
            textStyle: const TextStyle(fontFamily: 'Ahem', fontSize: 16),
          ),
        );
        final action = enabled ? () {} : null;
        final button = kind == 'TextButton'
            ? TextButton(
                key: buttonKey,
                style: style,
                onPressed: action,
                child: const Text('Continue'),
              )
            : FilledButton(
                key: buttonKey,
                style: style,
                onPressed: action,
                child: const Text('Continue'),
              );
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              backgroundColor: Colors.white,
              body: Center(
                child: RepaintBoundary(
                  key: boundaryKey,
                  child: SizedBox(
                    width: 360,
                    height: 140,
                    child: ColoredBox(
                      color: Colors.white,
                      child: Center(
                        child: ZyraFloatingSurface(
                          gold: true,
                          radius: 999,
                          child: button,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        // Production premium wrappers delegate native shadow ownership. A
        // disabled wrapper must not retain a shadow of its own.
        final shadows = find.descendant(
          of: find.byKey(boundaryKey),
          matching: find.byWidgetPredicate((widget) {
            if (widget is! DecoratedBox) return false;
            final decoration = widget.decoration;
            return (decoration is BoxDecoration &&
                    (decoration.boxShadow?.isNotEmpty ?? false)) ||
                (decoration is ShapeDecoration &&
                    (decoration.shadows?.isNotEmpty ?? false));
          }),
        );
        expect(shadows, enabled ? findsOneWidget : findsNothing);
        final oldShadows = debugDisableShadows;
        debugDisableShadows = false;
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(boundaryKey),
        );
        void repaint(RenderObject object) {
          object.markNeedsPaint();
          object.visitChildren(repaint);
        }

        try {
          repaint(boundary);
          await tester.pump();
          await tester.runAsync(() async {
            final image = await boundary.toImage(pixelRatio: 1);
            try {
              final data = await image.toByteData(
                format: ui.ImageByteFormat.rawRgba,
              );
              final bytes = data!.buffer.asUint8List();
              final origin = boundary.localToGlobal(Offset.zero);
              final rect = tester.getRect(find.byKey(buttonKey)).shift(-origin);
              expect(rect.size, const Size(300, 52));
              final expected = enabled
                  ? ZyraColors.ivoryTop
                  : Color.alphaBlend(ZyraButtonStyle.fill(true), Colors.white);
              final expectedArgb = expected.toARGB32();
              final rgba = [
                (expectedArgb >> 16) & 255,
                (expectedArgb >> 8) & 255,
                expectedArgb & 255,
                255,
              ];
              // Top and bottom samples catch the inset crescent caused by a
              // shadow painted over the Material's otherwise correct fill.
              for (final x in [24, 45, 255, 276]) {
                for (final y in [9, 17, 35, 43]) {
                  final pixel =
                      ((rect.top + y).round() * image.width +
                          (rect.left + x).round()) *
                      4;
                  for (var channel = 0; channel < 4; channel++) {
                    expect(
                      bytes[pixel + channel],
                      closeTo(rgba[channel], 1),
                      reason: '$kind enabled=$enabled interior ($x,$y)',
                    );
                  }
                }
              }
              final paintedBorder = Color.alphaBlend(
                ZyraButtonStyle.border(!enabled).color,
                expected,
              ).toARGB32();
              final borderRgba = [
                (paintedBorder >> 16) & 255,
                (paintedBorder >> 8) & 255,
                paintedBorder & 255,
                255,
              ];
              // These points lie on the straight top stroke, away from the
              // rounded corners and text. This proves a visible single 60%
              // enabled / 30% disabled border after every paint layer.
              for (final x in [80, 150, 220]) {
                final edgePixel =
                    (rect.top.round() * image.width + (rect.left + x).round()) *
                    4;
                final innerPixel =
                    ((rect.top + 2).round() * image.width +
                        (rect.left + x).round()) *
                    4;
                for (var channel = 0; channel < 4; channel++) {
                  expect(
                    bytes[edgePixel + channel],
                    closeTo(borderRgba[channel], 2),
                    reason: '$kind enabled=$enabled top border at $x',
                  );
                  expect(
                    bytes[innerPixel + channel],
                    closeTo(rgba[channel], 1),
                    reason: '$kind enabled=$enabled inside 1pt border at $x',
                  );
                }
              }
              final label = tester
                  .getRect(find.text('Continue'))
                  .shift(-origin);
              var inkPixels = 0;
              final espresso = ZyraColors.espresso.toARGB32() & 0xffffff;
              for (var y = label.top.ceil(); y < label.bottom.floor(); y++) {
                for (var x = label.left.ceil(); x < label.right.floor(); x++) {
                  final pixel = (y * image.width + x) * 4;
                  final rgb =
                      (bytes[pixel] << 16) |
                      (bytes[pixel + 1] << 8) |
                      bytes[pixel + 2];
                  if (rgb == espresso && bytes[pixel + 3] == 255) inkPixels++;
                }
              }
              expect(inkPixels, greaterThan(10));
              if (enabled) {
                enabledInkPixels = inkPixels;
              } else {
                expect(
                  inkPixels,
                  enabledInkPixels,
                  reason: 'Disabling chrome must not fade the label.',
                );
              }
            } finally {
              image.dispose();
            }
          });
        } finally {
          debugDisableShadows = oldShadows;
        }
      }
    });
  }

  testWidgets(
    'PF17 disabled shared action fades only chrome and rejects taps',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 335,
              child: zyraProfilesPill(
                key: const ValueKey('line156-disabled'),
                label: 'Continue Journey',
                onTap: null,
                primary: true,
                defaultAppearance: true,
              ),
            ),
          ),
        ),
      );
      final ink = tester.widget<Ink>(find.byType(Ink));
      final material = tester.widget<Material>(
        find
            .ancestor(of: find.byType(Ink), matching: find.byType(Material))
            .first,
      );
      expect(material.color, ZyraColors.ivoryTop.withValues(alpha: .5));
      expect(
        ((ink.decoration! as BoxDecoration).border! as Border).top.color,
        ZyraColors.journeyGold.withValues(alpha: .35),
      );
      expect(
        tester.widget<Text>(find.text('Continue Journey')).style!.color,
        ZyraColors.espresso,
      );
      expect(
        tester
            .widget<InkWell>(find.byKey(const ValueKey('line156-disabled')))
            .onTap,
        isNull,
      );
      expect(
        find.ancestor(
          of: find.text('Continue Journey'),
          matching: find.byType(Opacity),
        ),
        findsNothing,
      );
      expect(
        tester.getSemantics(
          find.byWidgetPredicate(
            (widget) =>
                widget is Semantics &&
                widget.properties.label == 'Continue Journey',
          ),
        ),
        matchesSemantics(
          label: 'Continue Journey',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      semantics.dispose();
    },
  );

  for (final (width, height) in [(375.0, 812.0), (430.0, 932.0)]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets(
        'PF18 centered name and ONE $width @$scale; Network options',
        (tester) async {
          tester.view.physicalSize = Size(width, height);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          await tester.pumpWidget(
            MaterialApp(
              builder: (_, child) => MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(20),
                  child: ZyraProfileDetailsPage(
                    profile: _person,
                    locationLabel: 'TOWN',
                    showCompatibility: false,
                    mainGuardianDetail: false,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final name = tester.getRect(find.text('Amira Rahman'));
          final pill = tester.getRect(find.byType(ZyraOnePill));
          expect(pill.top - name.bottom, closeTo(7, .01));
          expect(pill.center.dx, closeTo(width / 2, .01));
          expect(name.center.dx, closeTo(width / 2, .01));
          expect(find.text('TOWN'), findsOneWidget);
          expect(find.text('LOCATION'), findsNothing);
          expect(find.text('Compatibility score'), findsNothing);
          expect(find.text('Walks every Journey with Amira'), findsNothing);
          expect(find.text('Main Guardian · Father'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  test('PF17 all native gold-filled button styles use the shared override', () {
    final violations = <String>[];
    final nativeStyle = RegExp(
      r'(?:FilledButton|OutlinedButton|TextButton|ElevatedButton)\.styleFrom\(',
    );
    final gold = RegExp(
      r'ZyraColors\.(?:goldTextFill|primaryAction|actionFill|journeyGold)',
    );
    for (final dir in ['lib/dev', 'lib/widgets', 'lib/screens']) {
      for (final file in Directory(
        dir,
      ).listSync(recursive: true).whereType<File>()) {
        if (!file.path.endsWith('.dart')) continue;
        final source = file.readAsStringSync();
        for (final style in nativeStyle.allMatches(source)) {
          final end = _endOfCall(source, style.end);
          final backgrounds = _arguments(
            source.substring(style.end, end),
          ).where((arg) => arg.trimLeft().startsWith('backgroundColor:'));
          if (!backgrounds.any(
            (arg) => gold.hasMatch(arg) && !arg.contains('.withValues('),
          )) {
            continue;
          }
          final context = source.substring(
            (style.start - 80).clamp(0, source.length),
            style.start,
          );
          if (!context.contains('ZyraButtonStyle.defaultStyle') &&
              !context.contains('ZyraButtonStyle.main') &&
              !context.contains('ZyraButtonStyle.inCard')) {
            violations.add(
              '${file.path}:${source.substring(0, style.start).split('\n').length}',
            );
          }
        }
      }
    }
    expect(
      violations,
      isEmpty,
      reason: 'Button fills must use the PF17 override.',
    );
  });
}

// Balanced call/argument boundaries exclude neighbouring badges and symbols.
int _endOfCall(String source, int start) {
  var depth = 1;
  String? quote;
  for (var i = start; i < source.length; i++) {
    final c = source[i];
    if (quote != null) {
      if (c == r'\') {
        i++;
        continue;
      }
      if (c == quote) quote = null;
    } else if (c == "'" || c == '"') {
      quote = c;
    } else if (c == '(') {
      depth++;
    } else if (c == ')') {
      depth--;
      if (depth == 0) return i;
    }
  }
  throw StateError('Unbalanced button style call');
}

List<String> _arguments(String source) {
  final result = <String>[];
  var depth = 0;
  var start = 0;
  String? quote;
  for (var i = 0; i < source.length; i++) {
    final c = source[i];
    if (quote != null) {
      if (c == r'\') {
        i++;
        continue;
      }
      if (c == quote) quote = null;
    } else if (c == "'" || c == '"') {
      quote = c;
    } else if ('([{'.contains(c)) {
      depth++;
    } else if (')]}'.contains(c)) {
      depth--;
    } else if (c == ',' && depth == 0) {
      result.add(source.substring(start, i));
      start = i + 1;
    }
  }
  result.add(source.substring(start));
  return result;
}
