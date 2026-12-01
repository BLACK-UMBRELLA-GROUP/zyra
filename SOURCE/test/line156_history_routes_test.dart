import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_guardian_history_presentation.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/widgets/zyra_shell_navigation.dart';
import 'visual/baseline_capture_support.dart';
import 'visual/line156_text_audit.dart';

const capture = bool.fromEnvironment('ZYRA_LINE156_CAPTURE');
Finder key(String id) => find.byKey(ValueKey(id));

void main() {
  setUpAll(baselineSetUp);
  tearDownAll(baselineTearDown);

  test('Q249 aggregates only linked Main/shared Seekers newest first', () {
    ZyraGuardianEndedRow row(String seeker, String id, int day) =>
        ZyraGuardianEndedRow(
          id: id,
          seekerId: seeker,
          seekerName: seeker,
          otherFirstName: 'Sara',
          startedAt: DateTime.utc(2026, 10),
          endedAt: DateTime.utc(2026, 11, day),
        );
    final rows = zyraVisibleGuardianEndedRows([
      ZyraGuardianSeekerHistory(
        seekerId: 'Adam',
        main: true,
        shared: false,
        rows: [row('Adam', 'old', 1), row('Yusuf', 'wrong-owner', 30)],
      ),
      ZyraGuardianSeekerHistory(
        seekerId: 'Yusuf',
        main: false,
        shared: true,
        rows: [row('Yusuf', 'new', 12)],
      ),
      ZyraGuardianSeekerHistory(
        seekerId: 'Hidden',
        main: false,
        shared: false,
        rows: [row('Hidden', 'secret', 15)],
      ),
      ZyraGuardianSeekerHistory(
        seekerId: 'Unlinked',
        linked: false,
        main: true,
        shared: true,
        rows: [row('Unlinked', 'unlinked', 20)],
      ),
    ]);
    expect(rows.map((row) => row.id), ['new', 'old']);
  });

  testWidgets('Q249 many ended rows finish above My ZYRA navigation', (
    t,
  ) async {
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final h = BaselineHarness(
      t,
      group: 'line156_many',
      reduceMotion: true,
      logicalSize: const Size(375, 812),
      textScale: 1.3,
    );
    final model = ViewRequestDraftModel(clock: () => DateTime.utc(2026, 12, 1));
    for (final person in draftProfiles.take(7)) {
      expect(
        model.replacePreviewJourneys([
          (profileId: person.id, stage: 'salam_exchange'),
        ]),
        isTrue,
      );
      expect(model.end(person.id), isTrue);
    }
    await h.mount(
      guardian: true,
      tab: 2,
      model: model,
      previewClock: () => DateTime.utc(2026, 12, 1),
    );
    expect(find.text('7 ended'), findsOneWidget);
    await h.tap('guardian_ended');
    final rows = find.byType(ZyraGuardianEndedHistoryRow);
    expect(rows, findsNWidgets(7));
    final scroll = t.state<ScrollableState>(
      find
          .descendant(
            of: key('concept_held_action'),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    scroll.position.jumpTo(scroll.position.maxScrollExtent);
    await h.flush();
    final nav = key('compact-nav-surface');
    expect(
      t.getRect(rows.last).bottom,
      lessThanOrEqualTo(t.getRect(nav).top - 16),
    );
    await line156Audit(h, 'g24_many_rows_last');
  });

  for (final size in [const Size(375, 812), const Size(430, 932)]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets(
        'LINE156 requests/history actual routes ${size.width} @$scale',
        (t) async {
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          final h = BaselineHarness(
            t,
            group: 'line156',
            reduceMotion: true,
            logicalSize: size,
            textScale: scale,
            outputRoot: 'build/line156/screens',
            evidenceRoot: 'build/line156/audit',
            flatOutput: true,
          );
          final model = ViewRequestDraftModel(
            clock: () => DateTime.utc(2026, 12, 1),
          );
          expect(
            model.replacePreviewJourneys([
              (profileId: 'draft-sara', stage: 'salam_exchange'),
            ]),
            isTrue,
          );
          expect(
            model.end('draft-sara', mainGuardianId: 'draft-guardian-hassan'),
            isTrue,
          );
          expect(model.seedReceived('draft-amira'), isTrue);
          // Sara owns the separate ended-history proof below. Keep that exact
          // attempt intact and use the existing Noor fixture for current Sent.
          expect(model.request('draft-noor'), isTrue);
          expect(
            model.seedPastRequest(
              profileId: 'draft-maryam',
              outcome: DraftPastRequestOutcome.youDeclined,
              requestedAt: DateTime.utc(2026, 10, 20),
              movedAt: DateTime.utc(2026, 10, 21),
            ),
            isTrue,
          );
          expect(
            model.seedPastRequest(
              profileId: 'draft-aisha',
              outcome: DraftPastRequestOutcome.notTakenUp,
              requestedAt: DateTime.utc(2026, 10, 12),
              movedAt: DateTime.utc(2026, 10, 19),
            ),
            isTrue,
          );
          Future<void> mount({bool main = true, bool history = false}) =>
              h.mount(
                guardian: true,
                previewClock: () => DateTime.utc(2026, 12, 1),
                checkpoint: ZyraPreviewNavigationCheckpoint(
                  guardian: true,
                  model: model.snapshot(),
                  tab: 2,
                  pages: const [],
                  mainGuardianId: main
                      ? 'draft-guardian-hassan'
                      : 'draft-guardian-yusuf',
                  guardianHistory: {'draft-guardian-hassan': history},
                ),
              );
          Future<void> shot(String name) async {
            if (capture) {
              await h.capture(
                'line156',
                name,
                '$scale',
                'Actual guarded route',
                fileName: '${name}_${size.width.toInt()}_$scale.png',
              );
            }
            await line156Audit(h, '${name}_${size.width.toInt()}_$scale');
          }

          void nav() => expect(
            t
                .widget<ZyraShellNavigation>(find.byType(ZyraShellNavigation))
                .currentIndex,
            2,
          );
          await mount();
          expect(key('guardian_ended'), findsOneWidget);
          expect(find.text('1 ended'), findsOneWidget);
          await shot('gm01');
          await h.tap('guardian_requests');
          nav();
          expect(find.text('Adam'), findsOneWidget);
          expect(find.textContaining('All Seekers'), findsNothing);
          expect(
            t.widget<GestureDetector>(key('guardian_request_seeker')).onTap,
            isNull,
          );
          expect(find.text('Amira Rahman'), findsOneWidget);
          expect(find.text('Journey request to Adam'), findsOneWidget);
          await shot('g02');
          await h.tap('guardian_requests_tab_1');
          expect(find.text('Noor Patel'), findsOneWidget);
          expect(find.text('Adam is waiting for a response'), findsOneWidget);
          await shot('g03');
          await h.tap('guardian_requests_tab_2');
          expect(find.text('Maryam Hussain'), findsOneWidget);
          expect(find.text('Aisha Khan'), findsOneWidget);
          expect(find.text('Adam declined'), findsOneWidget);
          expect(find.text('Not taken up'), findsOneWidget);
          expect(find.text('You declined'), findsNothing);
          nav();
          await shot('g03b');
          await mount();
          await h.tap('guardian_ended');
          nav();
          expect(find.text('Adam & Sara'), findsOneWidget);
          expect(find.byType(ZyraGuardianEndedHistoryRow), findsOneWidget);
          expect(find.text('Compatibility score'), findsNothing);
          expect(find.text('View profile'), findsNothing);
          final row = find.byType(ZyraGuardianEndedHistoryRow);
          expect(
            find.descendant(of: row, matching: find.byType(Image)),
            findsNothing,
          );
          await shot('g24');
          await mount(main: false);
          expect(find.text('1 ended'), findsNothing);
          await h.tap('guardian_ended');
          expect(find.text('No ended Journeys to show.'), findsOneWidget);
          expect(
            find.text('When a Journey ends, it appears here.'),
            findsOneWidget,
          );
          expect(find.text('Adam & Sara'), findsNothing);
          nav();
          await shot('g23');
          await mount(main: false, history: true);
          expect(find.text('1 ended'), findsOneWidget);
        },
      );
    }
  }
}
