// LOCK 53: render the real Seeker presenter from legal local stage events.
// Capture output is opt-in and isolated from all retained evidence/goldens.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_one_journey_inside_content.dart';
import 'package:zyra/dev/zyra_one_journey_inside_page.dart';
import 'package:zyra/dev/zyra_one_journey_inside_state.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';

import 'baseline_capture_support.dart';
import 'line156_text_audit.dart';

const _capture = bool.fromEnvironment('ZYRA_LINE188_CAPTURE');
const _output = 'build/line188';
const _masters = <String>[
  'sj01_salam__begin',
  'sj02_salam__waiting',
  'sj03_salam__exchanged',
  'sj04_compatibility__choose',
  'sj05_compatibility__revealed',
  'sj06_bio__share',
  'sj07_bio__open',
  'sj08_meet__send_salam',
  'sj09_meet__salam_back',
  'sj10_faith__intro',
  'sj11_faith__question',
  'sj12_faith__review_answers',
  'sj13_faith__sealed',
  'sj14_faith__opened',
  'sj15_family_review',
  'sj16_family_review__paused',
  'sj17_family_review__done',
  'sj18_family_compatibility__intro',
  'sj19_family_compatibility__question',
  'sj20_family_compatibility__sealed',
  'sj21_family_compatibility__families_answers',
  'sj22_open_conversation__empty',
  'sj23_open_conversation',
  'sj24_open_conversation__who_can_read',
  'sj25_hold__your_main_guardian',
  'sj26_hold__her_main_guardian',
];

class _Fixture {
  _Fixture(int stage, {bool bio = false}) {
    state = ZyraJourneyInsideState(
      peerId: 'draft-aisha',
      peerName: 'Aisha',
      canAct: () => active,
      hasOwnMainGuardian: () => ownMain,
      hasPeerMainGuardian: () => peerMain,
      canSimulate: () => true,
      clock: () => now,
      initialStage: stage,
      initialBio: bio,
    );
  }

  late final ZyraJourneyInsideState state;
  DateTime now = DateTime.utc(2026, 12, 3, 21);
  bool active = true, ownMain = true, peerMain = true;
  final sent = <String>[];

  void fillAnswers() {
    expect(state.beginQuestions(), isTrue);
    for (final question in ZyraInsideContent.questions(state.stage)) {
      expect(state.answerQuestion(question.mySample), isTrue);
      expect(state.nextQuestion(), isTrue);
    }
    expect(state.questionMode, ZyraJourneyQuestionMode.review);
  }

  void seal() {
    fillAnswers();
    expect(state.sealAnswers(), isTrue);
  }

  void openAnswers() {
    seal();
    expect(
      state.simulatePeerSeal(
        answers: [
          for (final question in ZyraInsideContent.questions(state.stage))
            question.peerSample,
        ],
      ),
      isTrue,
    );
    if (state.stage == 7) {
      expect(
        state.simulateOwnMainSeal(
          answers: [
            for (final question in ZyraInsideContent.familyResponses)
              question.peerSample,
          ],
        ),
        isTrue,
      );
      expect(
        state.simulatePeerMainSeal(
          answers: [
            for (final question in ZyraInsideContent.familyResponses)
              question.mySample,
          ],
        ),
        isTrue,
      );
    }
    expect(state.questionMode, ZyraJourneyQuestionMode.opened);
  }

  void startReview() {
    openAnswers();
    while (state.openedQuestionIndex < state.openedQuestionCount - 1) {
      expect(state.nextOpenedAnswer(), isTrue);
    }
    expect(state.closeChapter(), isTrue);
    expect(state.simulatePeerCloseChapter(), isTrue);
    expect(state.questionMode, ZyraJourneyQuestionMode.familyReview);
  }

  static _Fixture forMaster(int number) {
    final stage = switch (number) {
      <= 3 => 1,
      <= 7 => 2,
      <= 9 => 3,
      <= 17 => 4,
      <= 21 => 7,
      <= 24 => 8,
      _ => 8,
    };
    final f = _Fixture(stage, bio: number == 6 || number == 7);
    final s = f.state;
    switch (number) {
      case 2:
        expect(s.sendSalam(), isTrue);
      case 3:
        expect(s.sendSalam(), isTrue);
        expect(s.simulatePeerSalam(), isTrue);
      case 5:
        expect(s.revealCompatibility(), isTrue);
        expect(s.simulatePeerReveal(), isTrue);
      case 7:
        expect(s.shareBio(), isTrue);
        expect(s.simulatePeerBioShare(), isTrue);
      case 9:
        expect(s.sendGuardianSalam(), isTrue);
        expect(s.simulateFamilySalam(ownFamily: false), isTrue);
      case 11 || 19:
        expect(s.beginQuestions(), isTrue);
      case 12:
        f.fillAnswers();
      case 13 || 20:
        f.seal();
      case 14:
        f.openAnswers();
      case 15:
        f.startReview();
      case 16:
        f.startReview();
        expect(
          s.simulateFamilyReviewChoice(ownFamily: true, pause: true),
          isTrue,
        );
      case 17:
        f.startReview();
        expect(
          s.simulateFamilyReviewChoice(ownFamily: true, pause: false),
          isTrue,
        );
        expect(
          s.simulateFamilyReviewChoice(ownFamily: false, pause: false),
          isTrue,
        );
      case 21:
        f.openAnswers();
        for (var i = 0; i < 4; i++) {
          expect(s.nextOpenedAnswer(), isTrue);
        }
      case 25:
        f.ownMain = false;
      case 26:
        f.peerMain = false;
    }
    return f;
  }
}

const _ownGuardians = [
  ZyraInsideGuardian(name: 'Hassan Khan', relationship: 'Father', isMain: true),
  ZyraInsideGuardian(name: 'Yusuf Khan', relationship: 'Brother'),
];
const _peerGuardians = [
  ZyraInsideGuardian(name: 'Y. Khan', relationship: 'Father', isMain: true),
  ZyraInsideGuardian(name: 'K. Khan', relationship: 'Mother'),
  ZyraInsideGuardian(name: 'O. Khan', relationship: 'Brother'),
];
const _conversation = [
  ZyraInsideMessage(
    text:
        'Assalaamu alaikum, Aisha. I am really glad our families feel good about this.',
    mine: true,
    time: '9:12 PM',
  ),
  ZyraInsideMessage(
    text: 'Wa alaikum assalaam. I am glad we got here.',
    mine: false,
    time: '9:14 PM',
  ),
  ZyraInsideMessage(
    text:
        'I would like that. Would your parents be free to meet mine this month?',
    mine: false,
    time: '9:15 PM',
  ),
];

ZyraPreviewNavigationCheckpoint _checkpoint() {
  final model = ViewRequestDraftModel(capacity: 3)..seedJourneys(2);
  return ZyraPreviewNavigationCheckpoint(
    guardian: false,
    model: model.snapshot(),
    tab: 1,
    pages: const ['journey'],
    personId: 'draft-aisha',
  );
}

Widget _page(
  _Fixture f, {
  bool conversation = false,
  bool ownOne = true,
  bool ownUnlocked = false,
  bool arabicOnly = false,
  bool showTitle = false,
}) => Material(
  type: MaterialType.transparency,
  child: ZyraOneJourneyInsidePage(
    state: f.state,
    onLeave: () {},
    onOptions: () {},
    onCompatibility: () {},
    onBio: () {},
    onMakeMain: () {},
    onInvite: () {},
    onChanged: () {},
    onSend: f.sent.add,
    ownMainName: 'Hassan',
    peerMainName: 'Y. Khan',
    ownPhoto: const AssetImage('assets/dev/one_journey_photos/seeker_self.jpg'),
    peerPhoto: const AssetImage('assets/dev/one_journey_photos/zyra2a.jpg'),
    peerOne: false,
    ownOne: ownOne,
    ownCompatibilityUnlocked: ownUnlocked,
    arabicOnly: arabicOnly,
    showTitle: showTitle,
    compatibilityScore: 79,
    ownGuardians: f.ownMain ? _ownGuardians : [_ownGuardians.last],
    peerGuardians: f.peerMain ? _peerGuardians : _peerGuardians.sublist(1),
    messages: conversation ? _conversation : const [],
    conversationSeen: conversation,
  ),
);

Future<void> _mount(
  BaselineHarness h,
  _Fixture f, {
  bool conversation = false,
  bool ownOne = true,
  bool ownUnlocked = false,
  bool arabicOnly = false,
  bool showTitle = false,
}) async {
  await h.mountPresentation(
    checkpoint: _checkpoint(),
    child: _page(
      f,
      conversation: conversation,
      ownOne: ownOne,
      ownUnlocked: ownUnlocked,
      arabicOnly: arabicOnly,
      showTitle: showTitle,
    ),
  );
  // CircleAvatar paints a DecorationImage, so the shared harness's Image
  // readiness pass does not visit it. Await every actual provider's frame.
  final avatars = find.byType(CircleAvatar).evaluate().toList();
  await h.tester.runAsync(() async {
    for (final element in avatars) {
      final provider = (element.widget as CircleAvatar).backgroundImage;
      if (provider == null) continue;
      final stream = provider.resolve(createLocalImageConfiguration(element));
      final ready = Completer<void>();
      late final ImageStreamListener listener;
      listener = ImageStreamListener(
        (frame, _) {
          expect(frame.image.width, greaterThan(0));
          expect(frame.image.height, greaterThan(0));
          frame.dispose();
          if (!ready.isCompleted) ready.complete();
        },
        onError: (Object error, StackTrace? stack) {
          if (!ready.isCompleted) ready.completeError(error, stack);
        },
      );
      stream.addListener(listener);
      try {
        await ready.future.timeout(const Duration(seconds: 10));
      } finally {
        stream.removeListener(listener);
      }
    }
  });
  await h.flush();
}

BaselineHarness _harness(
  WidgetTester tester,
  String group,
  Size size,
  double scale, {
  bool reduceMotion = true,
}) => BaselineHarness(
  tester,
  group: group,
  logicalSize: size,
  devicePixelRatio: 3,
  textScale: scale,
  safePadding: size.width == 375
      ? const EdgeInsets.only(top: 20)
      : const EdgeInsets.only(top: 59, bottom: 34),
  reduceMotion: reduceMotion,
  flatOutput: true,
  outputRoot: '$_output/screens',
  evidenceRoot: '$_output/environment',
);

Future<void> _shot(BaselineHarness h, String stem) async {
  if (!_capture) return;
  final previous = debugDisableShadows;
  try {
    debugDisableShadows = false;
    await h.prepareRasterFrame();
    final boundary = h.tester.renderObject<RenderRepaintBoundary>(
      h.key('zyra-founder-baseline-boundary'),
    );
    void repaint(RenderObject node) {
      node.markNeedsPaint();
      node.visitChildren(repaint);
    }

    repaint(boundary);
    await h.tester.pump(const Duration(milliseconds: 2600));
    await h.capture(
      'line188',
      stem,
      stem,
      'LOCK 53 presenter, legal sample-stage events',
      fileName: '$stem.png',
    );
    await line156Audit(h, stem, outputRoot: '$_output/audit');
  } finally {
    debugDisableShadows = previous;
  }
}

void _visible(WidgetTester tester, Finder finder, Size viewport) {
  expect(finder, findsOneWidget);
  final rect = tester.getRect(finder);
  expect(rect.left, greaterThanOrEqualTo(-.1));
  expect(rect.right, lessThanOrEqualTo(viewport.width + .1));
  expect(rect.top, greaterThanOrEqualTo(-.1));
  expect(rect.bottom, lessThanOrEqualTo(viewport.height + .1));
}

void _questionChrome(WidgetTester tester, Size size, String counter) {
  _visible(tester, find.byKey(const ValueKey('inside_leave')), size);
  _visible(tester, find.byKey(const ValueKey('inside_options')), size);
  _visible(tester, find.text('You are answering privately.'), size);
  _visible(tester, find.text(counter), size);
  _visible(tester, find.byKey(const ValueKey('inside_primary')), size);
}

void main() {
  setUpAll(() async {
    await baselineSetUp(evidenceRoot: '$_output/environment');
    // Existing platform font, loaded in memory only; no font is installed or
    // copied into capture output. The app uses this same iOS Arabic family.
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

  testWidgets('LINE188 all 26 locked Seeker states at 430 x 932 @3x', (
    t,
  ) async {
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final h = _harness(t, 'line188_masters', const Size(430, 932), 1);
    for (var number = 1; number <= _masters.length; number++) {
      final f = _Fixture.forMaster(number);
      await _mount(h, f, conversation: number == 23);
      if (number == 24) {
        await t.tap(find.byKey(const ValueKey('inside_who_can_read')));
        await h.flush();
        expect(find.text('Who can read this conversation'), findsOneWidget);
      }
      if (number == 11 || number == 19) {
        _questionChrome(t, const Size(430, 932), '0 / 400');
      }
      expect(t.takeException(), isNull, reason: _masters[number - 1]);
      await _shot(h, _masters[number - 1]);
      await t.pumpWidget(const SizedBox());
      f.state.dispose();
    }
  });

  for (final size in [const Size(430, 932), const Size(375, 667)]) {
    for (final scale in [1.0, 23 / 17]) {
      testWidgets('LINE188 question review chat fit ${size.width} @$scale', (
        t,
      ) async {
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        final suffix = '${size.width.toInt()}_${scale == 1 ? 'normal' : 'cap'}';
        final h = _harness(t, 'line188_fit_$suffix', size, scale);
        for (final stage in [4, 5, 6, 7]) {
          final f = _Fixture(stage);
          expect(f.state.beginQuestions(), isTrue);
          await _mount(h, f);
          for (var i = 0; i < f.state.questionCount; i++) {
            final field = find.byKey(ValueKey('inside_answer_${stage}_$i'));
            expect(field, findsOneWidget);
            await t.enterText(field, List.filled(401, 'a').join());
            await h.flush();
            expect(f.state.answers[i].runes.length, 400);
            expect(find.text('400 / 400'), findsOneWidget);
            _questionChrome(t, size, '400 / 400');
            _visible(t, field, size);
            _visible(t, find.byKey(const ValueKey('inside_primary')), size);
            // Keep the unbroken-word geometry check above. Capture ordinary
            // prose at the same limit so the text auditor can assess words.
            final prose = List.filled(
              10,
              'I value kindness, honesty and patient conversation. ',
            ).join().substring(0, 401);
            await t.enterText(field, prose.substring(0, 400));
            await h.flush();
            expect(f.state.answers[i], prose.substring(0, 400));
            _visible(t, field, size);
            await _shot(h, 'fit_stage${stage}_question${i + 1}_$suffix');
            expect(f.state.nextQuestion(), isTrue);
            await h.flush();
          }
          expect(find.text('Read yours once more.'), findsOneWidget);
          expect(find.text('Seal my answers'), findsOneWidget);
          final lastAnswer = find.byKey(
            ValueKey('inside_edit_${f.state.questionCount - 1}'),
          );
          await t.ensureVisible(lastAnswer);
          await h.flush();
          _visible(t, lastAnswer, size);
          _visible(t, find.byKey(const ValueKey('inside_primary')), size);
          await _shot(h, 'fit_stage${stage}_answer_review_$suffix');
          await t.pumpWidget(const SizedBox());
          f.state.dispose();
        }
        final review = _Fixture.forMaster(15);
        await _mount(h, review);
        expect(find.text('FAMILY REVIEW'), findsOneWidget);
        expect(find.textContaining('48 hours'), findsWidgets);
        await _shot(h, 'fit_family_review_$suffix');
        await t.pumpWidget(const SizedBox());
        review.state.dispose();

        final chat = _Fixture(8);
        await _mount(h, chat, conversation: true);
        final who = find.byKey(const ValueKey('inside_who_can_read'));
        _visible(t, who, size);
        final whoBeforeScroll = t.getRect(who);
        final scroll = find.byKey(const ValueKey('inside_conversation_scroll'));
        await t.drag(scroll, const Offset(0, -200));
        await h.flush();
        expect(
          t.getRect(who),
          whoBeforeScroll,
          reason: 'The readership line stays outside the message scroller',
        );
        _visible(t, find.byType(TextField).last, size);
        await _shot(h, 'fit_conversation_$suffix');
        await t.pumpWidget(const SizedBox());
        chat.state.dispose();
      });
    }
  }

  testWidgets('LINE188 Basic mutual reveal keeps paid areas locked', (t) async {
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final h = _harness(t, 'line188_basic_locked', const Size(430, 932), 1);
    final f = _Fixture(2);
    expect(f.state.revealCompatibility(), isTrue);
    expect(f.state.simulatePeerReveal(), isTrue);
    await _mount(h, f, ownOne: false);
    expect(find.textContaining('The 12 areas open'), findsOneWidget);
    expect(find.text('STRONGEST AREAS'), findsNothing);
    expect(find.text('Continue to Journey Bio'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    f.state.dispose();
  });

  testWidgets('LINE188 private Unlock never supplies reveal consent', (
    t,
  ) async {
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final h = _harness(t, 'line188_prior_unlock', const Size(430, 932), 1);
    final f = _Fixture(2);
    await _mount(h, f, ownOne: false, ownUnlocked: true);
    expect(find.text('STRONGEST AREAS'), findsOneWidget);
    expect(find.textContaining('Your Unlock lets you see it'), findsOneWidget);
    expect(f.state.compatibilityChosen, isFalse);
    expect(f.state.peerCompatibilityChosen, isFalse);
    expect(f.state.continueStage(), isFalse);
    await t.tap(find.byKey(const ValueKey('inside_primary')));
    await h.flush();
    expect(f.state.compatibilityChosen, isTrue);
    expect(f.state.peerCompatibilityChosen, isFalse);
    expect(f.state.stageReady, isFalse);
    expect(find.text('Waiting for Aisha'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    f.state.dispose();
  });

  testWidgets('LINE188 Arabic Salam omits Latin transliteration', (t) async {
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final h = _harness(t, 'line188_arabic_salam', const Size(430, 932), 1);
    final f = _Fixture(1);
    await _mount(h, f, arabicOnly: true);
    expect(find.text('السلام عليكم ورحمة الله وبركاته'), findsOneWidget);
    expect(find.textContaining('Assalamu alaikum'), findsNothing);
    expect(find.textContaining('Wa alaikum assalam'), findsNothing);
    expect(find.text('Send Salam'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    f.state.dispose();
  });

  testWidgets('LINE188 first title respects Reduced Motion and fades away', (
    t,
  ) async {
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    for (final reduced in [true, false]) {
      final h = _harness(
        t,
        'line188_title_$reduced',
        const Size(430, 932),
        1,
        reduceMotion: reduced,
      );
      final f = _Fixture(1);
      await _mount(h, f, showTitle: true);
      expect(
        find.text('Your Journey with Aisha'),
        reduced ? findsNothing : findsOneWidget,
      );
      await t.pump(const Duration(seconds: 4));
      await h.flush();
      expect(find.text('Your Journey with Aisha'), findsNothing);
      expect(find.text('Begin with Salam.'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      f.state.dispose();
    }
  });
}
