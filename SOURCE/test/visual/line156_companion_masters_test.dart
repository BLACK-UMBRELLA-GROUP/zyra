// Line 156 named-master companions only: the existing admitted shell routes.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/data/zyra_journey_stages.dart';
import 'package:zyra/dev/zyra_one_journey_guardian_tabs.dart';
import 'package:zyra/dev/zyra_one_journey_tab.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/models/seeker_profile.dart';
import 'package:zyra/widgets/zyra_one_pill.dart';
import 'package:zyra/widgets/zyra_profile_details_page.dart';
import 'package:zyra/widgets/zyra_photo_card_header.dart';
import 'package:zyra/widgets/zyra_shell_navigation.dart';

import '../support/received_request_fixture.dart';
import 'baseline_capture_support.dart';
import 'line156_text_audit.dart';

const _capture = bool.fromEnvironment('ZYRA_LINE156_CAPTURE');
const _out = 'build/line156/companion';
const _hassan = 'draft-guardian-hassan';
Finder _key(String id) => find.byKey(ValueKey(id));

ViewRequestDraftModel _oneJourney({
  bool basicGuardian = false,
  bool familyReview = false,
}) {
  final model = ReceivedRequestFixture(
    capacity: 3,
    clock: () => DateTime.utc(2026, 10, 31, 12),
  );
  if (familyReview) {
    expect(
      model.replacePreviewJourneys([
        (profileId: 'draft-sara', stage: ZyraJourneyStages.all[3].value),
      ]),
      isTrue,
    );
  } else {
    expect(model.seedJourneys(1), isTrue);
  }
  if (basicGuardian) {
    expect(
      model.setSampleGuardianMembership(_hassan, DraftGuardianMembership.basic),
      isTrue,
    );
  }
  return model;
}

void main() {
  setUpAll(() => baselineSetUp(evidenceRoot: null));
  tearDownAll(baselineTearDown);

  for (final size in [const Size(375, 812), const Size(430, 932)]) {
    for (final scale in [1.0, 1.3]) {
      final suffix = '${size.width.toInt()}x${size.height.toInt()}_s$scale';
      testWidgets('LINE156 companion masters $suffix', (t) async {
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        final h = BaselineHarness(
          t,
          group: 'line156_companion_$suffix',
          outputRoot: _out,
          evidenceRoot: _out,
          logicalSize: size,
          textScale: scale,
          reduceMotion: true,
          flatOutput: true,
        );

        Future<void> shot(String master, String reached) async {
          // Retain the original mounted frame before the strict audit's
          // temporary paint probes. Both use the same settled real route.
          if (_capture) {
            final old = debugDisableShadows;
            debugDisableShadows = false;
            try {
              await h.prepareRasterFrame();
              await h.flush(auditText: false);
              await t.pumpAndSettle();
              await t.pump(const Duration(milliseconds: 2600));
              void repaint(RenderObject object) {
                object.markNeedsPaint();
                object.visitChildren(repaint);
              }

              repaint(t.renderObject(_key('zyra-founder-baseline-boundary')));
              await t.pump();
              await h.capture(
                'line156',
                master,
                suffix,
                reached,
                fileName: '${master}_$suffix.png',
              );
            } finally {
              debugDisableShadows = old;
            }
          }
          await line156Audit(h, master, outputRoot: '$_out/audit');
        }

        void myZyraNav() => expect(
          t
              .widget<ZyraShellNavigation>(find.byType(ZyraShellNavigation))
              .currentIndex,
          2,
        );

        // The five exact existing LOCK15 gm01–gm05 fixture states. No
        // synthetic member, Focus message, history or server reader is added.
        await h.mount(guardian: true, tab: 2);
        expect(_key('guardian_ended'), findsOneWidget);
        myZyraNav();
        await shot('gm01_family_review', 'LOCK15 default Guardian review.');
        await h.tap('focus-dot-target-1');
        expect(_key('guardian_received'), findsOneWidget);
        myZyraNav();
        await shot('gm02_connect_request', 'LOCK15 unopened Connect request.');

        await h.mount(
          guardian: true,
          checkpoint: ZyraPreviewNavigationCheckpoint(
            guardian: true,
            model: _oneJourney(familyReview: true).snapshot(),
            tab: 2,
            pages: const [],
            guardianTabs: const ZyraGuardianTabsSnapshot(
              review: ZyraGuardianReview.paused,
              reviewRevision: 1,
            ),
          ),
        );
        expect(_key('guardian_reopen'), findsOneWidget);
        myZyraNav();
        await shot(
          'gm03_review_paused',
          'LOCK15 paused review, unopened Connect.',
        );

        await h.mount(
          guardian: true,
          checkpoint: ZyraPreviewNavigationCheckpoint(
            guardian: true,
            model: _oneJourney(familyReview: true).snapshot(),
            tab: 2,
            pages: const [],
            guardianTabs: const ZyraGuardianTabsSnapshot(
              review: ZyraGuardianReview.continued,
              connection: ZyraGuardianConnection.dismissed,
            ),
          ),
        );
        expect(_key('guardian_continue'), findsNothing);
        expect(_key('guardian_received'), findsNothing);
        myZyraNav();
        await shot(
          'gm04_all_caught_up',
          'LOCK15 continued review, dismissed Connect.',
        );

        await h.mount(
          guardian: true,
          tab: 2,
          guardianMembership: 'Guardian Basic',
        );
        expect(_key('guardian_ended'), findsOneWidget);
        myZyraNav();
        await shot(
          'gm05_guardian_basic',
          'LOCK15 Guardian Basic quick access.',
        );

        // PF23 now shares the B Profiles card. PF15 removes
        // only the Ended row and keeps the card 16 pt above the real bar.
        for (final (master, review, basic) in [
          ('g09_journeys__adam', ZyraGuardianReview.open, false),
          ('g09b_journeys__adam_paused', ZyraGuardianReview.paused, false),
          ('g09c_journeys__adam_guardian_basic', ZyraGuardianReview.open, true),
        ]) {
          await h.mount(
            guardian: true,
            checkpoint: ZyraPreviewNavigationCheckpoint(
              guardian: true,
              model: _oneJourney(basicGuardian: basic).snapshot(),
              tab: 1,
              pages: const [],
              guardianMembership: basic ? 'Guardian Basic' : 'Guardian One',
              guardianTabs: ZyraGuardianTabsSnapshot(review: review),
            ),
          );
          expect(find.byType(ZyraJourneyProfilesCard), findsOneWidget);
          expect(_key('guardian_ended'), findsNothing);
          expect(find.text('Ended Journeys'), findsNothing);
          expect(
            t.getRect(_key('compact-nav-surface')).top -
                t.getRect(_key('guardian_journey_card')).bottom,
            closeTo(16, .02),
          );
          expect(
            find.textContaining(basic ? 'View only' : 'View and Chat'),
            findsOneWidget,
          );
          await shot(
            master,
            'Existing active Sara fixture; review=${review.name}; Basic=$basic.',
          );
        }

        // PF18 uses the normal Profiles details face, then PF10 its real
        // options bar. The Compatibility card row remains the sole entry.
        await h.mount();
        final details = t.widget<ZyraProfileDetailsPage>(
          find.byType(ZyraProfileDetailsPage),
        );
        final profile = details.profile;
        expect(profile.seekerPlan, ZyraPlan.one);
        final fullName = '${profile.firstName} ${profile.surnameLine ?? ''}'
            .trim();
        final name = find.text(fullName);
        final pill = find.byType(ZyraOnePill);
        expect(pill, findsOneWidget);
        expect(t.getRect(pill).top - t.getRect(name).bottom, closeTo(7, .02));
        final profilesHeader = t.widget<ZyraPhotoCardHeader>(
          find.byType(ZyraPhotoCardHeader),
        );
        if (profilesHeader.compact) {
          expect(t.getRect(pill).left, closeTo(t.getRect(name).left, .02));
        } else {
          expect(t.getCenter(pill).dx, closeTo(t.getCenter(name).dx, .02));
        }
        await shot(
          'profiles_pf18',
          'Actual Profiles ONE below its name; left aligned when measured compact.',
        );
        await h.tap('concept_browse_menu');
        final options = t.widget<ZyraShellNavigation>(
          _key('concept_browse_options_navigation'),
        );
        expect(options.items.map((item) => item.label), [
          'Scan',
          'Hide profile',
          'Filters',
          'Report',
        ]);
        expect(options.currentIndex, -1);
        expect(
          options.items.any((item) => item.label == 'Compatibility score'),
          isFalse,
        );
        await shot(
          'profiles_tab__options_bar',
          'PF10 four real destinations; none selected. PF18 pill below.',
        );

        await h.mount(tab: 1, model: _oneJourney());
        final journey = t.widget<ZyraOneJourneyTab>(
          find.byType(ZyraOneJourneyTab),
        );
        final card = journey.journeys.single;
        expect(card.seekerOne, isTrue);
        final journeyName = find.text(card.displayName);
        final journeyPill = _key('journey_tab_one_${card.id}');
        expect(journeyPill, findsOneWidget);
        expect(
          t.getRect(journeyPill).top - t.getRect(journeyName).bottom,
          closeTo(7, .02),
        );
        final journeyHeader = t.widget<ZyraPhotoCardHeader>(
          find.byType(ZyraPhotoCardHeader),
        );
        if (journeyHeader.compact) {
          expect(
            t.getRect(journeyPill).left,
            closeTo(t.getRect(journeyName).left, .02),
          );
        } else {
          expect(
            t.getCenter(journeyPill).dx,
            closeTo(t.getCenter(journeyName).dx, .02),
          );
        }
        await shot(
          'journey_pf18',
          'Existing locked B-only Journey; ONE below name follows measured header.',
        );
      });
    }
  }
}
