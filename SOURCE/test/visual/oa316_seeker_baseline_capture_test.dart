// Founder-authorized captures of unchanged public local-preview routes.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_draft_compatibility_presentation.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import '../support/received_request_fixture.dart';
import 'package:zyra/dev/zyra_circle_topics_presentation.dart';
import 'package:zyra/dev/zyra_my_zyra_activity_preview.dart';
import 'package:zyra/dev/zyra_one_journey_tab.dart';
import 'package:zyra/services/zyra_internal_preview_client.dart';
import 'package:zyra/widgets/floating_nav_bar.dart';
import 'package:zyra/widgets/zyra_browse_designs.dart';
import 'package:zyra/widgets/zyra_browse_next_photo_motion.dart';
import 'package:zyra/widgets/zyra_browse_options_button.dart';
import '../support/zyra_hidden_dev_controls_driver.dart';
import 'baseline_capture_support.dart';

const _enabled = bool.fromEnvironment('ZYRA_BASELINE_CAPTURE');
const _sara = 'draft-sara';
DateTime _clock() => DateTime.utc(2026, 10, 29, 12);
ViewRequestDraftModel _active([int count = 3]) =>
    ReceivedRequestFixture(capacity: 3, clock: _clock)..seedJourneys(count);
void _next(ViewRequestDraftModel model) {
  final stage = model.stageFor(_sara)!.value;
  if (stage == 'salam_exchange') {
    expect(model.sendSalam(_sara), isTrue);
    expect(model.simulatePeerSalam(_sara), isTrue);
  }
  if (stage == 'compatibility_reveal') {
    expect(model.chooseCompatibilityReveal(_sara), isTrue);
    expect(model.simulatePeerCompatibilityReveal(_sara), isTrue);
    expect(model.chooseStageContinue(_sara), isTrue);
    expect(model.simulatePeerStageContinue(_sara), isTrue);
    expect(model.beginBioStep(_sara), isTrue);
    expect(model.chooseBioReveal(_sara), isTrue);
    expect(model.simulatePeerBioReveal(_sara), isTrue);
    expect(model.chooseBioContinue(_sara), isTrue);
    expect(model.simulatePeerBioContinue(_sara), isTrue);
    expect(model.completeBioStep(_sara), isTrue);
    return;
  }
  expect(model.chooseStageContinue(_sara), isTrue);
  expect(model.simulatePeerStageContinue(_sara), isTrue);
  expect(model.advanceStage(_sara), isTrue);
}

ViewRequestDraftModel _stage(int index) {
  final model = _active();
  for (var n = 0; n < index; n++) {
    _next(model);
  }
  return model;
}

void _assertPreparingCard(BaselineHarness h) {
  expect(h.latest.pages, isEmpty);
  expect(h.latest.tab, 1);
  final tab = h.tester.widget<ZyraOneJourneyTab>(
    find.byType(ZyraOneJourneyTab),
  );
  expect(tab.journeys[tab.index].id, _sara);
}

Future<void> _safe(
  BaselineHarness h,
  String area,
  String page,
  String state,
  ViewRequestDraftModel model, {
  int tab = 1,
  int requestsTab = 0,
}) async {
  await h.mount(
    tab: tab,
    pages: page.startsWith('ended_') ? ['ended', page] : [page],
    model: model,
    requestsTab: requestsTab,
  );
  if (page == 'journey' &&
      model.stateFor(_sara) == DraftJourneyState.preparing) {
    _assertPreparingCard(h);
  } else {
    h.assertPage(page);
  }
  await h.capture(
    area,
    page,
    state,
    'Public sample-model checkpoint; role/page eligibility checked by unchanged shell',
  );
  if (page == 'journey') {
    final pages = find.byKey(const ValueKey('concept_current_journey_pages'));
    if (pages.evaluate().isNotEmpty) {
      await h.tester.timedDrag(
        pages,
        Offset(0, -h.tester.getSize(pages).height * .8),
        const Duration(milliseconds: 650),
      );
      await h.flush();
      await h.capture(
        area,
        page,
        '${state}_content',
        'Existing Journey vertical pager to current chapter content',
      );
    }
  }
}

Future<void> _browseOption(BaselineHarness h, ZyraBrowseAction action) async {
  if (action == ZyraBrowseAction.compatibility) {
    // PF-10 leaves Compatibility on the displayed profile's details card.
    await h.tap('profile-detail-compatibility-row');
    return;
  }
  await h.tap('concept_browse_menu');
  final nav = find.byKey(const ValueKey('concept_browse_options_navigation'));
  final target = find.descendant(of: nav, matching: find.byIcon(action.icon));
  expect(target, findsOneWidget);
  await h.tester.tapAt(h.tester.getCenter(target));
  await h.flush();
}

void main() {
  setUpAll(baselineSetUp);
  tearDownAll(baselineTearDown);
  testWidgets(
    'baseline seeker roots and safe pages',
    (tester) async {
      final h = BaselineHarness(tester, group: 'seeker');
      final tabs = [
        'profiles_tab',
        'journey_tab',
        'my_zyra_tab',
        'guardian_tab',
        'profile_tab',
      ];
      final areas = [
        'browse_and_requests',
        'journey',
        'profile_membership_settings',
        'guardians',
        'profile_membership_settings',
      ];
      for (var tab = 0; tab < 5; tab++) {
        await h.mount(tab: tab);
        expect(h.latest.pages, isEmpty);
        expect(h.latest.tab, tab);
        await h.capture(
          areas[tab],
          tabs[tab],
          'normal',
          'Fresh local Founder-preview Seeker tab $tab',
        );
      }
      for (final count in [1, 2, 3]) {
        await h.mount(tab: 1, model: _active(count));
        await h.capture(
          'journey',
          'journey_tab',
          'active_$count',
          'Public seedJourneys($count), same local preview preset',
        );
      }
      for (final capacity in [1, 3]) {
        final m = ReceivedRequestFixture(capacity: capacity, clock: _clock);
        await h.mount(
          tab: 1,
          model: m,
          seekerMembership: capacity == 1 ? 'Seeker Basic' : 'Seeker One',
        );
        await h.capture(
          'journey',
          'journey_tab',
          'empty_${capacity}_places',
          'Public empty local model, membership matching capacity',
        );
      }
      final m = ReceivedRequestFixture(capacity: 3, clock: _clock);
      await _safe(h, 'browse_and_requests', 'profile', 'normal', m, tab: 0);
      await _safe(
        h,
        'browse_and_requests',
        'compatibility',
        'locked_zero_unlocks',
        m,
        tab: 0,
      );
      await _safe(h, 'browse_and_requests', 'requests', 'received', m, tab: 2);
      await _safe(
        h,
        'browse_and_requests',
        'requests',
        'sent_empty',
        m,
        tab: 2,
        requestsTab: 1,
      );
      m.request(_sara);
      await _safe(
        h,
        'browse_and_requests',
        'requests',
        'sent',
        m,
        tab: 2,
        requestsTab: 1,
      );
      m.declineReceived(draftProfiles.first.id);
      await _safe(
        h,
        'browse_and_requests',
        'requests',
        'received_empty',
        m,
        tab: 2,
      );
      await _safe(
        h,
        'browse_and_requests',
        'introductions',
        'empty',
        m,
        tab: 2,
      );
      final history = _active();
      history.end(_sara);
      for (final page in ['ended', 'past_journeys']) {
        await _safe(h, 'ended_journeys', page, 'normal', history, tab: 2);
        await _safe(
          h,
          'ended_journeys',
          page,
          'empty',
          ReceivedRequestFixture(capacity: 3, clock: _clock),
          tab: 2,
        );
      }
      for (final page in [
        'ended_bio',
        'ended_guardians',
        'ended_compatibility',
      ]) {
        await _safe(h, 'ended_journeys', page, 'locked', history, tab: 2);
      }
      final shared = _stage(3);
      shared.end(_sara);
      for (final page in [
        'ended_bio',
        'ended_guardians',
        'ended_compatibility',
      ]) {
        await _safe(
          h,
          'ended_journeys',
          page,
          'shared_archive',
          shared,
          tab: 2,
        );
      }
      final legacy = ReceivedRequestFixture(capacity: 3, clock: _clock)
        ..seedHistory();
      await h.mount(tab: 2, pages: ['ended'], model: legacy);
      h.assertPage('ended');
      await h.capture(
        'ended_journeys',
        'ended',
        'undated_archive',
        'Existing Add Ended history sample fixture',
      );
    },
    skip: !_enabled && !baselineTextAuditOnly,
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    timeout: const Timeout(Duration(minutes: 20)),
  );

  testWidgets(
    'baseline seeker live Journey stages and disclosure',
    (tester) async {
      final h = BaselineHarness(tester, group: 'seeker');
      for (var index = 0; index < 8; index++) {
        final m = _stage(index);
        final stage = m.stageFor(_sara)!.value;
        await _safe(h, 'journey', 'journey', 'stage_$stage', m);
      }
      final p = ReceivedRequestFixture(capacity: 3, clock: _clock);
      p.request(_sara);
      p.simulateRecipientAccept(_sara);
      await _safe(h, 'journey', 'journey', 'preparing', p);
      p.markReady(_sara);
      await _safe(h, 'journey', 'journey', 'self_ready', p);
      p.simulatePeerReady(_sara);
      await _safe(h, 'journey', 'journey', 'both_ready', p);
      for (final own in [true, false]) {
        final held = _active();
        if (own) {
          held.setOwnMainGuardianPresent(false);
        } else {
          held.setPeerMainGuardianPresent(false, id: _sara);
        }
        await _safe(
          h,
          'journey',
          'journey',
          own ? 'own_main_missing' : 'peer_main_missing',
          held,
        );
      }
      for (final choice in ['bio', 'compatibility', 'guardians', 'end']) {
        await h.mount(tab: 1, model: _active());
        await h.tap('draft_journey_options_$_sara');
        await h.capture(
          'journey',
          'journey',
          'options_expanded',
          'Journey card options tapped',
        );
        await h.tap('draft_options_${choice}_$_sara');
        final page = {
          'bio': 'bio_locked',
          'compatibility': 'journey_compatibility_locked',
          'guardians': 'journey_guardians',
          'end': 'journey_options',
        }[choice]!;
        h.assertPage(page);
        if (choice == 'end') {
          expect(h.key('draft_journey_action_$_sara'), findsOneWidget);
          expect(h.key('draft_confirm_end_$_sara'), findsOneWidget);
        }
        await h.capture(
          'journey',
          page,
          choice == 'end' ? 'end_confirmation' : 'locked',
          'Actual current Journey options → $choice',
        );
      }
      final bio = _stage(1);
      bio.chooseCompatibilityReveal(_sara);
      bio.simulatePeerCompatibilityReveal(_sara);
      bio.chooseStageContinue(_sara);
      bio.simulatePeerStageContinue(_sara);
      bio.beginBioStep(_sara);
      await _safe(h, 'journey', 'journey', 'bio_unshared', bio);
      bio.chooseBioReveal(_sara);
      await _safe(h, 'journey', 'journey', 'bio_self_shared', bio);
      bio.simulatePeerBioReveal(_sara);
      await _safe(h, 'journey', 'journey', 'bio_both_shared', bio);
      bio.chooseBioContinue(_sara);
      await _safe(h, 'journey', 'journey', 'bio_self_ready', bio);
      bio.simulatePeerBioContinue(_sara);
      await _safe(h, 'journey', 'journey', 'bio_both_ready', bio);
      bio.completeBioStep(_sara);
      await _safe(h, 'journey', 'bio', 'shared', bio);
      await _safe(
        h,
        'journey',
        'journey_compatibility',
        'revealed_result_pending',
        bio,
      );
      await _safe(h, 'journey', 'journey_guardians', 'active', bio);
    },
    skip: !_enabled && !baselineTextAuditOnly,
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    timeout: const Timeout(Duration(minutes: 20)),
  );

  testWidgets(
    'baseline seeker browse and real transient routes',
    (tester) async {
      final h = BaselineHarness(tester, group: 'seeker');
      await h.mount();
      await _browseOption(h, ZyraBrowseAction.filters);
      h.assertPage('filters');
      await h.capture(
        'browse_and_requests',
        'filters',
        'normal',
        'Profiles → actual options → Filters',
      );
      await h.tap('concept_age_1');
      await h.capture(
        'browse_and_requests',
        'filters',
        'age_range',
        'Actual Age filter expansion',
      );
      await h.mount();
      await _browseOption(h, ZyraBrowseAction.scan);
      h.assertPage('scan');
      await h.capture(
        'browse_and_requests',
        'scan',
        'manual_empty',
        'Profiles → actual options → Scan; default manual entry',
      );
      await h.mount(tab: 2, pages: ['requests'], model: _active());
      await h.tap('concept_request_${draftProfiles.first.id}_header');
      await h.tap('draft_accept_${draftProfiles.first.id}');
      h.assertPage('request_capacity');
      await h.capture(
        'browse_and_requests',
        'request_capacity',
        'full',
        'Real received request → Accept while three sample places occupied',
      );
      await h.mount(tab: 2, pages: ['ended'], model: (_active()..end(_sara)));
      await h.tap('draft_journey_${_sara}_header');
      await h.tap('draft_ended_restart_$_sara');
      h.assertPage('ended_restart');
      await h.capture(
        'ended_journeys',
        'ended_restart',
        'not_available',
        'Ended card → actual Request restart',
      );
    },
    skip: !_enabled && !baselineTextAuditOnly,
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    timeout: const Timeout(Duration(minutes: 20)),
  );
  testWidgets(
    'baseline current Guardian Circle topics for both roles',
    (tester) async {
      final h = BaselineHarness(tester, group: 'seeker');
      for (final role in [false, true]) {
        await h.mount(
          guardian: role,
          tab: role ? 0 : 3,
          pages: ['guardian_circle'],
          model: _active(),
        );
        h.assertPage('guardian_circle');
        expect(find.byType(ZyraCircleTopicsPresentation), findsOneWidget);
        await h.capture(
          'guardians',
          'guardian_circle',
          'normal',
          'Actual allowed Guardian Circle checkpoint with local sample transcript',
        );
        await h.tap('circle_topics_topic_$_sara');
        h.assertPage('guardian_circle');
        final selected = tester.widget<ZyraCircleTopicsPresentation>(
          find.byType(ZyraCircleTopicsPresentation),
        );
        expect(selected.viewerIsSeeker, !role);
        expect(selected.selected?.name, 'Sara');
        await h.capture(
          'guardians',
          'guardian_circle',
          'current_sara_topic',
          'Actual current Circle Sara topic; locked current presentation, '
              'without the removed design dropdown.',
        );
        await h.tap('circle_topics_all');
        expect(
          tester
              .widget<ZyraCircleTopicsPresentation>(
                find.byType(ZyraCircleTopicsPresentation),
              )
              .selected,
          isNull,
        );
      }
    },
    skip: !_enabled && !baselineTextAuditOnly,
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    timeout: const Timeout(Duration(minutes: 30)),
  );
  testWidgets(
    'baseline seeker Guardian invite and paid agreement',
    (tester) async {
      final h = BaselineHarness(tester, group: 'seeker');
      await h.mount(tab: 3, model: _active());
      await h.tap('guardian-add-top');
      h.assertPage('guardian_invite');
      expect(
        find.byKey(const ValueKey('zyra_code_local_preview_denied')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('zyra-code-main-card')), findsOneWidget);
      await h.capture(
        'guardians',
        'guardian_invite',
        'normal',
        'Guardian tab → actual Add Guardian',
      );
      final preparing = ReceivedRequestFixture(capacity: 3, clock: _clock)
        ..request(_sara)
        ..simulateRecipientAccept(_sara)
        ..markReady(_sara)
        ..simulatePeerReady(_sara);
      await h.mount(tab: 1, pages: ['journey'], model: preparing);
      _assertPreparingCard(h);
      await h.tap('journey_tab_continue');
      h.assertPage('guardian_access_agreement');
      await h.capture(
        'journey',
        'guardian_access_agreement',
        'paid_additional_consent',
        'Both sample people ready → actual Begin Journey',
      );
    },
    skip: !_enabled && !baselineTextAuditOnly,
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    timeout: const Timeout(Duration(minutes: 30)),
  );
  testWidgets(
    'baseline seeker actual activity checklist states',
    (tester) async {
      final h = BaselineHarness(tester, group: 'seeker');
      for (final example in ZyraMyZyraActivityExample.values) {
        await h.mount(tab: 2);
        await h.controls();
        await h.tap('concept_activity_checklist');
        await h.tap('activity-checklist-${example.name}');
        await h.capture(
          'profile_membership_settings',
          'my_zyra_tab',
          'activity_${example.name}',
          'Actual My ZYRA controls → Activity checklist → ${example.name}',
        );
        if (example.items.isNotEmpty) {
          final item = example.items.first;
          final door = find.byKey(ValueKey('my-zyra-route-${item.id}'));
          if (door.evaluate().isNotEmpty) {
            await h.tapFinder(door);
            if (h.latest.pages.lastOrNull == 'activity_preview_detail') {
              await h.capture(
                'profile_membership_settings',
                'activity_preview_detail',
                example.name,
                'Actual activity item from selected checklist example',
              );
            }
          }
        }
      }
    },
    skip: !_enabled && !baselineTextAuditOnly,
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    timeout: const Timeout(Duration(minutes: 30)),
  );
  testWidgets(
    'baseline seeker Details-first photo pages',
    (tester) async {
      final h = BaselineHarness(tester, group: 'profiles_photos');
      await h.mount();
      final browse = tester.widget<ZyraBrowseDesigns>(
        find.byType(ZyraBrowseDesigns),
      );
      final id = browse.profiles[browse.selectedIndex].id;
      final gallery = h.key('concept_browse_photo_tap_$id');
      expect(gallery, findsOneWidget);
      for (var page = 1; page <= 2; page++) {
        final rect = tester.getRect(gallery);
        await tester.tapAt(
          Offset(rect.left + rect.width * .75, rect.center.dy),
        );
        await h.flush();
        expect(h.latest.galleryIndices[id], page);
        expect(h.latest.photoIndices[id], page - 1);
        final photo = h.key('concept_browse_photo_${id}_${page - 1}');
        expect(photo, findsOneWidget);
        expect(
          find.descendant(of: photo, matching: find.byType(Text)),
          findsNothing,
        );
        await h.capture(
          'browse_and_requests',
          'profiles_tab',
          'photo_$page',
          'Details-first Profiles: name card → actual right-side photo tap $page; gallery index $page and photo ordinal ${page - 1} verified',
        );
      }
    },
    skip: !_enabled && !baselineTextAuditOnly,
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    timeout: const Timeout(Duration(minutes: 10)),
  );
  // LOCK 41 V2 owns the menu, LOCK 22 V2 the reasons, and LOCK 37 the receipt.
  testWidgets(
    'baseline seeker missing Profiles options and utility states',
    (tester) async {
      final h = BaselineHarness(tester, group: 'profiles_photos');
      ZyraInternalPreviewClient.beginPreview();
      try {
        Finder iconOnlyOptions() {
          final navigation = h.key('concept_browse_options_navigation');
          expect(navigation, findsOneWidget);
          final bar = tester.widget<FloatingNavBar>(
            find.descendant(
              of: navigation,
              matching: find.byType(FloatingNavBar),
            ),
          );
          expect(bar.items.map((item) => item.icon), [
            for (final action in ZyraBrowseAction.profileOptions) action.icon,
          ]);
          expect(bar.items.map((item) => item.label), const [
            'Scan',
            'Hide profile',
            'Filters',
            'Report',
          ]);
          expect(bar.currentIndex, -1);
          expect(bar.showLabels, isFalse);
          expect(
            find.descendant(of: navigation, matching: find.byType(Text)),
            findsNothing,
          );
          return navigation;
        }

        await h.mount();
        await h.tap('concept_browse_menu');
        iconOnlyOptions();
        expect(h.latest.pages, isEmpty);
        expect(h.latest.tab, 0);
        await h.capture(
          'browse_and_requests',
          'profiles_tab',
          'options_open',
          'Actual Profiles ••• tap; four locked action icons verified with no item highlighted and no text labels',
        );

        await h.mount();
        await h.controls();
        await h.tap('draft_compatibility_unlock_1');
        await h.closeControls();
        await _browseOption(h, ZyraBrowseAction.compatibility);
        h.assertPage('compatibility');
        final locked = tester.widget<ZyraDraftCompatibilityPresentation>(
          find.byType(ZyraDraftCompatibilityPresentation),
        );
        expect(locked.balance, 1);
        expect(locked.revealed, isFalse);
        await h.tap('draft_compatibility_reveal');
        final revealed = tester.widget<ZyraDraftCompatibilityPresentation>(
          find.byType(ZyraDraftCompatibilityPresentation),
        );
        expect(revealed.balance, 0);
        expect(revealed.revealed, isTrue);
        expect(h.key('draft_compatibility_overall_score'), findsOneWidget);
        await h.capture(
          'browse_and_requests',
          'compatibility',
          'revealed',
          'Existing local controls set 1 unlock → Profiles card row → Compatibility score → actual Unlock compatibility; revealed state and 1→0 debit verified',
        );

        await h.mount(tab: 0, pages: ['profile'], personId: _sara);
        h.assertPage('profile');
        expect(h.key('full_profile_options').hitTestable(), findsOneWidget);
        await h.tap('full_profile_options');
        h.assertPage('profile');
        expect(find.text('Hide Sara'), findsOneWidget);
        expect(find.text('Report Sara'), findsOneWidget);
        expect(find.text('Block Sara'), findsOneWidget);
        await h.capture(
          'browse_and_requests',
          'profile',
          'options_open',
          'Actual full-profile menu shows only Hide, Report and Block for Sara.',
        );
        await h.tapText('Report Sara');
        h.assertPage('safety');
        final submit = h.key('draft_report_submit');
        final receipt = find.text('Your report about Sara has been sent.');

        void expectReadyToSubmit(String reason) {
          final option = h.key('draft_report_reason_$reason');
          final semantics = tester.widgetList<Semantics>(
            find.ancestor(of: option, matching: find.byType(Semantics)),
          );
          expect(
            semantics.any((item) => item.properties.selected == true),
            isTrue,
          );
          expect(
            find.descendant(
              of: option,
              matching: find.byIcon(Icons.radio_button_checked),
            ),
            findsOneWidget,
          );
          expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
          expect(tester.widget<OutlinedButton>(submit).onPressed, isNotNull);
          expect(receipt, findsNothing);
          expect(find.text('Report sent'), findsNothing);
        }

        expectReadyToSubmit('fakeProfile');
        await h.capture(
          'browse_and_requests',
          'report',
          'opened',
          'The first reason is selected when Report opens and Submit report is enabled.',
        );
        await h.tap('draft_report_reason_harassment');
        expectReadyToSubmit('harassment');
        await h.capture(
          'browse_and_requests',
          'report',
          'reason_selected',
          'Harassment is selected and Submit report remains enabled.',
        );
        final before = h.latest.model.states;
        await h.tapFinder(submit);
        h.assertPage('help_report_sent');
        expect(receipt, findsOneWidget);
        expect(h.latest.model.states, before);
        await returnZyraPreviewPage(tester);
        await h.flush();
        h.assertPage('safety');
        await returnZyraPreviewPage(tester);
        await h.flush();
        h.assertPage('profile');
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        ZyraInternalPreviewClient.finishSignOut();
      }
    },
    skip: !_enabled && !baselineTextAuditOnly,
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    timeout: const Timeout(Duration(minutes: 10)),
  );
  testWidgets(
    'baseline seeker current Browse motion and actual controls',
    (tester) async {
      final h = BaselineHarness(tester, group: 'seeker');
      await h.mount();
      await h.controls();
      expect(
        find.byWidgetPredicate(
          (widget) => widget is DropdownButtonFormField<ZyraBrowseNextMotion>,
        ),
        findsNothing,
      );
      await h.capture(
        'browse_and_requests',
        'controls',
        'current',
        'Actual current protected controls; removed Next comparison picker '
            'is absent.',
      );
      await h.closeControls();
      expect(
        tester
            .widget<ZyraBrowseDesigns>(find.byType(ZyraBrowseDesigns))
            .nextProfileMotion,
        ZyraBrowseNextMotion.current,
      );
      await h.capture(
        'browse_and_requests',
        'profiles_tab',
        'next_current',
        'Actual current Browse presenter after closing protected controls. '
            'Dormant comparison fields are not claimed as rendered choices.',
      );
    },
    skip: !_enabled && !baselineTextAuditOnly,
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    timeout: const Timeout(Duration(minutes: 30)),
  );
}
