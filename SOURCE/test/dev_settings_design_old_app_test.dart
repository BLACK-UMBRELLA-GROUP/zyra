import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/screens/settings/settings_screen.dart';
import 'package:zyra/services/zyra_developer_access.dart';

import 'dev_settings_design_test.dart' show registerDevSettingsDesignFixture;

void main() {
  registerDevSettingsDesignFixture();

  testWidgets(
    'Founder opens the current Guardian Settings without a design picker',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: SettingsScreen(guardian: true)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('dev_settings_open')), findsNothing);
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(
        find.byKey(const ValueKey('settings_smooth_header')),
        findsNothing,
      );
      expect(find.text('Linked Seekers'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Guardian privacy'), 200);
      expect(find.text('Guardian privacy'), findsOneWidget);
      expect(find.text('Pause My Profile'), findsOneWidget);
      expect(find.text('Discovery & visibility'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('comparison is absent without Founder preview authority', (
    tester,
  ) async {
    ZyraDeveloperAccess.setMainAppFounderPreviewForTesting(false);
    await tester.pumpWidget(
      const MaterialApp(home: SettingsScreen(guardian: false)),
    );
    expect(find.text('Settings design'), findsNothing);
    expect(find.byKey(const ValueKey('dev_settings_open')), findsNothing);

    await tester.pumpWidget(
      const MaterialApp(home: SettingsScreen(guardian: true)),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('settings_smooth_header')), findsNothing);
    expect(find.text('Settings'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Seeker current Settings retains seeker privacy destinations', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: SettingsScreen(guardian: false)),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Pause My Profile'), 200);
    expect(find.text('Pause My Profile'), findsOneWidget);
    expect(find.text('Discovery & visibility'), findsNothing);
    expect(find.text('Guardian privacy'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
