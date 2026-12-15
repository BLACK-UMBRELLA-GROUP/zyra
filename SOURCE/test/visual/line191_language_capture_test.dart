// Focused LOCK54 presenters/three named RTL pages only. Never a whole-app gate.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as raster;
import 'package:zyra/dev/zyra_app_language.dart';
import 'package:zyra/dev/zyra_language_controller.dart';
import 'package:zyra/dev/zyra_language_page.dart';
import 'package:zyra/dev/zyra_one_journey_account_presentation.dart';
import 'package:zyra/dev/zyra_one_journey_inside_page.dart';
import 'package:zyra/dev/zyra_one_journey_inside_state.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/theme/zyra_colors.dart';
import '../zyra_language_presenters_test.dart' show LanguageTranslationFixture;
import 'baseline_capture_support.dart';
import 'line189_guardian_journey_capture_test.dart' as guardian_reference;

const capture = bool.fromEnvironment('ZYRA_LINE191_CAPTURE');
const out = 'build/line191-translation-rtl/ui';
const masterRoot = '../PRODUCT/APPROVED/LANGUAGES/MASTERS';
const regional = ZyraPhoneRegionFormat(Locale('en', 'GB'));
const arabicOriginal =
    'يسعدني ذلك. اقترح والدي بعد صلاة الجمعة الأسبوع القادم.';
const seekerOriginal = 'تمام. سأسأل أمي الليلة إن شاء الله.';

class _ChoiceStore extends ZyraAppLanguageStore {
  _ChoiceStore(this.choice);
  ZyraLanguageChoice choice;
  @override
  Future<ZyraLanguageChoice> read() async => choice;
  @override
  Future<bool> write(ZyraLanguageChoice value) async {
    choice = value;
    return true;
  }
}

class LanguageCaptureTranslation extends LanguageTranslationFixture {
  @override
  Future<String?> detect(String text) async =>
      [arabicOriginal, seekerOriginal].contains(text) ? 'ar' : 'en';
  @override
  Future<String> translate(
    String text,
    ZyraAppLanguage source,
    ZyraAppLanguage target,
  ) async {
    if (failure != null) throw PlatformException(code: failure!);
    return 'I would like that. My father suggested after Jumu’ah next week.';
  }
}

final controllers = <ZyraAppLanguage, ZyraLanguageController>{};
late ZyraLanguageController phoneEnglish, phoneArabic;
ZyraPreviewNavigationCheckpoint checkpoint() => ZyraPreviewNavigationCheckpoint(
  guardian: false,
  model: (ViewRequestDraftModel(capacity: 3)..seedJourneys(2)).snapshot(),
  tab: 2,
  pages: const ['settings'],
);
Widget host(
  ZyraLanguageController c,
  Widget child,
  LanguageCaptureTranslation service,
) => ZyraLanguageHost(
  controller: c,
  translation: service,
  region: regional,
  canAct: () => true,
  child: child,
);
Widget languagePage(
  ZyraLanguageController c,
  LanguageCaptureTranslation service,
) => host(
  c,
  ZyraLanguagePage(
    controller: c,
    translation: service,
    region: regional,
    canAct: () => true,
    onFailure: () => fail('Unexpected Language fixture error'),
  ),
  service,
);
ZyraConceptAccountData accountData(bool guardian) => ZyraConceptAccountData(
  guardian: guardian,
  name: guardian ? 'Hassan Khan' : 'Adam Khan',
  age: guardian ? '54' : '30',
  gender: 'Male',
  location: 'London',
  membership: guardian ? 'Guardian One' : 'Seeker One',
  isOne: true,
  relationship: 'Father',
  linkedSeekers: '2',
  guardianCount: '2',
  signedInWith: 'Apple',
  backgroundLabel: 'Current',
  hapticLabel: 'Current',
  gold: false,
);
Widget settings(
  ZyraLanguageController c,
  LanguageCaptureTranslation service, {
  bool guardian = false,
}) => host(
  c,
  ZyraConceptSettingsPresentation(
    data: accountData(guardian),
    showBackButton: false,
    onAction: (_) {},
    onBack: () {},
    onLanguage: () {},
  ),
  service,
);
Widget conversation(
  LanguageCaptureTranslation service, {
  required bool guardian,
}) {
  final state = ZyraJourneyInsideState(
    peerId: guardian ? 'draft-sara' : 'draft-aisha',
    peerName: guardian ? 'Sara' : 'Aisha',
    canAct: () => true,
    hasOwnMainGuardian: () => true,
    hasPeerMainGuardian: () => true,
    initialStage: 8,
    role: () => guardian
        ? ZyraJourneyInsideRole.mainGuardian
        : ZyraJourneyInsideRole.seeker,
  );
  final who = guardian ? 'Sara' : 'Aisha';
  return host(
    phoneEnglish,
    Material(
      type: MaterialType.transparency,
      child: ZyraOneJourneyInsidePage(
        state: state,
        guardian: guardian,
        guardianMain: guardian,
        guardianChat: true,
        ownName: 'Adam',
        ownMainName: 'Hassan',
        peerMainName: 'Y. Khan',
        canInteract: () => true,
        onLeave: () {},
        onOptions: () {},
        onCompatibility: () {},
        onBio: () {},
        onMakeMain: () {},
        onInvite: () {},
        onChanged: () {},
        onSend: (_) {},
        ownPhoto: const AssetImage(
          'assets/dev/one_journey_photos/seeker_self.jpg',
        ),
        peerPhoto: const AssetImage('assets/dev/one_journey_photos/zyra2a.jpg'),
        ownGuardians: const [
          ZyraInsideGuardian(
            name: 'Hassan',
            relationship: 'Father',
            isMain: true,
          ),
        ],
        peerGuardians: const [
          ZyraInsideGuardian(
            name: 'Y. Khan',
            relationship: 'Father',
            isMain: true,
          ),
        ],
        messages: [
          ZyraInsideMessage(
            text:
                'Assalaamu alaikum, $who. I am really glad our families feel good about this.',
            mine: true,
            time: '9:12 PM',
            author: 'Adam',
          ),
          ZyraInsideMessage(
            text: 'Wa alaikum assalaam. I am glad we got here.',
            mine: false,
            time: '9:14 PM',
            author: who,
          ),
          ZyraInsideMessage(
            text:
                'Would your parents like to meet mine one evening this month?',
            mine: true,
            time: '9:15 PM',
            author: 'Adam',
          ),
          ZyraInsideMessage(
            text: guardian ? arabicOriginal : seekerOriginal,
            mine: false,
            time: '9:18 PM',
            author: who,
          ),
        ],
        conversationSeen: true,
      ),
    ),
    service,
  );
}

BaselineHarness harness(
  WidgetTester t,
  String group, {
  Size size = const Size(430, 932),
  double scale = 1,
}) => BaselineHarness(
  t,
  group: group,
  logicalSize: size,
  devicePixelRatio: 3,
  textScale: scale,
  safePadding: size.width == 375
      ? const EdgeInsets.only(top: 20)
      : const EdgeInsets.only(top: 59, bottom: 34),
  reduceMotion: true,
  flatOutput: true,
  outputRoot: '$out/screens',
  evidenceRoot: '$out/environment',
);
Future<void> shot(
  BaselineHarness h,
  String stem, {
  String? master,
  String? difference,
}) async {
  expect(h.tester.takeException(), isNull, reason: stem);
  if (!capture) return;
  final before = debugDisableShadows;
  try {
    debugDisableShadows = false;
    await h.prepareRasterFrame();
    final boundary = h.tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('zyra-founder-baseline-boundary')),
    );
    void repaint(RenderObject node) {
      node.markNeedsPaint();
      node.visitChildren(repaint);
    }

    repaint(boundary);
    await h.tester.pump(const Duration(milliseconds: 2600));
    await h.capture(
      'line191',
      stem,
      stem,
      'LOCK54 focused fixture; no MLKit model/native execution',
      fileName: '$stem.png',
    );
    if (master != null) {
      await h.tester.runAsync(() async {
        final source = Directory(masterRoot)
            .listSync()
            .whereType<File>()
            .singleWhere(
              (f) => f.path.split('/').last.startsWith('${master}_'),
            );
        final expected = raster.decodePng(await source.readAsBytes())!,
            actual = raster.decodePng(
              await File('$out/screens/$stem.png').readAsBytes(),
            )!;
        final pair = raster.Image(
          width: expected.width + actual.width,
          height: expected.height > actual.height
              ? expected.height
              : actual.height,
        );
        raster.compositeImage(pair, expected);
        raster.compositeImage(pair, actual, dstX: expected.width);
        await Directory('$out/comparisons').create(recursive: true);
        await File(
          '$out/comparisons/${master}_left_master_right_fixture.png',
        ).writeAsBytes(raster.encodePng(pair));
        await File('$out/comparisons/$master.json').writeAsString(
          jsonEncode({
            'master': source.path,
            'capture': '$stem.png',
            'comparison': 'left master / right fixture',
            'difference': difference,
            'visualVerdict':
                'Manual comparison required; see dated VISUAL_REVIEW.json; no pixel-match claim',
            'nativeTranslationProof': false,
            'provesWholeLanguagesLine': false,
          }),
        );
      });
    }
  } finally {
    debugDisableShadows = before;
  }
}

// Record the last visible line too when a short viewport crops a card.
Future<void> _captureScrollEnd(
  WidgetTester tester,
  BaselineHarness h,
  String stem,
) async {
  if (!capture) return;
  final positions = tester
      .stateList<ScrollableState>(find.byType(Scrollable))
      .map((state) => state.position)
      .where((p) => p.axis == Axis.vertical && p.maxScrollExtent > 0)
      .toList();
  if (positions.isEmpty) return;
  final original = [for (final position in positions) position.pixels];
  for (final position in positions) {
    position.jumpTo(position.maxScrollExtent);
  }
  await tester.pumpAndSettle();
  for (final position in positions) {
    expect(position.extentAfter, closeTo(0, .1), reason: stem);
  }
  await shot(h, '${stem}_end');
  for (final (i, position) in positions.indexed) {
    position.jumpTo(original[i]);
  }
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await baselineSetUp(evidenceRoot: null, useSystemSymbolFont: false);
    if (Platform.isMacOS) {
      for (final entry in {
        'Geeza Pro': '/System/Library/Fonts/GeezaPro.ttc',
        'Noto Nastaliq Urdu': '/System/Library/Fonts/NotoNastaliq.ttc',
        'Kohinoor Bangla': '/System/Library/Fonts/KohinoorBangla.ttc',
        'Kohinoor Devanagari': '/System/Library/Fonts/Kohinoor.ttc',
        'Arial': '/System/Library/Fonts/Supplemental/Arial.ttf',
      }.entries) {
        final loader = FontLoader(entry.key)
          ..addFont(File(entry.value).readAsBytes().then(ByteData.sublistView));
        await loader.load();
      }
    }
    for (final language in ZyraAppLanguage.values) {
      controllers[language] = await ZyraLanguageController.load(
        store: _ChoiceStore(ZyraLanguageChoice.choose(language)),
        preferredPhoneLanguages: const [Locale('en', 'GB')],
      );
    }
    phoneEnglish = await ZyraLanguageController.load(
      store: _ChoiceStore(const ZyraLanguageChoice.followPhone()),
      preferredPhoneLanguages: const [Locale('en', 'GB')],
    );
    phoneArabic = await ZyraLanguageController.load(
      store: _ChoiceStore(const ZyraLanguageChoice.followPhone()),
      preferredPhoneLanguages: const [Locale('ar')],
    );
  });
  tearDownAll(() async {
    for (final c in [...controllers.values, phoneEnglish, phoneArabic]) {
      c.dispose();
    }
    await baselineTearDown();
  });
  testWidgets(
    'LOCK54 Language page renders all24 languages without layout exceptions at both sizes and Larger Text',
    (t) async {
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      for (final size in [const Size(430, 932), const Size(375, 667)]) {
        for (final scale in [1.0, 23 / 17]) {
          for (final entry in controllers.entries) {
            final h = harness(t, 'language_fit', size: size, scale: scale);
            await h.mountPresentation(
              checkpoint: checkpoint(),
              backdrop: BoxDecoration(gradient: ZyraColors.brandGradient),
              child: languagePage(entry.value, LanguageCaptureTranslation()),
            );
            await t.pumpAndSettle();
            expect(
              find.byKey(const ValueKey('language_title')),
              findsOneWidget,
            );
            expect(
              t.takeException(),
              isNull,
              reason: '${entry.key.code}/$size/$scale',
            );
            if ([
              ZyraAppLanguage.arabic,
              ZyraAppLanguage.urdu,
              ZyraAppLanguage.persian,
              ZyraAppLanguage.pashto,
              ZyraAppLanguage.turkish,
            ].contains(entry.key)) {
              await shot(
                h,
                'language_${entry.key.code}_${size.width.toInt()}_${scale == 1 ? 'normal' : 'large'}',
              );
            }
          }
        }
      }
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
  testWidgets(
    'real shell Language removal confirms through observed owned modal route',
    (t) async {
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final engine = LanguageCaptureTranslation()
        ..packs = {ZyraAppLanguage.arabic};
      final observer = ZyraPreviewRouteObserver();
      final h = harness(t, 'language_owned_modal');
      await h.mount(
        checkpoint: checkpoint(),
        navigatorObservers: [observer],
        shellWrapper: (shell) => host(phoneEnglish, shell, engine),
      );
      final row = find.byKey(const ValueKey('concept_settings_language'));
      await t.ensureVisible(row);
      await t.tap(row);
      await t.pumpAndSettle();
      expect(find.byType(ZyraLanguagePage), findsOneWidget);
      await t.ensureVisible(find.byKey(const ValueKey('language_remove_ar')));
      await t.tap(find.byKey(const ValueKey('language_remove_ar')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(ZyraLanguageRemoval.secondaryKey));
      await t.pumpAndSettle();
      expect(engine.packs, contains(ZyraAppLanguage.arabic));
      await t.tap(find.byKey(const ValueKey('language_remove_ar')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(ZyraLanguageRemoval.primaryKey));
      await t.pumpAndSettle();
      expect(engine.packs, isEmpty);
      expect(engine.calls.where((x) => x == 'remove:ar'), hasLength(1));
      expect(find.text('Arabic removed. About 30 MB freed.'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      observer.dispose();
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
  testWidgets(
    'LOCK54 named Language/removal and Translate states at430x932',
    (t) async {
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final h = harness(t, 'language_masters');
      for (final state in [
        ('lg01', settings(phoneEnglish, LanguageCaptureTranslation())),
        ('lg02', languagePage(phoneEnglish, LanguageCaptureTranslation())),
        (
          'lg03',
          languagePage(
            controllers[ZyraAppLanguage.turkish]!,
            LanguageCaptureTranslation(),
          ),
        ),
        ('lg04', languagePage(phoneArabic, LanguageCaptureTranslation())),
        ('lg05', settings(phoneArabic, LanguageCaptureTranslation())),
        (
          'lg10',
          languagePage(
            phoneEnglish,
            LanguageCaptureTranslation()
              ..packs = {ZyraAppLanguage.arabic, ZyraAppLanguage.urdu},
          ),
        ),
      ]) {
        await h.mountPresentation(
          checkpoint: checkpoint(),
          backdrop: BoxDecoration(gradient: ZyraColors.brandGradient),
          child: state.$2,
        );
        await t.pumpAndSettle();
        await shot(
          h,
          state.$1,
          master: state.$1,
          difference: state.$1 == 'lg05'
              ? 'Expected spec difference: Settings labels start at the right, values and arrows to their left; master keeps LTR rows'
              : null,
        );
        if (state.$1 == 'lg10') {
          await t.ensureVisible(
            find.byKey(const ValueKey('language_remove_ar')),
          );
          await t.tap(find.byKey(const ValueKey('language_remove_ar')));
          await t.pumpAndSettle();
          await shot(h, 'lg11', master: 'lg11');
          await t.tap(find.byKey(const ValueKey('language_remove_keep')));
          await t.pumpAndSettle();
        }
      }
      await h.mount(
        guardian: true,
        checkpoint: guardian_reference.checkpoint(),
        shellWrapper: (shell) =>
            host(phoneArabic, shell, LanguageCaptureTranslation()),
      );
      await shot(
        h,
        'lg06',
        master: 'lg06',
        difference:
            'Current LOCK53 card; expected spec difference: RTL tiles start at the right and all app words are translated, including the master starter English words',
      );
      for (final name in ['lg07', 'lg08', 'lg09', 'lg12', 'lg13', 'lg14']) {
        final service = LanguageCaptureTranslation();
        if (name == 'lg08') service.preparation = Completer<void>();
        if (['lg09', 'lg14'].contains(name)) {
          service.packs = {ZyraAppLanguage.arabic};
        }
        service.failure = switch (name) {
          'lg12' => 'offline',
          'lg13' => 'download_stopped',
          'lg14' => 'translation_failed',
          _ => null,
        };
        await h.mountPresentation(
          checkpoint: checkpoint(),
          backdrop: BoxDecoration(gradient: ZyraColors.brandGradient),
          child: conversation(
            service,
            guardian: !['lg12', 'lg13', 'lg14'].contains(name),
          ),
        );
        await t.pumpAndSettle();
        await t.ensureVisible(find.byKey(const ValueKey('translation_start')));
        if (name != 'lg07') {
          await t.tap(find.byKey(const ValueKey('translation_start')));
          await t.pumpAndSettle();
        }
        await shot(
          h,
          '${name}_fixture',
          master: name,
          difference:
              'Current LOCK53 presenter; on-device status/result is an explicit fixture, not MLKit proof',
        );
        if (name == 'lg08') {
          await t.pumpWidget(const SizedBox());
          service.preparation!.complete();
          await t.pumpAndSettle();
        }
      }
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
  testWidgets(
    'LOCK54 three named RTL surfaces in Arabic and Urdu at both sizes and Larger Text',
    (t) async {
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      for (final language in [ZyraAppLanguage.arabic, ZyraAppLanguage.urdu]) {
        for (final size in [const Size(430, 932), const Size(375, 667)]) {
          for (final scale in [1.0, 23 / 17]) {
            final h = harness(t, 'rtl_named', size: size, scale: scale);
            final c = controllers[language]!,
                service = LanguageCaptureTranslation();
            for (final page in ['my_zyra', 'profiles']) {
              await h.mount(
                tab: page == 'my_zyra' ? 2 : 0,
                receivedRequest: false,
                shellWrapper: (shell) => host(c, shell, service),
              );
              await shot(
                h,
                '${page}_${language.code}_${size.width.toInt()}_${scale == 1 ? 'normal' : 'large'}',
                difference:
                    'Focused current-source RTL/text-fit fixture; manual review recorded separately; no native or whole-app render claim',
              );

              await _captureScrollEnd(
                t,
                h,
                '${page}_${language.code}_${size.width.toInt()}_${scale == 1 ? 'normal' : 'large'}',
              );
            }
            final state = ZyraJourneyInsideState(
              peerId: 'draft-sara',
              peerName: 'Sara',
              canAct: () => true,
              hasOwnMainGuardian: () => true,
              hasPeerMainGuardian: () => true,
            );
            await h.mountPresentation(
              checkpoint: checkpoint(),
              backdrop: BoxDecoration(gradient: ZyraColors.brandGradient),
              child: host(
                c,
                Material(
                  type: MaterialType.transparency,
                  child: ZyraOneJourneyInsidePage(
                    state: state,
                    arabicOnly: c.language == ZyraAppLanguage.arabic,
                    onLeave: () {},
                    onOptions: () {},
                    onCompatibility: () {},
                    onBio: () {},
                    onMakeMain: () {},
                    onInvite: () {},
                    onChanged: () {},
                    onSend: (_) {},
                    ownPhoto: const AssetImage(
                      'assets/dev/one_journey_photos/seeker_self.jpg',
                    ),
                    peerPhoto: const AssetImage(
                      'assets/dev/one_journey_photos/zyra2a.jpg',
                    ),
                  ),
                ),
                service,
              ),
            );
            await shot(
              h,
              'journey_scene_${language.code}_${size.width.toInt()}_${scale == 1 ? 'normal' : 'large'}',
              difference:
                  'Focused current-source RTL/text-fit fixture; manual review recorded separately; no native or whole-app render claim',
            );

            await _captureScrollEnd(
              t,
              h,
              'journey_scene_${language.code}_${size.width.toInt()}_${scale == 1 ? 'normal' : 'large'}',
            );
            state.dispose();
          }
        }
      }
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
