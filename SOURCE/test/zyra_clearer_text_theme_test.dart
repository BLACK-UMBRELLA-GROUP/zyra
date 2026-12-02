import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/theme/zyra_colors.dart';
import 'package:zyra/theme/zyra_button_style.dart';
import 'package:zyra/theme/zyra_card_metrics.dart';
import 'package:zyra/widgets/zyra_floating_surface.dart';
import 'package:zyra/theme/zyra_text.dart';

void main() {
  setUp(() => ZyraText.useTestFontStubs = true);
  tearDown(() => ZyraText.useTestFontStubs = false);

  test(
    'LOCK52 text jobs and Material defaults use the same reading ladder',
    () {
      final jobs = [
        ZyraText.title(),
        ZyraText.bigLine(),
        ZyraText.smallTitle(),
        ZyraText.subheading(),
        ZyraText.mainText(),
        ZyraText.helper(),
        ZyraText.detail(),
        ZyraText.label(),
      ];
      expect(jobs.map((style) => style.fontSize), [
        28,
        24,
        20,
        16,
        14,
        13,
        12,
        11,
      ]);
      expect(
        jobs.take(2).map((style) => style.fontWeight),
        everyElement(FontWeight.w300),
      );
      expect(jobs.map((style) => style.fontFamily), everyElement('Poppins'));
      expect(ZyraText.pageTitle().fontSize, 28);
      expect(ZyraText.body().fontSize, 14);
      expect(ZyraText.subtext().fontSize, 13);
      expect(ZyraText.chapterLabel().fontSize, 11);
      expect(ZyraText.chapterLabel().letterSpacing, 1);
      final theme = ZyraText.textTheme(ThemeData().textTheme);
      expect(theme.headlineLarge, ZyraText.title());
      expect(theme.titleLarge, ZyraText.smallTitle());
      expect(theme.titleMedium, ZyraText.subheading());
      expect(theme.bodyMedium, ZyraText.mainText());
      expect(theme.bodySmall, ZyraText.helper());
      expect(theme.labelMedium, ZyraText.detail());
      expect(theme.labelSmall, ZyraText.label());
      // Exempt or explicitly classified callers are never rounded by a helper.
      expect(ZyraText.heading(size: 35).fontSize, 35);
      expect(ZyraText.body(size: 12.5).fontSize, 12.5);
    },
  );

  test('largest normal iPhone cap preserves every smaller member setting', () {
    for (final scale in [.8, 1.0, 1.3, 23 / 17, 2.0, 3.0]) {
      final limited = ZyraText.limitScaler(TextScaler.linear(scale));
      for (final size in [11.0, 14.0, 20.0, 28.0]) {
        expect(
          limited.scale(size),
          closeTo(size * (scale > 23 / 17 ? 23 / 17 : scale), .000001),
        );
      }
    }
    final nonlinear = _NonlinearScaler();
    final limited = ZyraText.limitScaler(nonlinear);
    expect(limited.scale(11), nonlinear.scale(11));
    expect(limited.scale(28), closeTo(28 * 23 / 17, .000001));
  });

  test(
    'reading ink steps on the actual paint without a retired middle grey',
    () {
      expect(ZyraColors.strongSecondaryText, ZyraColors.secondaryText);
      expect(ZyraColors.mutedText, ZyraColors.secondaryText);
      expect(
        ZyraColors.readingTextOn(
          ZyraColors.secondaryText,
          const Color(0xFFE1D8CA),
        ),
        ZyraColors.espresso,
      );
      expect(
        ZyraColors.readingTextOn(ZyraColors.goldText, const Color(0xFFDCC8A8)),
        ZyraColors.goldTextStrong,
      );
      expect(
        ZyraColors.readingTextOn(
          ZyraColors.dangerText,
          const Color(0xFFDCC8A8),
        ),
        ZyraColors.dangerTextStrong,
      );
      expect(
        ZyraColors.readingTextOn(ZyraColors.ivoryTop, ZyraColors.espresso),
        ZyraColors.ivoryTop,
      );
      expect(
        ZyraColors.readingTextColor(const Color(0xFF867A6E), 13),
        ZyraColors.secondaryText,
      );
    },
  );

  test('LOCK52 surface jobs keep shadow conversion and corner meaning', () {
    expect(ZyraColors.cardSurface, const Color.fromRGBO(250, 245, 236, .85));
    expect(ZyraColors.solidSurface, const Color(0xFFFBF7F0));
    expect(ZyraColors.bigCardSurface, const Color(0xFFF4EEE4));
    expect(ZyraColors.sheetSurface, const Color(0xFFF7F2EA));
    expect(ZyraColors.highlightSurface, const Color(0xFFFFFDF8));
    expect(ZyraColors.cardShadows.single.offset, const Offset(0, 6));
    expect(
      .57735 * ZyraColors.cardShadows.single.blurRadius + .5,
      closeTo(9, .01),
    );
    expect(
      .57735 * ZyraColors.sheetShadows.single.blurRadius + .5,
      closeTo(15, .01),
    );
    expect(ZyraFloatingSurface.standardShadows, ZyraColors.cardShadows);
    expect(ZyraFloatingSurface.tabShadows, ZyraColors.raisedShadows);
    expect(
      [
        ZyraCardMetrics.requestRadius,
        ZyraCardMetrics.photoRadius,
        ZyraCardMetrics.floatingRadius,
        ZyraCardMetrics.tileRadius,
        ZyraCardMetrics.innerRadius,
      ],
      [26, 22, 20, 16, 12],
    );
    expect(ZyraCardMetrics.padding, 16);
    expect(ZyraCardMetrics.spacing, 12);
  });

  testWidgets(
    'default and in-card button jobs retain disabled ink and callbacks',
    (tester) async {
      var calls = 0;
      final mainStyle = ZyraButtonStyle.main();
      final cardStyle = ZyraButtonStyle.inCard();
      expect(mainStyle.minimumSize!.resolve({})!.height, 52);
      expect(cardStyle.minimumSize!.resolve({})!.height, 46);
      expect(mainStyle.textStyle!.resolve({})!.fontSize, 14);
      expect(cardStyle.textStyle!.resolve({})!.fontSize, 13);
      expect(
        ZyraButtonStyle.border(false).color,
        const Color.fromRGBO(169, 121, 46, .7),
      );
      expect(
        ZyraButtonStyle.border(true).color,
        const Color.fromRGBO(169, 121, 46, .35),
      );
      expect(ZyraButtonStyle.shadows, ZyraColors.cardShadows);
      expect(mainStyle.textStyle!.resolve({})!.fontFamily, 'Poppins');
      final semantic = ZyraButtonStyle.inCardWith(
        OutlinedButton.styleFrom(
          foregroundColor: ZyraColors.dangerText,
          side: const BorderSide(color: ZyraColors.dangerText),
          textStyle: const TextStyle(fontSize: 15),
        ),
        apply: false,
      );
      expect(semantic.minimumSize!.resolve({})!.height, 46);
      expect(semantic.textStyle!.resolve({})!.fontSize, 13);
      expect(semantic.textStyle!.resolve({})!.fontFamily, 'Poppins');
      expect(semantic.side!.resolve({})!.color, ZyraColors.dangerText);

      expect(
        mainStyle.foregroundColor!.resolve({WidgetState.disabled}),
        ZyraColors.espresso,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                FilledButton(
                  style: mainStyle,
                  onPressed: () => calls++,
                  child: const Text('Continue'),
                ),
                FilledButton(
                  style: cardStyle,
                  onPressed: null,
                  child: const Text('Unavailable'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Continue'));
      expect(calls, 1);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Unavailable'),
            )
            .onPressed,
        isNull,
      );
      final provider = ZyraButtonStyle.defaultStyle(
        FilledButton.styleFrom(
          minimumSize: const Size(0, 54),
          textStyle: ZyraText.button(size: 16),
        ),
        apply: false,
      );
      expect(provider.minimumSize!.resolve({})!.height, 54);
      expect(provider.textStyle!.resolve({})!.fontSize, 16);
      expect(tester.takeException(), isNull);
    },
  );

  test('reading roles meet V9 on the darkest locked page background', () {
    for (final ink in [
      ZyraColors.goldText,
      ZyraColors.greenText,
      ZyraColors.secondaryText,
      ZyraColors.dangerText,
    ]) {
      final ratio =
          (ZyraColors.ivoryBottom.computeLuminance() + .05) /
          (ink.computeLuminance() + .05);
      expect(ratio, greaterThanOrEqualTo(4.5), reason: '$ink');
    }
    expect(
      ZyraText.body(color: ZyraColors.journeyGold).color,
      ZyraColors.goldText,
    );
    expect(
      ZyraText.body(color: ZyraColors.positiveGreen).color,
      ZyraColors.greenText,
    );
    expect(
      ZyraText.subtext(color: ZyraColors.mutedText).color,
      ZyraColors.secondaryText,
    );
    expect(
      ZyraText.body(color: ZyraColors.espresso.withValues(alpha: .45)).color,
      ZyraColors.secondaryText,
    );
  });

  test('all small reading styles and Material slots have regular minimum', () {
    final theme = ZyraText.textTheme(ThemeData().textTheme);
    for (final style in [
      ZyraText.heading(size: 15),
      ZyraText.body(),
      ZyraText.subtext(),
      ZyraText.option(),
      ZyraText.button(),
      ZyraText.chapterLabel(),
      ZyraText.privacyText(),
      theme.bodySmall!,
      theme.bodyMedium!,
      theme.labelSmall!,
      theme.labelMedium!,
      theme.labelLarge!,
    ]) {
      if ((style.fontSize ?? 14) < 16) {
        expect(style.fontWeight!.value, greaterThanOrEqualTo(400));
      }
    }
    expect(ZyraText.body(size: 16).fontWeight, FontWeight.w300);
    expect(ZyraText.heading(size: 26).fontWeight, FontWeight.w200);
    expect(
      ZyraText.body(color: ZyraColors.espresso).color,
      ZyraColors.espresso,
    );
  });

  test('large accent and white photo ink preserve their roles', () {
    expect(
      ZyraText.heading(size: 24, color: ZyraColors.journeyGold).color,
      ZyraColors.journeyGold,
    );
    expect(ZyraText.wordmark(size: 24).color, ZyraColors.splashWordmark);
    expect(ZyraText.wordmark(size: 22).color, ZyraColors.goldText);
    expect(ZyraText.body(color: Colors.white).color, Colors.white);
    expect(ZyraText.button().color, isNull);
    expect(ZyraColors.journeyGold, const Color(0xFFA9792E));
    expect(ZyraColors.positiveGreen, const Color(0xFF4E9A72));
  });

  test('locked darker fallback inks work on the specified tinted surfaces', () {
    double ratio(Color ink, Color bg) =>
        (bg.computeLuminance() + .05) / (ink.computeLuminance() + .05);
    expect(
      ratio(ZyraColors.goldTextStrong, const Color(0xFFDCC8A8)),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      ratio(ZyraColors.secondaryStrong, const Color(0xFFE1D8CA)),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      ratio(ZyraColors.espresso, const Color(0xFFC09D66)),
      greaterThanOrEqualTo(3),
    );
  });
}

class _NonlinearScaler extends TextScaler {
  @override
  double scale(double fontSize) => fontSize * (fontSize < 20 ? 1.2 : 1.6);
  @override
  double get textScaleFactor => 1.2;
}
