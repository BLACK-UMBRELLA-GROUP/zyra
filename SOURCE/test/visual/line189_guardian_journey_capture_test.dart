// LOCK53 part2: focused real Guardian presenter and tab captures, no live data.
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/data/zyra_journey_stages.dart';
import 'package:zyra/dev/zyra_draft_compatibility_people.dart';
import 'package:zyra/dev/zyra_draft_compatibility_score_designs.dart';
import 'package:zyra/dev/zyra_one_journey_guardian_tabs.dart';
import 'package:zyra/dev/zyra_one_journey_inside_content.dart';
import 'package:zyra/dev/zyra_one_journey_inside_page.dart';
import 'package:zyra/dev/zyra_one_journey_inside_state.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/models/zyra_compatibility_area.dart';
import 'package:zyra/widgets/zyra_compatibility_area_row.dart';
import 'baseline_capture_support.dart';
import 'line156_text_audit.dart';

const capture = bool.fromEnvironment('ZYRA_LINE189_CAPTURE');
const output = 'build/line189/2026-12-06_Q266';
const names = [
  'gj01_journeys__card',
  'gj02_salam__begin',
  'gj03_salam__exchanged',
  'gj04_compatibility__revealed',
  'gj05_bio__open',
  'gj06_meet__reply',
  'gj07_meet__salam_sent',
  'gj08_building__writing',
  'gj09_building__open',
  'gj10_building__reader',
  'gj11_family_review',
  'gj12_family_review__continued',
  'gj13_family_review__paused',
  'gj14_family_compatibility__intro',
  'gj15_family_compatibility__question',
  'gj16_family_compatibility__review',
  'gj17_family_compatibility__sealed',
  'gj18_open_conversation',
  'gj19_options',
  'gj20_who_can_see',
  'gj21_ended',
  'gj22_additional__review',
  'gj23_chat_off',
  'gj24_not_shared',
  'gj25_basic',
  'gj26_every_area__guardian_one',
  'gj27_every_area__guardian_basic',
  'gj28_my_zyra__salam_from_sara',
];

class Fixture {
  Fixture(this.number) {
    final stage = switch (number) {
      <= 3 => 1,
      4 || 5 || 26 || 27 => 2,
      6 || 7 || 28 => 3,
      >= 8 && <= 13 => 5,
      >= 14 && <= 17 => 7,
      21 => 5,
      22 => 6,
      _ => 8,
    };
    final review = [11, 12, 13, 22].contains(number);
    final qs = ZyraInsideContent.questions(stage);
    state = ZyraJourneyInsideState(
      peerId: 'draft-sara',
      peerName: 'Sara',
      canAct: () => active,
      hasOwnMainGuardian: () => true,
      hasPeerMainGuardian: () => true,
      role: () => role,
      canSimulate: () => true,
      initialStage: stage,
      initialBio: number == 5,
      readOnly: number == 21,
      initialReview: review
          ? ZyraJourneyInsideReviewSeed(
              ownAnswers: [for (final q in qs) q.mySample],
              peerAnswers: [for (final q in qs) q.peerSample],
              paused: number == 13,
              ownReviewed: number == 12,
            )
          : null,
    );
    if (number == 3) {
      state.sendSalam();
      state.simulatePeerSalam();
    }
    if (number == 4 || number == 26 || number == 27) {
      state.revealCompatibility();
      state.simulatePeerReveal();
    }
    if (number == 5) {
      state.shareBio();
      state.simulatePeerBioShare();
    }
    if (number == 9 || number == 10) {
      state.simulateOwnSeal(answers: [for (final q in qs) q.mySample]);
      state.simulatePeerSeal(answers: [for (final q in qs) q.peerSample]);
    }
    role = number == 22 || number == 23
        ? ZyraJourneyInsideRole.additionalGuardian
        : ZyraJourneyInsideRole.mainGuardian;
    if (number == 7) state.sendSalamBack();
    if ([15, 16, 17].contains(number)) {
      state.beginGuardianQuestions();
      if (number >= 16) {
        for (final q in ZyraInsideContent.familyResponses) {
          state.answerGuardianQuestion(
            q.peerSample.replaceAll('Aisha', 'Sara'),
          );
          state.nextGuardianQuestion();
        }
      }
      if (number == 17) state.sealGuardianAnswers();
    }
  }
  final int number;
  late ZyraJourneyInsideState state;
  bool active = true;
  ZyraJourneyInsideRole role = ZyraJourneyInsideRole.seeker;
}

// The Q266 readers and Needs-you card are captured through their actual
// guarded host routes, using a matching active attempt and legal reveal facts.
ZyraPreviewNavigationCheckpoint q266Checkpoint(Fixture f) {
  final reader = f.number == 26 || f.number == 27;
  final basic = f.number == 27;
  final model = ViewRequestDraftModel(capacity: 3);
  expect(
    model.replacePreviewJourneys([
      (
        profileId: 'draft-sara',
        stage: ZyraJourneyStages.all[f.state.stage - 1].value,
      ),
    ]),
    isTrue,
  );
  expect(
    model.setSampleGuardianMembership(
      'draft-guardian-hassan',
      basic ? DraftGuardianMembership.basic : DraftGuardianMembership.one,
    ),
    isTrue,
  );
  if (reader) {
    expect(model.chooseCompatibilityReveal('draft-sara'), isTrue);
    expect(model.simulatePeerCompatibilityReveal('draft-sara'), isTrue);
  }
  return ZyraPreviewNavigationCheckpoint(
    guardian: true,
    model: model.snapshot(),
    tab: reader ? 1 : 2,
    pages: const [],
    guardianJourneyId: 'draft-sara',
    guardianJourneyAttemptRevision: model.attemptRevisionFor('draft-sara'),
    guardianMembership: basic ? 'Guardian Basic' : 'Guardian One',
    guardianTabs: const ZyraGuardianTabsSnapshot(
      review: ZyraGuardianReview.continued,
      connection: ZyraGuardianConnection.pending,
    ),
    insideJourneys: {
      'draft-sara:${model.attemptRevisionFor('draft-sara')}': f.state
          .snapshot(),
    },
  );
}

Future<void> visibleTap(BaselineHarness h, String id) async {
  final target = find.byKey(ValueKey(id));
  expect(target, findsOneWidget);
  await h.tester.ensureVisible(target);
  await h.flush();
  expect(target.hitTestable(), findsOneWidget);
  await h.tester.tap(target);
  await h.flush();
}

Future<void> mountQ266(BaselineHarness h, Fixture f) async {
  await h.mount(
    guardian: true,
    checkpoint: q266Checkpoint(f),
    previewClock: () => DateTime.utc(2026, 12, 6, 12),
  );
  if (f.number == 28) {
    final action = find.byKey(const ValueKey('guardian_salam_back_draft-sara'));
    expect(action, findsOneWidget);
    final card = find.ancestor(
      of: action,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget.key is ValueKey<String> &&
            (widget.key! as ValueKey<String>).value.startsWith(
              'focus-item-guardian-salam-draft-sara-',
            ),
      ),
    );
    expect(card, findsOneWidget);
    expect(
      find.descendant(
        of: card,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              widget.data?.replaceAll('\n', ' ') ==
                  'Sara sent Salam to your family',
        ),
      ),
      findsOneWidget,
      reason:
          'The shared balanced title may insert only a word-boundary newline',
    );
    expect(find.text('Send Salam back'), findsOneWidget);
    expect(h.latest.tab, 2);
    return;
  }
  await visibleTap(h, 'guardian_journey');
  h.assertPage('guardian');
  expect(find.byType(ZyraOneJourneyInsidePage), findsOneWidget);
  if (f.number == 26) {
    await visibleTap(h, 'draft_guardian_compatibility_draft-sara');
  } else {
    await visibleTap(h, 'inside_options');
    await visibleTap(h, 'guardian_inside_compatibility');
  }
  h.assertPage('guardian_compatibility');
  expect(find.byType(ZyraCompatibilityScoreReader), findsOneWidget);
  final reader = h.tester.widget<ZyraCompatibilityScoreReader>(
    find.byType(ZyraCompatibilityScoreReader),
  );
  expect(reader.personName, 'Sara');
  expect(reader.areaGate?.guardian, f.number == 27 ? isTrue : isNull);
  await visibleTap(h, 'draft_compatibility_score_dot_target_1');
  final rows = find.descendant(
    of: find.byKey(const ValueKey('draft_compatibility_areas')).hitTestable(),
    matching: find.byType(ZyraCompatibilityAreaRow),
  );
  expect(rows, findsNWidgets(ZyraCompatibilityArea.values.length));
  for (final row in h.tester.widgetList<ZyraCompatibilityAreaRow>(rows)) {
    expect(row.band, f.number == 27 ? isNull : isNotNull);
  }
  if (f.number == 27) {
    expect(find.text('See Guardian One'), findsOneWidget);
  }
}

const messages = [
  ZyraInsideMessage(
    text:
        'Assalaamu alaikum, Sara. I am really glad our families feel good about this.',
    mine: false,
    author: 'Adam',
    time: '9:12 PM',
  ),
  ZyraInsideMessage(
    text: 'Wa alaikum assalaam. I am glad we got here.',
    mine: false,
    author: 'Sara',
    time: '9:14 PM',
  ),
  ZyraInsideMessage(
    text: 'Would your parents like to meet mine one evening this month?',
    mine: false,
    author: 'Adam',
    time: '9:15 PM',
  ),
];
ZyraPreviewNavigationCheckpoint checkpoint({bool shared = true}) {
  final m = ViewRequestDraftModel(capacity: 3)..seedJourneys(1);
  if (!shared) {
    expect(
      m.setSampleGuardianJourneyAccess(
        'draft-guardian-hassan',
        'draft-sara',
        viewEnabled: false,
        chatEnabled: false,
      ),
      isTrue,
    );
  }
  return ZyraPreviewNavigationCheckpoint(
    guardian: true,
    model: m.snapshot(),
    tab: 1,
    pages: const [],
    mainGuardianId: shared ? 'draft-guardian-hassan' : 'draft-guardian-yusuf',
  );
}

Widget page(Fixture f) => Material(
  type: MaterialType.transparency,
  child: ZyraOneJourneyInsidePage(
    state: f.state,
    guardian: true,
    guardianMain: f.role == ZyraJourneyInsideRole.mainGuardian,
    guardianBasic: f.number == 25,
    guardianChat: ![22, 23, 25].contains(f.number),
    guardianScoreAvailable: f.number == 4 || f.number == 5 || f.state.stage > 2,
    showTitle: false,
    onLeave: () {},
    onOptions: () {},
    onCompatibility: () {},
    onBio: () {},
    onMakeMain: () {},
    onInvite: () {},
    onChanged: () {},
    onSend: (_) {},
    ownPhoto: const AssetImage('assets/dev/one_journey_photos/seeker_self.jpg'),
    peerPhoto: AssetImage(
      draftCompatibilityPhoto(
        draftProfiles.firstWhere((person) => person.id == 'draft-sara'),
      )!,
    ),
    ownOne: true,
    peerOne: true,
    compatibilityScore: 76,
    peerMainName: 'Y. Ahmed',
    ownGuardians: const [
      ZyraInsideGuardian(
        name: 'Hassan',
        relationship: 'Father',
        isMain: true,
        viewer: true,
      ),
      ZyraInsideGuardian(name: 'Yusuf', relationship: 'Brother'),
    ],
    peerGuardians: const [
      ZyraInsideGuardian(
        name: 'Y. Ahmed',
        relationship: 'Father',
        isMain: true,
      ),
      ZyraInsideGuardian(name: 'K. Ahmed', relationship: 'Mother'),
      ZyraInsideGuardian(name: 'O. Ahmed', relationship: 'Brother'),
    ],
    messages: messages,
    endedSummary: f.number == 21
        ? (
            endedBy: 'Adam',
            reason: 'Not the right match',
            dates: '19 Nov – 3 Dec 2026',
            stage: 5,
            stageName: 'Building a Life',
          )
        : null,
  ),
);
Future<void> shot(BaselineHarness h, String stem) async {
  if (!capture) return;
  final old = debugDisableShadows;
  try {
    debugDisableShadows = false;
    await h.prepareRasterFrame();
    await h.tester.pump(const Duration(milliseconds: 2600));
    await h.capture(
      'line189',
      stem,
      stem,
      'LOCK53 Guardian real presenter',
      fileName: '$stem.png',
    );
    await line156Audit(h, stem, outputRoot: '$output/audit');
  } finally {
    debugDisableShadows = old;
  }
}

void main() {
  setUpAll(() async {
    await baselineSetUp(evidenceRoot: '$output/environment');
    if (Platform.isMacOS) {
      final arabic = FontLoader('Geeza Pro')
        ..addFont(
          File(
            '/System/Library/Fonts/GeezaPro.ttc',
          ).readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
        );
      await arabic.load();
    }
  });
  tearDownAll(baselineTearDown);
  for (final config in [
    (const Size(430, 932), 1.0, '430_normal'),
    (const Size(375, 667), 1.0, '375_normal'),
    (const Size(430, 932), 23 / 17, '430_cap'),
    (const Size(375, 667), 23 / 17, '375_cap'),
  ]) {
    testWidgets('Guardian masters and true fit ${config.$3}', (t) async {
      final h = BaselineHarness(
        t,
        group: 'line189_${config.$3}',
        logicalSize: config.$1,
        devicePixelRatio: 3,
        textScale: config.$2,
        safePadding: config.$1.width == 375
            ? const EdgeInsets.only(top: 20)
            : const EdgeInsets.only(top: 59, bottom: 34),
        reduceMotion: true,
        flatOutput: true,
        outputRoot: '$output/screens',
        evidenceRoot: '$output/environment',
      );
      final indices = config.$3 == '430_normal'
          ? List.generate(28, (i) => i + 1)
          : [1, 6, 10, 11, 15, 16, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28];
      for (final number in indices) {
        final f = Fixture(number);
        if (number >= 26) {
          await mountQ266(h, f);
        } else if (number == 1 || number == 24) {
          await h.mount(
            guardian: true,
            checkpoint: checkpoint(shared: number != 24),
          );
        } else {
          await h.mountPresentation(checkpoint: checkpoint(), child: page(f));
          if (number == 10) {
            await h.tap('inside_primary');
          }
          if (number == 19) {
            await h.tap('inside_options');
          }
          if (number == 20) {
            await h.tap('inside_who_can_read');
          }
        }
        await h.flush();
        expect(
          t.takeException(),
          isNull,
          reason: '${names[number - 1]} ${config.$3}',
        );
        if (number != 1 && number != 24 && number < 26) {
          expect(
            find.byKey(const ValueKey('inside_journey_scene')),
            findsOneWidget,
          );
        }
        await shot(h, '${names[number - 1]}_${config.$3}');
        if (config.$3 != '430_normal' &&
            [6, 10, 11, 16, 18, 20, 21, 24, 25, 26, 27, 28].contains(number)) {
          final scrolls = find
              .byWidgetPredicate(
                (w) =>
                    w is Scrollable &&
                    (w.axisDirection == AxisDirection.up ||
                        w.axisDirection == AxisDirection.down),
              )
              .hitTestable();
          if (scrolls.evaluate().isNotEmpty) {
            await t.drag(
              scrolls.last,
              number == 18 || number == 25
                  ? const Offset(0, 600)
                  : const Offset(0, -600),
            );
            await h.flush();
            if (number == 18 || number == 25) {
              final viewport = t.getRect(scrolls.last);
              final first = t.getRect(find.text(messages.first.text));
              expect(first.top, greaterThanOrEqualTo(viewport.top - .1));
              expect(first.bottom, lessThanOrEqualTo(viewport.bottom + .1));
            }
          }
          if (number == 24) {
            final action = h.key('guardian_journey');
            expect(t.widget<FilledButton>(action).onPressed, isNull);
            final rect = t.getRect(action);
            expect(rect.top, greaterThanOrEqualTo(0));
            expect(rect.bottom, lessThanOrEqualTo(config.$1.height));
          }
          await shot(h, '${names[number - 1]}_${config.$3}_scrolled');
        }

        expect(
          t.takeException(),
          isNull,
          reason: '${names[number - 1]} ${config.$3} after raster',
        );
        await t.pumpWidget(const SizedBox.shrink());
        await h.flush();
        f.state.dispose();
      }
    });
  }
}
