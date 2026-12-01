// Line 156 PF-9/11/12: normal preview routes, named-master replay only.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_circle_topics_presentation.dart';
import 'package:zyra/dev/zyra_one_journey_guardian_tabs.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/dev/zyra_planned_family_messaging_screens.dart';
import 'package:zyra/widgets/zyra_one_pill.dart';
import 'package:zyra/widgets/zyra_profile_details_page.dart';
import 'package:zyra/widgets/zyra_photo_card_header.dart';

import 'baseline_capture_support.dart';
import 'line156_text_audit.dart';

const _capture = bool.fromEnvironment('ZYRA_LINE156_CAPTURE');
const _out = 'build/line156/cards_circle';
const _hassan = 'draft-guardian-hassan';
Finder _key(String key) => find.byKey(ValueKey(key));

void main() {
  setUpAll(() => baselineSetUp(evidenceRoot: null));
  tearDownAll(baselineTearDown);

  for (final size in [const Size(375, 812), const Size(430, 932)]) {
    for (final scale in [1.0, 1.3]) {
      final suffix = '${size.width.toInt()}x${size.height.toInt()}_s$scale';
      BaselineHarness harness(WidgetTester tester) {
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        return BaselineHarness(
          tester,
          group: 'line156_$suffix',
          outputRoot: _out,
          evidenceRoot: _out,
          flatOutput: true,
          logicalSize: size,
          textScale: scale,
          reduceMotion: true,
        );
      }

      Future<void> capture(BaselineHarness h, String master) async {
        // Save the original mounted scene before the audit's temporary paint
        // probes. The strict audit below validates this same settled state.
        if (_capture) {
          final old = debugDisableShadows;
          debugDisableShadows = false;
          try {
            await h.prepareRasterFrame();
            await h.flush(auditText: false);
            await h.tester.pumpAndSettle();
            void repaint(RenderObject object) {
              object.markNeedsPaint();
              object.visitChildren(repaint);
            }

            repaint(
              h.tester.renderObject(_key('zyra-founder-baseline-boundary')),
            );
            await h.tester.pump();
            await h.capture(
              'line156',
              master,
              suffix,
              'Actual guarded preview; PF-9/11/12.',
              fileName: '${master}_$suffix.png',
            );
          } finally {
            debugDisableShadows = old;
          }
        }
        await line156Audit(h, master);
      }

      void expectCircleHeader(WidgetTester tester) {
        expect(find.text('Guardian Circle').hitTestable(), findsOneWidget);
        expect(_key('circle_topics_menu').hitTestable(), findsOneWidget);
        expect(_key('circle_topics_all').hitTestable(), findsOneWidget);
        expect(_key('circle_topics_past').hitTestable(), findsOneWidget);
        final title = tester.getRect(find.text('Guardian Circle'));
        expect(title.top, greaterThanOrEqualTo(0));
        expect(title.bottom, lessThan(size.height));
      }

      testWidgets('LINE156 Seekers named cards and Circle route $suffix', (
        t,
      ) async {
        final h = harness(t);
        final model = ViewRequestDraftModel(capacity: 3)..seedJourneys(1);
        await h.mount(
          guardian: true,
          checkpoint: ZyraPreviewNavigationCheckpoint(
            guardian: true,
            model: model.snapshot(),
            tab: 3,
            pages: const [],
          ),
        );
        expect(_key('guardian_seekers_chat'), findsNothing);
        expect(_key('guardian_invite'), findsOneWidget);
        expect(find.text('Adam Khan'), findsOneWidget);
        expect(find.text('YOU ARE HIS MAIN GUARDIAN'), findsOneWidget);
        expect(find.byType(ZyraProfileFactTile), findsNWidgets(3));
        final name = t.getRect(find.text('Adam Khan'));
        final one = t.getRect(find.byType(ZyraOnePill));
        expect(one.top - name.bottom, closeTo(7, .01));
        final header = t.widget<ZyraPhotoCardHeader>(
          find.byType(ZyraPhotoCardHeader),
        );
        if (header.compact) {
          expect(one.left, closeTo(name.left, .01));
        } else {
          expect(one.center.dx, closeTo(name.center.dx, .01));
        }
        await capture(h, 'g10_seekers__list');
        // A row carries its own Seeker even if the fixture-selected state differs.
        await h.tap('guardian_seekers_dot_target_1');
        await h.flush();
        expect(find.text('Yusuf Khan'), findsOneWidget);
        expect(find.byType(ZyraOnePill), findsNothing);
        expect(
          t
              .widget<ZyraProfileDetailsAvatar>(
                find.byType(ZyraProfileDetailsAvatar),
              )
              .firstPhoto,
          isNull,
        );
        await capture(h, 'g10b_seekers__additional');
        await t.ensureVisible(_key('guardian_seekers_circle_1'));
        await h.tap('guardian_seekers_circle_1');
        final circle = t.widget<ZyraGuardianCircleScreen>(
          find.byType(ZyraGuardianCircleScreen),
        );
        expect(circle.seekerId, 'draft-linked-yusuf');
        expect(circle.seekerFirstName, 'Yusuf');
        expect(
          circle.previewData!.participants.any((p) => p.firstName == 'Adam'),
          isFalse,
        );
        expect(t.takeException(), isNull);
      });

      for (final basic in [false, true]) {
        testWidgets(
          'LINE156 Main card is always shared ${basic ? 'Basic' : 'One'} $suffix',
          (t) async {
            final h = harness(t);
            final model = ViewRequestDraftModel(capacity: basic ? 1 : 3)
              ..seedJourneys(1);
            await h.mount(
              initialSeekerBasic: basic,
              checkpoint: ZyraPreviewNavigationCheckpoint(
                guardian: false,
                model: model.snapshot(),
                tab: 3,
                pages: const [],
                seekerMembership: basic ? 'Seeker Basic' : 'Seeker One',
              ),
            );
            expect(find.text('Always shared'), findsOneWidget);
            expect(_key('guardian-card-history-$_hassan'), findsNothing);
            expect(
              _key('guardian-card-history-always-$_hassan'),
              findsOneWidget,
            );
            await capture(
              h,
              basic
                  ? 'k17_basic__card_front_hassan'
                  : 'k01_card_front__hassan_main',
            );
            expect(t.takeException(), isNull);
          },
        );
      }

      for (final main in [true, false]) {
        for (final basic in [false, true]) {
          testWidgets(
            'LINE156 Circle ${main ? 'Main' : 'Additional'} ${basic ? 'Basic' : 'One'} sharing off $suffix',
            (t) async {
              final h = harness(t);
              final model = ViewRequestDraftModel(capacity: 3)..seedJourneys(1);
              if (basic) {
                model.setSampleGuardianMembership(
                  _hassan,
                  DraftGuardianMembership.basic,
                );
              }
              await h.mount(
                guardian: true,
                checkpoint: ZyraPreviewNavigationCheckpoint(
                  guardian: true,
                  model: model.snapshot(),
                  tab: 3,
                  pages: const [],
                  mainGuardianId: main ? _hassan : 'draft-guardian-yusuf',
                  guardianMembership: basic ? 'Guardian Basic' : 'Guardian One',
                  guardianHistory: const {_hassan: false},
                  guardianTabs: const ZyraGuardianTabsSnapshot(seeker: 0),
                ),
              );
              await t.ensureVisible(_key('guardian_seekers_circle_0'));
              await h.tap('guardian_seekers_circle_0');
              final presentation = t.widget<ZyraCircleTopicsPresentation>(
                find.byType(ZyraCircleTopicsPresentation),
              );
              expect(presentation.showPast, isTrue);
              expect(presentation.pastShared, main);
              expect(presentation.past.isNotEmpty, main);
              expectCircleHeader(t);
              if (main) {
                await capture(
                  h,
                  basic
                      ? 'gc09_guardian__main_basic_proof'
                      : 'gc09_guardian__everyone_sharing_off',
                );
              }
              await h.tap('circle_topics_past');
              expectCircleHeader(t);
              if (main) {
                expect(find.textContaining('Adam & Elif'), findsWidgets);
                expect(find.textContaining('hasn’t shared'), findsNothing);
                await capture(
                  h,
                  basic
                      ? 'gc09_guardian__past_basic_proof'
                      : 'gc09_guardian__past_main_proof',
                );
              } else {
                expect(
                  find.text("Adam hasn’t shared these with you"),
                  findsOneWidget,
                );
                expect(find.text('Adam & Elif'), findsNothing);
                expect(find.byType(TextField), findsNothing);
                await capture(
                  h,
                  basic
                      ? 'gc15_guardian_basic__past_not_shared'
                      : 'gc15_guardian_one__past_not_shared_proof',
                );
              }
              expect(t.takeException(), isNull);
            },
          );
        }
      }
      testWidgets('LINE156 Seeker Past footer $suffix', (t) async {
        final h = harness(t);
        await h.mount(
          tab: 3,
          model: ViewRequestDraftModel(capacity: 3)..seedJourneys(1),
        );
        await h.tap('guardian-family-messages-top');
        await h.tap('circle_topics_past');
        final presentation = t.widget<ZyraCircleTopicsPresentation>(
          find.byType(ZyraCircleTopicsPresentation),
        );
        expect(presentation.viewerIsSeeker, isTrue);
        expectCircleHeader(t);
        await capture(h, 'gc04_seeker__past_list');
        presentation.scrollController.jumpTo(
          presentation.scrollController.position.maxScrollExtent,
        );
        await h.flush();
        expect(
          find
              .textContaining('Your Main Guardian always sees these.')
              .hitTestable(),
          findsOneWidget,
        );
        await capture(h, 'gc04_seeker__past_footer_proof');
        expect(t.takeException(), isNull);
      });
    }
  }
}
