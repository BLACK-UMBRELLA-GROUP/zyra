import 'package:zyra/dev/zyra_full_profile_preview.dart';
// Focused LOCK54 follow-up fixtures. No native/model/network execution.
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_app_language.dart';
import 'package:zyra/dev/zyra_language_catalog.dart';
import 'package:zyra/dev/zyra_language_controller.dart';
import 'package:zyra/dev/zyra_one_journey_inside_page.dart';
import 'package:zyra/dev/zyra_one_journey_inside_state.dart';
import 'package:zyra/dev/zyra_circle_topics_presentation.dart';
import 'package:zyra/models/seeker_profile.dart';
import 'package:zyra/theme/zyra_colors.dart';
import 'package:zyra/widgets/zyra_profile_details_page.dart';
import 'package:zyra/widgets/zyra_profile_name_block.dart';
import 'baseline_capture_support.dart';
import 'line191_language_capture_test.dart' as base;

class _Store extends ZyraAppLanguageStore {
  _Store(this.choice);
  final ZyraLanguageChoice choice;
  @override
  Future<ZyraLanguageChoice> read() async => choice;
  @override
  Future<bool> write(ZyraLanguageChoice choice) async => true;
}

final _controllers = <ZyraAppLanguage, ZyraLanguageController>{};
const _small = Size(375, 667);
const _maximum = 23 / 17;

ZyraOneJourneyInsidePage _scene(ZyraJourneyInsideState state) =>
    ZyraOneJourneyInsidePage(
      state: state,
      showTitle: false,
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
    );
ZyraJourneyInsideState _state(int stage) => ZyraJourneyInsideState(
  peerId: 'draft-sara',
  peerName: 'Sara',
  initialStage: stage,
  canAct: () => true,
  hasOwnMainGuardian: () => true,
  hasPeerMainGuardian: () => true,
);

Widget _circle(TextEditingController composer, ScrollController scroll) =>
    ZyraCircleTopicsPresentation(
      sourceCopy: true,
      viewerIsSeeker: true,
      guardianBasic: false,
      loading: false,
      available: true,
      pastSelected: false,
      showPast: false,
      mainUnread: 0,
      mainMuted: false,
      unreadDividerId: null,
      canCompose: true,
      senderId: 'fixture-self',
      seekerName: 'Adam',
      current: const [],
      past: const [],
      selected: null,
      messages: const [],
      now: DateTime(2026, 12, 6),
      scrollController: scroll,
      composer: composer,
      sending: false,
      onMenu: () {},
      onSend: () {},
      onAll: () {},
      onPast: () {},
      onAllPast: () {},
      onViewJourney: () {},
      onMembership: () {},
      onRetry: () {},
      onTopic: (_) {},
      onReport: (_) {},
      bind: (_, callback) => callback,
    );

Future<void> _assertEditable(
  WidgetTester t,
  Finder field,
  String original,
  ZyraAppLanguage language,
) async {
  await t.showKeyboard(field);
  await t.enterText(field, original);
  await t.pumpAndSettle();
  final finder = find.descendant(
    of: field,
    matching: find.byType(EditableText),
  );
  final editable = t.widget<EditableText>(finder);
  expect(editable.controller.text, original);
  expect(editable.style.fontSize, 14);
  expect(editable.strutStyle.forceStrutHeight, isNot(isTrue));
  expect(editable.strutStyle.height, 0); // Framework StrutStyle.disabled.
  if (language == ZyraAppLanguage.urdu) expect(editable.style.height, 2.5);
  final render = t.state<EditableTextState>(finder).renderEditable;
  final line = TextPainter(
    text: TextSpan(text: original, style: editable.style),
    textDirection: render.textDirection,
    textScaler: render.textScaler,
    strutStyle: editable.strutStyle,
  )..layout(maxWidth: render.size.width);
  expect(
    render.size.height + 1,
    greaterThanOrEqualTo(line.computeLineMetrics().first.height),
  );
  line.dispose();
  final global = render.localToGlobal(Offset.zero) & render.size;
  final keyboardTop =
      (t.view.physicalSize.height - t.view.viewInsets.bottom) /
      t.view.devicePixelRatio;
  expect(global.bottom, lessThanOrEqualTo(keyboardTop + 1));
  expect(global.top, greaterThanOrEqualTo(0));
  expect(t.takeException(), isNull);
}

void main() {
  setUpAll(() async {
    await baselineSetUp(evidenceRoot: null, useSystemSymbolFont: false);
    if (Platform.isMacOS) {
      for (final entry in {
        'Geeza Pro': '/System/Library/Fonts/GeezaPro.ttc',
        'Noto Nastaliq Urdu': '/System/Library/Fonts/NotoNastaliq.ttc',
        'Arial': '/System/Library/Fonts/Supplemental/Arial.ttf',
      }.entries) {
        final loader = FontLoader(entry.key)
          ..addFont(File(entry.value).readAsBytes().then(ByteData.sublistView));
        await loader.load();
      }
    }
    for (final language in [
      ZyraAppLanguage.arabic,
      ZyraAppLanguage.urdu,
      ZyraAppLanguage.persian,
      ZyraAppLanguage.pashto,
      ZyraAppLanguage.turkish,
    ]) {
      _controllers[language] = await ZyraLanguageController.load(
        store: _Store(ZyraLanguageChoice.choose(language)),
        preferredPhoneLanguages: const [Locale('en', 'GB')],
      );
    }
  });
  tearDownAll(() async {
    for (final c in _controllers.values) {
      c.dispose();
    }
    await baselineTearDown();
  });

  testWidgets(
    'LOCK54 representative FA PS LTR actual named surfaces at375 maximum',
    (t) async {
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      for (final language in [
        ZyraAppLanguage.persian,
        ZyraAppLanguage.pashto,
        ZyraAppLanguage.turkish,
      ]) {
        final c = _controllers[language]!,
            service = base.LanguageCaptureTranslation();
        final h = base.harness(
          t,
          'rtl_representative',
          size: _small,
          scale: _maximum,
        );
        for (final page in ['my_zyra', 'profiles']) {
          await h.mount(
            tab: page == 'my_zyra' ? 2 : 0,
            receivedRequest: false,
            shellWrapper: (shell) => base.host(c, shell, service),
          );
          await base.shot(h, '${page}_${language.code}_375_large');
        }
        final state = _state(1);
        await h.mountPresentation(
          checkpoint: base.checkpoint(),
          backdrop: BoxDecoration(gradient: ZyraColors.brandGradient),
          child: base.host(
            c,
            Scaffold(backgroundColor: Colors.transparent, body: _scene(state)),
            service,
          ),
        );
        await base.shot(h, 'journey_scene_${language.code}_375_large');
        await t.pumpWidget(const SizedBox());
        state.dispose();
      }
    },
    timeout: const Timeout(Duration(minutes: 4)),
  );

  testWidgets(
    'LOCK54 Urdu nested Language list and downloaded controls remain reachable at375 maximum',
    (t) async {
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final c = _controllers[ZyraAppLanguage.urdu]!;
      final service = base.LanguageCaptureTranslation()
        ..packs = {ZyraAppLanguage.arabic, ZyraAppLanguage.urdu};
      final h = base.harness(
        t,
        'language_nested_scroll',
        size: _small,
        scale: _maximum,
      );
      await h.mountPresentation(
        checkpoint: base.checkpoint(),
        backdrop: BoxDecoration(gradient: ZyraColors.brandGradient),
        child: base.languagePage(c, service),
      );
      final list = find.byKey(const ValueKey('language_choices'));
      final listScroll = find
          .descendant(of: list, matching: find.byType(Scrollable))
          .first;
      final last = find.byKey(
        ValueKey('language_${ZyraAppLanguage.values.last.code}'),
      );
      await t.scrollUntilVisible(
        last,
        120,
        scrollable: listScroll,
        maxScrolls: 60,
      );
      expect(last.hitTestable(), findsOneWidget);
      for (final code in ['ar', 'ur']) {
        final remove = find.byKey(ValueKey('language_remove_$code'));
        await t.ensureVisible(remove);
        await t.pumpAndSettle();
        expect(remove.hitTestable(), findsOneWidget);
      }
      final note = find.textContaining(
        c.text(
          ZyraLanguageCopy.note,
          arguments: {'0': base.regional.number(30)},
        ),
      );
      await t.ensureVisible(note);
      await t.pumpAndSettle();
      expect(t.getRect(note).top, greaterThanOrEqualTo(0));
      expect(t.getRect(note).bottom, lessThanOrEqualTo(_small.height));
      expect(
        service.packs,
        containsAll([ZyraAppLanguage.arabic, ZyraAppLanguage.urdu]),
      );
      expect(t.takeException(), isNull);
      await base.shot(h, 'language_ur_375_large_bottom');
    },
  );

  testWidgets(
    'LOCK54 original long member names keep whole words and point sizes at375 maximum',
    (t) async {
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      for (final language in [ZyraAppLanguage.arabic, ZyraAppLanguage.urdu]) {
        final c = _controllers[language]!,
            service = base.LanguageCaptureTranslation();
        final h = base.harness(
          t,
          'long_original_names',
          size: _small,
          scale: _maximum,
        );
        final originalFirst = language == ZyraAppLanguage.urdu
            ? 'محمد عبد الرحمن ابن عبد الله أمين'
            : 'Language Muhammad Abdul Rahman Ibn Abdullah';
        final person = SeekerProfile(
          id: 'long-original-name',
          firstName: originalFirst,
          surnameLine: 'Settings Abdul Malik Khan',
          age: 27,
          city: 'بغداد 27',
          publicNationality: 'Remove',
          publicEthnicity: 'Keep',
          photos: ['assets/dev/one_journey_photos/zyra2a.jpg'],
          gender: 'woman',
        );
        await h.mountPresentation(
          checkpoint: base.checkpoint(),
          backdrop: BoxDecoration(gradient: ZyraColors.brandGradient),
          child: base.host(
            c,
            Scaffold(
              backgroundColor: Colors.transparent,
              body: ColoredBox(
                color: const Color(0xff3e2e1e),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ZyraProfileNameBlock(profile: person),
                ),
              ),
            ),
            service,
          ),
        );
        final fitted = find.byType(ZyraFittedProfileFirstName);
        final name = t.widget<Text>(
          find.descendant(of: fitted, matching: find.byType(Text)),
        );
        expect(name.style!.fontSize, 28);
        expect(name.maxLines, isNull);
        expect(name.overflow, TextOverflow.visible);
        expect(
          name.textDirection,
          language == ZyraAppLanguage.urdu
              ? TextDirection.rtl
              : TextDirection.ltr,
        );
        expect(name.data!.replaceAll('\n', ' '), person.firstName);
        expect(
          name.semanticsLabel,
          '${person.firstName} ${person.surnameLine}',
        );
        final meta = t.widget<Text>(find.text('27 · بغداد 27'));
        expect(meta.textDirection, TextDirection.rtl);
        expect(meta.maxLines, isNull);
        final surname = t.widget<Text>(find.text(person.surnameLine!));
        expect(surname.style!.fontSize, 20);
        expect(surname.maxLines, isNull);
        expect(surname.overflow, TextOverflow.visible);
        final render = t.renderObject<RenderParagraph>(
          find.descendant(of: fitted, matching: find.byType(RichText)),
        );
        for (final word in RegExp(r'\S+').allMatches(name.data!)) {
          final boxes = render.getBoxesForSelection(
            TextSelection(baseOffset: word.start, extentOffset: word.end),
          );
          expect(boxes, isNotEmpty);
          expect(
            boxes.every((box) => (box.top - boxes.first.top).abs() < .01),
            isTrue,
            reason: 'A stored word must stay on one line: ${word.group(0)}',
          );
        }
        await base.shot(h, 'long_name_${language.code}_375_large');
        await h.mountPresentation(
          checkpoint: base.checkpoint(),
          backdrop: BoxDecoration(gradient: ZyraColors.brandGradient),
          child: base.host(
            c,
            Scaffold(
              backgroundColor: Colors.transparent,
              body: ZyraProfileDetailsPage(
                profile: person,
                showCompatibility: false,
              ),
            ),
            service,
          ),
        );
        expect(person.firstName, originalFirst);
        expect(person.surnameLine, 'Settings Abdul Malik Khan');
        expect(person.city, 'بغداد 27');
        expect(find.text('Remove'), findsOneWidget);
        expect(find.text('Keep'), findsOneWidget);
        expect(t.takeException(), isNull);
        await base.shot(h, 'long_profile_${language.code}_375_large');
      }
      // The separately retained old app keeps LOCK33 shrink/ellipsis defaults.
      final h = base.harness(
        t,
        'old_name_defaults',
        size: _small,
        scale: _maximum,
      );
      const original = SeekerProfile(
        id: 'old-name-defaults',
        firstName: 'Language Muhammad Abdul Rahman Ibn Abdullah',
        surnameLine: 'Settings',
        age: 27,
        city: 'London',
        photos: [],
        gender: 'woman',
      );
      await h.mountPresentation(
        checkpoint: base.checkpoint(),
        backdrop: BoxDecoration(gradient: ZyraColors.brandGradient),
        child: const Scaffold(
          backgroundColor: Colors.transparent,
          body: SingleChildScrollView(
            child: ZyraProfileNameBlock(profile: original),
          ),
        ),
      );
      final outside = t.widget<Text>(
        find.descendant(
          of: find.byType(ZyraFittedProfileFirstName),
          matching: find.byType(Text),
        ),
      );
      expect(outside.maxLines, 1);
      expect(outside.overflow, TextOverflow.ellipsis);
      expect(outside.textDirection, isNull);
      expect(outside.style!.fontSize, lessThan(28));
      expect(outside.style!.fontSize, greaterThanOrEqualTo(28 * .75));
    },
  );

  testWidgets(
    'LOCK54 actual Journey and Circle composers fit simulated375 keyboard at maximum',
    (t) async {
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetViewInsets);
      for (final language in [ZyraAppLanguage.arabic, ZyraAppLanguage.urdu]) {
        final c = _controllers[language]!,
            service = base.LanguageCaptureTranslation();
        final draft = language == ZyraAppLanguage.urdu
            ? 'میری اپنی تحریر ہے'
            : 'هذه كلماتي الخاصة';
        final h = base.harness(
          t,
          'keyboard_glyph_fit',
          size: _small,
          scale: _maximum,
        );
        t.view.viewInsets = FakeViewPadding(bottom: 300 * 3);
        final state = _state(8);
        await h.mountPresentation(
          checkpoint: base.checkpoint(),
          backdrop: BoxDecoration(gradient: ZyraColors.brandGradient),
          child: base.host(
            c,
            Scaffold(backgroundColor: Colors.transparent, body: _scene(state)),
            service,
          ),
        );
        final field = find.byKey(const ValueKey('inside_message'));
        await _assertEditable(t, field, draft, language);
        await base.shot(
          h,
          'journey_keyboard_${language.code}_375_large',
          difference:
              'Simulated300pt keyboard inset; no native keyboard/model proof',
        );
        // A Latin draft restores the existing strut and size without a blanket
        // Nastaliq line box; switching scripts never rewrites the controller.
        await t.enterText(field, 'Language Settings 27');
        await t.pumpAndSettle();
        final latin = t.widget<EditableText>(
          find.descendant(of: field, matching: find.byType(EditableText)),
        );
        expect(latin.style.fontSize, 14);
        expect(latin.strutStyle.forceStrutHeight, isTrue);
        expect(latin.controller.text, 'Language Settings 27');
        await t.pumpWidget(const SizedBox());
        state.dispose();
        final composer = TextEditingController(), scroll = ScrollController();
        await h.mountPresentation(
          checkpoint: base.checkpoint(),
          backdrop: BoxDecoration(gradient: ZyraColors.brandGradient),
          child: base.host(
            c,
            Scaffold(
              backgroundColor: Colors.transparent,
              body: SafeArea(bottom: false, child: _circle(composer, scroll)),
            ),
            service,
          ),
        );
        final circle = find.byKey(const ValueKey('circle_topics_composer'));
        await _assertEditable(t, circle, draft, language);
        expect(composer.text, draft);
        await base.shot(
          h,
          'circle_keyboard_${language.code}_375_large',
          difference:
              'Actual LOCK20 presenter; simulated300pt keyboard inset; no native proof',
        );
        await t.pumpWidget(const SizedBox());
        composer.dispose();
        scroll.dispose();
        t.view.resetViewInsets();
      }
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
  testWidgets('LOCK54 localized profile actions retain full text at375 maximum', (
    t,
  ) async {
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    const profile = SeekerProfile(
      id: 'copy-profile-action',
      firstName: 'Language',
      surnameLine: 'Settings',
      age: 27,
      city: 'Birmingham',
      photos: ['assets/dev/one_journey_photos/zyra2a.jpg'],
      gender: 'woman',
    );
    for (final language in [
      ZyraAppLanguage.arabic,
      ZyraAppLanguage.urdu,
      ZyraAppLanguage.turkish,
    ]) {
      final c = _controllers[language]!;
      for (final paired in [false, true]) {
        var taps = 0;
        final h = base.harness(
          t,
          'localized_profile_actions',
          size: _small,
          scale: _maximum,
        );
        await h.mountPresentation(
          checkpoint: base.checkpoint(),
          backdrop: BoxDecoration(gradient: ZyraColors.brandGradient),
          child: base.host(
            c,
            Scaffold(
              backgroundColor: Colors.transparent,
              body: ZyraFullProfilePreview(
                profile: profile,
                situation: paired
                    ? ZyraFullProfileSituation.introduction
                    : ZyraFullProfileSituation.general,
                familyIntroduction: paired,
                canAct: () => true,
                onAction: () {
                  taps++;
                },
                onSecondary: () {},
                photoBuilder:
                    (
                      context,
                      photo, {
                      required width,
                      required height,
                      required alignment,
                    }) => Image.asset(
                      photo,
                      width: width,
                      height: height,
                      alignment: alignment,
                      fit: BoxFit.cover,
                    ),
              ),
            ),
            base.LanguageCaptureTranslation(),
          ),
        );
        await t.pumpAndSettle();
        final source = paired ? 'I’d like to begin' : 'Request a Journey';
        final button = find.byKey(
          ValueKey('full_profile_action_${source.replaceAll(' ', '_')}'),
        );
        expect(button.hitTestable(), findsOneWidget);
        final label = t.widget<Text>(
          find.descendant(of: button, matching: find.byType(Text)),
        );
        expect(label.data, c.text(source));
        expect(label.style!.fontSize, 14);
        expect(label.maxLines, isNull);
        expect(label.overflow, TextOverflow.visible);
        expect(t.getRect(button).bottom, lessThanOrEqualTo(_small.height));
        await t.tap(button);
        expect(taps, 1);
        expect(t.takeException(), isNull);
        await base.shot(
          h,
          'profile_action_${language.code}_${paired ? 'paired' : 'single'}_375_large',
        );
      }
    }
  });

  testWidgets('LOCK54 Urdu profile menu keeps long original names reachable', (
    t,
  ) async {
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final c = _controllers[ZyraAppLanguage.urdu]!;
    const original = 'Language محمد عبد الرحمن ابن عبد الله أمين';
    const profile = SeekerProfile(
      id: 'menu-original-name',
      firstName: original,
      surnameLine: 'Settings',
      age: 27,
      city: 'Birmingham',
      photos: ['assets/dev/one_journey_photos/zyra2a.jpg'],
      gender: 'woman',
    );
    final h = base.harness(
      t,
      'localized_profile_menu',
      size: _small,
      scale: _maximum,
    );
    await h.mountPresentation(
      checkpoint: base.checkpoint(),
      backdrop: BoxDecoration(gradient: ZyraColors.brandGradient),
      child: base.host(
        c,
        Scaffold(
          backgroundColor: Colors.transparent,
          body: ZyraFullProfilePreview(
            profile: profile,
            situation: ZyraFullProfileSituation.general,
            initialPage: 1,
            canAct: () => true,
            onOption: (_) {},
            photoBuilder:
                (
                  context,
                  photo, {
                  required width,
                  required height,
                  required alignment,
                }) => Image.asset(
                  photo,
                  width: width,
                  height: height,
                  alignment: alignment,
                  fit: BoxFit.cover,
                ),
          ),
        ),
        base.LanguageCaptureTranslation(),
      ),
    );
    await t.tap(find.byKey(const ValueKey('full_profile_options')));
    await t.pumpAndSettle();
    for (final action in ['hide', 'report', 'block']) {
      final row = find.byKey(ValueKey('full_profile_option_$action'));
      await t.ensureVisible(row);
      await t.pumpAndSettle();
      expect(row.hitTestable(), findsOneWidget);
      final label = t.widget<Text>(
        find.descendant(of: row, matching: find.byType(Text)),
      );
      expect(label.data, contains(original));
      expect(label.style!.fontSize, 16);
      expect(label.style!.height, 2.5);
      expect(t.takeException(), isNull);
    }
    final cancel = find.byKey(const ValueKey('full_profile_option_cancel'));
    await t.ensureVisible(cancel);
    await t.pumpAndSettle();
    expect(cancel.hitTestable(), findsOneWidget);
    await base.shot(h, 'profile_options_ur_long_original_375_large');
    await t.tap(cancel);
    await t.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('full_profile_option_hide')),
      findsNothing,
    );
    expect(t.takeException(), isNull);
  });
}
