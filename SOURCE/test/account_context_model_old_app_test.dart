import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:zyra/screens/profile/profile_screen.dart';
import 'package:zyra/services/zyra_developer_access.dart';
import 'package:zyra/services/zyra_internal_preview_client.dart';
import 'package:zyra/state/app_state.dart';
import 'package:zyra/theme/zyra_text.dart';
import 'package:zyra/widgets/zyra_account_switch_sheet.dart';

void main() {
  testWidgets('Founder Seeker Profile exposes the account switcher', (
    tester,
  ) async {
    ZyraText.useTestFontStubs = true;
    ZyraDeveloperAccess.setMainAppFounderPreviewForTesting(true);
    ZyraInternalPreviewClient.beginPreview();
    AppState.instance.applyDevPreset(
      name: 'Adam',
      gender: 'male',
      plan: ZyraPlan.one,
    );
    addTearDown(() {
      ZyraInternalPreviewClient.finishSignOut();
      ZyraDeveloperAccess.setMainAppFounderPreviewForTesting(null);
      AppState.instance.resetForAccountChange();
      ZyraText.useTestFontStubs = false;
    });

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ProfileScreen())),
    );
    await tester.tap(find.byKey(const ValueKey('switch-account-button')));
    await tester.pumpAndSettle();

    expect(find.byType(ZyraAccountSwitchScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('switch-account-back')), findsOneWidget);
    expect(find.text('Switch Account'), findsOneWidget);
    expect(find.text('Seeker Account'), findsOneWidget);
    expect(find.text('Guardian Account'), findsOneWidget);
    expect(find.text(ZyraAccountContextPolicy.sharedSummary), findsOneWidget);
    expect(find.text(ZyraAccountContextPolicy.separateSummary), findsOneWidget);
  });
}
