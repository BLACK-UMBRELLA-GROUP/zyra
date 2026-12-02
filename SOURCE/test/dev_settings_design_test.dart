import 'visual/baseline_capture_support.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/services/zyra_developer_access.dart';
import 'package:zyra/theme/zyra_text.dart';

void registerDevSettingsDesignFixture() {
  setUp(() {
    ZyraText.useTestFontStubs = true;
    ZyraDeveloperAccess.setAuthorizedForTesting(true);
    ZyraDeveloperAccess.setMainAppFounderPreviewForTesting(true);
  });

  tearDown(() {
    ZyraDeveloperAccess.setMainAppFounderPreviewForTesting(null);
    ZyraDeveloperAccess.setAuthorizedForTesting(false);
    ZyraText.useTestFontStubs = false;
  });
}

void main() {
  registerDevSettingsDesignFixture();

  testWidgets('current Settings fits a compact phone with enlarged text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const evidence =
        '/Users/shakeelahmad/Developer/DEVELOPMENT/ZYRA/SOURCE/.buildlog/queue44_20261103/settings';
    await tester.runAsync(() => baselineSetUp(evidenceRoot: evidence));
    addTearDown(baselineTearDown);
    final h = BaselineHarness(
      tester,
      group: 'settings-removal',
      outputRoot: evidence,
      evidenceRoot: evidence,
      textScale: 1.3,
    );
    await h.mount(guardian: true, tab: 3, pages: ['settings']);
    tester.view.physicalSize = const Size(960, 1704);
    await h.flush();
    expect(find.byKey(const ValueKey('settings_smooth_header')), findsNothing);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.byKey(const ValueKey('dev_settings_open')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
