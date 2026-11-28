// PF2/PF5: real shared profile rows consume photo taps while ordinary photo
// regions and Compatibility keep their existing actions. Offline sample data.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_full_profile_preview.dart';
import 'package:zyra/dev/zyra_guardian_before_pay_preview.dart';
import 'package:zyra/models/seeker_profile.dart';
import 'package:zyra/theme/zyra_colors.dart';
import 'package:zyra/widgets/zyra_profile_details_page.dart';

import 'visual/baseline_capture_support.dart';

Finder _key(String value) => find.byKey(ValueKey(value));

void _rowsUseSharedSurface(WidgetTester t) {
  for (final key in [
    'profile-detail-main-guardian-row',
    'profile-detail-compatibility-row',
  ]) {
    final row = _key(key);
    expect(row, findsOneWidget);
    final material = t.widget<Material>(
      find.descendant(of: row, matching: find.byType(Material)).first,
    );
    expect(material.color, ZyraColors.cardSurface);
  }
  expect(find.text('Verified'), findsNothing);
  expect(find.text('✓ Verified'), findsNothing);
  expect(
    find.descendant(
      of: _key('profile-detail-main-guardian-row'),
      matching: find.byIcon(Icons.chevron_right),
    ),
    findsNothing,
  );
}

const _profile = SeekerProfile(
  id: 'draft-sara',
  firstName: 'Sara',
  surnameLine: 'Ahmed',
  age: 27,
  city: 'Birmingham',
  gender: 'female',
  publicNationality: 'Pakistani',
  publicEthnicity: 'Pakistani',
  photos: ['first', 'second'],
  seekerPlan: ZyraPlan.one,
  mainGuardianRelationship: 'Father',
);

void main() {
  setUpAll(() => baselineSetUp(evidenceRoot: null));
  tearDownAll(baselineTearDown);

  testWidgets('PF5 Profiles Guardian row leaves gallery and route unchanged', (
    t,
  ) async {
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final h = BaselineHarness(
      t,
      group: 'line151_rows',
      outputRoot: 'build/line151',
      evidenceRoot: 'build/line151',
      flatOutput: true,
    );
    await h.mount(tab: 0);
    _rowsUseSharedSurface(t);
    final page = find.byType(ZyraProfileDetailsPage);
    expect(page, findsOneWidget);
    final before = t.widget<ZyraProfileDetailsPage>(page).profile.id;
    final row = _key('profile-detail-main-guardian-row');
    await t.tap(row);
    await h.flush();
    expect(find.byType(ZyraProfileDetailsPage), findsOneWidget);
    expect(t.widget<ZyraProfileDetailsPage>(page).profile.id, before);
    // The same tap still leaves the actual gallery on its details page.
    await t.tap(row);
    await h.flush();
    expect(page, findsOneWidget);
    await h.tap('profile-detail-compatibility-row');
    expect(find.text('READY TO REVEAL'), findsOneWidget);
    expect(_key('compatibility_unverified_person_photo'), findsNothing);
    await h.tap('draft_compatibility_reveal');
    expect(find.text('OVERALL COMPATIBILITY'), findsOneWidget);
    expect(find.text('Y. Ahmed'), findsOneWidget);
    expect(find.text('K. Ahmed'), findsOneWidget);
    expect(find.text('O. Ahmed'), findsOneWidget);
    expect(_key('compatibility_unverified_person_photo'), findsNothing);
    await t.binding.handlePopRoute();
    await h.flush();
    expect(page, findsOneWidget);
    // Normal card/photo hit regions still advance to the first photo.
    await t.tap(_key('concept_browse_details_avatar_$before'));
    await h.flush();
    expect(page, findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'PF5 Full Profile consumes Guardian row and preserves photo taps',
    (t) async {
      t.view.physicalSize = const Size(430, 932);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final indices = <int>[];
      var compatibility = 0;
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ZyraFullProfilePreview(
              profile: _profile,
              situation: ZyraFullProfileSituation.general,
              canAct: () => true,
              onPageChanged: indices.add,
              onCompatibility: () => compatibility++,
              photoBuilder:
                  (
                    context,
                    source, {
                    required width,
                    required height,
                    required alignment,
                  }) => ColoredBox(
                    key: ValueKey('photo_$source'),
                    color: Colors.teal,
                  ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      _rowsUseSharedSurface(t);
      await t.tap(_key('profile-detail-main-guardian-row'));
      await t.pumpAndSettle();
      expect(indices, isEmpty);
      expect(compatibility, 0);
      expect(find.byType(ZyraProfileDetailsPage), findsOneWidget);
      await t.tap(_key('profile-detail-compatibility-row'));
      await t.pumpAndSettle();
      expect(compatibility, 1);
      expect(indices, isEmpty);
      await t.tap(_key('concept_browse_details_avatar_draft-sara'));
      await t.pumpAndSettle();
      expect(indices, [1]);
      expect(_key('photo_first'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('PF5 before-pay common card retains the shared fill and shadow', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ZyraGuardianBeforePayPreview(
            seekerFirstName: 'Adam',
            canAct: () => true,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final box =
        t.widget<Container>(_key('guardian-before-pay-card')).decoration!
            as BoxDecoration;
    expect(box.color, ZyraColors.cardSurface);
    expect(box.boxShadow, ZyraColors.cardShadows);
    expect(t.takeException(), isNull);
  });
}
