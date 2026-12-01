// PF-23 and the measured compact-header rule on actual admitted preview routes.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_one_journey_guardian_tabs.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/widgets/zyra_photo_card_header.dart';
import 'package:zyra/widgets/zyra_shell_navigation.dart';
import '../support/received_request_fixture.dart';
import 'baseline_capture_support.dart';
import 'line156_text_audit.dart';

const _capture = bool.fromEnvironment('ZYRA_LINE157_CAPTURE');
const _out = 'build/line157/compact_cards';
const _hassan = 'draft-guardian-hassan';
Finder _key(String id) => find.byKey(ValueKey(id));

void main() {
  setUpAll(() => baselineSetUp(evidenceRoot: null));
  tearDownAll(baselineTearDown);
  testWidgets(
    'LINE157 unavailable Guardian projection redacts identity and actions',
    (t) async {
      final semantics = t.ensureSemantics();
      try {
        final actions = <String>[];
        await t.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ZyraGuardianJourneyPager(
                cards: const [
                  ZyraGuardianJourneyCard(
                    id: 'unavailable',
                    title: 'Adam & Private',
                    details: 'Private person',
                    stageLine: 'Stage 4 of 8 · Family Review',
                    fullName: 'Private surname, 27',
                    location: 'Private town',
                    accessLabel: 'Main Guardian · View and Chat',
                    nextStep: 'Private next step',
                    seekerOne: true,
                    unavailable: true,
                  ),
                ],
                index: 0,
                identity: Object(),
                onAction: actions.add,
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(find.text('User not found'), findsOneWidget);
        expect(find.textContaining('Private'), findsNothing);
        expect(find.text('WITH'), findsNothing);
        expect(find.byKey(const ValueKey('guardian_journey')), findsNothing);
        expect(find.bySemanticsLabel(RegExp('.*Private.*')), findsNothing);
        expect(actions, isEmpty);
      } finally {
        semantics.dispose();
      }
    },
  );
  for (final size in [const Size(375, 667), const Size(430, 932)]) {
    for (final scale in [1.0, 1.3]) {
      final suffix = '${size.width.toInt()}x${size.height.toInt()}_s$scale';
      testWidgets('LINE157 actual compact cards $suffix', (t) async {
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        final h = BaselineHarness(
          t,
          group: 'line157_compact_$suffix',
          logicalSize: size,
          textScale: scale,
          reduceMotion: true,
          flatOutput: true,
          outputRoot: _out,
          evidenceRoot: _out,
        );
        Future<void> shot(String name) async {
          // Capture and ordinary hosted runs settle the same admitted source
          // frame. Only the optional PNG write depends on the capture flag.
          final shadows = debugDisableShadows;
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
            if (_capture) {
              await h.capture(
                'line157',
                name,
                suffix,
                'Actual admitted route; compact measured header.',
                fileName: '${name}_$suffix.png',
              );
            }
          } finally {
            debugDisableShadows = shadows;
          }
          await line156Audit(h, name, outputRoot: '$_out/audit');
        }

        void header(String id) {
          final widget = t.widget<ZyraPhotoCardHeader>(
            find.byWidgetPredicate(
              (w) => w is ZyraPhotoCardHeader && w.identity == id,
            ),
          );
          if (size.height == 667) {
            expect(
              widget.compact,
              isTrue,
              reason:
                  'Measured ${widget.availableHeight} < ${widget.portraitSize + 12 + widget.largeTextHeight} for $id',
            );
            final row = _key('compact_photo_header_$id');
            expect(row, findsOneWidget);
            final children = t.widget<Row>(row).children;
            final portrait = find.byWidget(children.first);
            expect(t.getSize(portrait), const Size(64, 64));
            final textBlock = find.byWidget(children.last);
            expect(
              t.getRect(textBlock).left - t.getRect(portrait).right,
              closeTo(14, .01),
            );
            expect(t.getRect(textBlock).overlaps(t.getRect(portrait)), isFalse);
          }
          if (size.height == 932 && scale == 1) {
            expect(widget.compact, isFalse);
          }
        }

        await h.mount();
        final profileHeader = t.widget<ZyraPhotoCardHeader>(
          find.byType(ZyraPhotoCardHeader),
        );
        header(profileHeader.identity);
        await shot('profiles');
        final one = ReceivedRequestFixture(
          capacity: 3,
          clock: () => DateTime.utc(2026, 12, 1),
        );
        expect(one.seedJourneys(1), isTrue);
        await h.mount(tab: 1, model: one);
        header('journey_draft-sara');
        await shot('seeker_journey');
        for (final (name, review, basic) in [
          ('g09_journeys__adam', ZyraGuardianReview.open, false),
          ('g09b_journeys__adam_paused', ZyraGuardianReview.paused, false),
          ('g09c_journeys__adam_guardian_basic', ZyraGuardianReview.open, true),
        ]) {
          final model = ReceivedRequestFixture(
            capacity: 3,
            clock: () => DateTime.utc(2026, 12, 1),
          );
          expect(model.seedJourneys(1), isTrue);
          if (basic) {
            expect(
              model.setSampleGuardianMembership(
                _hassan,
                DraftGuardianMembership.basic,
              ),
              isTrue,
            );
          }
          await h.mount(
            guardian: true,
            checkpoint: ZyraPreviewNavigationCheckpoint(
              guardian: true,
              model: model.snapshot(),
              tab: 1,
              pages: const [],
              guardianTabs: ZyraGuardianTabsSnapshot(review: review),
              guardianMembership: basic ? 'Guardian Basic' : 'Guardian One',
            ),
          );
          header('guardian_draft-sara');
          expect(_key('guardian_ended'), findsNothing);
          expect(
            t
                .widget<ZyraShellNavigation>(find.byType(ZyraShellNavigation))
                .currentIndex,
            1,
          );
          expect(
            find.textContaining(basic ? 'View only' : 'View and Chat'),
            findsOneWidget,
          );
          await shot(name);
          await t.ensureVisible(_key('guardian_journey'));
          await h.tap('guardian_journey');
          expect(h.latest.pages.last, 'guardian');
          expect(h.latest.guardianJourneyId, 'draft-sara');
          if (basic) {
            expect(find.byType(TextField), findsNothing);
          }
        }
        await h.mount(
          guardian: true,
          checkpoint: ZyraPreviewNavigationCheckpoint(
            guardian: true,
            model: one.snapshot(),
            tab: 3,
            pages: const [],
          ),
        );
        header('seeker_0');
        await shot('seekers_adam');
        await h.tap('guardian_seekers_circle_0');
        expect(find.text('Guardian Circle').hitTestable(), findsOneWidget);
      });
    }
  }
}
