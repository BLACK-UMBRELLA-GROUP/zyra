import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_one_journey_inside_page.dart';
import 'package:zyra/dev/zyra_one_journey_inside_state.dart';
import 'support/zyra_rendered_text.dart';

const _entry = ValueKey('q266_visible_score');
const _options = ValueKey('inside_options');
const _sheetEntry = ValueKey('guardian_inside_compatibility');

ZyraJourneyInsideState _state(int stage, {bool opened = false}) =>
    ZyraJourneyInsideState(
      peerId: 'draft-sara',
      peerName: 'Sara',
      initialStage: stage,
      initialCompatibilityChosen: opened,
      initialPeerCompatibilityChosen: opened,
      initialReview: stage == 7 && opened
          ? ZyraJourneyInsideReviewSeed(
              ownAnswers: List.filled(4, 'Adam answer'),
              peerAnswers: List.filled(4, 'Sara answer'),
              ownMainAnswers: List.filled(4, 'Hassan answer'),
              peerMainAnswers: List.filled(4, 'Other family answer'),
            )
          : null,
      canAct: () => true,
      hasOwnMainGuardian: () => true,
      hasPeerMainGuardian: () => true,
      role: () => ZyraJourneyInsideRole.additionalGuardian,
    );

Widget _page(
  ZyraJourneyInsideState state, {
  bool score = false,
  bool author = true,
  bool main = false,
  bool title = false,
  VoidCallback? onTitle,
  VoidCallback? onScore,
  bool ended = false,
}) => MaterialApp(
  home: MediaQuery(
    data: const MediaQueryData(size: Size(430, 932), disableAnimations: true),
    child: Material(
      child: ZyraOneJourneyInsidePage(
        state: state,
        guardian: true,
        guardianMain: main,
        guardianOwnMainAuthor: author,
        guardianScoreAvailable: score,
        guardianCompatibilityActionKey: 'q266_visible_score',
        showTitle: title,
        onTitlePresented: onTitle,
        ownMainName: 'Hassan',
        peerMainName: 'Y. Ahmed',
        onLeave: () {},
        onOptions: () {},
        onCompatibility: onScore ?? () {},
        onBio: () {},
        onMakeMain: () {},
        onInvite: () {},
        onChanged: () {},
        onSend: (_) {},
        endedSummary: ended
            ? (
                endedBy: 'Sara',
                reason: 'Prefer not to say',
                dates: '19 Nov – 3 Dec 2026',
                stage: state.stage,
                stageName: 'Building a Life',
              )
            : null,
      ),
    ),
  ),
);

Future<void> _tap(WidgetTester t, Finder target) async {
  expect(target.hitTestable(), findsOneWidget);
  await t.tap(target);
  await t.pumpAndSettle();
  expect(t.takeException(), isNull);
}

void main() {
  testWidgets('Q266 full eight answers name Hassan only for another viewer', (
    t,
  ) async {
    t.view.physicalSize = const Size(430, 932);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    for (final author in [true, false]) {
      final s = _state(7, opened: true);
      await t.pumpWidget(_page(s, author: author));
      await _tap(t, find.byKey(const ValueKey('guardian_inside_read')));
      for (var i = 1; i < 8; i++) {
        expect(find.text('FAMILY COMPATIBILITY · $i OF 8'), findsOneWidget);
        await _tap(t, find.text('Next · ${i + 1} of 8'));
        if (i >= 4) {
          expect(find.text('Y. AHMED · TO ADAM'), findsOneWidget);
          expect(
            find.text('${author ? 'YOU' : 'HASSAN'} · TO SARA'),
            findsOneWidget,
          );
          expect(find.text('Hassan answer'), findsOneWidget);
          expect(find.text('Other family answer'), findsOneWidget);
        }
      }
      expect(find.text('FAMILY COMPATIBILITY · 8 OF 8'), findsOneWidget);
      await _tap(t, find.text('Done reading'));
      expect(find.text('Hassan answer'), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
      s.dispose();
    }
  });

  testWidgets('Q266 visible score link and first options row keep all stages', (
    t,
  ) async {
    t.view.physicalSize = const Size(430, 932);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    for (final stage in [1, 2, 3, 4, 5, 6, 7, 8]) {
      final s = _state(stage, opened: stage >= 2);
      var opens = 0;
      await t.pumpWidget(_page(s, score: stage >= 2, onScore: () => opens++));
      await t.pumpAndSettle();
      expect(
        find.byKey(_entry),
        stage == 2 ? findsOneWidget : findsNothing,
        reason: 'visible stage $stage entry',
      );
      if (stage == 2) {
        expect(find.text('See every area ›'), findsOneWidget);
        await _tap(t, find.byKey(_entry));
        expect(opens, 1);
      }
      await _tap(t, find.byKey(_options));
      expect(
        find.byKey(_sheetEntry),
        stage >= 2 ? findsOneWidget : findsNothing,
      );
      if (stage >= 2) {
        final rows = t.widgetList<ListTile>(find.byType(ListTile)).toList();
        expect(rows.first.key, _sheetEntry);
        final title = find.descendant(
          of: find.byKey(_sheetEntry),
          matching: find.byWidget(rows.first.title!),
        );
        expect(renderedText(t, title).data, 'Compatibility score');
        expect((rows.first.leading! as Icon).icon, Icons.auto_graph);
        await _tap(t, find.byKey(_sheetEntry));
        expect(opens, stage == 2 ? 2 : 1);
        expect(find.byKey(_sheetEntry), findsNothing);
      }
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpAndSettle();
      s.dispose();
    }
    final ended = _state(5);
    await t.pumpWidget(_page(ended, score: true, ended: true));
    await _tap(t, find.byKey(_options));
    expect(find.byKey(_sheetEntry), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpAndSettle();
    ended.dispose();
  });

  testWidgets(
    'Q266 title renders once in its admitted page with reduced motion',
    (t) async {
      final s = _state(6);
      var presented = 0;
      await t.pumpWidget(_page(s, title: true, onTitle: () => presented++));
      expect(
        find.byKey(const ValueKey('guardian_inside_title')),
        findsOneWidget,
      );
      expect(find.text('Adam’s Journey with Sara'), findsOneWidget);
      expect(
        find.text('Adam has shared this Journey with you.'),
        findsOneWidget,
      );
      expect(presented, 1);
      await t.pump(const Duration(seconds: 2));
      expect(find.byKey(const ValueKey('guardian_inside_title')), findsNothing);
      await t.pumpWidget(
        _page(s, title: true, main: true, onTitle: () => presented++),
      );
      expect(find.byKey(const ValueKey('guardian_inside_title')), findsNothing);
      expect(presented, 1);
      await t.pumpWidget(const SizedBox.shrink());
      s.dispose();
    },
  );
}
