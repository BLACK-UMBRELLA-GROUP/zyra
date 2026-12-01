import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:zyra/dev/zyra_planned_my_profile_preview_screen.dart';
import 'package:zyra/screens/profile/profile_screen.dart';
import 'package:zyra/screens/profile/seeker_profile_screen.dart';
import 'package:zyra/services/zyra_account_state.dart';
import 'package:zyra/services/zyra_internal_preview_client.dart';
import 'package:zyra/state/app_state.dart';
import 'package:zyra/theme/zyra_text.dart';
import 'package:zyra/widgets/floating_nav_bar.dart';
import 'package:zyra/widgets/zyra_browse_designs.dart';
import 'package:zyra/widgets/zyra_pull_down_back_scope.dart';

import 'support/zyra_hidden_dev_controls_driver.dart';

const _scopeKey = ValueKey('concept_pull_down_back_scope');
const _backKey = ValueKey('zyra_visible_back_button');

ZyraBrowseDesigns _ownCard(WidgetTester tester) {
  final presenter = find.byType(ZyraBrowseDesigns);
  expect(presenter, findsOneWidget);
  final rendered = tester.widget<ZyraBrowseDesigns>(presenter);
  expect(rendered.readOnlyPreview, isTrue);
  expect(rendered.design, ZyraOneJourneyBrowseDesign.portraitCard);
  expect(rendered.profiles, hasLength(1));
  expect(rendered.selectedIndex, 0);
  expect(find.byType(SeekerProfileScreen), findsNothing);
  for (final key in [
    'concept_browse_footer',
    'concept_previous_profile',
    'concept_next_profile',
    'concept_profile_swipe_track',
    'concept_browse_photo_pagination',
    'concept_browse_menu',
    'concept_filters',
    'concept_save_my-profile-preview',
  ]) {
    expect(find.byKey(ValueKey(key)), findsNothing);
  }
  expect(find.text('Preview'), findsOneWidget);
  expect(find.text('This is how others see your profile.'), findsOneWidget);
  for (final title in ['My profile', 'Browse', 'Profiles']) {
    expect(find.text(title), findsNothing);
  }
  final navigation = tester.widget<FloatingNavBar>(find.byType(FloatingNavBar));
  expect(navigation.items, hasLength(5));
  expect(navigation.items.first.label, 'Profiles');
  expect(navigation.currentIndex, 4);
  expect(navigation.lockedTabBar, isTrue);
  expect(
    tester
        .widget<IgnorePointer>(
          find.byKey(const ValueKey('own-profile-preview-inert-navigation')),
        )
        .ignoring,
    isTrue,
  );
  expect(rendered.onPrevious, isNull);
  expect(rendered.onNext, isNull);
  expect(rendered.onFilters, isNull);
  expect(rendered.onBrowseMenu, isNull);
  expect(rendered.onProfile, isNull);
  expect(rendered.onRequest, isNull);
  return rendered;
}

Future<void> _openOwnPreview(WidgetTester tester) async {
  await tester.pumpWidget(
    const MaterialApp(home: Scaffold(body: ProfileScreen())),
  );
  await tester.tap(find.text('Preview my profile'));
  await tester.pumpAndSettle();
  expect(find.byType(MyProfilePreviewScreen), findsOneWidget);
  expect(find.byKey(_backKey), findsNothing);
  expect(find.byKey(const ValueKey('zyra_back_header_space')), findsNothing);
  expect(find.byKey(const ValueKey('zyra_back_swipe_edge')), findsOneWidget);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    ZyraText.useTestFontStubs = true;
    ZyraAccountState.resetForTesting();
    ZyraAccountState.clearImagesForTesting = () async {};
    ZyraInternalPreviewClient.beginPreview();
    AppState.instance.applyDevPreset(
      name: 'Adam',
      gender: 'male',
      dob: DateTime(1997, 3, 14),
      location: 'London',
      plan: ZyraPlan.one,
    );
  });

  tearDown(() {
    ZyraInternalPreviewClient.finishSignOut();
    AppState.instance.resetForAccountChange();
    ZyraText.useTestFontStubs = false;
    ZyraAccountState.clearImagesForTesting = null;
    ZyraAccountState.resetForTesting();
  });

  testWidgets('own profile memory fixture decodes completely offline', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(
        base64Decode(_ownPhoto.split(',').last),
      );
      try {
        final frame = await codec.getNextFrame();
        try {
          expect(frame.image.width, 30);
          expect(frame.image.height, 40);
        } finally {
          frame.image.dispose();
        }
      } finally {
        codec.dispose();
      }
    });
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Preview my profile opens the bounded read-only card with edge return and no Back header',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: ProfileScreen())),
      );

      expect(
        find.byKey(const ValueKey('preview-profile-action')),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.visibility_outlined), findsNothing);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);

      await tester.tap(find.text('Preview my profile'));
      await tester.pumpAndSettle();

      expect(find.byType(MyProfilePreviewScreen), findsOneWidget);
      final previewContext = tester.element(
        find.byType(MyProfilePreviewScreen),
      );
      expect(ModalRoute.of(previewContext)!.opaque, isFalse);
      final rendered = _ownCard(tester);
      expect(rendered.profiles.single.firstName, 'Adam');
      expect(rendered.profiles.single.photos, isEmpty);
      // The ordinary account model currently supplies no public heritage
      // fields. Preview must not infer them from private answers or identity.
      expect(rendered.profiles.single.publicNationality, isNull);
      expect(rendered.profiles.single.publicEthnicity, isNull);
      expect(find.text('NATIONALITY'), findsNothing);
      expect(find.text('ETHNICITY'), findsNothing);
      final card = tester.getRect(
        find.byKey(const ValueKey('concept_browse_portrait_card')),
      );
      final viewport = tester.getRect(find.byType(MyProfilePreviewScreen));
      expect(card.width, greaterThan(0));
      expect(card.height, greaterThan(0));
      expect(card.left, greaterThan(viewport.left));
      expect(card.right, lessThan(viewport.right));
      expect(card.height, lessThan(viewport.height));
      expect(
        find.descendant(
          of: find.byType(MyProfilePreviewScreen),
          matching: find.text('Adam'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(MyProfilePreviewScreen),
          matching: find.textContaining('London'),
        ),
        findsOneWidget,
      );
      final details = find.byKey(
        const ValueKey('concept_browse_details_my-profile-preview'),
      );
      expect(details, findsOneWidget);
      final request = find.descendant(
        of: details,
        matching: find.byKey(
          const ValueKey('draft_profile_my-profile-preview'),
        ),
      );
      expect(request, findsOneWidget);
      expect(tester.widget<InkWell>(request).onTap, isNotNull);
      expect(
        find.descendant(of: details, matching: find.text('AGE')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: details, matching: find.text('LOCATION')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: details, matching: find.byType(Image)),
        findsNothing,
      );
      expect(find.byType(SnackBar), findsNothing);
      expect(find.textContaining('building this next'), findsNothing);
      expect(find.byKey(const ValueKey('seeker-profile-close')), findsNothing);
      expect(
        find.byKey(const ValueKey('connections-profile-swipe-handle')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('seeker-profile-identity')),
        findsNothing,
      );
      expect(find.byKey(_scopeKey), findsOneWidget);
      expect(find.byKey(_backKey), findsNothing);
      expect(
        find.byKey(const ValueKey('zyra_back_swipe_edge')),
        findsOneWidget,
      );

      await swipeZyraBack(tester);
      expect(find.byType(MyProfilePreviewScreen), findsNothing);
      expect(find.text('Preview my profile'), findsOneWidget);
    },
  );

  testWidgets(
    'ordinary own card keeps center photo paging read-only and edge returns to Profile',
    (tester) async {
      _seedOwnPhotoProfile('Adam');
      AppState.instance.photos = [_ownPhoto, _ownPhoto];
      final photos = List<String>.of(AppState.instance.photos);
      final saved = List.of(AppState.instance.saved);
      final active = List.of(AppState.instance.activeJourneys);
      final potential = List.of(AppState.instance.potentialJourneys);
      final plan = AppState.instance.plan;
      await _openOwnPreview(tester);
      expect(_ownCard(tester).profiles.single.photos, photos);
      final pager = find.byKey(
        const ValueKey('concept_browse_photo_swipe_my-profile-preview'),
      );
      expect(pager, findsOneWidget);
      expect(tester.widget<PageView>(pager).controller!.page, 0);
      expect(
        find.byKey(const ValueKey('concept_browse_details_my-profile-preview')),
        findsOneWidget,
      );
      final request = find.byKey(
        const ValueKey('draft_profile_my-profile-preview'),
      );
      await tester.ensureVisible(request);
      await tester.tap(request);
      await tester.pump();
      const toast = 'Others tap here to request a Journey with you.';
      expect(find.text(toast), findsOneWidget);
      expect(tester.widget<PageView>(pager).controller!.page, 0);
      await tester.pump(const Duration(seconds: 3));
      expect(find.text(toast), findsNothing);
      final rect = tester.getRect(pager);
      await tester.timedDragFrom(
        Offset(rect.left + rect.width * .8, rect.center.dy),
        Offset(-rect.width * .6, 0),
        const Duration(milliseconds: 450),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<PageView>(pager).controller!.page, 0);
      final tapSurface = find.byKey(
        const ValueKey('concept_browse_photo_tap_my-profile-preview'),
      );
      await tester.tapAt(
        Offset(
          tester.getRect(tapSurface).right - 40,
          tester.getRect(tapSurface).top + 20,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<PageView>(pager).controller!.page, closeTo(1, .01));
      final photoPage = find.byKey(
        const ValueKey('concept_browse_photo_my-profile-preview_0'),
      );
      final photo = find.descendant(
        of: photoPage,
        matching: find.byType(Image),
      );
      expect(tester.getRect(photo), tester.getRect(photoPage));
      expect(tester.widget<Image>(photo).fit, BoxFit.cover);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && widget.properties.label == 'Photo 1 of 2',
        ),
        findsOneWidget,
      );
      expect(find.byType(MyProfilePreviewScreen), findsOneWidget);
      _ownCard(tester);
      final edge = tester.getRect(
        find.byKey(const ValueKey('zyra_back_swipe_edge')),
      );
      await tester.timedDragFrom(
        Offset(edge.left + 8, edge.top + edge.height * .35),
        const Offset(190, 0),
        const Duration(milliseconds: 450),
      );
      await tester.pumpAndSettle();
      expect(find.byType(MyProfilePreviewScreen), findsNothing);
      expect(find.text('Preview my profile'), findsOneWidget);
      expect(AppState.instance.photos, photos);
      expect(AppState.instance.saved, saved);
      expect(AppState.instance.activeJourneys, active);
      expect(AppState.instance.potentialJourneys, potential);
      expect(AppState.instance.plan, plan);
      expect(find.byType(SnackBar), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('ordinary own preview only uses the hydrated Seeker plan', (
    tester,
  ) async {
    ZyraInternalPreviewClient.finishSignOut();
    await _bindProfileOwner(tester, 'profile-owner');
    final state = AppState.instance;
    state.hydrateFrom(
      name: 'Adam',
      plan: ZyraPlan.basic,
      verifiedSeekerPlan: (plan: ZyraPlan.basic, expiresAt: null),
    );
    await tester.pumpWidget(const MaterialApp(home: MyProfilePreviewScreen()));
    await tester.pumpAndSettle();

    const avatarKey = ValueKey(
      'concept_browse_details_avatar_my-profile-preview',
    );
    final avatar = find.byKey(avatarKey);
    expect(_ownCard(tester).profiles.single.seekerPlan, ZyraPlan.basic);
    expect(
      (tester.widget<Container>(avatar).decoration! as BoxDecoration).border,
      isNull,
    );
    state.setPlan(ZyraPlan.one);
    await tester.pump();
    expect(_ownCard(tester).profiles.single.seekerPlan, ZyraPlan.basic);

    state.hydrateFrom(
      name: 'Adam',
      plan: ZyraPlan.one,
      verifiedSeekerPlan: (plan: ZyraPlan.one, expiresAt: null),
    );
    await tester.pumpAndSettle();
    expect(_ownCard(tester).profiles.single.seekerPlan, ZyraPlan.one);
    expect(
      tester.getSemantics(avatar),
      matchesSemantics(label: 'Profile photo, Seeker One', isImage: true),
    );
    state.hydrateFrom(
      name: 'Adam',
      plan: ZyraPlan.one,
      verifiedSeekerPlan: (plan: ZyraPlan.one, expiresAt: DateTime(2000)),
    );
    await tester.pumpAndSettle();
    expect(_ownCard(tester).profiles.single.seekerPlan, isNull);
    expect(
      (tester.widget<Container>(avatar).decoration! as BoxDecoration).border,
      isNull,
    );
  });

  testWidgets(
    'ordinary own preview withdraws loaded photos on owner change',
    (tester) async {
      await _bindProfileOwner(tester, 'profile-owner-a');
      _seedOwnPhotoProfile('Adam');
      await tester.pumpWidget(
        const MaterialApp(home: MyProfilePreviewScreen()),
      );
      await tester.pumpAndSettle();
      expect(_ownCard(tester).profiles.single.photos, [_ownPhoto]);

      await _bindProfileOwner(tester, 'profile-owner-b');
      _seedOwnPhotoProfile('Bilal');
      await tester.pump();
      expect(find.byType(ZyraBrowseDesigns), findsNothing);
      expect(find.byType(SeekerProfileScreen), findsNothing);
      expect(find.text('Adam'), findsNothing);
      expect(find.text('Bilal'), findsNothing);
      expect(
        find.byKey(const ValueKey('my-profile-preview-unavailable')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
    timeout: const Timeout(Duration(seconds: 25)),
  );

  testWidgets(
    'ordinary own preview cannot revive after owner A B A',
    (tester) async {
      await _bindProfileOwner(tester, 'profile-owner-a');
      _seedOwnPhotoProfile('Adam');
      await tester.pumpWidget(
        const MaterialApp(home: MyProfilePreviewScreen()),
      );
      await tester.pumpAndSettle();

      // No Flutter frame occurs between replacements. Generation, rather than
      // merely matching the final account ID, must revoke the old preview.
      await _bindProfileOwner(tester, 'profile-owner-b');
      await _bindProfileOwner(tester, 'profile-owner-a');
      _seedOwnPhotoProfile('Adam');
      await tester.pump();
      expect(find.byType(ZyraBrowseDesigns), findsNothing);
      expect(find.byType(SeekerProfileScreen), findsNothing);
      expect(
        find.byKey(const ValueKey('my-profile-preview-unavailable')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
    timeout: const Timeout(Duration(seconds: 25)),
  );

  testWidgets(
    'covered own preview removes only its revoked exact route',
    (tester) async {
      final navigator = GlobalKey<NavigatorState>();
      await _bindProfileOwner(tester, 'profile-owner-a');
      _seedOwnPhotoProfile('Adam');
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigator,
          home: const Scaffold(body: Text('Profile parent')),
        ),
      );
      navigator.currentState!.push<void>(
        MaterialPageRoute(builder: (_) => const MyProfilePreviewScreen()),
      );
      await tester.pumpAndSettle();
      _ownCard(tester);
      final scope = tester.widget<ZyraPullDownBackScope>(find.byKey(_scopeKey));
      expect(scope.enabled, isTrue);
      final close = scope.onBack;
      navigator.currentState!.push<void>(
        MaterialPageRoute(builder: (_) => const Scaffold(body: Text('Cover'))),
      );
      await tester.pumpAndSettle();

      await _bindProfileOwner(tester, 'profile-owner-b');
      close();
      await tester.pumpAndSettle();
      expect(find.text('Cover').hitTestable(), findsOneWidget);
      expect(
        find.byType(MyProfilePreviewScreen, skipOffstage: false),
        findsNothing,
      );
      navigator.currentState!.pop();
      await tester.pumpAndSettle();
      expect(find.text('Profile parent').hitTestable(), findsOneWidget);
      expect(find.byType(ZyraBrowseDesigns), findsNothing);
      expect(find.byType(SeekerProfileScreen), findsNothing);
      expect(tester.takeException(), isNull);
    },
    timeout: const Timeout(Duration(seconds: 25)),
  );

  testWidgets(
    'no-client synthetic own preview survives a harmless theme update',
    (tester) async {
      _seedOwnPhotoProfile('Adam');
      await tester.pumpWidget(
        const MaterialApp(home: MyProfilePreviewScreen()),
      );
      await tester.pumpAndSettle();
      final original = tester.state(find.byType(MyProfilePreviewScreen));
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          home: const MyProfilePreviewScreen(),
        ),
      );
      await tester.pumpAndSettle();
      final viewer = _ownCard(tester);
      expect(tester.state(find.byType(MyProfilePreviewScreen)), same(original));
      expect(viewer.profiles.single.firstName, 'Adam');
      expect(viewer.profiles.single.photos, [_ownPhoto]);
      expect(
        tester.widget<ZyraPullDownBackScope>(find.byKey(_scopeKey)).enabled,
        isTrue,
      );
      expect(find.byKey(_backKey), findsNothing);
      expect(tester.takeException(), isNull);
    },
    timeout: const Timeout(Duration(seconds: 25)),
  );
}

Future<void> _bindProfileOwner(WidgetTester tester, String owner) async {
  await tester.runAsync(() => ZyraAccountState.synchronize(owner));
}

final _ownPhoto = _localPhoto();

String _localPhoto() {
  final photo = img.Image(width: 30, height: 40);
  img.fill(photo, color: img.ColorRgb8(90, 70, 110));
  return 'data:image/png;base64,${base64Encode(img.encodePng(photo))}';
}

void _seedOwnPhotoProfile(String name) {
  ZyraInternalPreviewClient.beginPreview();
  AppState.instance.applyDevPreset(
    name: name,
    gender: 'male',
    dob: DateTime(1997, 3, 14),
    location: 'London',
    plan: ZyraPlan.one,
  );
  AppState.instance.photos = [_ownPhoto];
}
