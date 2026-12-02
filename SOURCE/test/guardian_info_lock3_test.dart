// LOCK 3 end-to-end sample shell: no live member data or transport.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zyra/dev/zyra_one_journey_account_presentation.dart';
import 'package:zyra/dev/zyra_one_journey_guardian_info_presentation.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/dev/zyra_planned_family_messaging_screens.dart';
import 'package:zyra/dev/zyra_one_journey_guardian_cards.dart';
import 'visual/baseline_capture_support.dart';
import 'package:zyra/widgets/zyra_profiles_components.dart';

const _hassan = 'draft-guardian-hassan';
const _yusuf = 'draft-guardian-yusuf';
const _evidence =
    '/Users/shakeelahmad/Developer/DEVELOPMENT/ZYRA/REPORTS/EVIDENCE/LOCK3_GUARDIAN_INFO_2026-10-30';
const _output =
    '/Users/shakeelahmad/Developer/DEVELOPMENT/ZYRA/PRODUCT/APPROVED/GUARDIAN_INFO/BUILT';
const _capture = bool.fromEnvironment('ZYRA_LOCK3_CAPTURE');
Finder _key(String id) => find.byKey(ValueKey(id));
BaselineHarness _h(WidgetTester tester) {
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  return BaselineHarness(
    tester,
    group: 'lock3',
    outputRoot: _output,
    evidenceRoot: _evidence,
    flatOutput: true,
  );
}

Future<void> _guardianStep(BaselineHarness h, int direction) async {
  final dots = h.tester.widget<ZyraProfilesDots>(find.byType(ZyraProfilesDots));
  final next = (dots.index + direction).clamp(0, dots.count - 1);
  await h.tap('guardian_info_dot_target_$next');
}

ZyraPreviewNavigationCheckpoint _checkpoint({
  bool guardian = false,
  int tab = 3,
  List<String> pages = const [],
  Map<String, bool> history = const {},
  Set<String> removed = const {},
  bool noMain = false,
  String mainGuardianId = _hassan,
  int guardianPage = 0,
}) => ZyraPreviewNavigationCheckpoint(
  guardian: guardian,
  model: (ViewRequestDraftModel()..setOwnMainGuardianPresent(!noMain))
      .snapshot(),
  tab: tab,
  pages: pages,
  guardianHistory: history,
  removedGuardians: removed,
  mainGuardianId: mainGuardianId,
  guardianPage: guardianPage,
);
ZyraGuardianCircleScreen _circle(WidgetTester tester) =>
    tester.widget(find.byType(ZyraGuardianCircleScreen));
Future<void> _openGuardianCircle(
  BaselineHarness h, {
  Map<String, bool> history = const {},
  String mainGuardianId = _hassan,
}) async {
  await h.mount(
    guardian: true,
    checkpoint: _checkpoint(
      guardian: true,
      tab: 2,
      pages: ['guardian_circle'],
      history: history,
      mainGuardianId: mainGuardianId,
    ),
  );
  h.assertPage('guardian_circle');
}

void main() {
  setUp(() => baselineSetUp(evidenceRoot: _evidence));
  tearDown(baselineTearDown);
  testWidgets(
    'Seeker first safety row omits NEW, seen persists and Manage opens Guardian tab; all masters',
    (tester) async {
      final h = _h(tester);
      await h.mount(tab: 4);
      expect(
        tester
            .widget<ZyraConceptProfilePresentation>(
              find.byType(ZyraConceptProfilePresentation),
            )
            .data
            .guardianInfoSeen,
        isFalse,
      );
      final row = _key('concept_guardian_info');
      await Scrollable.ensureVisible(tester.element(row), alignment: .5);
      await h.flush();
      expect(
        tester.getTopLeft(row).dy,
        lessThan(tester.getTopLeft(_key('concept_safety_advice')).dy),
      );
      expect(_key('guardian_info_new'), findsNothing);
      if (_capture) {
        await h.capture(
          'profile',
          'profile_tab',
          'what_guardians_can_do_row',
          'Actual Seeker Profile, scrolled to first Safety & Sharing row',
        );
      }
      await h.tap('concept_guardian_info');
      h.assertPage('guardian_info');
      expect(find.text('Hassan · Father'), findsOneWidget);
      final semantics = tester.ensureSemantics();

      const names = [
        '1_your_main_guardian',
        '2_your_additional_guardians',
        '3_other_seekers_guardians',
        '4_no_guardian_ever_sees',
      ];
      const titles = [
        'Your Main Guardian',
        'Your Additional Guardians',
        'Other Seekers’ Guardians',
        'No Guardian ever sees',
      ];
      for (var i = 0; i < 4; i++) {
        expect(
          find.bySemanticsLabel('${titles[i]}, card ${i + 1} of 4'),
          findsOneWidget,
        );
        final cardTitle = tester.widget<Text>(find.text(titles[i]));
        expect(cardTitle.style!.fontSize, 28);
        expect(cardTitle.style!.fontWeight, FontWeight.w300);
        if (_capture) {
          await h.capture(
            'profile',
            'what_guardians_can_do',
            names[i],
            'Actual Profile entry, card ${i + 1} of 4; shared Profiles card and pills',
          );
        }
        if (i < 3) {
          await _guardianStep(h, 1);
          await tester.pumpAndSettle();
        }
      }
      semantics.dispose();
      expect(_key('guardian_info_next'), findsNothing);
      expect(_key('guardian_info_previous'), findsNothing);
      await h.tap('guardian_info_manage');
      expect(h.latest.tab, 3);
      expect(h.latest.pages, isEmpty);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('zyra_preview_guardian_info_seen_v1'), isTrue);
      await h.mount(tab: 4);
      expect(
        tester
            .widget<ZyraConceptProfilePresentation>(
              find.byType(ZyraConceptProfilePresentation),
            )
            .data
            .guardianInfoSeen,
        isTrue,
      );
      expect(_key('guardian_info_new'), findsNothing);
      await h.mount(guardian: true, tab: 4);
      expect(row, findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Tap halves, swipe, dots and endpoints never wrap; no Main wording',
    (tester) async {
      final h = _h(tester);
      await h.mount(
        checkpoint: _checkpoint(tab: 4, pages: ['guardian_info'], noMain: true),
      );
      expect(find.text('You have no Main Guardian yet'), findsOneWidget);
      expect(_key('guardian_info_previous'), findsNothing);
      final cards = _key('guardian_info_cards');
      var rect = tester.getRect(cards);
      await tester.tapAt(Offset(rect.left + 30, rect.center.dy));
      await tester.pumpAndSettle();
      expect(find.text('Your Main Guardian'), findsOneWidget);
      await tester.tapAt(Offset(rect.right - 30, rect.center.dy));
      await tester.pumpAndSettle();
      expect(find.text('Your Additional Guardians'), findsOneWidget);
      await tester.drag(cards, const Offset(-360, 0));
      await tester.pumpAndSettle();
      expect(find.text('Other Seekers’ Guardians'), findsOneWidget);
      await _guardianStep(h, -1);
      await tester.pumpAndSettle();
      expect(find.text('Your Additional Guardians'), findsOneWidget);
      await tester.drag(cards, const Offset(360, 0));
      await tester.pumpAndSettle();
      expect(find.text('Your Main Guardian'), findsOneWidget);
      await _guardianStep(h, 1);
      await tester.pumpAndSettle();
      await _guardianStep(h, 1);
      await tester.pumpAndSettle();
      await _guardianStep(h, 1);
      await tester.pumpAndSettle();
      rect = tester.getRect(cards);
      await tester.tapAt(Offset(rect.right - 30, rect.center.dy));
      await tester.pumpAndSettle();
      expect(_key('guardian_info_next'), findsNothing);
      expect(_key('guardian_info_previous'), findsNothing);
      expect(find.text('No Guardian ever sees'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Main always sees Past; Additional sharing defaults off per person and exposes only safe archive',
    (tester) async {
      final h = _h(tester);
      await _openGuardianCircle(h);
      expect(_circle(tester).previewPastTopics, hasLength(12));
      await _openGuardianCircle(h, history: {_hassan: false});
      expect(_circle(tester).previewPastTopics, hasLength(12));
      // Hassan remains linked but becomes Additional when Yusuf is Main.
      await _openGuardianCircle(h, mainGuardianId: _yusuf);
      expect(_circle(tester).previewPastTopics, isEmpty);
      await _openGuardianCircle(
        h,
        mainGuardianId: _yusuf,
        history: {_yusuf: true},
      );
      expect(_circle(tester).previewPastTopics, isEmpty);
      await _openGuardianCircle(
        h,
        mainGuardianId: _yusuf,
        history: {_hassan: true},
      );
      final circle = _circle(tester);
      final topics = circle.previewPastTopics;
      expect(topics.length, 12);
      final hafsa = topics.singleWhere((topic) => topic.firstName == 'Hafsa');
      expect(hafsa.sharedSummaryLabel, 'Adam & Hafsa · 20 Aug–10 Sep 2026');
      final archive = circle.previewDiscussionArchiveFor!(hafsa)!;
      expect(archive.sharedSummaryLabel, hafsa.sharedSummaryLabel);
      expect(circle.previewDiscussionProfileFor, isNull);
      // Captured archive capability ends when its admitted shell is replaced.
      await _openGuardianCircle(h, mainGuardianId: _yusuf);
      expect(_circle(tester).previewPastTopics, isEmpty);
      expect(circle.previewDiscussionArchiveFor!(hafsa), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Additional consent writes off/on/off, removal clears grant, removed-link checkpoint cannot restore it',
    (tester) async {
      final h = _h(tester);
      await h.mount(checkpoint: _checkpoint(guardianPage: 1));
      ZyraOneJourneyGuardianCards page() =>
          tester.widget(find.byType(ZyraOneJourneyGuardianCards));
      expect(
        page().people.singleWhere((p) => p.person.id == _yusuf).person.isMain,
        isFalse,
      );
      Future<bool> consent({bool? enabled}) async {
        if (enabled != null) {
          page().onHistory(_yusuf, enabled);
          await h.flush();
        }
        return page().people.firstWhere((p) => p.person.id == _yusuf).history;
      }

      expect(await consent(), isFalse);
      expect(await consent(enabled: true), isTrue);
      expect(h.latest.guardianHistory[_yusuf], isTrue);
      expect(await consent(enabled: false), isFalse);
      expect(h.latest.guardianHistory[_yusuf], isFalse);
      expect(await consent(enabled: true), isTrue);
      expect(await page().remove(_yusuf), isNull);
      await h.flush();
      expect(h.latest.removedGuardians, contains(_yusuf));
      expect(h.latest.guardianHistory.containsKey(_yusuf), isFalse);
      await h.mount(
        checkpoint: _checkpoint(history: {_yusuf: true}, removed: {_yusuf}),
      );
      expect(h.latest.guardianHistory.containsKey(_yusuf), isFalse);
      // A fresh re-link/sample seed starts with no consent.
      await h.mount(checkpoint: _checkpoint(guardianPage: 1));
      expect(await consent(), isFalse);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Seeker Circle catalog and archive presentation stay unchanged with sharing off',
    (tester) async {
      final h = _h(tester);
      await h.mount(tab: 3, pages: ['guardian_circle']);
      final circle = _circle(tester);
      expect(circle.previewPastTopics.length, 12);
      final topic = circle.previewPastTopics.first;
      expect(topic.firstName, 'Elif');
      expect(topic.sharedSummaryLabel, isNull);
      final archive = circle.previewDiscussionArchiveFor!(topic)!;
      expect(archive.sharedSummaryLabel, isNull);
      expect(archive.startedOn, DateTime.utc(2026, 9, 19));
      expect(archive.endedOn, DateTime.utc(2026, 10, 10));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Larger text cards scroll without overflow and revoked presenter callbacks cannot navigate',
    (tester) async {
      var allowed = true;
      var managed = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 568),
              textScaler: TextScaler.linear(2),
            ),
            child: SizedBox(
              width: 320,
              height: 568,
              child: ZyraGuardianInfoPresentation(
                mainGuardian: 'Hassan · Father',
                canAct: () => allowed,
                onManage: () => managed++,
                onMove: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      allowed = false;
      await tester.tap(_key('guardian_info_manage'));
      await tester.pumpAndSettle();
      expect(managed, 0);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
