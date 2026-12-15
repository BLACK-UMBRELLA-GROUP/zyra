import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zyra/dev/zyra_app_language.dart';
import 'package:zyra/dev/zyra_language_controller.dart';
import 'package:zyra/dev/zyra_language_routes.dart';
import 'package:zyra/theme/zyra_text.dart';

class _MemoryChoice extends ZyraAppLanguageStore {
  @override
  Future<ZyraLanguageChoice> read() async =>
      const ZyraLanguageChoice.choose(ZyraAppLanguage.arabic);
  @override
  Future<bool> write(ZyraLanguageChoice choice) async => true;
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => ZyraText.useTestFontStubs = true);
  tearDown(() => ZyraText.useTestFontStubs = false);

  testWidgets('unscoped route factories retain original route defaults', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            final material = zyraLanguageMaterialRoute<void>(
              sourceContext: context,
              builder: (_) => const SizedBox.shrink(),
            );
            final cupertino = zyraLanguageCupertinoRoute<void>(
              sourceContext: context,
              builder: (_) => const SizedBox.shrink(),
            );
            expect(material.runtimeType, MaterialPageRoute<void>);
            expect(cupertino.runtimeType, CupertinoPageRoute<void>);
            expect(material.fullscreenDialog, isFalse);
            expect(cupertino.fullscreenDialog, isFalse);
            material.dispose();
            cupertino.dispose();
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  for (final cupertino in [false, true]) {
    testWidgets(
      '${cupertino ? 'Cupertino' : 'Material iOS'} route carries preview scope and RTL back gesture',
      (tester) async {
        late ZyraLanguageController controller;
        await tester.runAsync(() async {
          controller = await ZyraLanguageController.load(
            store: _MemoryChoice(),
            preferredPhoneLanguages: const [Locale('en', 'GB')],
          );
        });
        const region = ZyraPhoneRegionFormat(Locale('en', 'GB'));
        bool allowed() => true;
        const originalName = 'Adam';
        late BuildContext source;
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(platform: TargetPlatform.iOS),
            home: ZyraLanguageHost(
              controller: controller,
              region: region,
              canAct: allowed,
              child: Builder(
                builder: (context) {
                  source = context;
                  return const Scaffold(body: Text('source page'));
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        Widget page(BuildContext context) {
          final scope = ZyraLanguageScope.previewOf(context)!;
          expect(scope.controller, same(controller));
          expect(scope.region, same(region));
          expect(scope.canAct, same(allowed));
          expect(Directionality.of(context), TextDirection.rtl);
          return const Scaffold(
            key: ValueKey('carried page'),
            body: Text(originalName),
          );
        }

        final PageRoute<void> route = cupertino
            ? zyraLanguageCupertinoRoute<void>(
                sourceContext: source,
                builder: page,
              )
            : zyraLanguageMaterialRoute<void>(
                sourceContext: source,
                builder: page,
              );
        final pending = Navigator.of(source).push(route);
        await tester.pumpAndSettle();
        final detector = find.byWidgetPredicate(
          (widget) => widget.runtimeType.toString().startsWith(
            '_CupertinoBackGestureDetector<',
          ),
        );
        expect(detector, findsWidgets);
        for (final element in detector.evaluate()) {
          if (ModalRoute.of(element)?.isCurrent == true) {
            expect(Directionality.of(element), TextDirection.rtl);
          }
        }
        expect(originalName, 'Adam');
        final bounds = tester.getRect(
          find.byKey(const ValueKey('carried page')),
        );
        final gesture = await tester.startGesture(
          Offset(bounds.right - 2, bounds.center.dy),
        );
        await gesture.moveBy(Offset(-bounds.width * .75, 0));
        await gesture.up();
        await tester.pumpAndSettle();
        await pending;
        expect(find.byKey(const ValueKey('carried page')), findsNothing);
        expect(find.text('source page'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        controller.dispose();
      },
    );
  }
}
