import 'support/lock52_card_navigation_driver.dart';
import 'support/profile_swipe_driver.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_journey_peer_guardians_presentation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zyra/dev/dev_discovery_directions.dart';
import 'package:zyra/dev/zyra_concept_preview_boundary.dart';
import 'package:zyra/dev/zyra_draft_timeline_presentation.dart';
import 'package:zyra/dev/zyra_draft_compatibility_presentation.dart';
import 'package:zyra/dev/zyra_full_profile_preview.dart';
import 'package:zyra/dev/zyra_membership_preview.dart';
import 'package:zyra/dev/zyra_one_journey_concept_shell.dart';
import 'package:zyra/dev/zyra_one_journey_guardian_cards.dart';
import 'package:zyra/dev/zyra_one_journey_guardian_tabs.dart';
import 'package:zyra/dev/zyra_one_journey_discovery_presentation.dart';
import 'package:zyra/dev/zyra_request_activity_presentation.dart';
import 'package:zyra/dev/zyra_one_journey_inside_page.dart';
import 'package:zyra/dev/zyra_one_journey_inside_state.dart';
import 'package:zyra/dev/zyra_one_journey_options.dart';
import 'package:zyra/dev/zyra_one_journey_tab.dart';
import 'package:zyra/dev/zyra_subscription_wallet_draft.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/dev/zyra_one_journey_options_page.dart';
import 'package:zyra/dev/zyra_one_journey_account_presentation.dart';
import 'package:zyra/dev/zyra_one_journey_browse_designs.dart';
import 'package:zyra/data/zyra_journey_stages.dart';
import 'package:zyra/models/seeker_profile.dart';
import 'package:zyra/screens/wali/seeker_guardian_designs.dart';
import 'package:zyra/dev/zyra_planned_family_messaging_screens.dart';
import 'package:zyra/dev/zyra_planned_link_guardian_panel.dart';
import 'package:zyra/dev/zyra_planned_zyra_code_screen.dart';
import 'package:zyra/services/zyra_account_state.dart';
import 'package:zyra/services/zyra_developer_access.dart';
import 'package:zyra/services/zyra_internal_preview_client.dart';
import 'package:zyra/services/zyra_local_prefs.dart';
import 'package:zyra/state/app_state.dart';
import 'package:zyra/theme/zyra_app_gold_style.dart';
import 'package:zyra/theme/zyra_colors.dart';
import 'package:zyra/theme/zyra_interaction_style.dart';
import 'package:zyra/theme/zyra_text.dart';
import 'package:zyra/widgets/floating_nav_bar.dart';
import 'package:zyra/widgets/zyra_profile_details_page.dart';
import 'package:zyra/widgets/zyra_photo_card_header.dart';
import 'package:zyra/widgets/zyra_browse_designs.dart';
import 'package:zyra/widgets/zyra_guardian_dashboard_profile_card.dart';
import 'package:zyra/widgets/zyra_journey_icon.dart';
import 'package:zyra/widgets/zyra_profile_name_block.dart';
import 'package:zyra/widgets/zyra_segmented_toggle.dart';
import 'package:zyra/widgets/zyra_shell_navigation.dart';
import 'package:zyra/widgets/zyra_browse_next_photo_motion.dart';
import 'package:zyra/widgets/zyra_profile_image.dart';
import 'package:zyra/widgets/zyra_focus_dashboard.dart';

import 'support/zyra_hidden_dev_controls_driver.dart';
import 'support/zyra_qr_assertions.dart';

// Retired control identities remain absence-only regression evidence.
const _historicalBrowseControlNames = [
  'portraitCard',
  'photoStrip',
  'compactList',
  'twoColumnGallery',
  'profileFolio',
  'galleryStack',
  'galleryDuo',
  'galleryMosaic',
  'galleryRail',
  'galleryFrame',
  'gallerySplit',
  'galleryContactSheet',
  'galleryRibbon',
  'galleryAlbum',
  'galleryFocus',
  'peoplePortraitGrid',
  'peopleMosaic',
  'peopleStaggered',
  'peopleEditorialRows',
  'peopleContactSheet',
  'peopleSideBySide',
  'peopleFramedPortraits',
  'peopleFilmstrip',
  'peoplePairedAlbums',
  'peopleSpotlight',
];

const _capture = bool.fromEnvironment('ZYRA_VIEW_REQUEST_CAPTURE');
const _cardLockinCapture = bool.fromEnvironment('ZYRA_CARD_LOCKIN_CAPTURE');
const _simplifiedCapture = bool.fromEnvironment(
  'ZYRA_MY_ZYRA_SIMPLIFIED_CAPTURE',
);
const _requestsCapture = bool.fromEnvironment('ZYRA_REQUESTS_CAPTURE');
const _requestsCaptureDirectory = String.fromEnvironment(
  'ZYRA_REQUESTS_CAPTURE_DIRECTORY',
);
const _useRealFonts =
    _capture || _cardLockinCapture || _simplifiedCapture || _requestsCapture;
const _boundary = ValueKey('view-request-draft-candidate');
const _candidateDirectory =
    'visual/candidates/non_swipe_theme_review_2026_10_09';
const _cardLockinCandidateDirectory =
    'visual/candidates/journey_card_locked_2026_10_09';
const _simplifiedCandidateDirectory =
    'visual/candidates/my_zyra_simplified_2026_10_09';
const _fixture = 'draft-sara';
const _hassan = 'draft-guardian-hassan';
const _yusuf = 'draft-guardian-yusuf';
const _guardianView = 'guardian-card-view-$_yusuf-$_fixture';
const _guardianChat = 'guardian-card-chat-$_yusuf-$_fixture';
const _guardianHistory = 'guardian-card-history-$_yusuf';
const _requestLabels = ['Received', 'Sent', 'Past'];

Finder _key(String value) => find.byKey(ValueKey(value));

Finder _textWithOriginalLabel(String value) => find.byWidgetPredicate(
  (widget) => widget is Text && (widget.semanticsLabel ?? widget.data) == value,
);

SeekerProfile _currentBrowseDetailsProfile(WidgetTester tester) {
  final browse = tester.widget<ZyraOneJourneyBrowseDesigns>(
    find.byType(ZyraOneJourneyBrowseDesigns),
  );
  final profile = browse.profiles[browse.selectedIndex];
  final details = _key('concept_browse_details_${profile.id}');
  expect(details, findsOneWidget);
  final expectedValues = [
    '${profile.firstName} ${profile.surnameLine ?? ''}'.trim(),
    if (profile.age > 0) ...['AGE', '${profile.age}'],
    if (profile.city.trim().isNotEmpty && profile.city.trim() != '—') ...[
      'LOCATION',
      profile.city.trim(),
    ],
    if (profile.publicNationality?.trim().isNotEmpty ?? false) ...[
      'NATIONALITY',
      profile.publicNationality!.trim(),
    ],
    if (profile.publicEthnicity?.trim().isNotEmpty ?? false) ...[
      'ETHNICITY',
      profile.publicEthnicity!.trim(),
    ],
  ];
  for (final value in expectedValues.toSet()) {
    expect(
      find.descendant(
        of: details,
        matching: value == expectedValues.first
            ? _textWithOriginalLabel(value)
            : find.text(value),
      ),
      findsNWidgets(expectedValues.where((item) => item == value).length),
    );
  }
  // LOCK 4 V3 shows the first photo inside the Design 2 details face.
  final avatar = _key('concept_browse_details_avatar_${profile.id}');
  expect(avatar, findsOneWidget);
  final avatarSize = tester.getSize(avatar).width;
  final header = tester.widget<ZyraPhotoCardHeader>(
    find.descendant(of: details, matching: find.byType(ZyraPhotoCardHeader)),
  );
  if (header.compact) {
    expect(_key('compact_photo_header_${profile.id}'), findsOneWidget);
    expect(avatarSize, 64);
  } else {
    expect(avatarSize, inInclusiveRange(72, 150));
  }
  expect(tester.getSize(avatar).height, closeTo(avatarSize, .01));
  final detailsImages = find.descendant(
    of: details,
    matching: find.byType(Image),
  );
  if (profile.photos.isEmpty) {
    expect(detailsImages, findsNothing);
    expect(avatar, findsOneWidget);
  } else {
    final photo = _key('concept_browse_details_avatar_photo_${profile.id}');
    expect(detailsImages, findsOneWidget);
    expect(photo, findsOneWidget);
    expect(
      tester.getSize(photo),
      Size.square(avatarSize - (profile.seekerPlan == ZyraPlan.basic ? 0 : 9)),
    );
    final image = tester.widget<Image>(detailsImages);
    expect(image.image, isA<MemoryImage>());
    expect(
      (image.image as MemoryImage).bytes,
      base64Decode(profile.photos.first.split(',').last),
    );
    expect(image.fit, BoxFit.cover);
    expect(image.alignment, ZyraProfileDetailsPage.photoAlignment);
  }
  expect(
    tester
        .widget<PageView>(_key('concept_browse_photo_swipe_${profile.id}'))
        .controller!
        .page,
    closeTo(0, .01),
  );
  return profile;
}

void _expectBrowsePhoto(WidgetTester tester, SeekerProfile profile, int index) {
  final photo = _key('concept_browse_photo_${profile.id}_$index');
  expect(photo, findsOneWidget);
  final image = tester.widget<Image>(
    find.descendant(of: photo, matching: find.byType(Image)),
  );
  expect(image.image, isA<MemoryImage>());
  expect(
    (image.image as MemoryImage).bytes,
    base64Decode(profile.photos[index].split(',').last),
  );
}

Finder _compatibilityResult(String id) =>
    find.byKey(ValueKey(('draft_journey_compatibility', id)));
Semantics _permissionCircle(WidgetTester tester, String key) =>
    tester.widget<Semantics>(_key(key));

Iterable<ZyraOneJourneyBrowseDesign> get _visibleBrowseDesigns => const [
  ZyraOneJourneyBrowseDesign.portraitCard,
];

Widget _app({
  bool launcher = false,
  bool enabled = true,
  double scale = 1,
  bool reduce = true,
  VoidCallback? onBeforeOpen,
  int? generation,
  bool guardianReviewFixture = false,
}) => MaterialApp(
  navigatorObservers: [ZyraPreviewRouteObserver()],
  debugShowCheckedModeBanner: false,
  theme: ThemeData.dark(),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      textScaler: ZyraText.limitScaler(TextScaler.linear(scale)),
      padding: const EdgeInsets.only(top: 44, bottom: 34),
      viewPadding: const EdgeInsets.only(top: 44, bottom: 34),
      disableAnimations: reduce,
    ),
    child: RepaintBoundary(key: _boundary, child: child!),
  ),
  home: launcher
      ? const Scaffold(body: SizedBox(key: ValueKey('code-fixture-root')))
      : ViewRequestDraftScreen(
          fixture: ZyraShellTestFixture(
            receivedRequest: true,
            guardianTabs: guardianReviewFixture
                ? const ZyraGuardianTabsSnapshot()
                : null,
          ).fixture,
          ownerGeneration: generation ?? ZyraAccountState.generation,
          ownerId: ZyraAccountState.userId,
        ),
);

Future<void> _openCodeFixture(
  WidgetTester tester, {
  VoidCallback? before,
}) async {
  final generation = ZyraAccountState.generation;
  final userId = ZyraAccountState.userId;
  before?.call();
  final navigator = tester.state<NavigatorState>(find.byType(Navigator));
  navigator.push<void>(
    MaterialPageRoute(
      builder: (_) => ViewRequestDraftScreen(
        ownerGeneration: generation,
        ownerId: userId,
        fixture: ZyraShellTestFixture(receivedRequest: true).fixture,
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(_key('dev_discovery_view_request'), findsNothing);
}

Future<void> _mount(
  WidgetTester tester, {
  bool launcher = false,
  bool enabled = true,
  double scale = 1,
  bool reduce = true,
  VoidCallback? onBeforeOpen,
  int? generation,
  Size size = const Size(390, 844),
  bool guardianReviewFixture = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    _app(
      launcher: launcher,
      enabled: enabled,
      scale: scale,
      reduce: reduce,
      onBeforeOpen: onBeforeOpen,
      generation: generation,
      guardianReviewFixture: guardianReviewFixture,
    ),
  );
  await tester.pumpAndSettle();
  final effectiveScaler = MediaQuery.textScalerOf(
    tester.element(find.byKey(_boundary)),
  );
  expect(
    effectiveScaler.scale(17),
    closeTo(scale > ZyraText.maximumTextScale ? 23 : 17 * scale, .0001),
    reason: 'The real-app fixture preserves phone size up to LOCK52 23/17.',
  );
  // Real image codecs finish outside the fake test clock. Wait for the shell's
  // guarded first-frame publication, not an arbitrary number of fake pumps.
  if (!launcher && enabled && generation == null) {
    await tester.runAsync(() async {
      final deadline = DateTime.now().add(const Duration(seconds: 5));
      while (DateTime.now().isBefore(deadline)) {
        final browse = find.byType(ZyraOneJourneyBrowseDesigns);
        if (browse.evaluate().isEmpty) return;
        final deck = tester.widget<ZyraOneJourneyBrowseDesigns>(browse);
        if (deck.profiles.isNotEmpty && deck.profiles.first.photos.isNotEmpty) {
          return;
        }
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await tester.pump();
      }
      fail('The offline Browse deck did not publish prepared photo frames.');
    });
    await tester.pumpAndSettle();
  }
  final failure = tester.takeException();
  if (failure is FlutterError) {
    debugPrint(
      failure.diagnostics.map((node) => node.toStringDeep()).join('\n'),
    );
  }
  expect(failure, isNull);
}

ZyraOneJourneyInsidePage _insidePage(WidgetTester tester) => tester
    .widget<ZyraOneJourneyInsidePage>(find.byType(ZyraOneJourneyInsidePage));

void _expectInside(WidgetTester tester, [String id = _fixture]) {
  expect(find.byType(ZyraOneJourneyInsidePage), findsOneWidget);
  expect(_insidePage(tester).state.peerId, id);
  expect(find.byType(ZyraShellNavigation), findsNothing);
  expect(_key('concept_current_journey_pages'), findsNothing);
}

Future<void> _seedInsideStage(
  WidgetTester tester,
  String stage, {
  bool bothRevealed = false,
}) async {
  await _nav(tester, 1);
  final fixture = zyraShellFixtureFor(tester);
  expect(
    fixture.changeModel(() {
      expect(fixture.model.setPreviewJourneyStage(_fixture, stage), isTrue);
      if (bothRevealed) {
        expect(fixture.model.chooseCompatibilityReveal(_fixture), isTrue);
        expect(fixture.model.simulatePeerCompatibilityReveal(_fixture), isTrue);
      }
    }),
    isTrue,
  );
  await tester.pumpAndSettle();
  await _press(tester, 'draft_journey_$_fixture');
  _expectInside(tester);
}

Future<void> _press(WidgetTester tester, String id) async {
  if (id.startsWith('draft_end_') && !id.startsWith('draft_ended_')) {
    final subject = id.substring('draft_end_'.length);
    if (find.byType(ZyraOneJourneyInsidePage).evaluate().isNotEmpty) {
      expect(_insidePage(tester).state.peerId, subject);
      await _press(tester, 'inside_options');
    } else if (find.byType(ZyraOneJourneyOptionsPage).evaluate().isEmpty) {
      await _nav(tester, 1);
      await _press(tester, 'draft_journey_options_$subject');
    }
    await _press(tester, 'draft_options_end_$subject');
    return;
  }
  if (find.byType(ZyraOneJourneyInsidePage).evaluate().isNotEmpty) {
    final subject = _insidePage(tester).state.peerId;
    if (id == 'draft_salam_$subject' || id == 'draft_reveal_$subject') {
      await _press(tester, 'inside_primary');
      return;
    }
    if (id == 'concept_journey_menu') {
      await _press(tester, 'inside_options');
      return;
    }
  }

  if (await swipeProfileForControlKey(tester, id)) return;
  // LOCK 13 V3 (JOURNEY_TAB/MASTERS/j01–j07,j10–j12): one
  // visible place, a real Continue pill and a pushed options page.
  final rootJourney = RegExp(r'^draft_journey_(draft-[a-z]+)$').firstMatch(id);
  final optionsJourney = RegExp(
    r'^draft_journey_options_(draft-[a-z]+)$',
  ).firstMatch(id);
  if (optionsJourney != null &&
      find.byType(ZyraOneJourneyOptionsPage).evaluate().isNotEmpty) {
    final page = tester.widget<ZyraOneJourneyOptionsPage>(
      find.byType(ZyraOneJourneyOptionsPage),
    );
    if (page.id == optionsJourney.group(1)) {
      await swipeZyraBack(tester);
      return;
    }
  }
  if ((rootJourney != null || optionsJourney != null) &&
      find.byType(ZyraOneJourneyTab).evaluate().isNotEmpty) {
    final subject = (rootJourney ?? optionsJourney)!.group(1)!;
    final reader = tester.widget<ZyraOneJourneyTab>(
      find.byType(ZyraOneJourneyTab),
    );
    final place = reader.journeys.indexWhere(
      (journey) => journey.id == subject,
    );
    expect(
      place,
      greaterThanOrEqualTo(0),
      reason: 'Only an occupied current place may open $subject',
    );
    await _press(tester, 'journey_tab_dot_target_$place');
    if (rootJourney != null) id = 'journey_tab_continue';
  }

  if (id == 'draft_rules') {
    await openZyraDevControls(tester);
    expect(find.text('Page options'), findsNothing);
    expect(_key('dev_controls_close'), findsNothing);
    expect(_key('draft_rules'), findsNothing);
    return;
  }
  if (id == 'draft_back' &&
      find.text('Page options').evaluate().isEmpty &&
      [
        'draft_compatibility_card',
        'concept_activity_requests',
        'concept_activity_ended',
      ].any((key) => _key(key).evaluate().isNotEmpty)) {
    // These leaves now own real Actions controls. Existing return tests must
    // use the shared Back instead of mistaking Actions for Back.
    await _returnPage(tester);
    return;
  }
  if (await pressZyraDevControlKey(tester, id)) return;
  // Code-only fixture setup must not impersonate a member route. Once an
  // actual member target is used, subsequent Back returns that actual page.
  if (zyraShellFixtureFor(tester).setupScopeOpen && id != 'draft_back') {
    await closeZyraDevControls(tester);
  }

  final contextualTab = id.startsWith('concept_journey_preview_')
      ? 1
      : id == 'draft_history'
      ? 2
      : id.startsWith('concept_guardian_plan_')
      ? 3
      : id.startsWith('draft_membership_seeker_')
      ? 4
      : null;
  if (contextualTab != null && _key(id).evaluate().isEmpty) {
    await _nav(tester, contextualTab);
    await _press(tester, 'draft_rules');
  }
  final target = _key(id);
  // PF-10 keeps Filters third in the four-action Browse bar; Compatibility
  // remains on the shared profile card.
  if (id == 'concept_filters' &&
      target.evaluate().isEmpty &&
      _key('concept_browse_menu').evaluate().isNotEmpty) {
    await _press(tester, 'concept_browse_menu');
    await _nav(tester, 2);
    return;
  }
  // Existing safety/Block tests use the actual Report destination exposed by
  // Browse's restored action bar, rather than the replaced full-view icon.
  if (id == 'draft_safety' &&
      target.evaluate().isEmpty &&
      _key('concept_browse_menu').evaluate().isNotEmpty) {
    await _press(tester, 'concept_browse_menu');
    await _nav(tester, 3);
    return;
  }
  // Current production Connections cards deliberately reveal actions inline.
  // Use their genuine headers rather than injecting an expanded state.
  if (target.evaluate().isEmpty) {
    for (final prefix in [
      'draft_accept_',
      'draft_decline_',
      'draft_recipient_',
      'draft_cancel_',
    ]) {
      if (id.startsWith(prefix)) {
        final header = 'concept_request_${id.substring(prefix.length)}_header';
        if (_key(header).evaluate().isNotEmpty) await _press(tester, header);
      }
    }
    if (id.startsWith('concept_saved_') || id.startsWith('draft_journey_')) {
      final header = '${id}_header';
      if (_key(header).evaluate().isNotEmpty) await _press(tester, header);
    }
  }
  if (target.evaluate().isEmpty && id.startsWith('draft_journey_')) {
    final owner = find.byKey(
      const PageStorageKey('concept_connections_page_0'),
    );
    if (owner.evaluate().isNotEmpty) {
      final scrollable = find
          .descendant(of: owner, matching: find.byType(Scrollable))
          .first;
      // Search lazy cards from their real reading origin through gestures.
      // This changes no Journey, permission or card state.
      for (var attempt = 0; attempt < 20; attempt++) {
        final state = tester.state<ScrollableState>(scrollable);
        if (state.position.pixels <= state.position.minScrollExtent) break;
        await tester.drag(owner, const Offset(0, 250));
        await tester.pumpAndSettle();
      }
      await tester.scrollUntilVisible(target, 200, scrollable: scrollable);
      await tester.pumpAndSettle();
    }
  }
  if (target.evaluate().isEmpty) {
    final scrollKey =
        id.startsWith('my-zyra-route-') || id.startsWith('concept-my-')
        ? 'my-zyra-focus-scroll'
        : id.startsWith('concept_settings_')
        ? 'concept-current-settings-scroll'
        : 'concept-current-profile-scroll';
    final owner = _key(scrollKey);
    if (owner.evaluate().isNotEmpty) {
      final scrollable = find
          .descendant(of: owner, matching: find.byType(Scrollable))
          .first;
      await tester.scrollUntilVisible(target, 250, scrollable: scrollable);
      await tester.pumpAndSettle();
    }
  }
  expect(
    target,
    findsOneWidget,
    reason:
        'Target $id; stage=${find.byType(ZyraOneJourneyInsidePage).evaluate().isEmpty ? "none" : _insidePage(tester).state.title}; page=${_key("concept_current_journey_pages").evaluate().isEmpty ? "none" : tester.widget<PageView>(_key("concept_current_journey_pages")).controller?.page}',
  );
  if (id == 'concept_journey_arrival_continue') {
    expect(target.hitTestable(), findsOneWidget);
    await tester.tap(target);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    return;
  }
  if (target.hitTestable().evaluate().isEmpty) {
    await tester.ensureVisible(target);
  }
  await tester.pumpAndSettle();
  // Bounded Browse cards scroll beneath the current floating navigation.
  // Reveal an oversized action in the reading area before selecting a hit point.
  if (find
          .ancestor(of: target, matching: _key('concept_browse_design_scroll'))
          .evaluate()
          .isNotEmpty &&
      tester.getRect(target).bottom >
          tester.view.physicalSize.height / tester.view.devicePixelRatio -
              34 -
              ZyraNavBarMetrics.legacyRestingHeight -
              ZyraNavBarMetrics.bottomInset) {
    await Scrollable.ensureVisible(tester.element(target), alignment: .5);
    await tester.pumpAndSettle();
  }
  final requestControl =
      id.startsWith('concept_request_') && id.endsWith('_header') ||
      id.startsWith('draft_recipient_');
  final bar = find.byType(FloatingNavBar);
  final focusControl =
      id.startsWith('concept-my-') || id == 'focus-notifications';
  if (focusControl && bar.evaluate().length == 1) {
    await Scrollable.ensureVisible(tester.element(target), alignment: 1);
    await tester.pumpAndSettle();
  }
  if (requestControl && bar.evaluate().length == 1) {
    await Scrollable.ensureVisible(tester.element(target), alignment: .12);
    await tester.pumpAndSettle();
  }
  // At large text a legitimate button can be taller than the scroll viewport.
  // Tap its visible intersection, and prove that exact target receives events.
  // Never silence missed-tap warnings or count a no-op as destination coverage.
  var visible = tester
      .getRect(target)
      .intersect(
        Offset.zero & (tester.view.physicalSize / tester.view.devicePixelRatio),
      );
  if (find
      .ancestor(of: target, matching: _key('draft_scroll'))
      .evaluate()
      .isNotEmpty) {
    visible = visible.intersect(tester.getRect(_key('draft_scroll')));
  }
  if ((requestControl || focusControl) && bar.evaluate().length == 1) {
    final size = tester.view.physicalSize / tester.view.devicePixelRatio;
    visible = visible.intersect(
      Rect.fromLTRB(0, 0, size.width, tester.getRect(bar).top),
    );
    for (final viewport
        in find
            .ancestor(of: target, matching: find.byType(Scrollable))
            .evaluate()) {
      visible = visible.intersect(
        tester.getRect(find.byWidget(viewport.widget)),
      );
    }
  }
  expect(visible.width, greaterThan(0));
  expect(visible.height, greaterThan(0));
  final box = tester.renderObject<RenderBox>(target);
  final local = box.globalToLocal(visible.center);
  final alignment = Alignment(
    2 * local.dx / box.size.width - 1,
    2 * local.dy / box.size.height - 1,
  );
  expect(
    target.hitTestable(at: alignment),
    findsOneWidget,
    reason:
        '$id box=${tester.getRect(target)} visible=$visible local=$local alignment=$alignment callback=${id.startsWith("draft_begin_") ? _action(tester, id) : "unchecked"} scroll=${_key("draft_scroll").evaluate().isNotEmpty ? tester.getRect(_key("draft_scroll")) : "none"} hits=${tester.hitTestOnBinding(visible.center).path.map((hit) => hit.target.runtimeType).toList()}',
  );
  await tester.tapAt(visible.center);
  await tester.pumpAndSettle();
  final failure = tester.takeException();
  if (failure is FlutterError) {
    debugPrint(
      failure.diagnostics.map((node) => node.toStringDeep()).join('\n'),
    );
  }
  expect(failure, isNull);
}

VoidCallback _callback(WidgetTester tester, String id) {
  final callback = _action(tester, id);
  expect(callback, isNotNull, reason: '$id must expose its real action.');
  return callback!;
}

Future<void> _nav(WidgetTester tester, int index) async {
  // Full-page production destinations correctly hide the bottom navigation.
  // Close page controls, then use actual Back for their owned leaves.
  for (
    var depth = 0;
    find.byType(ZyraShellNavigation).evaluate().isEmpty && depth < 6;
    depth++
  ) {
    if (find.text('Page options').evaluate().isNotEmpty ||
        _key('concept_pull_down_back_scope').evaluate().isEmpty) {
      await returnZyraPreviewPage(tester);
    } else {
      await _returnPage(tester);
    }
  }
  final nav = tester.widget<ZyraShellNavigation>(
    find.byType(ZyraShellNavigation),
  );
  if (nav.items.first.label == 'Network') index = const [2, 0, 3, 4][index];
  nav.onTap(index);
  await tester.pumpAndSettle();
  final failure = tester.takeException();
  if (failure is FlutterError) {
    debugPrint(
      failure.diagnostics.map((node) => node.toStringDeep()).join('\n'),
    );
  }
  if (failure is FlutterError) {
    for (final element
        in find
            .byWidgetPredicate((widget) => widget is Row || widget is Column)
            .evaluate()) {
      final row = element.renderObject;
      if (row is! RenderFlex || !row.hasSize) continue;
      var width = 0.0;
      row.visitChildren((child) {
        if (child is RenderBox && child.hasSize) {
          width += row.direction == Axis.horizontal
              ? child.size.width
              : child.size.height;
        }
      });
      if (width >
          (row.direction == Axis.horizontal
                  ? row.size.width
                  : row.size.height) +
              .1) {
        final ancestors = <String>[];
        element.visitAncestorElements((ancestor) {
          ancestors.add(ancestor.widget.runtimeType.toString());
          return ancestors.length < 14;
        });
        final copy = find
            .descendant(
              of: find.byWidget(element.widget),
              matching: find.byType(Text),
            )
            .evaluate()
            .map(
              (child) =>
                  (child.widget as Text).data ??
                  (child.widget as Text).textSpan?.toPlainText(),
            )
            .toList();
        debugPrint(
          'Measured overflowing ${row.direction}: ${row.debugCreator}; size=${row.size}; child extent=$width; ancestors=$ancestors; copy=$copy',
        );
      }
    }
  }
  expect(failure, isNull, reason: 'Root navigation destination $index');
}

Future<void> _openHaptics(WidgetTester tester) async {
  expect(_key('concept_personalisation'), findsNothing);
  await _press(tester, 'concept_settings');
  await _press(tester, 'concept_settings_haptics');
  expect(_key('zyra-haptic-strength-slider'), findsOneWidget);
}

Future<void> _changeLocalHaptics(WidgetTester tester) async {
  await _openHaptics(tester);
  final slider = _key('zyra-haptic-strength-slider');
  final control = tester.widget<Slider>(slider);
  final next = control.value == 4 ? 1.0 : 4.0;
  control.onChangeStart!(control.value);
  control.onChanged!(next);
  control.onChangeEnd!(next);
  await tester.pumpAndSettle();
  expect(tester.widget<Slider>(slider).value, next);
}

Offset _visibleTabBodyPoint(WidgetTester tester, Finder target) {
  final body = tester.getRect(target);
  final bar = tester.getRect(_key('compact-nav-surface'));
  final screenWidth =
      tester.view.physicalSize.width / tester.view.devicePixelRatio;
  final visible = body.intersect(Rect.fromLTRB(0, 0, screenWidth, bar.top));
  expect(visible.isEmpty, isFalse, reason: 'The reading area is above tabs.');
  return visible.center;
}

Future<void> _tapRootNav(WidgetTester tester, String label) async {
  await expandZyraPreviewTabBarIfIdle(tester);
  final navigation = tester.widget<ZyraShellNavigation>(
    find.byType(ZyraShellNavigation),
  );
  final index = navigation.items.indexWhere((item) => item.label == label);
  expect(index, greaterThanOrEqualTo(0));
  final item = navigation.items[index];
  final target = find.descendant(
    of: find.byType(ZyraShellNavigation),
    matching: item.useJourneyGlyph
        ? find.byType(ZyraJourneyIcon)
        : find.byIcon(item.icon),
  );
  expect(target, findsOneWidget);
  // Canonical current navigation deliberately puts IgnorePointer around each
  // icon cell: its one bar-wide detector owns the real touch gesture.
  final touchBar = find
      .ancestor(
        of: target,
        matching: find.byWidgetPredicate(
          (widget) => widget is GestureDetector && widget.onTapDown != null,
        ),
      )
      .first;
  expect(touchBar.hitTestable(), findsOneWidget);
  final point = tester.getCenter(target);
  expect(tester.getRect(touchBar).contains(point), isTrue);
  await tester.tapAt(point);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  expect(
    tester
        .widget<ZyraShellNavigation>(find.byType(ZyraShellNavigation))
        .currentIndex,
    index,
  );
}

Future<void> _openGallerySara(WidgetTester tester) async {
  // Current Browse is the real public-card action surface; it no longer opens
  // a gallery-only full-photo route. Exercise that current surface for guards.
  await _nav(tester, 0);
  expect(find.byType(ZyraOneJourneyBrowseDesigns), findsOneWidget);
  expect(_key('draft_profile_$_fixture'), findsOneWidget);
}

Future<void> _openBrowseSafety(WidgetTester tester, String id) async {
  for (var attempt = 0; attempt < 8; attempt++) {
    final browse = tester.widget<ZyraOneJourneyBrowseDesigns>(
      find.byType(ZyraOneJourneyBrowseDesigns),
    );
    if (browse.profiles[browse.selectedIndex].id == id) break;
    await _press(tester, 'concept_next_profile');
  }
  final browse = tester.widget<ZyraOneJourneyBrowseDesigns>(
    find.byType(ZyraOneJourneyBrowseDesigns),
  );
  expect(browse.profiles[browse.selectedIndex].id, id);
  await _press(tester, 'draft_safety');
}

ZyraOneJourneyGuardianCards _guardianCards(WidgetTester tester) =>
    tester.widget(find.byType(ZyraOneJourneyGuardianCards));

ZyraGuardianCardJourney _guardianJourney(
  WidgetTester tester,
  String guardian,
) => _guardianCards(
  tester,
).journeysFor(guardian).singleWhere((journey) => journey.id == _fixture);

Future<void> _openAdditionalGuardian(WidgetTester tester) async {
  if (_key(_guardianView).evaluate().isNotEmpty) return;
  if (_key(_guardianHistory).evaluate().isEmpty) {
    await _press(tester, 'guardian-card-dot-target-1');
  }
}

Future<void> _filterPage(WidgetTester tester, int target) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  int active() => _key('concept_age_0').evaluate().isNotEmpty
      ? 0
      : _key('concept_where_0').evaluate().isNotEmpty
      ? 1
      : _key('filter_search_nationality').evaluate().isNotEmpty
      ? 2
      : 3;
  while (active() != target) {
    await tapFilterStep(tester, active() < target ? 1 : -1);
  }
}

// Sets the criterion used by existing deck/history regression fixtures.
// Multi-selection behavior is exercised separately by LOCK10 interaction tests.
Future<void> _chooseBrowseFilter(
  WidgetTester tester,
  String field,
  String label,
) async {
  await _filterPage(
    tester,
    field == 'country'
        ? 1
        : field == 'nationality'
        ? 2
        : 3,
  );
  if (field == 'country') {
    await _press(tester, 'concept_where_1');
    await _press(tester, 'concept_country');
    await tester.enterText(find.byType(TextField), label);
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
  } else {
    final index = field == 'nationality' ? 2 : 3;
    Finder removals() => find.byWidgetPredicate(
      (w) =>
          w is InkWell && w.key.toString().contains('filter_remove_${index}_'),
    );
    while (removals().evaluate().isNotEmpty) {
      await tester.tap(removals().first);
      await tester.pumpAndSettle();
    }
    if (label != 'Any') {
      final plain = label.split(' (').first;
      await tester.enterText(_key('filter_search_$field'), plain);
      await tester.pumpAndSettle();
      await tester.tap(find.text(plain).last);
    }
  }
  await tester.pumpAndSettle();
  await _filterPage(tester, 0);
  expect(tester.takeException(), isNull);
}

VoidCallback? _action(WidgetTester tester, String id) {
  if (isZyraFixtureCommandKey(id) ||
      ['draft_close', 'dev_controls_close'].contains(id)) {
    return captureZyraFixtureCommand(tester, id);
  }
  final target = tester.widget<Widget>(_key(id));
  if (target is ButtonStyleButton) return target.onPressed;
  if (target is InkWell) return target.onTap;
  if (target is GestureDetector) return target.onTap;
  final ink = find.descendant(of: _key(id), matching: find.byType(InkWell));
  if (ink.evaluate().isNotEmpty) return tester.widget<InkWell>(ink.first).onTap;
  throw TestFailure(
    '$id has an unsupported action type: ${target.runtimeType}.',
  );
}

Future<void> _sendRequest(WidgetTester tester) async {
  await _press(tester, 'draft_profile_$_fixture');
  expect(find.byType(ZyraOneJourneyBrowseDesigns), findsOneWidget);
  expect(find.byType(ZyraOneJourneyBrowsePresentation), findsNothing);
  expect(_key('draft_confirm_request'), findsNothing);
  await _openRequests(tester, sent: true);
}

Future<void> _openRequests(WidgetTester tester, {bool sent = false}) async {
  await _nav(tester, 2);
  await _press(tester, 'concept-my-requests');
  await _press(tester, 'draft_requests_${sent ? 1 : 0}');
}

Future<void> _revealSentContent(WidgetTester tester, Finder target) async {
  final pager = tester.widget<PageView>(_key('request_activity_pager'));
  expect(pager.controller!.page, closeTo(1, .001));
  final list = find.byKey(const PageStorageKey('concept_connections_page_1'));
  expect(list, findsOneWidget);
  final scrollable = find.descendant(
    of: list,
    matching: find.byType(Scrollable),
  );
  expect(scrollable, findsOneWidget);
  final position = tester.state<ScrollableState>(scrollable).position;
  expect(position.axis, Axis.vertical);
  bool visible() {
    if (target.evaluate().isEmpty) return false;
    final body = tester.getRect(list);
    final tabs = tester.getRect(_key('compact-nav-surface'));
    final readingArea = body.intersect(
      Rect.fromLTRB(body.left, body.top, body.right, tabs.top),
    );
    return !readingArea.isEmpty && tester.getRect(target).overlaps(readingArea);
  }

  // On compact Larger Text the floating bar covers the list's centre.
  // Start each gesture in the visible reading area above it.
  for (var attempt = 0; attempt < 12 && !visible(); attempt++) {
    final before = position.pixels;
    await tester.dragFrom(
      _visibleTabBodyPoint(tester, list),
      const Offset(0, -64),
    );
    await tester.pumpAndSettle();
    expect(position.pixels, greaterThan(before));
  }
  expect(
    visible(),
    isTrue,
    reason: 'Sent content is reachable above the tabs.',
  );
}

Finder _returnSemantics() => find
    .descendant(
      of: _key('concept_pull_down_back_scope'),
      matching: find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.onDismiss != null,
      ),
    )
    .first;

Future<void> _returnPage(WidgetTester tester, {Finder? from}) async {
  final scope = _key('concept_pull_down_back_scope');
  expect(scope, findsOneWidget);
  if (from != null) {
    expect(find.descendant(of: scope, matching: from), findsOneWidget);
  }
  await returnZyraPreviewPage(tester);
}

Future<void> _openEnded(WidgetTester tester) async {
  await _nav(tester, 2);
  await _press(tester, 'concept-my-ended');
}

Future<void> _selectBrowseDesign(
  WidgetTester tester,
  ZyraOneJourneyBrowseDesign design,
) async {
  expect(design, ZyraOneJourneyBrowseDesign.portraitCard);
  expect(
    tester
        .widget<ZyraOneJourneyBrowseDesigns>(
          find.byType(ZyraOneJourneyBrowseDesigns),
        )
        .design,
    design,
  );
}

Future<void> _confirmGuardianMain(
  WidgetTester tester, {
  required bool remove,
}) async {
  final base = remove ? 'guardian-clear-main' : 'guardian-make-main';
  await _press(tester, 'guardian-card-menu');
  await _press(tester, base);
  final confirm = find.byKey(ValueKey('$base-confirmation-approve'));
  expect(confirm, findsOneWidget);
  if (confirm.hitTestable().evaluate().isEmpty) {
    await tester.ensureVisible(confirm);
  }
  expect(confirm.hitTestable(), findsOneWidget);
  await tester.tap(confirm);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  if (!remove) {
    expect(_key('concept_main_guardian_notice'), findsNothing);
  }
  final people = _guardianCards(tester).people;
  expect(people.where((card) => card.person.isMain).length, remove ? 0 : 1);
}

Future<void> _fillJourney(WidgetTester tester) async {
  await _nav(tester, 1);
  await _press(tester, 'draft_rules');
  expect(_key('draft_fill'), findsNothing);
  await _press(tester, 'concept_journey_preview_1');
  await _press(tester, 'draft_journey_$_fixture');
}

Future<void> _seedJourneyCards(WidgetTester tester, int count) async {
  await _nav(tester, 1);
  await _press(tester, 'draft_rules');
  await _press(tester, 'concept_journey_preview_$count');
  // LOCK 13 V3: all occupied places remain in the projection, with only
  // the selected full-height photo card mounted at a time.
  final reader = tester.widget<ZyraOneJourneyTab>(
    find.byType(ZyraOneJourneyTab),
  );
  expect(reader.journeys, hasLength(count));
  expect(
    reader.journeys.map((card) => card.id),
    draftProfiles.skip(1).take(count).map((profile) => profile.id),
  );
}

Future<void> _cancelJourneyOptions(WidgetTester tester) async {
  final options = tester.widget<ZyraConceptJourneyOptions>(
    find.byType(ZyraConceptJourneyOptions),
  );
  if (options.lockedPage) {
    await swipeZyraBack(tester);
    expect(find.byType(ZyraConceptJourneyOptions), findsNothing);
    expect(tester.takeException(), isNull);
    return;
  }
  if (options.inline) {
    expect(find.byType(BottomSheet), findsNothing);
    await swipeZyraBack(tester);
    expect(find.byType(ZyraConceptJourneyOptions), findsNothing);
    expect(tester.takeException(), isNull);
    return;
  }
  final cancel = find.widgetWithText(OutlinedButton, 'Cancel');
  expect(cancel, findsOneWidget);
  await tester.ensureVisible(cancel);
  await tester.pumpAndSettle();
  expect(cancel.hitTestable(), findsOneWidget);
  await tester.tap(cancel);
  await tester.pumpAndSettle();
  expect(find.byType(ZyraConceptJourneyOptions), findsNothing);
  expect(tester.takeException(), isNull);
}

Future<void> _advanceStage(WidgetTester tester) async {
  final fixture = zyraShellFixtureFor(tester);
  expect(
    fixture.changeModel(() {
      expect(fixture.model.chooseStageContinue(_fixture), isTrue);
      expect(fixture.model.simulatePeerStageContinue(_fixture), isTrue);
      expect(
        fixture.model.stageFor(_fixture)?.order == 2
            ? fixture.model.beginBioStep(_fixture)
            : fixture.model.advanceStage(_fixture),
        isTrue,
      );
    }),
    isTrue,
  );
  await tester.pumpAndSettle();
}

Future<void> _completeBioStep(WidgetTester tester) async {
  final fixture = zyraShellFixtureFor(tester);
  expect(
    fixture.changeModel(() {
      final model = fixture.model;
      expect(model.isBioStepOpen(_fixture), isTrue);
      expect(model.simulatePeerBioContinue(_fixture), isFalse);
      expect(model.chooseBioReveal(_fixture), isTrue);
      expect(model.simulatePeerBioReveal(_fixture), isTrue);
      expect(model.canViewJourneyBio(_fixture), isFalse);
      expect(model.chooseBioContinue(_fixture), isTrue);
      expect(model.canViewJourneyBio(_fixture), isFalse);
      expect(model.simulatePeerBioContinue(_fixture), isTrue);
      expect(model.completeBioStep(_fixture), isTrue);
      expect(model.canViewJourneyBio(_fixture), isTrue);
    }),
    isTrue,
  );
  await tester.pumpAndSettle();
}

class _NoNetwork extends HttpOverrides {
  int attempts = 0;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    attempts++;
    throw StateError('The synthetic concept must not create an HTTP client.');
  }
}

ZyraRequestActivityPresentation _selector(
  WidgetTester tester,
  List<String> labels,
) => tester
    .widgetList<ZyraRequestActivityPresentation>(
      find.byType(ZyraRequestActivityPresentation),
    )
    .singleWhere((widget) => listEquals(widget.labels, labels));

ValueChanged<int> _retainedRequestTabs(WidgetTester tester) {
  final callbacks = [
    for (var index = 0; index < _requestLabels.length; index++)
      tester.widget<InkWell>(_key('draft_requests_$index')).onTap!,
  ];
  return (index) => callbacks[index]();
}

void _expectRequestTabs(
  WidgetTester tester,
  ZyraRequestActivityPresentation selector,
) {
  expect(selector.labels, _requestLabels);
  for (var index = 0; index < _requestLabels.length; index++) {
    final tab = _key('draft_requests_$index');
    expect(tab, findsOneWidget);
    expect(tester.getSize(tab).height, 42);
    final semantics = tester
        .widgetList<Semantics>(
          find.ancestor(of: tab, matching: find.byType(Semantics)),
        )
        .firstWhere(
          (widget) => widget.properties.label == _requestLabels[index],
        );
    expect(semantics.properties.selected, selector.selectedIndex == index);
    expect(semantics.properties.inMutuallyExclusiveGroup, isTrue);
    expect(tester.widget<InkWell>(tab).onTap, isNotNull);
  }
}

void _expectSingleMyZyra(WidgetTester tester) {
  final dashboard = tester.widget<ZyraFocusDashboard>(
    find.byType(ZyraFocusDashboard),
  );
  // LOCK 15 V3, MY_ZYRA/MASTERS/m01–m06: one Focus item at a
  // time with four permanent route tiles, separate from Journey cards.
  expect(dashboard.tiles, hasLength(4));
  // The lazy list may keep Quick access below the reading viewport. Confirm
  // the permanent destination contract without moving its preserved scroll.
  for (final id in [
    'concept-my-requests',
    'concept-my-introductions',
    'concept-my-ended',
  ]) {
    expect(dashboard.tiles.where((card) => card.id == id), hasLength(1));
  }
  expect(dashboard.previewControls, isNull);
  expect(_key('focus-area'), findsOneWidget);
  expect(find.text('My ZYRA'), findsOneWidget);
  expect(find.byType(ZyraSegmentedToggle), findsNothing);
  expect(find.byType(PageView), findsNothing);
  expect(_key('my-zyra-now-tab'), findsNothing);
  expect(_key('my-zyra-insights-tab'), findsNothing);
  expect(_key('my-zyra-insights-empty'), findsNothing);
  expect(_key('my-zyra-route-concept-saved'), findsNothing);
  expect(_key('my-zyra-route-concept-my-paused'), findsNothing);
  expect(find.text('Saved'), findsNothing);
  expect(find.text('Paused Journeys'), findsNothing);
}

Future<void> _captureCandidate(
  WidgetTester tester,
  String filename, {
  bool cardLockin = false,
  bool requests = false,
}) async {
  if (requests) {
    if (!_requestsCapture) return;
    expect(_requestsCaptureDirectory, startsWith('/'));
  } else {
    if (!_simplifiedCapture && !(cardLockin ? _cardLockinCapture : _capture)) {
      return;
    }
  }
  expect(autoUpdateGoldenFiles, isTrue);
  // Capture the stable destination after the informational local notice.
  await tester.pump(const Duration(seconds: 3));
  // Browse owns the full viewport; other pages can have their own nested
  // vertical scrollers. Reset only visible vertical positions under this
  // capture root, retaining the selected horizontal page and request segment.
  for (final state in tester.stateList<ScrollableState>(
    find.descendant(
      of: find.byKey(_boundary),
      matching: find.byType(Scrollable),
    ),
  )) {
    if (axisDirectionToAxis(state.widget.axisDirection) == Axis.vertical &&
        state.position.hasContentDimensions) {
      state.position.jumpTo(state.position.minScrollExtent);
    }
  }
  await tester.pumpAndSettle();
  await _settlePaintedImages(tester);
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_boundary),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await expectLater(
        bytes!.buffer.asUint8List(),
        matchesGoldenFile(
          '${requests
              ? _requestsCaptureDirectory
              : _simplifiedCapture
              ? _simplifiedCandidateDirectory
              : cardLockin
              ? _cardLockinCandidateDirectory
              : _candidateDirectory}/$filename.png',
        ),
      );
    } finally {
      image.dispose();
    }
  });
}

Future<void> _settlePaintedImages(WidgetTester tester) async {
  final images = tester.widgetList<Image>(find.byType(Image)).toList();
  // A valid byte decode is not evidence the actual UI painted its photos.
  // Let each genuine mounted provider deliver a frame outside FakeAsync.
  await tester.runAsync(() async {
    for (final widget in images) {
      expect(
        widget.image,
        isA<MemoryImage>(),
        reason: 'Concept photos must use the actual local image provider.',
      );
      final context = tester.element(find.byWidget(widget));
      final stream = widget.image.resolve(
        createLocalImageConfiguration(context),
      );
      final painted = Completer<void>();
      final listener = ImageStreamListener(
        (info, _) {
          info.dispose();
          if (!painted.isCompleted) painted.complete();
        },
        onError: (error, stack) {
          if (!painted.isCompleted) painted.completeError(error, stack);
        },
      );
      stream.addListener(listener);
      try {
        await painted.future.timeout(const Duration(seconds: 10));
      } finally {
        stream.removeListener(listener);
      }
    }
  });
  await tester.pumpAndSettle();
  for (final widget in images) {
    final raw = find.descendant(
      of: find.byWidget(widget),
      matching: find.byType(RawImage),
    );
    expect(
      raw,
      findsOneWidget,
      reason: 'An actual mounted photo must paint, not fall back.',
    );
    expect(tester.widget<RawImage>(raw).image, isNotNull);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final previousFatalHitTests = WidgetController.hitTestWarningShouldBeFatal;

  setUpAll(() async {
    WidgetController.hitTestWarningShouldBeFatal = true;
    final reading = FontLoader('PoppinsViewRequestDraftAudit');
    for (final weight in [
      'ExtraLight',
      'Light',
      'Regular',
      'Medium',
      'SemiBold',
      'Bold',
    ]) {
      reading.addFont(
        Future.value(
          ByteData.sublistView(
            File('assets/fonts/Poppins-$weight.ttf').readAsBytesSync(),
          ),
        ),
      );
    }
    await reading.load();
    if (!_useRealFonts) return;
    final wordmark = FontLoader('SyneViewRequestDraftAudit')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            File('assets/fonts/Syne-SemiBold.ttf').readAsBytesSync(),
          ),
        ),
      );
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await Future.wait([wordmark.load(), icons.load()]);
  });

  tearDownAll(() {
    WidgetController.hitTestWarningShouldBeFatal = previousFatalHitTests;
  });

  setUp(() {
    ZyraText.useTestFontStubs = true;
    ZyraText.testReadingFontFamily = _useRealFonts
        ? 'PoppinsViewRequestDraftAudit'
        : null;
    ZyraText.testWordmarkFontFamily = _useRealFonts
        ? 'SyneViewRequestDraftAudit'
        : null;
    ZyraAccountState.resetForTesting();
    ZyraDeveloperAccess.resetAuthorizationForTesting();
    ZyraDeveloperAccess.setAuthorizedForTesting(true);
    AppState.instance.resetForAccountChange();
    ZyraAccountState.clearImagesForTesting = () async {};
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
    final previousErrorHandler = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exceptionAsString().contains('RenderFlex overflowed')) {
        debugPrint(details.toString());
        debugPrint(
          details.informationCollector
                  ?.call()
                  .map((node) => node.toStringDeep())
                  .join('\n') ??
              'No render diagnostic collector supplied.',
        );
      }
      previousErrorHandler?.call(details);
    };
    addTearDown(() => FlutterError.onError = previousErrorHandler);
  });

  tearDown(() {
    ZyraDeveloperAccess.setAuthorizedForTesting(false);
    ZyraDeveloperAccess.resetAuthorizationForTesting();
    ZyraText.useTestFontStubs = false;
    ZyraText.testReadingFontFamily = null;
    ZyraText.testWordmarkFontFamily = null;
    ZyraAccountState.clearImagesForTesting = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  testWidgets(
    'Browse filters Apply, Back and Clear preserve public sample boundaries',
    (tester) async {
      final network = _NoNetwork();
      await HttpOverrides.runWithHttpOverrides(() async {
        await _mount(tester);
        ZyraOneJourneyBrowseDesigns browse() =>
            tester.widget<ZyraOneJourneyBrowseDesigns>(
              find.byType(ZyraOneJourneyBrowseDesigns),
            );
        final original = browse().profiles.map((p) => p.id).toList();
        final sara = browse().profiles.firstWhere((p) => p.id == _fixture);
        expect(sara.publicNationality, 'Pakistani');
        expect(sara.publicEthnicity, 'Pakistani');
        await _press(tester, 'concept_filters');
        expect(find.text('Sample people only'), findsNothing);
        expect(find.text('City'), findsNothing);
        await _chooseBrowseFilter(tester, 'nationality', 'Pakistani (PK)');
        await returnZyraPreviewPage(tester);
        expect(browse().profiles.map((p) => p.id), original);
        await _press(tester, 'concept_filters');
        await _chooseBrowseFilter(tester, 'country', 'United Kingdom');
        await _chooseBrowseFilter(tester, 'nationality', 'Pakistani (PK)');
        await _chooseBrowseFilter(tester, 'ethnicity', 'Pakistani');
        await _press(tester, 'concept_age_1');
        final slider = tester.widget<RangeSlider>(_key('concept_age_range'));
        slider.onChanged!(const RangeValues(27, 27));
        await tester.pumpAndSettle();
        await _press(tester, 'concept_apply_filter');
        expect(browse().profiles.map((p) => p.id), [_fixture]);
        await _press(tester, 'concept_filters');
        await _press(tester, 'concept_age_1');
        tester.widget<RangeSlider>(_key('concept_age_range')).onChanged!(
          const RangeValues(60, 70),
        );
        await tester.pumpAndSettle();
        await _press(tester, 'concept_apply_filter');
        expect(find.byType(ZyraOneJourneyBrowseDesigns), findsNothing);
        expect(find.text('No profiles in this view.'), findsOneWidget);
        await _press(tester, 'concept_clear_filters');
        expect(browse().profiles.map((p) => p.id), original);
        await _press(tester, 'concept_filters');
        expect(find.text('Clear'), findsOneWidget);
        expect(_key('concept_age_range'), findsNothing);
        await returnZyraPreviewPage(tester);
      }, network);
      expect(network.attempts, 0);
    },
  );

  testWidgets(
    'retained filter slider cannot write after an editing-session ABA',
    (tester) async {
      await _mount(tester);
      await _press(tester, 'concept_filters');
      await _press(tester, 'concept_age_1');
      final oldSlider = tester
          .widget<RangeSlider>(_key('concept_age_range'))
          .onChanged!;
      await returnZyraPreviewPage(tester);
      await _press(tester, 'concept_filters');
      await _press(tester, 'concept_age_1');
      oldSlider(const RangeValues(60, 70));
      await tester.pumpAndSettle();
      expect(
        tester.widget<RangeSlider>(_key('concept_age_range')).values,
        const RangeValues(18, 70),
      );
      await _press(tester, 'concept_apply_filter');
      expect(find.byType(ZyraOneJourneyBrowseDesigns), findsOneWidget);
    },
  );

  testWidgets(
    'hidden controls keep one animation dropdown and no Browse designs',
    (tester) async {
      await _mount(tester);
      expect(_key('draft_close'), findsNothing);
      expect(_key('draft_back'), findsNothing);
      expect(_key('dev_controls_hold_surface'), findsNothing);
      expect(_key('draft_rules'), findsNothing);
      await _press(tester, 'draft_rules');
      expect(_key('draft_rules'), findsNothing);
      expect(find.text('Page options'), findsNothing);
      expect(_key('draft_back'), findsNothing);
      expect(_key('dev_controls_close'), findsNothing);
      expect(
        find.byType(DropdownButtonFormField<ZyraBrowseNextMotion>),
        findsNothing,
      );
      for (final name in _historicalBrowseControlNames) {
        expect(_key('concept_browse_design_$name'), findsNothing);
      }
      await _press(tester, 'draft_back');
      expect(
        tester
            .widget<ZyraOneJourneyBrowseDesigns>(
              find.byType(ZyraOneJourneyBrowseDesigns),
            )
            .design,
        ZyraOneJourneyBrowseDesign.portraitCard,
      );
    },
  );

  for (final viewport in const [
    (size: Size(390, 844), scale: 1.0),
    (size: Size(320, 568), scale: 1.4),
    (size: Size(320, 568), scale: 2.0),
  ]) {
    testWidgets(
      'Journey title and locked empty state remain nav-safe ${viewport.scale}',
      (tester) async {
        await _mount(tester, size: viewport.size, scale: viewport.scale);
        await _nav(tester, 1);
        final titleFinder = find.text('Journey');
        final title = tester.widget<Text>(titleFinder);
        expect(title.style?.fontSize, 28);
        final titleRect = tester.getRect(titleFinder);
        expect(titleRect.left, closeTo(20, .1));
        expect(titleRect.top, lessThan(85));
        final reader = tester.widget<ZyraOneJourneyTab>(
          find.byType(ZyraOneJourneyTab),
        );
        expect(reader.capacity, 3);
        expect(reader.journeys, isEmpty);
        expect(_key('journey_tab_card'), findsNothing);
        expect(_key('journey_tab_dot_target_0'), findsNothing);
        expect(find.text('No Journey yet'), findsOneWidget);
        final copy = find.textContaining('You have 3 places.');
        await tester.ensureVisible(copy);
        await tester.pumpAndSettle();
        final paragraph = tester.renderObject<RenderParagraph>(copy);
        expect(paragraph.didExceedMaxLines, isFalse);
        expect(
          tester.widget<Text>(copy).overflow,
          isNot(TextOverflow.ellipsis),
        );
        expect(copy.hitTestable(), findsOneWidget);
        final browse = _key('journey_tab_browse');
        await tester.ensureVisible(browse);
        await tester.pumpAndSettle();
        expect(browse.hitTestable(), findsOneWidget);
        expect(
          tester.getRect(browse).bottom,
          lessThan(tester.getRect(find.byType(FloatingNavBar)).top),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final guardian in [_hassan, _yusuf]) {
    // Q35 (R2): check the live LOCK 19 card and its guarded permission action.
    testWidgets(
      'Basic $guardian has view but no chat including forged local writes',
      (tester) async {
        await _mount(tester);
        await _fillJourney(tester);
        await _nav(tester, 3);
        if (guardian == _yusuf) {
          await _openAdditionalGuardian(tester);
        }
        final stale = _guardianCards(tester).onPermission;
        await _press(tester, 'draft_rules');
        await _press(tester, 'concept_guardian_plan_${guardian}_0');
        await _press(tester, 'draft_back');
        final view = _key('guardian-card-view-$guardian-$_fixture');
        if (view.evaluate().isEmpty) {
          await _press(
            tester,
            'guardian-card-dot-target-${guardian == _hassan ? 0 : 1}',
          );
        }
        expect(view, findsOneWidget);
        expect(
          _permissionCircle(
            tester,
            'guardian-card-chat-$guardian-$_fixture',
          ).properties.toggled,
          isNull,
        );
        final basic = _guardianJourney(tester, guardian);
        expect((basic.view, basic.chat), (true, false));
        final forged = _guardianCards(tester).onPermission;
        forged(guardian, _fixture, chat: true);
        stale(guardian, _fixture, chat: true);
        await tester.pumpAndSettle();
        expect(_guardianJourney(tester, guardian).chat, isFalse);
        final card = _guardianCards(
          tester,
        ).people.singleWhere((card) => card.person.id == guardian);
        expect(card.basic, isTrue);
        expect(_key('guardian_chat'), findsNothing);
        await _press(tester, 'draft_rules');
        await _press(tester, 'concept_guardian_plan_${guardian}_1');
        await _press(tester, 'draft_back');
        expect(
          _guardianCards(
            tester,
          ).people.singleWhere((card) => card.person.id == guardian).basic,
          isFalse,
        );
        expect(_guardianJourney(tester, guardian).chat, guardian == _hassan);
        if (guardian == _yusuf) {
          // Reopen from another tab to capture a new, live access lease.
          await _nav(tester, 2);
          await _nav(tester, 3);
          await _openAdditionalGuardian(tester);
          final chat = _permissionCircle(tester, _guardianChat).properties;
          expect(chat.onTap, isNotNull);
          chat.onTap!();
          await tester.pumpAndSettle();
          expect(_guardianJourney(tester, guardian).chat, isTrue);
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final action in ['hide', 'block']) {
    testWidgets(
      'fictional $action excludes Browse but retains ended archive without stale writes',
      (tester) async {
        final network = _NoNetwork();
        await HttpOverrides.runWithHttpOverrides(() async {
          await _mount(tester);
          await _fillJourney(tester);
          await _press(tester, 'draft_end_$_fixture');
          await _press(tester, 'draft_confirm_end_$_fixture');
          await _nav(tester, 0);
          final browse = tester.widget<ZyraOneJourneyBrowseDesigns>(
            find.byType(ZyraOneJourneyBrowseDesigns),
          );
          expect(browse.profiles.map((p) => p.id), contains(_fixture));
          expect(
            browse.canRequest!(
              browse.profiles.firstWhere((p) => p.id == _fixture),
            ),
            isFalse,
          );
          await _press(tester, 'concept_browse_open_$_fixture');
          await _press(tester, 'draft_safety');
          final staleOther = _callback(
            tester,
            'draft_safety_${action == 'hide' ? 'block' : 'hide'}',
          );
          await _press(tester, 'draft_safety_$action');
          staleOther();
          await tester.pumpAndSettle();
          final after = tester.widget<ZyraOneJourneyBrowseDesigns>(
            find.byType(ZyraOneJourneyBrowseDesigns),
          );
          expect(after.profiles.map((p) => p.id), isNot(contains(_fixture)));
          await _openEnded(tester);
          if (action == 'hide') {
            expect(_key('draft_journey_${_fixture}_header'), findsOneWidget);
          } else {
            expect(find.text('No ended Journeys'), findsOneWidget);
            expect(find.text('Sara'), findsNothing);
          }
          if (action == 'hide') {
            await _press(tester, 'draft_journey_${_fixture}_header');
            await _press(tester, 'draft_ended_view_$_fixture');
            expect(_key('draft_options_archive_$_fixture'), findsNothing);
            expect(find.text('View archive'), findsNothing);
            await _press(tester, 'draft_ended_timeline_$_fixture');
          }
          expect(_key('concept_journey_menu'), findsNothing);
          expect(_key('concept_message'), findsNothing);
          expect(_key('concept_send_message'), findsNothing);
          expect(_key('draft_request'), findsNothing);
          if (action == 'hide') {
            final history = tester.widget<ZyraDraftTimelinePresentation>(
              find.byType(ZyraDraftTimelinePresentation),
            );
            expect(history.subjectId, _fixture);
            expect(history.view.frozen, isTrue);
            expect(history.onPropose, isNull);
            expect(history.onConfirm, isNull);
            expect(history.onNotYet, isNull);
            expect(
              history.view.entries.map((entry) => entry.type),
              containsAll([
                'match_created',
                'journey_started',
                'journey_ended',
              ]),
            );
            expect(find.text('User not found'), findsNothing);
          } else {
            expect(find.text('Journey with Sara'), findsNothing);
            expect(find.byType(ZyraProfileImage), findsNothing);
            expect(_key('concept_activity_ended'), findsOneWidget);
            expect(
              zyraShellFixtureFor(
                tester,
              ).model.currentEndedAttemptFor(_fixture),
              isNotNull,
            );
          }
          expect(tester.takeException(), isNull);
        }, network);
        expect(network.attempts, 0);
      },
    );
  }

  for (final sent in [false, true]) {
    testWidgets(
      'blocked ${sent ? 'sent' : 'received'} request keeps its record but hides identity',
      (tester) async {
        await _mount(tester);
        expect(
          tester
              .widget<ZyraShellNavigation>(find.byType(ZyraShellNavigation))
              .items[2]
              .dot,
          isTrue,
        );
        if (sent) await _sendRequest(tester);
        await _nav(tester, 2);
        final before = tester.widget<ZyraFocusDashboard>(
          find.byType(ZyraFocusDashboard),
        );
        expect(
          before.tiles
              .firstWhere((card) => card.id == 'concept-my-requests')
              .status,
          '1 new',
        );
        expect(
          tester
              .widget<ZyraShellNavigation>(find.byType(ZyraShellNavigation))
              .items[2]
              .dot,
          // LOCK 5 clears tab attention on this My ZYRA visit, while Amira's
          // unopened request retains its own New activity treatment.
          isFalse,
        );
        expect(
          before.tiles
              .singleWhere((card) => card.id == 'concept-my-requests')
              .isNew,
          isTrue,
        );
        await _nav(tester, 0);
        final body = tester.widget<ZyraOneJourneyBrowseDesigns>(
          find.byType(ZyraOneJourneyBrowseDesigns),
        );
        final id = sent ? _fixture : 'draft-amira';
        final person = body.profiles.firstWhere((p) => p.id == id);
        await _openBrowseSafety(tester, id);
        await _press(tester, 'draft_safety_block');
        await _nav(tester, 2);
        expect(find.textContaining(person.firstName), findsNothing);
        final after = tester.widget<ZyraFocusDashboard>(
          find.byType(ZyraFocusDashboard),
        );
        expect(
          after.tiles
              .firstWhere((card) => card.id == 'concept-my-requests')
              .status,
          sent ? '1 new' : 'None',
        );
        expect(
          tester
              .widget<ZyraShellNavigation>(find.byType(ZyraShellNavigation))
              .items[2]
              .dot,
          isFalse,
        );
        expect(
          after.tiles
              .singleWhere((card) => card.id == 'concept-my-requests')
              .isNew,
          sent,
        );
        // LOCK 15 V3: Focus exposes only bound actions, not a generic
        // caller-supplied route card. A blocked invitation has no action.
        expect(after.items.where((item) => item.id.contains(id)), isEmpty);
        await tester.pumpAndSettle();
        expect(_key('concept_activity_requests'), findsNothing);
        expect(find.byType(ZyraFocusDashboard), findsOneWidget);
        await _press(tester, 'focus-notifications');
        await tester.pumpAndSettle();
        expect(
          find.text(
            sent
                ? 'A Journey invitation is waiting in My ZYRA.'
                : 'No Journey requests need your attention right now.',
          ),
          findsOneWidget,
        );
        expect(find.textContaining(person.firstName), findsNothing);
        await _openRequests(tester, sent: sent);
        expect(_key('concept_request_${id}_header'), findsNothing);
        expect(find.textContaining(person.firstName), findsNothing);
        expect(find.byType(ZyraProfileImage), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'Hide preserves request counts and item attention while My ZYRA clears its tab badge',
    (tester) async {
      await _mount(tester);
      final body = tester.widget<ZyraOneJourneyBrowseDesigns>(
        find.byType(ZyraOneJourneyBrowseDesigns),
      );
      expect(body.onProfile, isNull);
      await _openBrowseSafety(tester, 'draft-amira');
      await _press(tester, 'draft_safety_hide');
      expect(
        tester
            .widget<ZyraOneJourneyBrowseDesigns>(
              find.byType(ZyraOneJourneyBrowseDesigns),
            )
            .profiles
            .map((person) => person.id),
        isNot(contains('draft-amira')),
      );
      expect(
        tester
            .widget<ZyraShellNavigation>(find.byType(ZyraShellNavigation))
            .items[2]
            .dot,
        isTrue,
      );
      await _nav(tester, 2);
      final dashboard = tester.widget<ZyraFocusDashboard>(
        find.byType(ZyraFocusDashboard),
      );
      expect(
        dashboard.tiles
            .firstWhere((card) => card.id == 'concept-my-requests')
            .status,
        '1 new',
      );
      expect(
        tester
            .widget<ZyraShellNavigation>(find.byType(ZyraShellNavigation))
            .items[2]
            .dot,
        isFalse,
      );
      expect(
        dashboard.tiles
            .singleWhere((card) => card.id == 'concept-my-requests')
            .isNew,
        isTrue,
      );
      await _press(tester, 'focus-notifications');
      await tester.pumpAndSettle();
      expect(
        find.text('A Journey invitation is waiting in My ZYRA.'),
        findsOneWidget,
      );
      await _openRequests(tester);
      expect(_key('concept_request_draft-amira_header'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Basic upgrade Apple preview notice leaves plan visible', (
    tester,
  ) async {
    await _mount(tester);
    await _press(tester, 'draft_rules');
    await _press(tester, 'draft_membership_seeker_basic');
    await _nav(tester, 4);
    await _press(tester, 'concept_membership');
    expect(find.text('Journey places'), findsOneWidget);
    await _press(tester, 'one-upgrade-continue');
    expect(find.text("Apple's subscription sheet opens here."), findsOneWidget);
    ScaffoldMessenger.of(
      tester.element(find.text('Journey places')),
    ).removeCurrentSnackBar();
    await tester.pumpAndSettle();
    expect(find.text("Apple's subscription sheet opens here."), findsNothing);
    expect(find.text('Journey places'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(_key('concept_membership'), findsOneWidget);
  });

  // Q36: Report profile (LOCK 22 V2 x05) belongs to the pushed LOCK 13 V3 options.
  testWidgets(
    'blocked active Journey retains capacity but has redacted safe End action',
    (tester) async {
      await _mount(tester);
      await _press(tester, 'draft_rules');
      await _press(tester, 'draft_membership_seeker_basic');
      await _press(tester, 'draft_back');
      await _seedJourneyCards(tester, 1);
      await _press(tester, 'draft_journey_options_$_fixture');
      await _press(tester, 'draft_options_report_$_fixture');
      expect(find.text('Report profile'), findsOneWidget);
      await returnZyraPreviewPage(tester);
      expect(
        tester
            .widget<ZyraOneJourneyOptionsPage>(
              find.byType(ZyraOneJourneyOptionsPage),
            )
            .id,
        _fixture,
      );
      await returnZyraPreviewPage(tester);

      // A block already present when Journey loads differs from the current
      // Report confirmation, which ends an active Journey as it blocks.
      final fixture = zyraShellFixtureFor(tester);
      fixture.changeModel(() => fixture.model.block(_fixture));
      await tester.pumpAndSettle();
      final reader = tester.widget<ZyraOneJourneyTab>(
        find.byType(ZyraOneJourneyTab),
      );
      expect(reader.journeys.single.unavailable, isTrue);
      expect(find.text('User not found'), findsOneWidget);
      expect(find.textContaining('Sara'), findsNothing);
      expect(find.byType(ZyraProfileImage), findsNothing);
      await _nav(tester, 2);
      expect(find.textContaining('Sara'), findsNothing);
      await _nav(tester, 1);
      await _press(tester, 'journey_tab_end_unavailable');
      expect(find.text('End this Journey?'), findsOneWidget);
      expect(find.textContaining('Sara'), findsNothing);
      await _press(tester, 'draft_confirm_end_$_fixture');
      await _nav(tester, 0);
      expect(find.byType(ZyraOneJourneyBrowseDesigns), findsOneWidget);
      await _openEnded(tester);
      expect(find.text('No ended Journeys'), findsOneWidget);
      expect(fixture.model.currentEndedAttemptFor(_fixture), isNotNull);
      expect(tester.takeException(), isNull);
    },
  );

  for (final viewport in const [
    (size: Size(390, 844), scale: 1.0, suffix: 'standard'),
    (size: Size(320, 568), scale: 1.4, suffix: 'compact140'),
    (size: Size(320, 568), scale: 2.0, suffix: 'compact200'),
  ]) {
    for (final design in _visibleBrowseDesigns) {
      testWidgets(
        'whole-app ${design.name} ${viewport.suffix} neutral Browse keeps decisions deliberate',
        (tester) async {
          final network = _NoNetwork();
          await HttpOverrides.runWithHttpOverrides(() async {
            await _mount(tester, size: viewport.size, scale: viewport.scale);
            await _selectBrowseDesign(tester, design);
            ZyraOneJourneyBrowseDesigns body() =>
                tester.widget<ZyraOneJourneyBrowseDesigns>(
                  find.byType(ZyraOneJourneyBrowseDesigns),
                );
            final before = body();
            expect(before.design, design);
            expect(before.profiles[before.selectedIndex].id, _fixture);
            final requestKey = 'draft_profile_$_fixture';
            final staleRequest = _callback(tester, requestKey);
            expect(_key('concept_save_$_fixture'), findsNothing);
            expect(find.text('Save'), findsNothing);
            final staleProfile = _action(
              tester,
              'concept_browse_open_$_fixture',
            );
            await _captureCandidate(
              tester,
              'browse_design_${design.name}_${viewport.suffix}',
            );
            await _press(tester, 'concept_next_profile');
            expect(body().profiles[body().selectedIndex].id, isNot(_fixture));
            staleRequest();
            staleProfile?.call();
            await tester.pumpAndSettle();
            expect(_key('draft_confirm_request'), findsNothing);
            for (var i = 1; i < before.profiles.length; i++) {
              await _press(tester, 'concept_next_profile');
            }
            expect(body().onNext, isNull);
            for (var i = 1; i < before.profiles.length; i++) {
              await _press(tester, 'concept_previous_profile');
            }
            expect(body().profiles[body().selectedIndex].id, _fixture);
            expect(
              body().profiles.map((profile) => profile.id),
              contains(_fixture),
            );
            await _openRequests(tester, sent: true);
            expect(_key('concept_request_${_fixture}_header'), findsNothing);
            await _nav(tester, 2);
            _expectSingleMyZyra(tester);
            expect(_key('concept_saved_${_fixture}_header'), findsNothing);
            await _nav(tester, 0);
            expect(body().design, design);
            expect(_key('concept_save_$_fixture'), findsNothing);
            await _openRequests(tester, sent: true);
            expect(_key('concept_request_${_fixture}_header'), findsNothing);
            await _nav(tester, 0);
            await _press(tester, requestKey);
            expect(_key('draft_confirm_request'), findsNothing);
            expect(find.byType(ZyraOneJourneyBrowsePresentation), findsNothing);
            expect(body().design, design);
            expect(body().selectedIndex, before.selectedIndex);
            final person = body().profiles.firstWhere((p) => p.id == _fixture);
            expect(body().requestLabel!(person), 'Request sent');
            expect(body().canRequest!(person), isTrue);
            await _press(tester, requestKey);
            expect(body().design, design);
            expect(body().selectedIndex, before.selectedIndex);
            expect(body().requestLabel!(person), 'Request a Journey');
            await _openRequests(tester, sent: true);
            expect(_key('concept_request_${_fixture}_header'), findsNothing);
            await _nav(tester, 0);
            expect(body().design, design);
            expect(tester.takeException(), isNull);
          }, network);
          expect(network.attempts, 0);
        },
      );
    }
  }

  testWidgets(
    'current Portrait survives tabs and local reset without global preference writes',
    (tester) async {
      final network = _NoNetwork();
      SharedPreferences.setMockInitialValues({'ordinary-preference': 'keep'});
      final prefs = await tester.runAsync(SharedPreferences.getInstance);
      Map<String, Object?> snapshot() => {
        for (final key in prefs!.getKeys()) key: prefs.get(key),
      };
      final beforePreferences = snapshot();
      final palette = ZyraColors.devPalette;
      final gold = ZyraAppGoldStyle.instance.enabled;
      final font = ZyraText.appFont;
      final haptic = ZyraInteractionStyle.hapticLevel;
      final app = AppState.instance;
      final ordinarySaved = List.of(app.saved);
      final ordinaryActive = List.of(app.activeJourneys);
      await HttpOverrides.runWithHttpOverrides(() async {
        await _mount(tester);
        for (final design in _visibleBrowseDesigns) {
          await _selectBrowseDesign(tester, design);
          await _nav(tester, 4);
          await _nav(tester, 0);
          expect(
            tester
                .widget<ZyraOneJourneyBrowseDesigns>(
                  find.byType(ZyraOneJourneyBrowseDesigns),
                )
                .design,
            design,
          );
          await _press(tester, 'draft_rules');
          await _press(tester, 'draft_reset');
          expect(
            tester
                .widget<ZyraOneJourneyBrowseDesigns>(
                  find.byType(ZyraOneJourneyBrowseDesigns),
                )
                .design,
            design,
          );
        }
        expect(snapshot(), beforePreferences);
        expect(ZyraColors.devPalette, palette);
        expect(ZyraAppGoldStyle.instance.enabled, gold);
        expect(ZyraText.appFont, font);
        expect(ZyraInteractionStyle.hapticLevel, haptic);
        expect(app.saved, ordinarySaved);
        expect(app.activeJourneys, ordinaryActive);
        expect(tester.takeException(), isNull);
      }, network);
      expect(network.attempts, 0);
    },
  );

  testWidgets(
    'stale request segments and single-page Dashboard routes refuse navigation ABA',
    (tester) async {
      await _mount(tester);
      await _nav(tester, 2);
      _expectSingleMyZyra(tester);
      final staleDashboardRoute = tester
          .widget<ZyraFocusDashboard>(find.byType(ZyraFocusDashboard))
          .tiles
          .singleWhere((tile) => tile.id == 'concept-my-requests')
          .onTap;
      await _openRequests(tester);
      final staleSegment = _retainedRequestTabs(tester);
      await _nav(tester, 0);
      await _openRequests(tester);
      staleSegment(1);
      await tester.pumpAndSettle();
      expect(_selector(tester, _requestLabels).selectedIndex, 0);
      await _nav(tester, 2);
      staleDashboardRoute();
      await tester.pumpAndSettle();
      _expectSingleMyZyra(tester);
      expect(_key('concept_activity_requests'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  for (final viewport in const [
    (size: Size(390, 844), scale: 1.0, suffix: 'standard'),
    (size: Size(320, 568), scale: 2.0, suffix: 'compact200'),
  ]) {
    for (final reduce in [false, true]) {
      testWidgets(
        'Requests has three swipe pages and Introductions has Received/Past separately ${viewport.suffix} reduce=$reduce',
        (tester) async {
          final network = _NoNetwork();
          final app = AppState.instance;
          final ordinarySaved = List.of(app.saved);
          final ordinaryJourneys = List.of(app.activeJourneys);
          final captureSuffix =
              '${viewport.suffix}_${reduce ? 'reduced' : 'motion'}';
          await HttpOverrides.runWithHttpOverrides(() async {
            await _mount(
              tester,
              size: viewport.size,
              scale: viewport.scale,
              reduce: reduce,
            );
            await _openRequests(tester);
            final pager = find.descendant(
              of: _key('concept_activity_requests'),
              matching: find.byType(PageView),
            );
            ZyraRequestActivityPresentation requests() =>
                tester.widget<ZyraRequestActivityPresentation>(
                  _key('concept_activity_requests'),
                );

            void expectQuickTabBar() {
              final nav = find.byType(ZyraShellNavigation);
              expect(nav, findsOneWidget);
              expect(tester.widget<ZyraShellNavigation>(nav).currentIndex, 2);
              expect(tester.getSize(_key('compact-nav-surface')).height, 58);
            }

            void expectRequestPage(int index) {
              expect(pager, findsOneWidget);
              final page = tester.widget<PageView>(pager);
              final source = requests();
              expect(source.labels, _requestLabels);
              expect(source.pages, hasLength(3));
              expect(source.selectedIndex, index);
              expect(page.scrollDirection, Axis.horizontal);
              expect(page.controller!.page, closeTo(index, .01));
              final selector = _selector(tester, _requestLabels);
              _expectRequestTabs(tester, selector);
              expect(selector.selectedIndex, index);
              expect(selector.segmentKeys, const [
                ValueKey('draft_requests_0'),
                ValueKey('draft_requests_1'),
                ValueKey('draft_requests_2'),
              ]);
              expect(_key('draft_requests_2'), findsOneWidget);
              expect(_key('concept_activity_introductions'), findsNothing);
              expect(_key('concept_activity_back'), findsNothing);
              expect(_key('concept_pull_down_back_scope'), findsOneWidget);
              expectQuickTabBar();
              expect(find.byType(ZyraFocusDashboard), findsNothing);
            }

            void expectIntroductions([int selected = 0]) {
              expect(_key('concept_activity_requests'), findsNothing);
              final source = tester.widget<ZyraRequestActivityPresentation>(
                _key('concept_activity_introductions'),
              );
              expect(source.title, 'Introductions');
              expect(source.labels, const ['Received', 'Past']);
              expect(source.pages, hasLength(2));
              expect(source.selectedIndex, selected);
              for (final page in source.pages) {
                expect(page.whereType<ZyraRequestActivityCard>(), isEmpty);
              }
              final introPager = find.descendant(
                of: _key('concept_activity_introductions'),
                matching: find.byType(PageView),
              );
              expect(introPager, findsOneWidget);
              expect(
                tester.widget<PageView>(introPager).controller!.page,
                closeTo(selected, .01),
              );
              for (final index in [0, 1, 2]) {
                expect(_key('draft_requests_$index'), findsNothing);
              }
              expect(
                find.text(
                  selected == 0
                      ? 'No introductions yet'
                      : 'No past introductions.',
                ),
                findsOneWidget,
              );
              expect(
                find.text(
                  selected == 0
                      ? 'People your Guardians put forward will appear here.'
                      : 'Introductions you declined or took forward stay here.',
                ),
                findsOneWidget,
              );
              expect(_key('concept_pull_down_back_scope'), findsOneWidget);
              expectQuickTabBar();
            }

            Future<void> backToMyZyra() async {
              await _returnPage(
                tester,
                from: _key('concept_connections_title'),
              );
              _expectSingleMyZyra(tester);
              expect(_key('concept_activity_requests'), findsNothing);
              expect(_key('concept_activity_introductions'), findsNothing);
              expect(find.byType(ZyraShellNavigation), findsOneWidget);
            }

            expectRequestPage(0);
            expect(_key('concept_request_draft-amira_header'), findsOneWidget);
            await _captureCandidate(
              tester,
              'requests_received_$captureSuffix',
              requests: true,
            );
            for (final index in [1, 0]) {
              await _press(tester, 'draft_requests_$index');
              expectRequestPage(index);
              if (index == 1) {
                final empty = find.text('No sent requests yet.');
                await _revealSentContent(tester, empty);
                expect(empty, findsOneWidget);
                await _captureCandidate(
                  tester,
                  'requests_sent_$captureSuffix',
                  requests: true,
                );
              }
            }
            // Actual body swipes page Received/Sent in both directions.
            for (final index in [1, 0]) {
              final current = tester.widget<PageView>(pager).controller!.page!;
              await tester.dragFrom(
                _visibleTabBodyPoint(tester, pager),
                Offset(
                  (index > current ? -1.0 : 1.0) *
                      tester.getSize(pager).width *
                      .8,
                  0,
                ),
              );
              await tester.pumpAndSettle();
              expectRequestPage(index);
            }
            // Past follows Sent; Introductions remains its own separate destination.
            await _press(tester, 'draft_requests_1');
            await tester.dragFrom(
              _visibleTabBodyPoint(tester, pager),
              Offset(-tester.getSize(pager).width * .8, 0),
            );
            await tester.pumpAndSettle();
            expectRequestPage(2);
            await _press(tester, 'draft_requests_0');
            await tester.dragFrom(
              tester.getCenter(_key('concept_connections_title')),
              const Offset(0, 24),
            );
            await tester.pumpAndSettle();
            expectRequestPage(0);
            await tester.dragFrom(
              tester.getCenter(_key('concept_connections_title')),
              const Offset(120, 8),
            );
            await tester.pumpAndSettle();
            expectRequestPage(0);

            final staleSource = requests().onChanged;
            final staleSegments = _retainedRequestTabs(tester);
            await backToMyZyra();
            for (final index in [0, 1]) {
              await _press(tester, 'concept-my-requests');
              if (index != 0) await _press(tester, 'draft_requests_$index');
              expectRequestPage(index);
              await backToMyZyra();
            }
            await _captureCandidate(
              tester,
              'my_zyra_requests_introductions_$captureSuffix',
              requests: true,
            );
            await _press(tester, 'concept-my-introductions');
            expectIntroductions();
            staleSource(1);
            staleSegments(0);
            staleSegments(1);
            await tester.pumpAndSettle();
            expectIntroductions();
            await _captureCandidate(
              tester,
              'requests_introductions_$captureSuffix',
              requests: true,
            );
            await tester.dragFrom(
              _visibleTabBodyPoint(
                tester,
                find.byKey(const PageStorageKey('concept_connections_page_0')),
              ),
              const Offset(-200, 0),
            );
            await tester.pumpAndSettle();
            expectIntroductions(1);
            await tester.tap(find.text('Received'));
            await tester.pumpAndSettle();
            expectIntroductions();
            await backToMyZyra();

            // Same-name route ABA cannot revive the former delegates.
            await _press(tester, 'concept-my-requests');
            expectRequestPage(0);
            staleSource(1);
            staleSegments(1);
            await tester.pumpAndSettle();
            expectRequestPage(0);
            await backToMyZyra();
            expect(app.saved, ordinarySaved);
            expect(app.activeJourneys, ordinaryJourneys);
            expect(tester.takeException(), isNull);
          }, network);
          expect(network.attempts, 0);
        },
      );
    }
  }

  for (final reduce in [false, true]) {
    testWidgets(
      'Requests downward scroll below the reading origin does not close reduce=$reduce',
      (tester) async {
        final network = _NoNetwork();
        await HttpOverrides.runWithHttpOverrides(() async {
          await _mount(
            tester,
            size: const Size(320, 568),
            scale: 2,
            reduce: reduce,
          );
          await _openRequests(tester);
          await _press(tester, 'concept_request_draft-amira_header');
          final list = find.byKey(
            const PageStorageKey('concept_connections_page_0'),
          );
          final scrollable = find
              .descendant(of: list, matching: find.byType(Scrollable))
              .first;
          ScrollPosition position() =>
              tester.state<ScrollableState>(scrollable).position;
          expect(position().maxScrollExtent, greaterThan(0));
          await tester.dragFrom(
            _visibleTabBodyPoint(tester, list),
            const Offset(0, -260),
          );
          await tester.pumpAndSettle();
          expect(position().pixels, greaterThan(0));
          // This gesture begins below the top. Even a deliberate downward pull
          // must read/scroll the card, not turn an in-flight return to the top
          // into dismissal of the entire Requests page.
          final belowTop = position().pixels;
          await tester.dragFrom(
            _visibleTabBodyPoint(tester, list),
            const Offset(0, 180),
          );
          await tester.pumpAndSettle();
          expect(_key('concept_activity_requests'), findsOneWidget);
          expect(_selector(tester, _requestLabels).selectedIndex, 0);
          expect(find.byType(ZyraFocusDashboard), findsNothing);
          expect(position().pixels, lessThan(belowTop));
          for (
            var attempt = 0;
            position().pixels > .5 && attempt < 8;
            attempt++
          ) {
            await tester.dragFrom(
              _visibleTabBodyPoint(tester, list),
              const Offset(0, 220),
            );
            await tester.pumpAndSettle();
            expect(_key('concept_activity_requests'), findsOneWidget);
          }
          expect(position().pixels, closeTo(0, .5));
          // Returning through Back is separate from ordinary reading gestures.
          await _returnPage(tester, from: list);
          _expectSingleMyZyra(tester);
          expect(find.byType(ZyraShellNavigation), findsOneWidget);
          expect(tester.takeException(), isNull);
        }, network);
        expect(network.attempts, 0);
      },
    );

    testWidgets(
      'Requests Sent profile Back returns one level with its selected tab reduce=$reduce',
      (tester) async {
        final network = _NoNetwork();
        await HttpOverrides.runWithHttpOverrides(() async {
          await _mount(tester, reduce: reduce);
          await _press(tester, 'draft_profile_$_fixture');
          await _openRequests(tester, sent: true);
          final staleSource = tester
              .widget<ZyraRequestActivityPresentation>(
                _key('concept_activity_requests'),
              )
              .onChanged;
          await _press(tester, 'concept_request_${_fixture}_header');
          await _press(tester, 'concept_request_profile_$_fixture');
          expect(find.byType(ZyraFullProfilePreview), findsOneWidget);
          expect(find.byType(ZyraShellNavigation), findsNothing);
          expect(_key('concept_activity_requests'), findsNothing);
          final staleLeafBack = tester
              .widget<Semantics>(_returnSemantics())
              .properties
              .onDismiss!;
          await _returnPage(tester);
          expect(find.byType(ZyraFullProfilePreview), findsNothing);
          expect(_key('concept_activity_requests'), findsOneWidget);
          expect(_selector(tester, _requestLabels).selectedIndex, 1);
          expect(
            tester
                .widget<ZyraRequestActivityPresentation>(
                  _key('concept_activity_requests'),
                )
                .selectedIndex,
            1,
          );
          expect(_key('concept_request_${_fixture}_header'), findsOneWidget);
          expect(find.byType(ZyraFocusDashboard), findsNothing);
          final nav = find.byType(ZyraShellNavigation);
          expect(nav, findsOneWidget);
          expect(tester.widget<ZyraShellNavigation>(nav).currentIndex, 2);
          expect(tester.getSize(_key('compact-nav-surface')).height, 58);
          staleSource(0);
          staleLeafBack();
          await tester.pumpAndSettle();
          expect(_key('concept_activity_requests'), findsOneWidget);
          expect(_selector(tester, _requestLabels).selectedIndex, 1);
          await _returnPage(tester, from: _key('concept_connections_title'));
          _expectSingleMyZyra(tester);
          await _press(tester, 'concept-my-requests');
          await _press(tester, 'draft_requests_1');
          expect(_key('concept_request_${_fixture}_header'), findsOneWidget);
          expect(_key('draft_confirm_request'), findsNothing);
          expect(tester.takeException(), isNull);
        }, network);
        expect(network.attempts, 0);
      },
    );
  }

  for (final action in ['dismiss', 'custom Back', 'system Back']) {
    testWidgets(
      'Introductions accessible $action returns to My ZYRA with its captured Back return',
      (tester) async {
        final handle = tester.ensureSemantics();
        final network = _NoNetwork();
        try {
          await HttpOverrides.runWithHttpOverrides(() async {
            await _mount(tester);
            await _openRequests(tester);
            await _returnPage(tester);
            await _press(tester, 'concept-my-introductions');
            expect(_key('concept_activity_introductions'), findsOneWidget);
            expect(find.text('No introductions yet'), findsOneWidget);
            expect(_key('concept_activity_back'), findsNothing);
            final semantics = _returnSemantics();
            expect(semantics, findsOneWidget);
            final annotation = tester.widget<Semantics>(semantics);
            final retainedDismiss = annotation.properties.onDismiss!;
            final node = tester.getSemantics(semantics);
            final owner = tester.renderObject<RenderObject>(semantics).owner;
            expect(owner, isNotNull);
            final semanticsOwner = owner!.semanticsOwner;
            expect(semanticsOwner, isNotNull);
            expect(
              node.getSemanticsData().hasAction(ui.SemanticsAction.dismiss),
              isTrue,
            );
            if (action == 'system Back') {
              await tester
                  .state<NavigatorState>(find.byType(Navigator))
                  .maybePop();
            } else if (action == 'custom Back') {
              final custom = annotation.properties.customSemanticsActions!.keys
                  .singleWhere((entry) => entry.label == 'Back');
              final id = CustomSemanticsAction.getIdentifier(custom);
              expect(
                node.getSemanticsData().customSemanticsActionIds,
                contains(id),
              );
              semanticsOwner!.performAction(
                node.id,
                ui.SemanticsAction.customAction,
                id,
              );
            } else {
              semanticsOwner!.performAction(
                node.id,
                ui.SemanticsAction.dismiss,
              );
            }
            await tester.pumpAndSettle();
            _expectSingleMyZyra(tester);
            expect(find.byType(ZyraShellNavigation), findsOneWidget);
            expect(find.byType(ZyraOneJourneyConceptShell), findsOneWidget);
            await _press(tester, 'concept-my-requests');
            retainedDismiss();
            await tester.pumpAndSettle();
            expect(_key('concept_activity_requests'), findsOneWidget);
            expect(_selector(tester, _requestLabels).selectedIndex, 0);
            expect(tester.takeException(), isNull);
          }, network);
          expect(network.attempts, 0);
        } finally {
          handle.dispose();
        }
      },
    );
  }

  testWidgets(
    'fresh inactive Requests card actions cannot act behind another tab',
    (tester) async {
      final network = _NoNetwork();
      final app = AppState.instance;
      final ordinarySaved = List.of(app.saved);
      final ordinaryJourneys = List.of(app.activeJourneys);
      await HttpOverrides.runWithHttpOverrides(() async {
        await _mount(tester);
        await _press(tester, 'draft_profile_$_fixture');
        await _openRequests(tester);
        ZyraRequestActivityPresentation source() =>
            tester.widget<ZyraRequestActivityPresentation>(
              _key('concept_activity_requests'),
            );
        List<String> requestIds(int tab) => source().pages[tab]
            .whereType<ZyraRequestActivityCard>()
            .map((card) => card.profile.id)
            .toList();
        final received = requestIds(0);
        final sent = requestIds(1);
        expect(received, contains('draft-amira'));
        expect(sent, [_fixture]);

        for (final visibleTab in [0, 1]) {
          await _press(tester, 'draft_requests_$visibleTab');
          for (final inactiveTab in [0, 1]) {
            if (inactiveTab == visibleTab) continue;
            final id = inactiveTab == 0 ? 'draft-amira' : _fixture;
            for (var action = 0; action < 4; action++) {
              // Read a fresh card/delegate from the current presentation,
              // rather than letting stale-revision guards mask tab authority.
              final card = source().pages[inactiveTab]
                  .whereType<ZyraRequestActivityCard>()
                  .singleWhere((card) => card.profile.id == id);
              final callbacks = [
                card.primary.onTap,
                ...card.actions.map((button) => button.onTap),
                if (card.pairedActions case (final decline, final accept)) ...[
                  decline.onTap,
                  accept.onTap,
                ],
                card.onReport,
              ];
              expect(callbacks, hasLength(4));
              expect(callbacks[action], isNotNull);
              callbacks[action]!();
              await tester.pumpAndSettle();
              expect(_key('concept_activity_requests'), findsOneWidget);
              expect(source().selectedIndex, visibleTab);
              expect(
                _selector(tester, _requestLabels).selectedIndex,
                closeTo(visibleTab, .01),
              );
              expect(requestIds(0), received);
              expect(requestIds(1), sent);
              expect(
                find.byType(ZyraOneJourneyBrowsePresentation),
                findsNothing,
              );
              expect(find.byType(ZyraOneJourneyInsidePage), findsNothing);
              expect(_key('draft_safety_block'), findsNothing);
              expect(find.text('Request declined.'), findsNothing);
              expect(find.text('Request cancelled.'), findsNothing);
              expect(tester.takeException(), isNull);
            }
          }
        }
        // The guards are not global disablement: genuine visible actions still
        // alter only the disposable fixture once their own tab is selected.
        await _press(tester, 'draft_requests_0');
        await _press(tester, 'draft_decline_draft-amira');
        expect(requestIds(0), isNot(contains('draft-amira')));
        expect(find.text('Request declined.'), findsNothing);
        expect(requestIds(1), sent);
        await _press(tester, 'draft_requests_1');
        await _press(tester, 'draft_cancel_$_fixture');
        expect(requestIds(1), isEmpty);
        expect(find.text('Request cancelled.'), findsNothing);
        expect(app.saved, ordinarySaved);
        expect(app.activeJourneys, ordinaryJourneys);
        expect(tester.takeException(), isNull);
      }, network);
      expect(network.attempts, 0);
    },
  );

  testWidgets(
    'local notification dispatcher routes requests to My ZYRA and focus to Journey',
    (tester) async {
      final network = _NoNetwork();
      await HttpOverrides.runWithHttpOverrides(() async {
        await _mount(tester);
        Future<void> openDispatcher() async {
          await _nav(tester, 2);
          // LOCK 15 V3 m01–m06: use the actual permanent member tile.
          await _press(tester, 'focus-notifications');
          await tester.pumpAndSettle();
        }

        await openDispatcher();
        expect(
          find.text('A Journey invitation is waiting in My ZYRA.'),
          findsOneWidget,
        );
        await _press(tester, 'concept_updates_connections');
        expect(find.text('Journey requests'), findsOneWidget);
        expect(_selector(tester, _requestLabels).selectedIndex, 0);
        await _fillJourney(tester);
        await openDispatcher();
        await _press(tester, 'concept_updates_connections');
        expect(find.byType(ZyraOneJourneyInsidePage), findsOneWidget);
        _expectInside(tester);
        expect(tester.takeException(), isNull);
      }, network);
      expect(network.attempts, 0);
    },
  );

  for (final viewport in const [
    (size: Size(390, 844), scale: 1.0, suffix: 'standard'),
    (size: Size(320, 568), scale: 1.4, suffix: 'compact140'),
    (size: Size(320, 568), scale: 2.0, suffix: 'compact200'),
  ]) {
    testWidgets(
      'simplified My ZYRA is one guarded information page ${viewport.suffix}',
      (tester) async {
        final network = _NoNetwork();
        final app = AppState.instance;
        final ordinarySaved = List.of(app.saved);
        final ordinaryJourneys = List.of(app.activeJourneys);
        await HttpOverrides.runWithHttpOverrides(() async {
          await _mount(tester, size: viewport.size, scale: viewport.scale);
          await _nav(tester, 2);
          _expectSingleMyZyra(tester);
          final dashboard = tester.widget<ZyraFocusDashboard>(
            find.byType(ZyraFocusDashboard),
          );
          expect(dashboard.tiles.map((card) => card.id), [
            'concept-my-requests',
            'concept-my-introductions',
            'concept-my-ended',
            'focus-notifications',
          ]);
          // LOCK 15 V3 Focus tiles exclude Saved/Paused; server Save/Pause
          // history remains until OA-ZYRA-317. Typed bound tile actions
          // replace the obsolete generic SupportiveCard dispatcher.
          for (final id in ['concept-saved', 'concept-my-paused']) {
            expect(dashboard.tiles.where((tile) => tile.id == id), isEmpty);
            expect(dashboard.items.where((item) => item.id == id), isEmpty);
            _expectSingleMyZyra(tester);
            for (final retired in ['saved', 'paused', 'requests']) {
              expect(_key('concept_activity_$retired'), findsNothing);
            }
          }
          await tester.drag(
            find.byKey(const PageStorageKey('my-zyra-focus-scroll')),
            const Offset(-200, 0),
          );
          await tester.pumpAndSettle();
          _expectSingleMyZyra(tester);
          await _captureCandidate(
            tester,
            'simplified_my_zyra_empty_${viewport.suffix}',
          );
          await _seedJourneyCards(tester, 2);
          await _nav(tester, 2);
          _expectSingleMyZyra(tester);
          await _captureCandidate(
            tester,
            'simplified_my_zyra_two_journeys_${viewport.suffix}',
          );
          expect(
            _key('my-zyra-route-concept-current-journey-draft-aisha'),
            findsNothing,
          );
          expect(find.text('Your Journey with Aisha'), findsNothing);
          await _nav(tester, 1);
          await _press(tester, 'draft_journey_draft-aisha');
          _expectInside(tester, 'draft-aisha');
          expect(_key('draft_pause_draft-aisha'), findsNothing);
          await _nav(tester, 2);
          await _press(tester, 'draft_rules');
          await _press(tester, 'draft_history');
          await _nav(tester, 2);
          _expectSingleMyZyra(tester);
          await _openEnded(tester);
          expect(_key('concept_activity_ended'), findsOneWidget);
          expect(_key('draft_journey_draft-noor_header'), findsOneWidget);
          expect(_key('draft_journey_draft-hana_header'), findsNothing);
          expect(find.textContaining('Paused'), findsNothing);
          await _captureCandidate(
            tester,
            'simplified_my_zyra_ended_${viewport.suffix}',
          );
          await _nav(tester, 1);
          expect(
            tester
                .widget<ZyraOneJourneyTab>(find.byType(ZyraOneJourneyTab))
                .journeys,
            hasLength(2),
          );
          expect(app.saved, ordinarySaved);
          expect(app.activeJourneys, ordinaryJourneys);
          expect(tester.takeException(), isNull);
        }, network);
        expect(network.attempts, 0);
      },
    );
  }

  for (final change in ['page ABA', 'role ABA', 'account generation']) {
    testWidgets('simplified My ZYRA retained navigation refuses $change', (
      tester,
    ) async {
      final network = _NoNetwork();
      await HttpOverrides.runWithHttpOverrides(() async {
        await _mount(tester);
        await _nav(tester, 2);
        final stale = tester
            .widget<ZyraFocusDashboard>(find.byType(ZyraFocusDashboard))
            .tiles
            .singleWhere((tile) => tile.id == 'concept-my-requests')
            .onTap;
        if (change == 'account generation') {
          ZyraAccountState.resetForTesting();
          AppState.instance.resetForAccountChange();
        } else if (change == 'role ABA') {
          await _press(tester, 'draft_rules');
          await _press(tester, 'draft_role_guardian');
          await _press(tester, 'draft_rules');
          await _press(tester, 'draft_role_seeker');
          await _nav(tester, 2);
        } else {
          await _nav(tester, 0);
          await _nav(tester, 2);
        }
        stale();
        await tester.pumpAndSettle();
        expect(_key('concept_activity_requests'), findsNothing);
        if (change == 'account generation') {
          expect(find.text('Preview closed'), findsOneWidget);
          expect(find.byType(ZyraFocusDashboard), findsNothing);
        } else {
          _expectSingleMyZyra(tester);
          await _openRequests(tester);
          expect(_key('concept_activity_requests'), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      }, network);
      expect(network.attempts, 0);
    });
  }

  for (final viewport in const [
    (size: Size(390, 844), scale: 1.0, suffix: 'standard'),
    (size: Size(320, 568), scale: 1.4, suffix: 'compact140'),
    (size: Size(320, 568), scale: 2.0, suffix: 'compact200'),
  ]) {
    testWidgets(
      'locked card addressed options keep both Journeys read-only ${viewport.suffix}',
      (tester) async {
        final network = _NoNetwork();
        final app = AppState.instance;
        final ordinarySaved = List.of(app.saved);
        final ordinaryPotential = List.of(app.potentialJourneys);
        final ordinaryActive = List.of(app.activeJourneys);
        await HttpOverrides.runWithHttpOverrides(() async {
          await _mount(tester, size: viewport.size, scale: viewport.scale);
          await _seedJourneyCards(tester, 2);
          for (final person in const [
            (id: 'draft-sara', name: 'Sara'),
            (id: 'draft-aisha', name: 'Aisha'),
          ]) {
            await _press(tester, 'draft_journey_options_${person.id}');
            final options = tester.widget<ZyraConceptJourneyOptions>(
              find.byType(ZyraConceptJourneyOptions),
            );
            expect(options.id, person.id);
            expect(options.firstName, person.name);
            expect(options.inline, isTrue);
            expect(find.byType(BottomSheet), findsNothing);
            expect(_key('journey_options_card_${person.id}'), findsOneWidget);
            expect(find.text('Compatibility score'), findsOneWidget);
            expect(find.text('Check compatibility score'), findsNothing);
            expect(find.text('Guardians'), findsOneWidget);
            expect(options.canViewBio, isFalse);
            expect(options.canViewCompatibility, isFalse);
            expect(
              _key('draft_options_compatibility_locked_${person.id}'),
              findsOneWidget,
            );
            expect(_key('draft_options_pause_${person.id}'), findsNothing);
            expect(find.text('Request Pause'), findsNothing);
            await _captureCandidate(
              tester,
              'addressed_options_${person.id}_${viewport.suffix}',
              cardLockin: true,
            );
            await _press(tester, 'draft_options_compatibility_${person.id}');
            expect(
              _key('draft_journey_compatibility_locked_${person.id}'),
              findsOneWidget,
            );
            expect(_compatibilityResult(person.id), findsNothing);
            expect(find.text('Compatibility score'), findsOneWidget);
            expect(find.text('You and ${person.name}'), findsNothing);
            expect(find.text('Your result stays private'), findsOneWidget);
            expect(find.text('Your shared result'), findsNothing);
            expect(find.textContaining('%'), findsNothing);
            expect(_key('draft_reveal_${person.id}'), findsNothing);
            expect(_key('draft_peer_reveal_${person.id}'), findsNothing);
            expect(_key('concept_message'), findsNothing);
            expect(
              find.text(
                'Complete Compatibility Reveal together to view your result.',
              ),
              findsOneWidget,
            );
            await _captureCandidate(
              tester,
              'addressed_compatibility_${person.id}_${viewport.suffix}',
              cardLockin: true,
            );
            await _press(tester, 'draft_disclosure_continue_${person.id}');
            expect(find.byType(ZyraOneJourneyInsidePage), findsOneWidget);
            _expectInside(tester, person.id);
            expect(
              tester
                  .widget<ZyraOneJourneyInsidePage>(
                    find.byType(ZyraOneJourneyInsidePage),
                  )
                  .state
                  .stage,
              1,
            );
            // Opening the locked explanation did not seal Salam or advance.
            await _returnPage(tester);
            expect(
              _key('draft_journey_compatibility_locked_${person.id}'),
              findsOneWidget,
            );
            expect(_compatibilityResult(person.id), findsNothing);
            await returnZyraPreviewPage(tester);
            // LOCK 13 V3: Back retains the addressed pushed options page.
            expect(
              tester
                  .widget<ZyraOneJourneyOptionsPage>(
                    find.byType(ZyraOneJourneyOptionsPage),
                  )
                  .id,
              person.id,
            );
            await _press(tester, 'draft_options_guardians_${person.id}');
            expect(
              _key('draft_journey_guardians_${person.id}'),
              findsOneWidget,
            );
            expect(
              find.descendant(
                of: _key('draft_journey_guardians_${person.id}'),
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is Text &&
                      widget.data == 'Journey with ${person.name}' &&
                      widget.style?.fontSize == 13,
                ),
              ),
              findsOneWidget,
              reason:
                  'The addressed context rail is distinct from retained permission-row titles.',
            );
            final peerRoute = _key('draft_journey_guardians_${person.id}');
            final guardians = tester
                .widget<ZyraJourneyPeerGuardiansPresentation>(peerRoute);
            expect(guardians.subjectId, person.id);
            expect(guardians.firstName, person.name);
            expect(
              guardians.guardians!.map(
                (g) => (g.firstName, g.relationship, g.isMain),
              ),
              [
                ('Ibrahim', 'uncle', true),
                ('Maryam', 'sister', false),
                ('Yusuf', 'grandfather', false),
              ],
            );
            expect(find.byType(SeekerGuardianPage), findsNothing);
            expect(_key('guardian-page-view'), findsNothing);
            expect(
              find.descendant(
                of: peerRoute,
                matching: find.byWidgetPredicate(
                  (w) =>
                      w is Switch || w is ButtonStyleButton || w is IconButton,
                ),
              ),
              findsNothing,
            );
            for (final label in [
              'Remove Guardian',
              'Remove as Main Guardian',
              'Active Journey access',
              'Share past Journey summaries',
            ]) {
              expect(
                find.descendant(of: peerRoute, matching: find.text(label)),
                findsNothing,
              );
            }
            await _captureCandidate(
              tester,
              'addressed_guardians_${person.id}_${viewport.suffix}',
              cardLockin: true,
            );
            await returnZyraPreviewPage(tester);
            expect(
              tester
                  .widget<ZyraOneJourneyOptionsPage>(
                    find.byType(ZyraOneJourneyOptionsPage),
                  )
                  .id,
              person.id,
            );
            await swipeZyraBack(tester);
            expect(
              tester
                  .widget<ZyraOneJourneyTab>(find.byType(ZyraOneJourneyTab))
                  .journeys,
              hasLength(2),
            );
            expect(_key('draft_journey_options_${person.id}'), findsOneWidget);
          }
          expect(app.saved, ordinarySaved);
          expect(app.potentialJourneys, ordinaryPotential);
          expect(app.activeJourneys, ordinaryActive);
          expect(tester.takeException(), isNull);
        }, network);
        expect(network.attempts, 0);
      },
    );
  }

  // Q37: the revealed LOCK 22 V1 screen is reached through LOCK 13 options.
  testWidgets(
    'locked card compatibility follows both reveal choices without computing a score',
    (tester) async {
      final network = _NoNetwork();
      await HttpOverrides.runWithHttpOverrides(() async {
        await _mount(tester);
        await _fillJourney(tester);
        await _press(tester, 'draft_salam_$_fixture');
        await _press(tester, 'draft_peer_salam_$_fixture');
        await _advanceStage(tester);
        await _seedInsideStage(tester, 'compatibility_reveal');
        await _press(tester, 'inside_primary');
        final model = zyraShellFixtureFor(tester).model;
        expect(model.hasChosenCompatibilityReveal(_fixture), isTrue);
        expect(model.compatibilityRevealed(_fixture), isFalse);
        await _nav(tester, 1);
        await _press(tester, 'draft_journey_options_$_fixture');
        expect(
          tester
              .widget<ZyraConceptJourneyOptions>(
                find.byType(ZyraConceptJourneyOptions),
              )
              .canViewCompatibility,
          isTrue,
        );
        await _press(tester, 'draft_options_compatibility_$_fixture');
        expect(_compatibilityResult(_fixture), findsNothing);
        expect(find.text('Your result stays private'), findsOneWidget);
        expect(
          _key('draft_journey_compatibility_locked_$_fixture'),
          findsOneWidget,
        );
        expect(
          find.text(
            'Complete Compatibility Reveal together to view your result.',
          ),
          findsOneWidget,
        );
        expect(find.textContaining('%'), findsNothing);
        await returnZyraPreviewPage(tester);
        await _press(tester, 'draft_journey_$_fixture');
        await _press(tester, 'draft_peer_reveal_$_fixture');
        expect(model.compatibilityRevealed(_fixture), isTrue);
        await _advanceStage(tester);
        await _completeBioStep(tester);
        await _nav(tester, 1);
        await _press(tester, 'draft_journey_options_$_fixture');
        final completedMenu = tester.widget<ZyraConceptJourneyOptions>(
          find.byType(ZyraConceptJourneyOptions),
        );
        expect(completedMenu.canViewCompatibility, isTrue);
        expect(completedMenu.canViewBio, isTrue);
        await _press(tester, 'draft_options_compatibility_$_fixture');
        expect(find.text('Compatibility score'), findsOneWidget);
        final reader = tester.widget<ZyraDraftCompatibilityPresentation>(
          find.byType(ZyraDraftCompatibilityPresentation),
        );
        expect(reader.personName, 'Sara');
        expect(reader.revealed, isTrue);
        expect(find.text('${reader.overallScore}%'), findsOneWidget);
        expect(_key('draft_reveal_$_fixture'), findsNothing);
        expect(_key('draft_peer_reveal_$_fixture'), findsNothing);
        expect(_key('draft_disclosure_continue_$_fixture'), findsNothing);
        expect(tester.takeException(), isNull);
      }, network);
      expect(network.attempts, 0);
    },
  );

  for (final choice in [
    ZyraConceptJourneyOption.compatibility,
    ZyraConceptJourneyOption.guardians,
  ]) {
    testWidgets(
      'locked card dismissed ${choice.name} handlers refuse after role ABA and preserve a fresh addressed page',
      (tester) async {
        final network = _NoNetwork();
        await HttpOverrides.runWithHttpOverrides(() async {
          await _mount(tester);
          await _seedJourneyCards(tester, 2);
          await _press(tester, 'draft_journey_options_$_fixture');
          final sheet = tester.widget<ZyraConceptJourneyOptions>(
            find.byType(ZyraConceptJourneyOptions),
          );
          final staleChoice = sheet.onSelected;
          final staleCancel = sheet.onCancel;
          await _cancelJourneyOptions(tester);
          staleChoice(choice);
          await tester.pumpAndSettle();
          expect(_compatibilityResult(_fixture), findsNothing);
          expect(
            _key('draft_journey_compatibility_locked_$_fixture'),
            findsNothing,
          );
          expect(_key('draft_journey_guardians_$_fixture'), findsNothing);
          await _tapRootNav(tester, 'Profile');
          await _press(tester, 'draft_role_guardian');
          await _tapRootNav(tester, 'Profile');
          await _press(tester, 'draft_role_seeker');
          await _tapRootNav(tester, 'Journey');
          staleChoice(choice);
          await tester.pumpAndSettle();
          expect(_compatibilityResult(_fixture), findsNothing);
          expect(
            _key('draft_journey_compatibility_locked_$_fixture'),
            findsNothing,
          );
          expect(_key('draft_journey_guardians_$_fixture'), findsNothing);
          await _press(tester, 'draft_journey_options_draft-aisha');
          await _press(tester, 'draft_options_${choice.name}_draft-aisha');
          final destination = choice == ZyraConceptJourneyOption.compatibility
              ? 'draft_journey_compatibility_locked_draft-aisha'
              : 'draft_journey_guardians_draft-aisha';
          expect(_key(destination), findsOneWidget);
          expect(_compatibilityResult('draft-aisha'), findsNothing);
          staleChoice(choice);
          staleCancel();
          await tester.pumpAndSettle();
          expect(_key(destination), findsOneWidget);
          expect(
            _key('draft_journey_compatibility_locked_$_fixture'),
            findsNothing,
          );
          expect(tester.takeException(), isNull);
        }, network);
        expect(network.attempts, 0);
      },
    );

    testWidgets(
      'locked card open ${choice.name} inline options refuse revoked authorization intent',
      (tester) async {
        final network = _NoNetwork();
        await HttpOverrides.runWithHttpOverrides(() async {
          await _mount(tester);
          await _seedJourneyCards(tester, 2);
          await _press(tester, 'draft_journey_options_$_fixture');
          final staleChoice = tester
              .widget<ZyraConceptJourneyOptions>(
                find.byType(ZyraConceptJourneyOptions),
              )
              .onSelected;
          ZyraDeveloperAccess.setAuthorizedForTesting(false);
          await tester.pumpAndSettle();
          staleChoice(choice);
          await tester.pumpAndSettle();
          expect(_compatibilityResult(_fixture), findsNothing);
          expect(
            _key('draft_journey_compatibility_locked_$_fixture'),
            findsNothing,
          );
          expect(_key('draft_journey_guardians_$_fixture'), findsNothing);
          expect(find.byType(ZyraOneJourneyConceptShell), findsNothing);
          expect(find.text('Preview closed'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }, network);
        expect(network.attempts, 0);
      },
    );
  }

  testWidgets('ordinary launcher is absent and direct ordinary route refuses', (
    tester,
  ) async {
    ZyraDeveloperAccess.setAuthorizedForTesting(false);
    await _mount(tester, launcher: true);
    expect(_key('dev_discovery_view_request'), findsNothing);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(find.text('Preview closed'), findsOneWidget);
    expect(_key('draft_scroll'), findsNothing);
    expect(find.byType(ZyraOneJourneyConceptShell), findsNothing);
    expect(find.text('Sara'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('busy launcher cannot open its draft', (tester) async {
    var beforeCalls = 0;
    await _mount(
      tester,
      launcher: true,
      enabled: false,
      onBeforeOpen: () => beforeCalls++,
    );
    expect(_key('dev_discovery_view_request'), findsNothing);
    expect(find.byType(OutlinedButton), findsNothing);
    expect(beforeCalls, 0);
    expect(find.byType(ViewRequestDraftScreen), findsNothing);
  });

  testWidgets('protected launcher opens and Close returns to current app', (
    tester,
  ) async {
    var beforeCalls = 0;
    await _mount(tester, launcher: true);
    await _openCodeFixture(tester, before: () => beforeCalls++);
    expect(beforeCalls, 1);
    expect(find.byType(ZyraOneJourneyConceptShell), findsOneWidget);
    expect(find.byType(FloatingNavBar), findsOneWidget);
    expect(ZyraConceptPreviewIsolation.active, isTrue);
    expect(_key('draft_profile_$_fixture'), findsOneWidget);
    await leaveZyraDeveloperPreview(tester);
    await tester.pumpAndSettle();
    expect(_key('code-fixture-root'), findsOneWidget);
    expect(_key('dev_discovery_view_request'), findsNothing);
    expect(_key('draft_scroll'), findsNothing);
    expect(find.byType(ZyraOneJourneyConceptShell), findsNothing);
    expect(ZyraConceptPreviewIsolation.active, isFalse);
  });

  for (final exit in ['draft_close', 'concept_sign_out']) {
    testWidgets('$exit turns off the entire concept from a nested page', (
      tester,
    ) async {
      await _mount(tester, launcher: true);
      await _openCodeFixture(tester);
      if (exit == 'draft_close') {
        await _openGallerySara(tester);
        await _press(tester, 'concept_filters');
        expect(_key('draft_save'), findsNothing);
      } else {
        await _nav(tester, 4);
      }
      await _press(tester, exit);
      expect(_key('code-fixture-root'), findsOneWidget);
      expect(_key('dev_discovery_view_request'), findsNothing);
      expect(_key('draft_scroll'), findsNothing);
      expect(find.byType(ZyraOneJourneyConceptShell), findsNothing);
      expect(ZyraConceptPreviewIsolation.active, isFalse);
      await _openCodeFixture(tester);
      await _openGallerySara(tester);
      expect(find.text('Save'), findsNothing);
      expect(_key('draft_save'), findsNothing);
      expect(_action(tester, 'draft_profile_$_fixture'), isNotNull);
    });
  }

  for (final change in ['revocation', 'ABA', 'account generation']) {
    testWidgets('$change refuses a captured stale launcher callback', (
      tester,
    ) async {
      await _mount(tester, launcher: true);
      await _openCodeFixture(tester);
      final shell = tester.widget<ZyraOneJourneyConceptShell>(
        find.byType(ZyraOneJourneyConceptShell),
      );
      final navigation = tester.widget<ZyraShellNavigation>(
        find.byType(ZyraShellNavigation),
      );
      final stale = navigation.onTap;
      if (change == 'account generation') {
        ZyraAccountState.resetForTesting();
        AppState.instance.resetForAccountChange();
      } else {
        ZyraDeveloperAccess.setAuthorizedForTesting(false);
        if (change == 'ABA') ZyraDeveloperAccess.setAuthorizedForTesting(true);
      }
      stale(1);
      await tester.pumpAndSettle();
      expect(shell.canAct(), isFalse);
      expect(find.text('Preview closed'), findsOneWidget);
      expect(_key('draft_scroll'), findsNothing);
      expect(find.byType(ZyraOneJourneyConceptShell), findsNothing);
      expect(_key('dev_discovery_view_request'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('$change closes an open route and refuses stale actions', (
      tester,
    ) async {
      await _mount(tester);
      await _openGallerySara(tester);
      final stale = _callback(tester, 'draft_profile_$_fixture');
      if (change == 'account generation') {
        ZyraAccountState.resetForTesting();
        AppState.instance.resetForAccountChange();
      } else {
        ZyraDeveloperAccess.setAuthorizedForTesting(false);
        if (change == 'ABA') {
          ZyraDeveloperAccess.setAuthorizedForTesting(true);
        }
      }
      stale();
      await tester.pumpAndSettle();
      expect(find.text('Preview closed'), findsOneWidget);
      expect(_key('draft_scroll'), findsNothing);
      expect(find.byType(ZyraOneJourneyConceptShell), findsNothing);
      expect(_key('draft_confirm_request'), findsNothing);
      expect(find.text('Sara'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('system Back first leaves a local page, not the concept route', (
    tester,
  ) async {
    await _mount(tester, launcher: true);
    await _openCodeFixture(tester);
    await _openGallerySara(tester);
    await _press(tester, 'concept_filters');
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    await navigator.maybePop();
    await tester.pumpAndSettle();
    expect(_key('draft_profile_$_fixture'), findsOneWidget);
    expect(_key('draft_request'), findsNothing);
    expect(_key('dev_discovery_view_request'), findsNothing);
    expect(ZyraConceptPreviewIsolation.active, isTrue);
    await leaveZyraDeveloperPreview(tester);
    await tester.pumpAndSettle();
    expect(_key('code-fixture-root'), findsOneWidget);
    expect(_key('dev_discovery_view_request'), findsNothing);
    expect(ZyraConceptPreviewIsolation.active, isFalse);
  });

  testWidgets('onBeforeOpen account drift refuses route construction', (
    tester,
  ) async {
    await _mount(tester, launcher: true);
    await _openCodeFixture(
      tester,
      before: () {
        ZyraAccountState.resetForTesting();
        AppState.instance.resetForAccountChange();
      },
    );
    expect(find.text('Preview closed'), findsOneWidget);
    expect(find.byType(ZyraOneJourneyConceptShell), findsNothing);
    expect(_key('dev_discovery_view_request'), findsNothing);
  });

  testWidgets('pending-open authorization ABA does not readmit lazy route', (
    tester,
  ) async {
    await _mount(tester, launcher: true);
    await _openCodeFixture(tester);
    // The actual guarded owner, once admitted, cannot regain authority after ABA.
    final shell = tester.widget<ZyraOneJourneyConceptShell>(
      find.byType(ZyraOneJourneyConceptShell),
    );
    final navigation = tester.widget<ZyraShellNavigation>(
      find.byType(ZyraShellNavigation),
    );
    ZyraDeveloperAccess.setAuthorizedForTesting(false);
    ZyraDeveloperAccess.setAuthorizedForTesting(true);
    navigation.onTap(1);
    await tester.pumpAndSettle();
    expect(shell.canAct(), isFalse);
    expect(find.text('Preview closed'), findsOneWidget);
    expect(_key('draft_scroll'), findsNothing);
    expect(find.byType(ZyraOneJourneyConceptShell), findsNothing);
    expect(find.text('Sara'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('retained Close cannot pop a newer route or act after disposal', (
    tester,
  ) async {
    await _mount(tester, launcher: true);
    await _openCodeFixture(tester);
    await openZyraDevControls(tester);
    final staleClose = _callback(tester, 'draft_close');
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push<void>(
      MaterialPageRoute(
        builder: (_) => const Scaffold(body: Text('Unrelated route')),
      ),
    );
    await tester.pumpAndSettle();
    staleClose();
    await tester.pumpAndSettle();
    expect(find.text('Unrelated route'), findsOneWidget);
    navigator.pop();
    await tester.pumpAndSettle();
    await leaveZyraDeveloperPreview(tester);
    await tester.pumpAndSettle();
    expect(_key('code-fixture-root'), findsOneWidget);
    expect(_key('dev_discovery_view_request'), findsNothing);
    staleClose();
    await tester.pumpAndSettle();
    expect(_key('code-fixture-root'), findsOneWidget);
    expect(_key('dev_discovery_view_request'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('direct stale-generation route refuses even authorized account', (
    tester,
  ) async {
    final previous = ZyraAccountState.generation;
    ZyraAccountState.resetForTesting();
    await _mount(tester, generation: previous);
    expect(find.text('Preview closed'), findsOneWidget);
    expect(_key('draft_scroll'), findsNothing);
    expect(find.byType(ZyraOneJourneyConceptShell), findsNothing);
  });

  testWidgets('covered concept cannot act behind a newer real route', (
    tester,
  ) async {
    await _mount(tester, launcher: true);
    await _openCodeFixture(tester);
    await _openGallerySara(tester);
    final request = _callback(tester, 'draft_profile_$_fixture');
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push<void>(
      MaterialPageRoute(
        builder: (_) => const Scaffold(body: Text('Unrelated route')),
      ),
    );
    await tester.pumpAndSettle();
    request();
    await tester.pumpAndSettle();
    expect(find.text('Unrelated route'), findsOneWidget);
    navigator.pop();
    await tester.pumpAndSettle();
    expect(_key('draft_confirm_request'), findsNothing);
    expect(_key('draft_profile_$_fixture'), findsOneWidget);
    final browse = tester.widget<ZyraOneJourneyBrowseDesigns>(
      find.byType(ZyraOneJourneyBrowseDesigns),
    );
    final person = browse.profiles.firstWhere(
      (person) => person.id == _fixture,
    );
    expect(browse.requestLabel!(person), 'Request a Journey');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'pending sign-out closes the concept and captured actions refuse',
    (tester) async {
      await _mount(tester);
      await _openGallerySara(tester);
      final stale = _callback(tester, 'draft_profile_$_fixture');
      await tester.runAsync(ZyraAccountState.beginSignOut);
      expect(ZyraAccountState.isSigningOut, isTrue);
      stale();
      await tester.pumpAndSettle();
      expect(find.text('Preview closed'), findsOneWidget);
      expect(_key('draft_confirm_request'), findsNothing);
      expect(ZyraConceptPreviewIsolation.active, isFalse);
      expect(tester.takeException(), isNull);
      ZyraAccountState.endSignOutAttempt();
    },
  );

  testWidgets(
    'Browse shares current navigation, full fake names and offline photos',
    (tester) async {
      await _mount(tester);
      final navigation = tester.widget<ZyraShellNavigation>(
        find.byType(ZyraShellNavigation),
      );
      expect(navigation.items.map((item) => item.label), [
        'Profiles',
        'Journey',
        'My ZYRA',
        'Guardian',
        'Profile',
      ]);
      expect(navigation.items.map((item) => item.icon), [
        Icons.search,
        Icons.route_outlined,
        Icons.dashboard_outlined,
        Icons.gpp_good_outlined,
        Icons.person_outline,
      ]);
      expect(navigation.items.map((item) => item.useJourneyGlyph), [
        false,
        true,
        false,
        false,
        false,
      ]);
      final position = tester
          .widgetList<Positioned>(
            find.descendant(
              of: find.byType(ZyraShellNavigation),
              matching: find.byType(Positioned),
            ),
          )
          .first;
      expect(position.left, 20);
      expect(position.right, 20);
      expect(position.bottom, 0);
      final initialProfile = _currentBrowseDetailsProfile(tester);
      expect(initialProfile.id, _fixture);
      expect(initialProfile.firstName, 'Sara');
      expect(initialProfile.surnameLine, 'Ahmed');
      expect(initialProfile.photos, hasLength(2));
      await _press(tester, 'concept_browse_photo_tap_$_fixture');
      _expectBrowsePhoto(tester, initialProfile, 0);
      expect(find.byType(ZyraProfileNameBlock), findsNothing);
      expect(_key('concept_browse_identity_$_fixture'), findsNothing);
      final browse = tester.widget<ZyraOneJourneyBrowseDesigns>(
        find.byType(ZyraOneJourneyBrowseDesigns),
      );
      final selectedProfile = browse.profiles[browse.selectedIndex];
      expect(selectedProfile.id, initialProfile.id);
      expect(selectedProfile.firstName, initialProfile.firstName);
      expect(selectedProfile.surnameLine, initialProfile.surnameLine);
      expect(selectedProfile.photos, initialProfile.photos);

      expect(
        initialProfile.photos.every(
          (photo) => photo.startsWith('data:image/jpeg;base64,'),
        ),
        isTrue,
      );
      expect(
        find.descendant(
          of: _key('concept_browse_photo_${_fixture}_0'),
          matching: find.byType(Image),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Illustrated'), findsNothing);
      expect(find.text('27 · Birmingham'), findsNothing);
      expect(_key('concept_next_profile'), findsNothing);
      expect(_key('concept_previous_profile'), findsNothing);
      final portrait = tester.getRect(
        _key('concept_browse_photo_${_fixture}_0'),
      );
      final card = tester.getRect(_key('concept_browse_portrait_card'));
      expect(portrait.height, greaterThanOrEqualTo(160));
      expect(portrait.height, card.height);
      expect(card.contains(portrait.topLeft), isTrue);
      expect(
        card.contains(portrait.bottomRight - const Offset(.01, .01)),
        isTrue,
      );
      await _press(tester, 'concept_next_profile');
      expect(_currentBrowseDetailsProfile(tester).id, isNot(_fixture));
      await _press(tester, 'concept_previous_profile');
      expect(_currentBrowseDetailsProfile(tester).id, _fixture);
      await _openRequests(tester, sent: true);
      expect(_key('draft_recipient_$_fixture'), findsNothing);
    },
  );

  for (final reduce in [false, true]) {
    testWidgets(
      'Current photo taps cycle the filtered Browse without expanding at reduce=$reduce',
      (tester) async {
        final network = _NoNetwork();
        await HttpOverrides.runWithHttpOverrides(() async {
          await _mount(tester, reduce: reduce);
          await _press(tester, 'concept_filters');
          await _chooseBrowseFilter(tester, 'nationality', 'British (GB)');
          await _press(tester, 'concept_apply_filter');
          await _press(tester, 'concept_next_profile');
          ZyraOneJourneyBrowseDesigns browse() =>
              tester.widget<ZyraOneJourneyBrowseDesigns>(
                find.byType(ZyraOneJourneyBrowseDesigns),
              );
          final before = browse();
          final ids = before.profiles.map((person) => person.id).toList();
          final person = before.profiles[before.selectedIndex];
          expect(ids.length, 2);
          expect(before.selectedIndex, 1);
          expect(before.onProfile, isNull);
          final pager = _key('concept_browse_photo_swipe_${person.id}');
          final tap = 'concept_browse_photo_tap_${person.id}';
          expect(person.photos.length, greaterThan(1));
          final pageCount = person.photos.length + 1;
          for (var step = 1; step <= pageCount; step++) {
            await _press(tester, tap);
            final page = step % pageCount;
            expect(
              tester.widget<PageView>(pager).controller!.page,
              closeTo(page, .01),
            );
            if (page == 0) {
              expect(_currentBrowseDetailsProfile(tester).id, person.id);
            } else {
              _expectBrowsePhoto(tester, person, page - 1);
            }
            expect(find.byType(ZyraOneJourneyBrowsePresentation), findsNothing);
            expect(_key('draft_confirm_request'), findsNothing);
          }
          await tester.drag(pager, const Offset(-300, 0));
          await tester.pumpAndSettle();
          expect(
            tester.widget<PageView>(pager).controller!.page,
            closeTo(0, .01),
          );
          expect(find.byType(ZyraOneJourneyBrowsePresentation), findsNothing);
          expect(browse().design, ZyraOneJourneyBrowseDesign.portraitCard);
          expect(browse().selectedIndex, before.selectedIndex);
          expect(browse().profiles.map((person) => person.id), ids);
          expect(browse().profiles[before.selectedIndex].id, person.id);
          expect(find.byType(ZyraShellNavigation), findsOneWidget);
          await _openRequests(tester, sent: true);
          for (final id in ids) {
            expect(_key('concept_request_${id}_header'), findsNothing);
          }
          expect(tester.takeException(), isNull);
        }, network);
        expect(network.attempts, 0);
      },
    );
  }

  testWidgets(
    'Current vertical pulls remain in bounded Browse without expanding',
    (tester) async {
      await _mount(tester, reduce: false);
      await _press(tester, 'concept_browse_photo_tap_$_fixture');
      final pager = _key('concept_browse_photo_swipe_$_fixture');
      for (final delta in [const Offset(0, 45), const Offset(0, -220)]) {
        await tester.timedDragFrom(
          const Offset(150, 330),
          delta,
          const Duration(milliseconds: 600),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ZyraOneJourneyBrowsePresentation), findsNothing);
        expect(find.byType(ZyraOneJourneyBrowseDesigns), findsOneWidget);
        expect(
          tester.widget<PageView>(pager).controller!.page,
          closeTo(1, .01),
        );
        expect(_key('draft_confirm_request'), findsNothing);
      }
      expect(find.byType(ZyraOneJourneyBrowseDesigns), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Current photo cycling leaves inline invitation state untouched',
    (tester) async {
      await _mount(tester);
      ZyraOneJourneyBrowseDesigns browse() =>
          tester.widget<ZyraOneJourneyBrowseDesigns>(
            find.byType(ZyraOneJourneyBrowseDesigns),
          );
      final before = browse();
      final ids = before.profiles.map((p) => p.id).toList();
      await _press(tester, 'draft_profile_$_fixture');
      expect(find.byType(ZyraOneJourneyBrowseDesigns), findsOneWidget);
      expect(find.byType(ZyraOneJourneyBrowsePresentation), findsNothing);
      expect(_key('draft_confirm_request'), findsNothing);
      expect(browse().selectedIndex, before.selectedIndex);
      expect(browse().profiles.map((p) => p.id), ids);
      final person = browse().profiles.firstWhere((p) => p.id == _fixture);
      expect(browse().requestLabel!(person), 'Request sent');
      final pager = _key('concept_browse_photo_swipe_$_fixture');
      // The avatar is a real, noninteractive part of the details photo surface.
      // The card center can belong to a Guardian or Compatibility row.
      await _press(tester, 'concept_browse_details_avatar_$_fixture');
      expect(tester.widget<PageView>(pager).controller!.page, closeTo(1, .01));
      await _press(tester, 'concept_browse_dot_target_0');
      expect(tester.widget<PageView>(pager).controller!.page, closeTo(0, .01));
      await _press(tester, 'concept_browse_details_avatar_$_fixture');
      expect(tester.widget<PageView>(pager).controller!.page, closeTo(1, .01));
      expect(find.byType(ZyraOneJourneyBrowsePresentation), findsNothing);
      expect(browse().selectedIndex, before.selectedIndex);
      expect(browse().profiles.map((p) => p.id), ids);
      expect(browse().requestLabel!(person), 'Request sent');
      // Photo taps inspect only. Cancel remains available on details.
      expect(_key('draft_profile_$_fixture').hitTestable(), findsNothing);
      await _press(tester, 'concept_browse_dot_target_0');
      await _press(tester, 'draft_profile_$_fixture');
      expect(browse().selectedIndex, before.selectedIndex);
      expect(browse().requestLabel!(person), 'Request a Journey');
      expect(tester.widget<PageView>(pager).controller!.page, closeTo(0, .01));
      await _openRequests(tester, sent: true);
      expect(_key('concept_request_${_fixture}_header'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Retained Current photo tap cannot affect a changed invitation or route',
    (tester) async {
      await _mount(tester);
      final pager = _key('concept_browse_photo_swipe_$_fixture');
      final tapRect = tester.getRect(
        _key('concept_browse_photo_tap_$_fixture'),
      );
      final local = Offset(tapRect.width * .75, tapRect.height * .5);
      final tapDetails = TapUpDetails(
        kind: ui.PointerDeviceKind.touch,
        globalPosition: tapRect.topLeft + local,
        localPosition: local,
      );
      final stale = tester
          .widget<GestureDetector>(_key('concept_browse_photo_tap_$_fixture'))
          .onTapUp!;
      await _press(tester, 'draft_profile_$_fixture');
      stale(tapDetails);
      await tester.pumpAndSettle();
      expect(_key('draft_confirm_request'), findsNothing);
      expect(find.byType(ZyraOneJourneyBrowsePresentation), findsNothing);
      expect(find.byType(ZyraOneJourneyBrowseDesigns), findsOneWidget);
      expect(tester.widget<PageView>(pager).controller!.page, closeTo(0, .01));
      expect(find.text('Request sent'), findsOneWidget);
      await _press(tester, 'concept_browse_details_avatar_$_fixture');
      expect(tester.widget<PageView>(pager).controller!.page, closeTo(1, .01));
      await _nav(tester, 2);
      stale(tapDetails);
      await tester.pumpAndSettle();
      expect(find.byType(ZyraFocusDashboard), findsOneWidget);
      expect(find.byType(ZyraOneJourneyBrowseDesigns), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Current bounded invitation double taps use only current delegates',
    (tester) async {
      await _mount(tester, reduce: false);
      ZyraOneJourneyBrowseDesigns browse() =>
          tester.widget<ZyraOneJourneyBrowseDesigns>(
            find.byType(ZyraOneJourneyBrowseDesigns),
          );
      final person = browse().profiles.firstWhere(
        (person) => person.id == _fixture,
      );
      final send = _callback(tester, 'draft_profile_$_fixture');
      expect(browse().requestLabel!(person), 'Request a Journey');
      await _press(tester, 'draft_profile_$_fixture');
      send();
      await tester.pumpAndSettle();
      expect(browse().profiles[browse().selectedIndex].id, _fixture);
      expect(browse().requestLabel!(person), 'Request sent');
      expect(find.byType(ZyraOneJourneyBrowsePresentation), findsNothing);
      expect(find.byType(ZyraShellNavigation), findsOneWidget);
      expect(_key('draft_confirm_request'), findsNothing);
      final cancel = _callback(tester, 'draft_profile_$_fixture');
      await _press(tester, 'draft_profile_$_fixture');
      cancel();
      send();
      await tester.pumpAndSettle();
      expect(browse().profiles[browse().selectedIndex].id, _fixture);
      expect(browse().requestLabel!(person), 'Request a Journey');
      expect(find.byType(ZyraOneJourneyBrowsePresentation), findsNothing);
      await _openRequests(tester, sent: true);
      expect(_key('concept_request_${_fixture}_header'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Browse swipes move exactly one eligible profile', (
    tester,
  ) async {
    await _mount(tester);
    String currentId() => _currentBrowseDetailsProfile(tester).id;
    expect(currentId(), _fixture);
    for (final id in const [
      'draft-aisha',
      'draft-maryam',
      'draft-hana',
      'draft-noor',
      'draft-zainab',
      'draft-amira',
    ]) {
      await _press(tester, 'concept_next_profile');
      expect(currentId(), id);
    }
    await _press(tester, 'concept_next_profile');
    expect(currentId(), 'draft-amira');
    for (final id in const [
      'draft-zainab',
      'draft-noor',
      'draft-hana',
      'draft-maryam',
      'draft-aisha',
      _fixture,
    ]) {
      await _press(tester, 'concept_previous_profile');
      expect(currentId(), id);
    }
    await _openRequests(tester, sent: true);
    expect(_key('draft_recipient_$_fixture'), findsNothing);
    expect(_key('draft_recipient_draft-aisha'), findsNothing);
  });

  testWidgets(
    'sent invitation stays in Browse after each other eligible profile is seen',
    (tester) async {
      await _mount(tester);
      ZyraOneJourneyBrowseDesigns browse() =>
          tester.widget<ZyraOneJourneyBrowseDesigns>(
            find.byType(ZyraOneJourneyBrowseDesigns),
          );
      String currentId() => browse().profiles[browse().selectedIndex].id;
      final eligible = browse().profiles.map((profile) => profile.id).toList();
      expect(currentId(), _fixture);
      await _press(tester, 'draft_profile_$_fixture');
      expect(currentId(), _fixture);
      expect(browse().profiles.map((profile) => profile.id), eligible);
      expect(find.byType(ZyraOneJourneyBrowsePresentation), findsNothing);
      expect(find.text('Request sent'), findsOneWidget);
      final visited = <String>[];
      for (final id in const [
        'draft-aisha',
        'draft-maryam',
        'draft-hana',
        'draft-noor',
        'draft-zainab',
        'draft-amira',
      ]) {
        await _press(tester, 'concept_next_profile');
        expect(currentId(), id);
        visited.add(currentId());
        expect(currentId(), isNot(_fixture));
        expect(browse().profiles.map((profile) => profile.id), eligible);
      }
      expect(visited.toSet(), eligible.where((id) => id != _fixture).toSet());
      expect(visited.toSet().length, visited.length);
      for (final id in [...visited.reversed.skip(1), _fixture]) {
        await _press(tester, 'concept_previous_profile');
        expect(currentId(), id);
      }
      expect(find.text('Request sent'), findsOneWidget);
      final returnedIndex = browse().selectedIndex;
      await _press(tester, 'draft_profile_$_fixture');
      expect(currentId(), _fixture);
      expect(browse().selectedIndex, returnedIndex);
      expect(browse().profiles.map((profile) => profile.id), eligible);
      expect(find.text('Request a Journey'), findsOneWidget);
      expect(find.text('Request sent'), findsNothing);
      await _openRequests(tester, sent: true);
      expect(_key('concept_request_${_fixture}_header'), findsNothing);
    },
  );

  testWidgets(
    'Next after Back replays the viewed profile before new profiles',
    (tester) async {
      await _mount(tester);
      String currentId() => _currentBrowseDetailsProfile(tester).id;
      expect(currentId(), _fixture);
      await _press(tester, 'concept_next_profile');
      expect(currentId(), 'draft-aisha');
      await _press(tester, 'concept_previous_profile');
      expect(currentId(), _fixture);
      await _press(tester, 'concept_next_profile');
      expect(currentId(), 'draft-aisha');
      await _press(tester, 'concept_next_profile');
      expect(currentId(), 'draft-maryam');
      expect(find.text('Request a Journey'), findsOneWidget);
      await _openRequests(tester, sent: true);
      expect(_key('concept_request_${_fixture}_header'), findsNothing);
      expect(_key('concept_request_draft-aisha_header'), findsNothing);
      expect(_key('concept_request_draft-maryam_header'), findsNothing);
    },
  );

  testWidgets('fresh Back is disabled and never exposes an unviewed profile', (
    tester,
  ) async {
    await _mount(tester);
    String currentId() => _currentBrowseDetailsProfile(tester).id;
    expect(currentId(), _fixture);
    expect(
      tester
          .widget<ZyraOneJourneyBrowseDesigns>(
            find.byType(ZyraOneJourneyBrowseDesigns),
          )
          .onPrevious,
      isNull,
    );
    await _press(tester, 'concept_previous_profile');
    expect(currentId(), _fixture);
    await _press(tester, 'concept_next_profile');
    expect(currentId(), 'draft-aisha');
    expect(find.text('Request a Journey'), findsOneWidget);
    expect(find.text('Request sent'), findsNothing);
    await _openRequests(tester, sent: true);
    expect(_key('concept_request_${_fixture}_header'), findsNothing);
    expect(_key('concept_request_draft-amira_header'), findsNothing);
    expect(_key('concept_request_draft-aisha_header'), findsNothing);
  });

  testWidgets('Back and Next replay visited profiles within the deck', (
    tester,
  ) async {
    await _mount(tester);
    ZyraOneJourneyBrowseDesigns browse() =>
        tester.widget(find.byType(ZyraOneJourneyBrowseDesigns));
    String currentId() => _currentBrowseDetailsProfile(tester).id;
    final visits = <String>[currentId()];
    for (var index = 1; index < browse().profiles.length; index++) {
      await _press(tester, 'concept_next_profile');
      visits.add(currentId());
    }
    expect(visits.toSet().length, browse().profiles.length);
    expect(browse().onNext, isNull);
    for (final id in visits.reversed.skip(1)) {
      expect(browse().onPrevious, isNotNull);
      await _press(tester, 'concept_previous_profile');
      expect(currentId(), id);
    }
    expect(browse().onPrevious, isNull);
    await _press(tester, 'concept_previous_profile');
    expect(currentId(), visits.first);
    for (final id in visits.skip(1)) {
      await _press(tester, 'concept_next_profile');
      expect(currentId(), id);
    }
    await _press(tester, 'concept_next_profile');
    expect(currentId(), visits.last);
    expect(find.text('Request sent'), findsNothing);
    await _openRequests(tester, sent: true);
    for (final person in visits) {
      expect(_key('concept_request_${person}_header'), findsNothing);
    }
  });

  testWidgets('applying and clearing filters retains seen Browse profiles', (
    tester,
  ) async {
    await _mount(tester);
    String currentId() => _currentBrowseDetailsProfile(tester).id;
    await _press(tester, 'concept_next_profile');
    expect(currentId(), 'draft-aisha');
    await _press(tester, 'concept_filters');
    await _chooseBrowseFilter(tester, 'nationality', 'Pakistani (PK)');
    await _press(tester, 'concept_apply_filter');
    expect(currentId(), _fixture);
    await _press(tester, 'concept_filters');
    await _chooseBrowseFilter(tester, 'nationality', 'Any');
    await _press(tester, 'concept_apply_filter');
    expect(currentId(), 'draft-amira');
    await _press(tester, 'concept_next_profile');
    expect(currentId(), 'draft-maryam');
    expect(find.text('Request a Journey'), findsOneWidget);
  });

  testWidgets('local reset clears seen Browse profiles without sending', (
    tester,
  ) async {
    await _mount(tester);
    String currentId() => _currentBrowseDetailsProfile(tester).id;
    await _press(tester, 'concept_next_profile');
    expect(currentId(), 'draft-aisha');
    await _press(tester, 'concept_previous_profile');
    expect(currentId(), _fixture);
    await _press(tester, 'draft_rules');
    await _press(tester, 'draft_reset');
    expect(currentId(), _fixture);
    await _press(tester, 'concept_next_profile');
    expect(currentId(), 'draft-aisha');
    await _openRequests(tester, sent: true);
    expect(_key('concept_request_${_fixture}_header'), findsNothing);
    expect(_key('concept_request_draft-aisha_header'), findsNothing);
  });

  testWidgets(
    'Browse Back retained callback cannot move two profiles in one frame',
    (tester) async {
      await _mount(tester);
      await _press(tester, 'concept_next_profile');
      await _press(tester, 'concept_next_profile');
      final previous = tester
          .widget<ZyraOneJourneyBrowseDesigns>(
            find.byType(ZyraOneJourneyBrowseDesigns),
          )
          .onPrevious!;
      previous();
      previous();
      await tester.pumpAndSettle();
      expect(_currentBrowseDetailsProfile(tester).id, 'draft-aisha');
      previous();
      await tester.pumpAndSettle();
      expect(_currentBrowseDetailsProfile(tester).id, 'draft-aisha');
      await _press(tester, 'concept_previous_profile');
      expect(_currentBrowseDetailsProfile(tester).id, _fixture);
    },
  );

  testWidgets('Browse Back respects one and two profile filtered decks', (
    tester,
  ) async {
    await _mount(tester);
    String currentId() => _currentBrowseDetailsProfile(tester).id;
    await _press(tester, 'concept_filters');
    await _chooseBrowseFilter(tester, 'nationality', 'British (GB)');
    await _press(tester, 'concept_apply_filter');
    expect(currentId(), 'draft-amira');
    await _press(tester, 'concept_previous_profile');
    expect(currentId(), 'draft-amira');
    await _press(tester, 'concept_next_profile');
    expect(currentId(), 'draft-aisha');
    await _press(tester, 'concept_previous_profile');
    expect(currentId(), 'draft-amira');
    await _press(tester, 'concept_previous_profile');
    expect(currentId(), 'draft-amira');
    await _press(tester, 'concept_next_profile');
    expect(currentId(), 'draft-aisha');
    await _press(tester, 'concept_filters');
    await _chooseBrowseFilter(tester, 'nationality', 'Pakistani (PK)');
    await _press(tester, 'concept_apply_filter');
    expect(currentId(), _fixture);
    await _press(tester, 'concept_previous_profile');
    expect(currentId(), _fixture);
    await _press(tester, 'concept_next_profile');
    expect(currentId(), _fixture);
  });

  testWidgets(
    'Connections shows only the current Journey; activity belongs to My ZYRA',
    (tester) async {
      await _mount(tester);
      await _nav(tester, 1);
      final header = tester
          .widgetList<Text>(find.text('Journey'))
          .where((text) => text.style?.fontSize == 28);
      expect(header, hasLength(1));
      expect(find.byType(ZyraSegmentedToggle), findsNothing);
      expect(find.text('Requests'), findsNothing);
      expect(find.text('Saved'), findsNothing);
      expect(find.text('Paused'), findsNothing);
      expect(find.text('Ended'), findsNothing);
      // LOCK 13 V3 j01: no fabricated cards or dots before a Journey.
      expect(find.text('No Journey yet'), findsOneWidget);
      expect(_key('journey_tab_card'), findsNothing);
      expect(_key('journey_tab_dot_target_0'), findsNothing);
      expect(_key('draft_accept_draft-amira'), findsNothing);
      expect(
        tester
            .widget<ZyraOneJourneyTab>(find.byType(ZyraOneJourneyTab))
            .journeys,
        isEmpty,
      );
      expect(find.byType(ZyraRequestActivityPresentation), findsNothing);
      expect(find.byType(PageView), findsNothing);
      await _openRequests(tester);
      final received = _selector(tester, _requestLabels);
      _expectRequestTabs(tester, received);
      expect(received.selectedIndex, 0);
      expect(received.segmentKeys, [
        const ValueKey('draft_requests_0'),
        const ValueKey('draft_requests_1'),
        const ValueKey('draft_requests_2'),
      ]);
      expect(_key('draft_requests_2'), findsOneWidget);
      expect(_key('draft_accept_draft-amira'), findsNothing);
      await _press(tester, 'concept_request_draft-amira_header');
      expect(_key('draft_accept_draft-amira'), findsOneWidget);
      await _press(tester, 'draft_requests_1');
      expect(_selector(tester, _requestLabels).selectedIndex, 1);
      await _fillJourney(tester);
      expect(find.byType(ZyraOneJourneyInsidePage), findsOneWidget);
      _expectInside(tester);
      expect(_insidePage(tester).state.stage, 1);
      _expectInside(tester);
      expect(_key('inside_primary'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'shared account widgets and My ZYRA keep sample destinations local',
    (tester) async {
      await _mount(tester, guardianReviewFixture: true);
      await _nav(tester, 4);
      // LOCK 21 V5, PROFILE_TAB/MASTERS/p11: 84 pt account avatar.
      expect(
        tester.getSize(_key('concept_profile_avatar')),
        const Size(84, 84),
      );
      final profile = tester.widget<ZyraConceptProfilePresentation>(
        find.byType(ZyraConceptProfilePresentation),
      );
      expect(profile.data.membership, 'Seeker One');
      expect(profile.data.guardian, isFalse);
      await _nav(tester, 2);
      _expectSingleMyZyra(tester);
      await _press(tester, 'concept-my-requests');
      expect(find.text('Journey requests'), findsOneWidget);
      expect(_selector(tester, _requestLabels).selectedIndex, 0);
      expect(_key('concept_request_draft-amira_header'), findsOneWidget);
      await _press(tester, 'draft_rules');
      await _press(tester, 'draft_role_guardian');
      await _nav(tester, 0);
      expect(find.byType(ZyraGuardianTabsPresentation), findsOneWidget);
      expect(find.textContaining('Family Review for'), findsOneWidget);
      await _nav(tester, 3);
      expect(find.text('Hassan Khan'), findsOneWidget);
      // LOCK 21 p04: the relationship moves into Your Seekers.
      expect(find.text('Your Seekers'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Browse is view-only; requests are deliberate, not automatic likes',
    (tester) async {
      await _mount(tester);
      expect(find.byType(FloatingNavBar), findsOneWidget);
      expect(_key('draft_capacity_0'), findsNothing);
      expect(_key('draft_capacity_1'), findsNothing);
      expect(_key('draft_profile_draft-safiya'), findsNothing);
      await _press(tester, 'concept_browse_photo_tap_$_fixture');
      expect(find.byType(ZyraOneJourneyBrowsePresentation), findsNothing);
      expect(_key('draft_save'), findsNothing);
      expect(find.text('Save'), findsNothing);
      await _nav(tester, 2);
      _expectSingleMyZyra(tester);
      expect(_key('concept_saved_${_fixture}_header'), findsNothing);
      expect(_key('draft_accept_draft-amira'), findsNothing);
      await _openRequests(tester, sent: true);
      expect(_key('draft_recipient_$_fixture'), findsNothing);
      await _nav(tester, 0);
      expect(_key('draft_profile_$_fixture').hitTestable(), findsNothing);
      await _press(tester, 'concept_browse_dot_target_0');
      await _press(tester, 'draft_profile_$_fixture');
      expect(_key('draft_confirm_request'), findsNothing);
      expect(find.byType(ZyraOneJourneyBrowsePresentation), findsNothing);
      expect(find.text('Request sent'), findsOneWidget);
      expect(_action(tester, 'draft_profile_$_fixture'), isNotNull);
      await _press(tester, 'draft_profile_$_fixture');
      expect(find.text('Request a Journey'), findsOneWidget);
      await _openRequests(tester, sent: true);
      expect(_key('draft_recipient_$_fixture'), findsNothing);
    },
  );

  testWidgets(
    'Basic accepted request reserves its place; readiness is mutual and deliberate',
    (tester) async {
      await _mount(tester);
      await _press(tester, 'draft_rules');
      await _press(tester, 'draft_membership_seeker_basic');
      await _nav(tester, 0);
      await _sendRequest(tester);
      await _press(tester, 'draft_recipient_$_fixture');
      expect(_action(tester, 'draft_begin_$_fixture'), isNull);
      await _press(tester, 'draft_ready_$_fixture');
      expect(_action(tester, 'draft_begin_$_fixture'), isNull);
      await _press(tester, 'draft_peer_ready_$_fixture');
      expect(_action(tester, 'draft_begin_$_fixture'), isNotNull);
      await _press(tester, 'draft_begin_$_fixture');
      await _press(tester, 'draft_agree_guardian_access_$_fixture');
      _expectInside(
        tester,
        zyraShellFixtureFor(tester).latest!.personId ?? _fixture,
      );
      expect(_insidePage(tester).state.stage, 1);
      expect(_key('draft_reveal_$_fixture'), findsNothing);
      await _nav(tester, 0);
      expect(_key('draft_profile_draft-amira'), findsNothing);
      expect(_key('draft_profile_$_fixture'), findsNothing);
      expect(find.text('Your Journey has your focus.'), findsOneWidget);
      expect(
        find.text(
          'You are out of search while your Journey place is reserved or active.',
        ),
        findsOneWidget,
      );
      await _nav(tester, 2);
      expect(find.text('Your Journey with Sara'), findsNothing);
      expect(
        _key('my-zyra-route-concept-current-journey-$_fixture'),
        findsNothing,
      );
      await _nav(tester, 1);
      await _press(tester, 'draft_journey_$_fixture');
      _expectInside(tester);
    },
  );

  testWidgets('received requests follow the same mutual preparation', (
    tester,
  ) async {
    await _mount(tester);
    await _openRequests(tester);
    await _press(tester, 'draft_accept_draft-amira');
    await _press(tester, 'draft_ready_draft-amira');
    expect(_action(tester, 'draft_begin_draft-amira'), isNull);
    await _press(tester, 'draft_peer_ready_draft-amira');
    await _press(tester, 'draft_begin_draft-amira');
    await _press(tester, 'draft_agree_guardian_access_draft-amira');
    _expectInside(
      tester,
      zyraShellFixtureFor(tester).latest!.personId ?? _fixture,
    );
    expect(_insidePage(tester).state.stage, 1);
  });

  testWidgets('cancellation and decline do not create a Journey', (
    tester,
  ) async {
    await _mount(tester);
    await _sendRequest(tester);
    await _press(tester, 'draft_cancel_$_fixture');
    expect(_key('draft_recipient_$_fixture'), findsNothing);
    expect(find.text('Request cancelled.'), findsNothing);
    await _press(tester, 'draft_requests_0');
    await _press(tester, 'draft_decline_draft-amira');
    expect(_key('draft_accept_draft-amira'), findsNothing);
    expect(find.text('Request declined.'), findsNothing);
    expect(find.byType(ZyraRequestActivityEmpty), findsWidgets);
    await _nav(tester, 0);
    expect(_key('draft_profile_$_fixture'), findsOneWidget);
  });

  testWidgets('Salam comes first and both compatibility choices are required', (
    tester,
  ) async {
    await _mount(tester);
    await _fillJourney(tester);
    _expectInside(tester);
    expect(_insidePage(tester).state.stage, 1);
    await _press(tester, 'inside_primary');
    expect(
      tester.widget<FilledButton>(_key('inside_primary')).onPressed,
      isNull,
    );
    final fixture = zyraShellFixtureFor(tester);
    expect(fixture.model.salamComplete(_fixture), isFalse);
    await _press(tester, 'draft_peer_salam_$_fixture');
    expect(fixture.model.salamComplete(_fixture), isTrue);
    await _advanceStage(tester);
    expect(fixture.model.stageFor(_fixture)?.value, 'compatibility_reveal');
    await _seedInsideStage(tester, 'compatibility_reveal');
    await _press(tester, 'inside_primary');
    expect(fixture.model.hasChosenCompatibilityReveal(_fixture), isTrue);
    expect(fixture.model.compatibilityRevealed(_fixture), isFalse);
    expect(
      tester.widget<FilledButton>(_key('inside_primary')).onPressed,
      isNull,
    );
    await _press(tester, 'draft_peer_reveal_$_fixture');
    expect(fixture.model.compatibilityRevealed(_fixture), isTrue);
    // Render the mutually chosen fictional result through a fresh current fixture.
    await _seedInsideStage(tester, 'compatibility_reveal', bothRevealed: true);
    expect(find.text('You and Sara'), findsOneWidget);
    expect(
      find.text('${_insidePage(tester).compatibilityScore}%'),
      findsOneWidget,
    );
    await _press(tester, 'inside_primary');
    expect(_insidePage(tester).state.bio, isTrue);
    await _completeBioStep(tester);
    expect(fixture.model.stageFor(_fixture)?.value, 'wali_gate');
  });

  // Q35: manage Main from the LOCK 19 Guardian card menu.
  testWidgets('Guardian gate and all eight stages remain meaningful', (
    tester,
  ) async {
    await _mount(tester);
    await _fillJourney(tester);
    await _seedInsideStage(tester, 'wali_gate');
    await _nav(tester, 3);
    await _confirmGuardianMain(tester, remove: true);
    await _nav(tester, 1);
    await _press(tester, 'draft_journey_$_fixture');
    expect(_insidePage(tester).state.onHold, isTrue);
    expect(_insidePage(tester).state.sendGuardianSalam(), isFalse);
    expect(_insidePage(tester).state.continueStage(), isFalse);
    await _nav(tester, 3);
    await _confirmGuardianMain(tester, remove: false);
    final fixture = zyraShellFixtureFor(tester);
    for (final stage in ZyraJourneyStages.all.skip(3)) {
      await _seedInsideStage(tester, stage.value);
      expect(_insidePage(tester).state.stage, stage.order);
      expect(_insidePage(tester).state.onHold, isFalse);
      if (stage.value != 'conversation') {
        expect(_key('inside_message'), findsNothing);
        await _press(tester, 'inside_primary');
        expect(
          _insidePage(tester).state.questionMode,
          ZyraJourneyQuestionMode.writing,
        );
        final question = _key('inside_answer_${stage.order}_0');
        expect(question, findsOneWidget);
        await tester.enterText(question, 'A local sample answer');
        await tester.pumpAndSettle();
        expect(
          _insidePage(tester).state.answers.first,
          'A local sample answer',
        );
      }
    }
    await tester.enterText(_key('inside_message'), 'A local sample greeting');
    await _press(tester, 'inside_send');
    expect(find.textContaining('A local sample greeting'), findsOneWidget);
    await tester.enterText(
      _key('inside_message'),
      'Must not send after ending',
    );
    final staleSend = _callback(tester, 'inside_send');
    expect(_key('draft_pause_$_fixture'), findsNothing);
    await _press(tester, 'draft_end_$_fixture');
    await _press(tester, 'draft_confirm_end_$_fixture');
    staleSend();
    await tester.pumpAndSettle();
    expect(fixture.model.stateFor(_fixture), DraftJourneyState.ended);
    expect(_key('inside_send'), findsNothing);
    expect(find.textContaining('Must not send after ending'), findsNothing);
    await returnZyraPreviewPage(tester);
    await tester.pumpAndSettle();
    expect(_key('concept_archive_$_fixture'), findsOneWidget);
    expect(find.text('You · A local sample greeting'), findsOneWidget);
    staleSend();
    await tester.pumpAndSettle();
    expect(find.textContaining('Must not send after ending'), findsNothing);
    expect(_key('inside_message'), findsNothing);
    expect(_key('concept_journey_menu'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'preview exposes no Pause; End stays deliberate, retains history and reset is draft-only',
    (tester) async {
      await _mount(tester);
      await _fillJourney(tester);
      _expectInside(tester);
      expect(_key('draft_pause_$_fixture'), findsNothing);
      expect(_key('draft_agree_pause_$_fixture'), findsNothing);
      expect(_key('draft_resume_$_fixture'), findsNothing);
      final state = _insidePage(tester).state;
      await _press(tester, 'inside_options');
      expect(_key('draft_options_pause_$_fixture'), findsNothing);
      expect(find.text('Request Pause'), findsNothing);
      await _captureCandidate(
        tester,
        'simplified_journey_options_no_pause_standard',
      );
      await _returnPage(tester);
      expect(_insidePage(tester).state, same(state));
      await _press(tester, 'inside_options');
      final detail = find.byType(ZyraOneJourneyOptionsPage);
      final parent = tester.element(detail);
      await _press(tester, 'draft_options_end_$_fixture');
      final retainedDuringEnd = parent.mounted;
      expect(
        retainedDuringEnd,
        isTrue,
        reason: 'Options remains mounted beneath End',
      );
      await _press(tester, 'draft_cancel_journey_action_$_fixture');
      final returnedToSameParent = identical(tester.element(detail), parent);
      expect(
        returnedToSameParent,
        isTrue,
        reason: 'Cancel restores the same Options Element',
      );
      expect(_key('draft_pause_$_fixture'), findsNothing);
      await _press(tester, 'draft_options_end_$_fixture');
      await _press(tester, 'draft_confirm_end_$_fixture');
      expect(_key('draft_resume_$_fixture'), findsNothing);
      await _nav(tester, 0);
      expect(_key('draft_profile_$_fixture'), findsOneWidget);
      expect(_action(tester, 'draft_profile_$_fixture'), isNull);
      expect(find.text('Journey archived'), findsOneWidget);
      await _nav(tester, 1);
      expect(_key('draft_journey_${_fixture}_header'), findsNothing);
      await _openEnded(tester);
      expect(_key('draft_journey_${_fixture}_header'), findsOneWidget);
      await _press(tester, 'draft_rules');
      await _press(tester, 'draft_reset');
      await _nav(tester, 0);
      expect(_key('draft_profile_$_fixture'), findsOneWidget);
      expect(retainedDuringEnd && returnedToSameParent, isTrue);
    },
  );

  testWidgets(
    'whole-app preview performs no HTTP or real member/preference changes',
    (tester) async {
      final noNetwork = _NoNetwork();
      await HttpOverrides.runWithHttpOverrides(() async {
        expect(() => Supabase.instance, throwsA(isA<AssertionError>()));
        SharedPreferences.setMockInitialValues({
          'zyra.cached_account_owner': 'synthetic-member-owner',
          'zyra.cached_first_name': 'Ordinary member',
          'zyra.cached_role': 'seeker',
          'zyra.app_gold_enabled': true,
          'zyra.haptic_level': 'medium',
          'sentinel.untouched': 'ordinary-setting',
        });
        await tester.runAsync(() async {
          await ZyraLocalPrefs.init();
          await ZyraLocalPrefs.bindAccount('synthetic-member-owner');
        });
        final prefs = await SharedPreferences.getInstance();
        Map<String, Object?> snapshot() => {
          for (final key in prefs.getKeys()) key: prefs.get(key),
        };
        final beforePreferences = snapshot();
        final app = AppState.instance;
        app
          ..name = 'Ordinary member'
          ..surnameLine = 'Private account'
          ..photos = ['unchanged-photo-reference']
          ..plan = ZyraPlan.one;
        app.saved.add(
          const SeekerProfile(
            id: 'ordinary-saved-fixture',
            firstName: 'Unchanged',
            age: 31,
            city: 'London',
            photos: [],
            gender: 'female',
          ),
        );
        final generation = ZyraAccountState.generation;
        final userId = ZyraAccountState.userId;
        final realSaved = List.of(app.saved);
        final realPotential = List.of(app.potentialJourneys);
        final realActive = List.of(app.activeJourneys);
        final palette = ZyraColors.devPalette;
        final gold = ZyraAppGoldStyle.instance.enabled;
        final haptic = ZyraInteractionStyle.hapticLevel;
        final font = ZyraText.appFont;
        var memberNotifications = 0;
        void changed() => memberNotifications++;
        app.addListener(changed);
        addTearDown(() => app.removeListener(changed));
        await _mount(tester);
        await _press(tester, 'concept_browse_photo_tap_$_fixture');
        expect(find.byType(ZyraOneJourneyBrowsePresentation), findsNothing);
        expect(_key('draft_save'), findsNothing);
        expect(_key('draft_profile_$_fixture').hitTestable(), findsNothing);
        await _press(tester, 'concept_browse_dot_target_0');
        await _press(tester, 'draft_profile_$_fixture');
        expect(_key('draft_confirm_request'), findsNothing);
        expect(find.text('Request sent'), findsOneWidget);
        for (final index in [1, 2, 3, 4]) {
          await _nav(tester, index);
          expect(find.byType(FloatingNavBar), findsOneWidget);
        }
        await _press(tester, 'concept_settings');
        expect(find.text('Settings'), findsWidgets);
        await _press(tester, 'concept_settings_notificationSettings');
        expect(find.text('Notifications & emails'), findsWidgets);
        await _nav(tester, 4);
        await _changeLocalHaptics(tester);
        await _nav(tester, 4);
        await _press(tester, 'concept_membership');
        expect(find.text('Membership'), findsWidgets);
        expect(find.byType(ZyraMembershipPreview), findsOneWidget);
        await _nav(tester, 4);
        final fixture = zyraShellFixtureFor(tester);
        expect(fixture.setOtherCoverage(ZyraWalletCoverage.none), isTrue);
        expect(fixture.setOtherReadiness(ZyraWalletReadiness.ready), isTrue);
        await tester.pumpAndSettle();
        await _press(tester, 'switch-account-button');
        await _press(tester, 'wallet_primary_guardian');
        expect(_key('membership-section-seeker'), findsOneWidget);
        await _press(tester, 'membership-section-seeker');
        expect(find.text('Up to 3 active Journeys'), findsOneWidget);
        await _press(tester, 'membership-next');
        expect(find.text('1 active Journey'), findsOneWidget);
        expect(_key('membership-select-seekerBasic'), findsOneWidget);
        expect(find.textContaining('Saved profiles'), findsNothing);
        expect(find.textContaining('Paused Journey'), findsNothing);
        expect(find.textContaining('Insights and initiating'), findsNothing);
        expect(find.textContaining('profile swipes'), findsNothing);
        await _captureCandidate(
          tester,
          'simplified_membership_features_standard',
        );
        expect(
          fixture.setOtherCoverage(ZyraWalletCoverage.individualOne),
          isTrue,
        );
        await tester.pumpAndSettle();
        await _press(tester, 'draft_rules');
        await _press(tester, 'draft_role_guardian');
        for (final index in [0, 1, 2, 3]) {
          await _nav(tester, index);
          expect(find.byType(ZyraShellNavigation), findsOneWidget);
        }
        await _changeLocalHaptics(tester);
        await tester.runAsync(
          () => ZyraLocalPrefs.bindAccount('synthetic-member-owner'),
        );
        expect(snapshot(), beforePreferences);
        expect(app.name, 'Ordinary member');
        expect(app.surnameLine, 'Private account');
        expect(app.photos, ['unchanged-photo-reference']);
        expect(app.plan, ZyraPlan.one);
        expect(app.saved, realSaved);
        expect(app.potentialJourneys, realPotential);
        expect(app.activeJourneys, realActive);
        expect(ZyraAccountState.generation, generation);
        expect(ZyraAccountState.userId, userId);
        expect(ZyraColors.devPalette, palette);
        expect(ZyraAppGoldStyle.instance.enabled, gold);
        expect(ZyraInteractionStyle.hapticLevel, haptic);
        expect(ZyraText.appFont, font);
        expect(memberNotifications, 0);
        expect(() => Supabase.instance, throwsA(isA<AssertionError>()));
      }, noNetwork);
      expect(noNetwork.attempts, 0);
    },
  );

  testWidgets('the admitted Guardian invite confirmation cancels only Omar', (
    tester,
  ) async {
    await _mount(tester);
    await _nav(tester, 3);
    final invitationIndex = _guardianCards(tester).people.length;
    await _press(tester, 'guardian-card-dot-target-$invitationIndex');
    expect(find.text('Waiting for Omar to accept'), findsOneWidget);
    await _press(tester, 'guardian-card-cancel-invitation');
    expect(find.text('Cancel Omar’s invitation?'), findsOneWidget);
    await _press(tester, 'guardian-card-confirm-cancel-invitation');
    expect(find.text('Omar'), findsNothing);
    expect(_key('guardian-card-add'), findsOneWidget);
    expect(_guardianCards(tester).people, hasLength(invitationIndex));
    await _nav(tester, 0);
    await _nav(tester, 3);
    expect(_key('guardian-card-dot-target-$invitationIndex'), findsOneWidget);
    await _press(tester, 'guardian-card-dot-target-$invitationIndex');
    expect(_key('guardian-card-add'), findsOneWidget);
  });

  testWidgets('Founder Add a Guardian retains its code page through rotation', (
    tester,
  ) async {
    final network = _NoNetwork();
    await HttpOverrides.runWithHttpOverrides(() async {
      addTearDown(ZyraInternalPreviewClient.finishSignOut);
      ZyraInternalPreviewClient.beginPreview();
      await _mount(tester);
      await _tapRootNav(tester, 'Guardian');
      await _press(tester, 'guardian-add-top');
      const original = 'ZYRA · DEMO · SEEKER · ADAM';
      const rotated = 'ZYRA · 7K2M · Q9TD · 4H8P · 2XJW · R6NB';
      expect(find.text(original), findsOneWidget);
      await _press(tester, 'zyra-code-rotate');
      expect(find.text('Get a new code?'), findsOneWidget);
      expect(_key('zyra_code_local_preview_denied'), findsNothing);
      await tester.tap(find.text('Keep my code'));
      await tester.pumpAndSettle();
      expect(find.text(original), findsOneWidget);
      await _press(tester, 'zyra-code-rotate');
      await tester.tap(find.text('Get new code'));
      await tester.pumpAndSettle();
      expect(find.text(rotated), findsOneWidget);
      expect(find.text(original), findsNothing);
      await expectZyraQrPayload(tester, 'ZYRA-7K2M-Q9TD-4H8P-2XJW-R6NB');
      expect(
        find.text('New code ready. Your old code no longer works.'),
        findsOneWidget,
      );
      await _press(tester, 'zyra-their-code-tab');
      await tester.enterText(_key('local-code-field'), '7K2MQ9TD4H8P2XJWR6NB');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await _press(tester, 'local-code-check');
      expect(find.text('Invalid code. Please try again.'), findsOneWidget);

      await tester.pumpAndSettle(const Duration(seconds: 5));
      await _press(tester, 'zyra-my-code-tab');
      await _press(tester, 'zyra-code-rotate');
      await tester.tap(find.text('Get new code'));
      await tester.pumpAndSettle();
      expect(find.text(rotated), findsNothing);
      await expectZyraQrPayload(tester, 'ZYRA-7K2M-Q9TD-4H8P-2XJW-0002');
      await _press(tester, 'zyra-their-code-tab');
      await tester.enterText(_key('local-code-field'), '7K2MQ9TD4H8P2XJWR6NB');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await _press(tester, 'local-code-check');
      expect(find.text('Invalid code. Please try again.'), findsOneWidget);
    }, network);
    expect(network.attempts, 0);
  });

  // Q40: an existing Guardian account does not get sign-up Add a Seeker.
  testWidgets(
    'Guardian plus reuses the Code page while Guardian-role invitations stay held and Circle stays working',
    (tester) async {
      final network = _NoNetwork();
      await HttpOverrides.runWithHttpOverrides(() async {
        // Match the protected host's offline latch only for this integration.
        // Its absence must keep the explicit local Code route denied.
        addTearDown(ZyraInternalPreviewClient.finishSignOut);
        ZyraInternalPreviewClient.beginPreview();
        await _mount(tester);
        await _tapRootNav(tester, 'Guardian');
        await _press(tester, 'guardian-add-top');
        expect(find.byType(LinkGuardianScreen), findsOneWidget);
        expect(find.byType(ZyraCodeScreen), findsOneWidget);
        final code = tester.widget<ZyraCodeScreen>(find.byType(ZyraCodeScreen));
        expect(code.asGuardian, isFalse);
        expect(code.signupPreview, isFalse);
        expect(code.localPreview, isNotNull);
        expect(find.text('Add a Guardian'), findsOneWidget);
        expect(find.text('Add a Seeker'), findsNothing);
        expect(_key('concept_held_action'), findsNothing);
        expect(_key('signup_code_preview'), findsNothing);
        expect(find.text('PREVIEW ONLY'), findsNothing);
        await returnZyraPreviewPage(tester);
        expect(find.byType(LinkGuardianScreen), findsNothing);
        expect(find.byType(ZyraOneJourneyGuardianCards), findsOneWidget);
        for (final route in const [
          (key: 'guardian-family-messages-top', title: 'Guardian Circle'),
        ]) {
          await _press(tester, route.key);
          final circle = route.key == 'guardian-family-messages-top';
          final title = route.title;
          expect(
            _key('concept_held_action'),
            circle ? findsNothing : findsOneWidget,
          );
          expect(find.text(title), findsOneWidget);
          expect(find.text('Add a Seeker'), findsNothing);
          expect(
            find.byType(ZyraGuardianCircleScreen),
            circle ? findsOneWidget : findsNothing,
          );
          expect(find.text('PREVIEW ONLY'), findsNothing);
          expect(_key('draft_fill'), findsNothing);
          expect(_key('concept_held_back'), findsNothing);
          await _returnPage(tester, from: find.text(title));
          expect(_key('concept_held_action'), findsNothing);
          expect(find.byType(ZyraOneJourneyGuardianCards), findsOneWidget);
        }
        await _press(tester, 'draft_rules');
        await _press(tester, 'draft_role_guardian');
        await _tapRootNav(tester, 'Seekers');
        expect(find.text('Add a Seeker'), findsNothing);
        for (final route in const [
          (key: 'guardian_invite', title: 'Invite your Seeker'),
          (key: 'guardian_seekers_chat', title: 'Guardian Circle'),
        ]) {
          await _press(tester, route.key);
          final circle = route.key == 'guardian_seekers_chat';
          final title = route.title;
          expect(
            _key('concept_held_action'),
            circle ? findsNothing : findsOneWidget,
          );
          expect(find.text(title), findsOneWidget);
          expect(find.text('Add a Seeker'), findsNothing);
          expect(
            find.byType(ZyraGuardianCircleScreen),
            circle ? findsOneWidget : findsNothing,
          );
          expect(find.text('PREVIEW ONLY'), findsNothing);
          expect(_key('draft_fill'), findsNothing);
          expect(_key('concept_held_back'), findsNothing);
          await _returnPage(tester, from: find.text(title));
          expect(_key('concept_held_action'), findsNothing);
          expect(find.byType(ZyraGuardianTabsPresentation), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      }, network);
      expect(network.attempts, 0);
    },
  );

  testWidgets(
    'own Profile Preview has visible and accessible Back; Ended archive lives only in My ZYRA',
    (tester) async {
      final network = _NoNetwork();
      final semantics = tester.ensureSemantics();
      try {
        await HttpOverrides.runWithHttpOverrides(() async {
          await _mount(tester);
          await _tapRootNav(tester, 'Profile');
          await _press(tester, 'concept_preview_profile');
          expect(_key('concept_own_profile_preview_back'), findsNothing);
          expect(find.byIcon(Icons.arrow_back_ios_new), findsNothing);
          expect(_key('concept_pull_down_back_scope'), findsOneWidget);
          final backSemantics = _returnSemantics();
          expect(
            tester
                .getSemantics(backSemantics)
                .getSemanticsData()
                .hasAction(ui.SemanticsAction.dismiss),
            isTrue,
          );
          expect(
            tester
                .widget<Semantics>(backSemantics)
                .properties
                .customSemanticsActions!
                .keys
                .map((action) => action.label),
            contains('Back'),
          );
          final preview = tester.widget<ZyraBrowseDesigns>(
            find.byType(ZyraBrowseDesigns),
          );
          final own = preview.profiles.single;
          expect(own.id, 'draft-self');
          final details = _key('concept_browse_details_${own.id}');
          expect(details, findsOneWidget);
          expect(
            find.descendant(
              of: details,
              matching: find.text(
                '${own.firstName} ${own.surnameLine ?? ''}'.trim(),
              ),
            ),
            findsOneWidget,
          );
          // LOCK 4 also uses the first admitted photo on the own-profile
          // Design 2 details card.
          final avatar = _key('concept_browse_details_avatar_${own.id}');
          final photo = _key('concept_browse_details_avatar_photo_${own.id}');
          expect(own.photos, isNotEmpty);
          expect(avatar, findsOneWidget);
          expect(photo, findsOneWidget);
          final avatarWidth = tester.getSize(avatar).width;
          final header = tester.widget<ZyraPhotoCardHeader>(
            find.descendant(
              of: details,
              matching: find.byType(ZyraPhotoCardHeader),
            ),
          );
          if (header.compact) {
            expect(_key('compact_photo_header_${own.id}'), findsOneWidget);
            expect(avatarWidth, 64);
          } else {
            expect(avatarWidth, inInclusiveRange(72, 150));
          }
          expect(tester.getSize(avatar).height, closeTo(avatarWidth, .01));
          expect(
            tester.getSize(photo),
            Size.square(
              avatarWidth - (own.seekerPlan == ZyraPlan.basic ? 0 : 9),
            ),
          );
          final detailsImages = find.descendant(
            of: details,
            matching: find.byType(Image),
          );
          expect(detailsImages, findsOneWidget);
          final image = tester.widget<Image>(detailsImages);
          expect(image.image, isA<MemoryImage>());
          expect(
            (image.image as MemoryImage).bytes,
            base64Decode(own.photos.first.split(',').last),
          );
          expect(image.fit, BoxFit.cover);
          expect(image.alignment, ZyraProfileDetailsPage.photoAlignment);
          expect(
            tester
                .widget<PageView>(_key('concept_browse_photo_swipe_${own.id}'))
                .controller!
                .page,
            closeTo(0, .01),
          );
          expect(_key('draft_request'), findsNothing);
          expect(_key('draft_fill'), findsNothing);
          await _returnPage(tester);
          expect(find.byType(ZyraConceptProfilePresentation), findsOneWidget);
          await _fillJourney(tester);
          expect(_key('draft_pause_$_fixture'), findsNothing);
          await _press(tester, 'draft_end_$_fixture');
          await _press(tester, 'draft_confirm_end_$_fixture');
          await _nav(tester, 4);
          expect(_key('concept_past_journeys'), findsNothing);
          expect(find.text('Past Journeys'), findsNothing);
          await _openEnded(tester);
          expect(_key('concept_activity_ended'), findsOneWidget);
          expect(find.text('Ended Journeys'), findsOneWidget);
          expect(find.text('Paused'), findsNothing);
          expect(_key('draft_journey_${_fixture}_header'), findsOneWidget);
          expect(_key('draft_fill'), findsNothing);
          await _press(tester, 'draft_journey_${_fixture}_header');
          await _press(tester, 'draft_ended_view_$_fixture');
          expect(_key('draft_options_archive_$_fixture'), findsNothing);
          expect(find.text('View archive'), findsNothing);
          await _press(tester, 'draft_ended_timeline_$_fixture');
          expect(find.text('Journey with Sara'), findsOneWidget);
          expect(_key('draft_end_$_fixture'), findsNothing);
          expect(_key('draft_pause_$_fixture'), findsNothing);
          expect(_key('draft_resume_$_fixture'), findsNothing);
          expect(_key('concept_message'), findsNothing);
          final history = tester.widget<ZyraDraftTimelinePresentation>(
            find.byType(ZyraDraftTimelinePresentation),
          );
          expect(history.subjectId, _fixture);
          expect(history.view.frozen, isTrue);
          expect(history.onPropose, isNull);
          expect(history.onConfirm, isNull);
          expect(history.onNotYet, isNull);
          expect(
            history.view.entries.map((entry) => entry.type),
            containsAll(['match_created', 'journey_started', 'journey_ended']),
          );
          await returnZyraPreviewPage(tester);
          expect(
            find.byType(ZyraEndedJourneyArchivePresentation),
            findsOneWidget,
          );
          await returnZyraPreviewPage(tester);
          expect(_key('concept_activity_ended'), findsOneWidget);
          expect(_key('draft_journey_${_fixture}_header'), findsOneWidget);
          expect(find.text('No paused Journeys.'), findsNothing);
          expect(find.text('No ended Journeys'), findsNothing);
          expect(tester.takeException(), isNull);
        }, network);
      } finally {
        semantics.dispose();
      }
      expect(network.attempts, 0);
    },
  );

  testWidgets('Guardian role has no Seeker request or acceptance actions', (
    tester,
  ) async {
    await _mount(tester);
    await _press(tester, 'draft_rules');
    await _press(tester, 'draft_role_guardian');
    await _nav(tester, 0);
    expect(_key('draft_request'), findsNothing);
    expect(_key('draft_profile_$_fixture'), findsNothing);
    await _nav(tester, 1);
    expect(_key('draft_accept_draft-amira'), findsNothing);
    await _nav(tester, 3);
    expect(find.textContaining('Guardian'), findsWidgets);
    await _press(tester, 'draft_rules');
    await _press(tester, 'draft_role_seeker');
    await _nav(tester, 0);
    expect(_key('draft_profile_$_fixture'), findsOneWidget);
  });

  // Q35 (R2): retain the LOCK 19 write delegates before removal, then
  // check the new card projection and the unlinked Guardian-role screens.
  testWidgets(
    'removing the actual Main Guardian revokes all local linked context and stale loaders',
    (tester) async {
      final network = _NoNetwork();
      await HttpOverrides.runWithHttpOverrides(() async {
        await _mount(tester);
        await _fillJourney(tester);
        await _nav(tester, 3);
        final before = _guardianCards(tester);
        final fixture = zyraShellFixtureFor(tester);
        final model = fixture.model;
        final access = Map.of(model.snapshot().guardianAccess);
        await _press(tester, 'guardian-card-menu');
        await _press(tester, 'guardian-remove');
        final confirmation = find.byKey(
          ValueKey('guardian-remove-confirmation-approve'),
        );
        expect(confirmation.hitTestable(), findsOneWidget);
        await tester.tap(confirmation);
        await tester.pumpAndSettle();
        expect(
          _guardianCards(tester).people.map((card) => card.person.id),
          isNot(contains(_hassan)),
        );
        final after = Map.of(model.snapshot().guardianAccess);
        final checkpoint = fixture.latest;
        before.onPermission(_hassan, _fixture, view: false);
        before.onHistory(_hassan, true);
        await tester.pumpAndSettle();
        expect(model.snapshot().guardianAccess, after);
        expect(fixture.latest!.guardianHistory, checkpoint!.guardianHistory);
        expect(
          model.snapshot().guardianAccess['$_yusuf|$_fixture'],
          access['$_yusuf|$_fixture'],
        );
        // Establish the unlinked role as test data, then use its real tabs.
        expect(fixture.selectRole(true), isTrue);
        await tester.pumpAndSettle();
        await _tapRootNav(tester, 'Seekers');
        final account = tester.widget<ZyraGuardianTabsPresentation>(
          find.byType(ZyraGuardianTabsPresentation),
        );
        expect(account.linked, isFalse);
        expect(_key('guardian_seeker_0'), findsNothing);
        for (final tab in ['Journeys', 'My ZYRA', 'Seekers']) {
          await _tapRootNav(tester, tab);
          expect(find.byType(GuardianDashboardProfileCard), findsNothing);
          expect(find.byType(ZyraProfileImage), findsNothing);
          expect(find.textContaining('Sara'), findsNothing);
          expect(
            tester
                .widget<ZyraGuardianTabsPresentation>(
                  find.byType(ZyraGuardianTabsPresentation),
                )
                .linked,
            isFalse,
          );
        }
        expect(tester.takeException(), isNull);
      }, network);
      expect(network.attempts, 0);
    },
  );

  testWidgets(
    'Guardian Seekers ignores optional Gold and keeps the local roster',
    (tester) async {
      final memberGold = ZyraAppGoldStyle.instance.enabled;
      await _mount(tester);
      await _nav(tester, 4);
      expect(_key('concept_personalisation'), findsNothing);
      expect(ZyraAppGoldStyle.instance.enabled, isFalse);
      await _press(tester, 'draft_role_guardian');
      await _nav(tester, 2);
      final roster = tester.widget<ZyraGuardianTabsPresentation>(
        find.byType(ZyraGuardianTabsPresentation),
      );
      expect(roster.page, 'seekers');
      final localPaint = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .where(
            (paint) =>
                paint.painter.runtimeType.toString() ==
                'ZyraOnboardingGoldPainter',
          );
      expect(localPaint, isEmpty);
      expect(ZyraAppGoldStyle.instance.enabled, memberGold);
      expect(tester.takeException(), isNull);
    },
  );

  // Q35 (R2): the Guardian card enforces the View → Chat dependency.
  testWidgets('Guardian permission choices stay linked and chat needs view', (
    tester,
  ) async {
    await _mount(tester);
    await _fillJourney(tester);
    await _nav(tester, 3);
    await _openAdditionalGuardian(tester);
    await _press(tester, _guardianChat);
    expect(_guardianJourney(tester, _yusuf).chat, isTrue);
    await _press(tester, _guardianView);
    final chat = _permissionCircle(tester, _guardianChat).properties;
    expect(chat.toggled, isFalse);
    expect(chat.enabled, isFalse);
    expect(chat.onTap, isNull);
    await _press(tester, _guardianView);
    expect(_guardianJourney(tester, _yusuf).chat, isFalse);
    await _press(tester, _guardianChat);
    expect(_guardianJourney(tester, _yusuf).chat, isTrue);
    await _press(tester, _guardianHistory);
    expect(
      _guardianCards(
        tester,
      ).people.singleWhere((card) => card.person.id == _yusuf).history,
      isTrue,
    );
  });

  for (final change in ['navigation', 'stage progress', 'end']) {
    // Q35 (R2): a captured card action cannot write after the owner leaves.
    testWidgets('stale Guardian grants refuse after $change', (tester) async {
      await _mount(tester);
      await _fillJourney(tester);
      await _nav(tester, 3);
      await _openAdditionalGuardian(tester);
      final card = _guardianCards(tester);
      final view = _permissionCircle(tester, _guardianView).properties.onTap!;
      final chat = _permissionCircle(tester, _guardianChat).properties.onTap!;
      final prior = _guardianJourney(tester, _yusuf);
      await _nav(tester, 1);
      await _press(tester, 'draft_journey_$_fixture');
      if (change == 'stage progress') {
        await _press(tester, 'draft_salam_$_fixture');
        await _press(tester, 'draft_peer_salam_$_fixture');
        await _advanceStage(tester);
      } else if (change == 'end') {
        await _press(tester, 'draft_end_$_fixture');
        await _press(tester, 'draft_confirm_end_$_fixture');
      }
      final model = zyraShellFixtureFor(tester).model;
      final permissions = Map.of(model.snapshot().guardianAccess);
      view();
      chat();
      card.onPermission(_yusuf, _fixture, view: !prior.view, chat: !prior.chat);
      card.onHistory(_yusuf, true);
      await tester.pumpAndSettle();
      expect(model.snapshot().guardianAccess, permissions);
      await _nav(tester, 3);
      await _openAdditionalGuardian(tester);
      expect(
        _guardianCards(
          tester,
        ).people.singleWhere((person) => person.person.id == _yusuf).history,
        isFalse,
      );
      if (change == 'end') {
        expect(_guardianCards(tester).journeysFor(_yusuf), isEmpty);
      } else {
        final after = _guardianJourney(tester, _yusuf);
        expect((after.view, after.chat), (prior.view, prior.chat));
      }
      expect(tester.takeException(), isNull);
    });
  }

  for (final scale in [1.0, 1.4, 2.0]) {
    testWidgets('compact 320×568 at scale $scale stays scroll reachable', (
      tester,
    ) async {
      // Check the actual glyph widths on the tightest device.
      ZyraText.testReadingFontFamily = 'PoppinsViewRequestDraftAudit';
      await _mount(
        tester,
        scale: scale,
        reduce: true,
        size: const Size(320, 568),
      );
      await _sendRequest(tester);
      await _press(tester, 'draft_recipient_$_fixture');
      await _press(tester, 'draft_ready_$_fixture');
      await _press(tester, 'draft_peer_ready_$_fixture');
      await _press(tester, 'draft_begin_$_fixture');
      await _press(tester, 'draft_agree_guardian_access_$_fixture');
      await _press(tester, 'draft_end_$_fixture');
      await _press(tester, 'draft_confirm_end_$_fixture');
      for (final index in [0, 2, 3, 4]) {
        await _nav(tester, index);
      }
      await _openHaptics(tester);
      expect(find.byType(Slider), findsOneWidget);
      final failure = tester.takeException();
      if (failure != null) {
        for (final element in find.byType(Row).evaluate()) {
          final row = element.renderObject;
          if (row is! RenderFlex || !row.hasSize) continue;
          var width = 0.0;
          row.visitChildren((child) {
            if (child is RenderBox && child.hasSize) width += child.size.width;
          });
          if (width > row.size.width + .1) {
            final copy = find
                .descendant(
                  of: find.byWidget(element.widget),
                  matching: find.byType(Text),
                )
                .evaluate()
                .map(
                  (child) =>
                      (child.widget as Text).data ??
                      (child.widget as Text).textSpan?.toPlainText(),
                )
                .toList();
            debugPrint(
              'Measured Personalisation overflowing Row: ${row.debugCreator}; size=${row.size}; child widths=$width; copy=$copy',
            );
          }
        }
      }
      expect(failure, isNull);
    });
  }

  testWidgets('actions expose labelled current-app targets and tokens', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      await _mount(tester);
      await tester.ensureVisible(_key('draft_profile_$_fixture'));
      await tester.pumpAndSettle();
      final request = tester.widget<InkWell>(_key('draft_profile_$_fixture'));
      expect(request.onTap, isNotNull);
      expect(
        tester.getSize(_key('draft_profile_$_fixture')).height,
        greaterThanOrEqualTo(48),
      );
      expect(
        tester.getSemantics(_key('draft_profile_$_fixture')).label,
        contains('Request a Journey'),
      );
      await _openRequests(tester);
      await _press(tester, 'concept_request_draft-amira_header');
      await tester.ensureVisible(_key('draft_accept_draft-amira'));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(_key('draft_accept_draft-amira')).height,
        greaterThanOrEqualTo(30),
      );
      expect(
        tester.getSemantics(_key('draft_accept_draft-amira')).label,
        contains('Accept'),
      );
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('compact 200% Browse identity clears neutral controls', (
    tester,
  ) async {
    final noNetwork = _NoNetwork();
    await HttpOverrides.runWithHttpOverrides(() async {
      await _mount(tester, scale: 2, size: const Size(320, 568));
      final identity = _key('concept_browse_details_$_fixture');
      expect(identity, findsOneWidget);
      expect(_key('concept_previous_profile'), findsNothing);
      expect(_key('concept_next_profile'), findsNothing);
      final request = _key('draft_profile_$_fixture');
      expect(find.descendant(of: identity, matching: request), findsOneWidget);
      await tester.ensureVisible(request);
      await tester.pumpAndSettle();
      expect(request.hitTestable(), findsOneWidget);
      _currentBrowseDetailsProfile(tester);
      final initial = find.descendant(
        of: identity,
        matching: _textWithOriginalLabel('Sara Ahmed'),
      );
      expect(initial, findsOneWidget);
      // Current remains a bounded portrait. At 200% text, vertical reading
      // reveals the full details identity without an enlarged viewer.
      await tester.ensureVisible(initial);
      await tester.pumpAndSettle();
      final footer = Offset.zero & tester.view.physicalSize;
      final initialParagraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: initial, matching: find.byType(RichText)),
      );
      final origin = initialParagraph.localToGlobal(Offset.zero);
      for (final box in initialParagraph.getBoxesForSelection(
        const TextSelection(baseOffset: 0, extentOffset: 4),
      )) {
        final bounds = box.toRect().shift(origin);
        expect(
          bounds.top,
          greaterThanOrEqualTo(footer.top),
          reason: 'The 200% detail name $bounds must fit the footer $footer.',
        );
        expect(bounds.bottom, lessThanOrEqualTo(footer.bottom));
      }
      await _captureCandidate(tester, 'browse_compact200');
      await _press(tester, 'concept_browse_photo_tap_$_fixture');
      expect(find.byType(ZyraOneJourneyBrowsePresentation), findsNothing);
      expect(find.byType(ZyraOneJourneyBrowseDesigns), findsOneWidget);
      await _captureCandidate(tester, 'browse_photo_2_compact200');
      expect(find.byType(ZyraProfileNameBlock), findsNothing);
      expect(_key('concept_browse_identity_$_fixture'), findsNothing);
      final browse = tester.widget<ZyraOneJourneyBrowseDesigns>(
        find.byType(ZyraOneJourneyBrowseDesigns),
      );
      final person = browse.profiles[browse.selectedIndex];
      _expectBrowsePhoto(tester, person, 0);
      final photoPager = _key('concept_browse_photo_swipe_$_fixture');
      final cleanPhoto = tester.getRect(
        _key('concept_browse_photo_${_fixture}_0'),
      );
      expect(cleanPhoto, tester.getRect(photoPager));
      expect(cleanPhoto, tester.getRect(_key('concept_browse_portrait_card')));
      expect(request.hitTestable(), findsNothing);
      expect(tester.takeException(), isNull);
    }, noNetwork);
    expect(noNetwork.attempts, 0);
  });

  for (final viewport in const [
    (size: Size(390, 844), scale: 1.0, suffix: '_standard_final'),
    (size: Size(320, 568), scale: 1.4, suffix: '_compact140_final'),
    (size: Size(320, 568), scale: 2.0, suffix: '_compact200_final'),
  ]) {
    testWidgets(
      // Q35: the Guardian capture selects the actual LOCK 19 card.
      'fresh whole-app real-font candidates are not approval${viewport.suffix}',
      (tester) async {
        final noNetwork = _NoNetwork();
        await HttpOverrides.runWithHttpOverrides(() async {
          Future<void> capture(String name) =>
              _captureCandidate(tester, '$name${viewport.suffix}');
          await _mount(tester, size: viewport.size, scale: viewport.scale);
          await capture('browse');
          await _press(tester, 'concept_browse_photo_tap_$_fixture');
          expect(find.byType(ZyraOneJourneyBrowsePresentation), findsNothing);
          await capture('browse_photo_2');
          expect(_key('draft_profile_$_fixture').hitTestable(), findsNothing);
          await _press(tester, 'concept_browse_dot_target_0');
          await _press(tester, 'draft_profile_$_fixture');
          expect(_key('draft_confirm_request'), findsNothing);
          expect(find.text('Request sent'), findsOneWidget);
          await _nav(tester, 1);
          await capture('connections');
          await _openRequests(tester, sent: true);
          await capture('my_zyra_sent_requests');
          await _revealSentContent(
            tester,
            _key('concept_request_${_fixture}_header'),
          );
          await _press(tester, 'draft_recipient_$_fixture');
          await capture('mutual_preparation');
          await _press(tester, 'draft_ready_$_fixture');
          await _press(tester, 'draft_peer_ready_$_fixture');
          await _press(tester, 'draft_begin_$_fixture');
          await _press(tester, 'draft_agree_guardian_access_$_fixture');
          await _nav(tester, 1);
          await capture('connections_current_journey');
          await _press(tester, 'draft_journey_$_fixture');
          await capture('journey_salam');
          await _nav(tester, 0);
          await capture('focused_browse');
          await _nav(tester, 2);
          _expectSingleMyZyra(tester);
          await capture('my_zyra');
          await _openEnded(tester);
          await capture('my_zyra_ended');
          await _nav(tester, 3);
          await capture('guardians');
          await _openAdditionalGuardian(tester);
          await capture('guardian_detail');
          await _nav(tester, 4);
          await capture('profile');
          await _press(tester, 'concept_settings');
          await capture('settings');
          await _nav(tester, 4);
          await _openHaptics(tester);
          await capture('settings_haptics');
          await _nav(tester, 4);
          await _press(tester, 'concept_membership');
          await capture('membership');
          await _press(tester, 'draft_rules');
          await _press(tester, 'draft_role_guardian');
          await capture('guardian_account');
          await _nav(tester, 1);
          await capture('guardian_network');
          await _nav(tester, 2);
          await capture('guardian_linked_seekers');
        }, noNetwork);
        expect(noNetwork.attempts, 0);
      },
    );
  }
}
