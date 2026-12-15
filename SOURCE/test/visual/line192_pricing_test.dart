import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as raster;
import 'package:zyra/dev/zyra_app_language.dart';
import 'package:zyra/dev/zyra_language_controller.dart';
import 'package:zyra/dev/zyra_membership_preview.dart';
import 'package:zyra/dev/zyra_subscription_wallet_draft.dart';
import 'package:zyra/theme/zyra_colors.dart';
import 'package:zyra/theme/zyra_text.dart';
import 'baseline_capture_support.dart';

const _capture = bool.fromEnvironment('ZYRA_LINE192_CAPTURE');
const _out = 'build/line192';
const _large = ZyraText.maximumTextScale;
const _normal = Size(430, 932);
const _small = Size(375, 667);
const _rtl = ZyraAppLanguage.arabic;
Finder _key(String id) => find.byKey(ValueKey(id));

class _LocalStore extends ZyraAppLanguageStore {
  @override
  Future<ZyraLanguageChoice> read() async =>
      const ZyraLanguageChoice.followPhone();
  @override
  Future<bool> write(ZyraLanguageChoice value) async => true;
}

void main() {
  late ZyraLanguageController controller;
  setUpAll(() async {
    await baselineSetUp(evidenceRoot: null, useSystemSymbolFont: false);
    if (Platform.isMacOS) {
      for (final entry in {
        'Geeza Pro': '/System/Library/Fonts/GeezaPro.ttc',
        'Noto Nastaliq Urdu': '/System/Library/Fonts/NotoNastaliq.ttc',
        'Kohinoor Bangla': '/System/Library/Fonts/KohinoorBangla.ttc',
        'Kohinoor Devanagari': '/System/Library/Fonts/Kohinoor.ttc',
        'Arial': '/System/Library/Fonts/Supplemental/Arial.ttf',
      }.entries) {
        final loader = FontLoader(entry.key)
          ..addFont(File(entry.value).readAsBytes().then(ByteData.sublistView));
        await loader.load();
      }
    }
    controller = await ZyraLanguageController.load(
      store: _LocalStore(),
      preferredPhoneLanguages: const [Locale('en', 'GB')],
    );
  });
  tearDownAll(() async {
    controller.dispose();
    await baselineTearDown();
  });

  Future<BaselineHarness> open(
    WidgetTester t,
    String name, {
    Size size = _normal,
    double scale = 1,
    ZyraAppLanguage language = ZyraAppLanguage.english,
    bool settings = false,
  }) async {
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await controller.choose(ZyraLanguageChoice.choose(language));
    final h = BaselineHarness(
      t,
      group: name,
      logicalSize: size,
      devicePixelRatio: 3,
      textScale: scale,
      reduceMotion: true,
      safePadding: size == _small
          ? const EdgeInsets.only(top: 20)
          : const EdgeInsets.only(top: 59, bottom: 34),
      flatOutput: true,
      outputRoot: '$_out/screens',
      evidenceRoot: '$_out/environment',
    );
    await h.mount(
      tab: 4,
      pages: settings ? const ['settings'] : const [],
      membershipRecords: {
        ZyraWalletRole.seeker: ZyraMembershipPreviewRecord.sample(),
      },
      shellWrapper: (shell) => ZyraLanguageHost(
        controller: controller,
        region: const ZyraPhoneRegionFormat(Locale('en', 'GB')),
        canAct: () => true,
        child: shell,
      ),
    );
    if (!settings) {
      await h.tap('concept_membership');
      h.assertPage('membership');
    }
    return h;
  }

  Future<void> shot(BaselineHarness h, String name) async {
    final t = h.tester;
    await t.pump(const Duration(milliseconds: 2600));
    expect(t.takeException(), isNull, reason: name);
    if (!_capture) return;
    await h.prepareRasterFrame();
    await h.capture(
      'pricing',
      name,
      'preview',
      'Profile → Membership or Settings',
      fileName: '$name.png',
    );
    if (name.startsWith('pr')) {
      await t.runAsync(() async {
        final master = Directory('../PRODUCT/APPROVED/PRICING/MASTERS')
            .listSync()
            .whereType<File>()
            .singleWhere(
              (file) => file.path.split('/').last.startsWith('${name}_'),
            );
        final left = raster.decodePng(await master.readAsBytes())!;
        final right = raster.decodePng(
          await File('$_out/screens/$name.png').readAsBytes(),
        )!;
        for (final frame in [left, right]) {
          expect((frame.width, frame.height), (1290, 2796));
        }
        final pair = raster.Image(width: 2580, height: 2796);
        raster.compositeImage(pair, left);
        raster.compositeImage(pair, right, dstX: left.width);
        await Directory('$_out/comparisons').create(recursive: true);
        await File(
          '$_out/comparisons/${name}_master_left_preview_right.png',
        ).writeAsBytes(raster.encodePng(pair));
      });
    }
  }

  Future<void> choose(WidgetTester t, String id, int n) async {
    final target = _key(id);
    final slider = t.widget<Slider>(target);
    final box = t.getRect(target);
    final rtl = Directionality.of(t.element(target)) == TextDirection.rtl;
    final fraction = n / slider.max;
    await t.tapAt(
      Offset(
        box.left + 13 + (box.width - 26) * (rtl ? 1 - fraction : fraction),
        box.center.dy,
      ),
    );
    await t.pumpAndSettle();
    expect(t.widget<Slider>(target).value, n);
  }

  Future<void> track(WidgetTester t, String id, {required bool rtl}) async {
    final rect = t.getRect(_key(id));
    final boundary = t.renderObject<RenderRepaintBoundary>(
      _key('zyra-founder-baseline-boundary'),
    );
    final colors = await t.runAsync(() async {
      final frame = await boundary.toImage();
      try {
        final data = (await frame.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        int pixel(double x) =>
            data.getUint32(
              4 * (rect.center.dy.floor() * frame.width + x.floor()),
            ) >>
            8;
        return [pixel(rect.left + 18), pixel(rect.right - 18)];
      } finally {
        frame.dispose();
      }
    });
    final gold = ZyraColors.journeyGold.toARGB32() & 0xffffff;
    expect(colors![rtl ? 1 : 0], gold, reason: '$id active');
    expect(colors[rtl ? 0 : 1], isNot(gold), reason: '$id inactive');
  }

  testWidgets(
    'LOCK55 pr01–05 actual route, live estimate, limits and preview only',
    (t) async {
      final h = await open(t, 'english');
      expect(find.text('£19.99 a month · renews 6 Dec 2026'), findsOneWidget);
      await shot(h, 'pr01');
      await h.tap('membership_more_family');
      h.assertPage('family_pricing');
      expect(find.byType(BackButton), findsNothing);
      expect(_key('floating-nav-item-0'), findsNothing);
      expect(find.text('£28.48'), findsOneWidget);
      expect(find.text('−£1.50'), findsOneWidget);
      await shot(h, 'pr02');
      await track(t, 'family_seekers', rtl: false);
      final handle = t.ensureSemantics();
      try {
        for (final label in ['Seekers', 'Guardians']) {
          final node = t.getSemantics(find.bySemanticsLabel(label));
          final data = node.getSemanticsData();
          expect(data.value, '1');
          expect(data.hasAction(ui.SemanticsAction.increase), isTrue);
          expect(data.hasAction(ui.SemanticsAction.decrease), isTrue);
          node.owner!.performAction(node.id, ui.SemanticsAction.increase);
          await t.pumpAndSettle();
          expect(
            t
                .getSemantics(find.bySemanticsLabel(label))
                .getSemanticsData()
                .value,
            '2',
          );
        }
      } finally {
        handle.dispose();
      }
      expect(find.text('£50.97'), findsOneWidget);
      await choose(t, 'family_guardians', 3);
      expect(find.text('£55.96'), findsOneWidget);
      await shot(h, 'pr03');
      await choose(t, 'family_guardians', 9);
      expect(t.widget<Slider>(_key('family_seekers')).value, 1);
      expect(find.text('£65.94'), findsOneWidget);
      final box = t.getRect(_key('family_seekers'));
      final gesture = await t.startGesture(
        Offset(box.left + 46, box.center.dy),
      );
      await gesture.moveTo(Offset(box.left + box.width * .6, box.center.dy));
      await t.pump();
      expect(find.text('£95.94'), findsOneWidget);
      await gesture.up();
      await t.pumpAndSettle();
      expect(t.widget<Slider>(_key('family_guardians')).value, 4);
      await shot(h, 'pr04');
      await choose(t, 'family_seekers', 10);
      expect(find.text('£119.94'), findsOneWidget);
      await choose(t, 'family_seekers', 0);
      expect(find.text('£0.00'), findsNWidgets(3));
      expect(find.text('−£0.00'), findsOneWidget);
      expect(find.text('Family saving · 0%'), findsOneWidget);
      expect(find.text('Choose at least one place'), findsOneWidget);
      expect(
        t.widget<FilledButton>(_key('family_pricing_preview')).enabled,
        isFalse,
      );
      await shot(h, 'pr05');
      await choose(t, 'family_guardians', 1);
      expect(find.text('1 place · each month'), findsOneWidget);
      expect(find.text('Family saving · 0%'), findsOneWidget);
      expect(t.widget<Text>(_key('family_total')).data, '£9.99');
      await shot(h, 'one_guardian');
      await h.tap('family_pricing_preview');
      expect(
        find.text('Opens Apple to show the new price before you pay.'),
        findsOneWidget,
      );
      h.assertPage('family_pricing');
      await t.binding.handlePopRoute();
      await h.flush();
      h.assertPage('membership');
      await h.tap('membership_more_family');
      expect(find.text('£28.48'), findsOneWidget);
    },
  );

  for (final language in ZyraAppLanguage.values.where((l) => l.rtl)) {
    testWidgets('LOCK55 mirrored fill and named sliders ${language.code}', (
      t,
    ) async {
      final h = await open(t, 'rtl_${language.code}', language: language);
      await h.tap('membership_more_family');
      await choose(t, 'family_guardians', 3);
      for (final pair in [
        ('family_seekers', 'Seekers'),
        ('family_guardians', 'Guardians'),
      ]) {
        final slider = t.widget<Slider>(_key(pair.$1));
        expect(slider.label, controller.text(pair.$2));
        await track(t, pair.$1, rtl: true);
      }
      expect(
        t
            .widget<Text>(_key('family_total'))
            .data!
            .replaceAll(RegExp('[\u2068\u2069]'), ''),
        '£42.47',
      );
      for (final (plan, price) in [
        ('Seeker One', '19.99'),
        ('Guardian One', '9.99'),
      ]) {
        final paragraph = t.renderObject<RenderParagraph>(
          find.descendant(
            of: find.textContaining('$plan ×'),
            matching: find.byType(RichText),
          ),
        );
        final line = paragraph.text.toPlainText();
        double x(String token) {
          final start = line.indexOf(token);
          expect(start, greaterThanOrEqualTo(0));
          return paragraph
              .getBoxesForSelection(
                TextSelection(baseOffset: start, extentOffset: start + 1),
              )
              .first
              .left;
        }

        expect(x(plan), lessThan(x('×')));
        expect(x('×'), lessThan(x('£')));
        expect(x('£'), lessThan(x(price)));
      }
      await shot(h, language == _rtl ? 'pr06' : 'rtl_${language.code}');
    });

    testWidgets('LOCK55 Settings Haptics RTL ${language.code}', (t) async {
      final h = await open(
        t,
        'haptic_${language.code}',
        language: language,
        settings: true,
      );
      await h.tap('concept_settings_haptics');
      const id = 'zyra-haptic-strength-slider';
      await t.ensureVisible(_key(id));
      await t.pumpAndSettle();
      await choose(t, id, 1);
      final slider = t.widget<Slider>(_key(id));
      expect(slider.label, controller.text('Haptic strength'));
      expect(slider.semanticFormatterCallback!(1), controller.text('Subtle'));
      await track(t, id, rtl: true);
      if (language == _rtl) await shot(h, 'haptics_ar');
    });
  }

  for (final size in [_small, _normal]) {
    for (final scale in [1.0, _large]) {
      final name =
          'fit_${size.width.toInt()}_${scale == 1 ? "normal" : "large"}';
      testWidgets('LOCK55 $name all languages wrap and retain totals', (
        t,
      ) async {
        final h = await open(t, name, size: size, scale: scale);
        await h.tap('membership_more_family');
        await choose(t, 'family_seekers', 10);
        for (final l in ZyraAppLanguage.values) {
          await controller.choose(ZyraLanguageChoice.choose(l));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull, reason: l.code);
          expect(
            t.widget<Text>(_key('family_total')).data!.contains('119.94'),
            isTrue,
          );
          final paragraphs = t.renderObjectList<RenderParagraph>(
            find.descendant(
              of: find.byType(ZyraFamilyPricingPreview),
              matching: find.byType(RichText),
            ),
          );
          expect(paragraphs, isNotEmpty);
          for (final paragraph in paragraphs) {
            expect(
              paragraph.didExceedMaxLines,
              isFalse,
              reason: '${l.code} ${paragraph.text}',
            );
            expect(paragraph.overflow, isNot(TextOverflow.ellipsis));
          }
          final position = Scrollable.of(
            t.element(_key('family_total')),
          ).position;
          position.jumpTo(0);
          await t.pumpAndSettle();
          final save =
              _capture &&
              (l == ZyraAppLanguage.english ||
                  l == _rtl ||
                  l == ZyraAppLanguage.urdu &&
                      size == _small &&
                      scale == _large);
          if (save) await shot(h, '${name}_${l.code}');
          position.jumpTo(position.maxScrollExtent);
          await t.pumpAndSettle();
          expect(
            _key('family_pricing_preview').hitTestable(),
            findsOneWidget,
            reason: l.code,
          );
          if (save && position.pixels > .1) {
            await shot(h, '${name}_${l.code}_end');
          }
        }
      });
    }
  }
}
