import 'package:zyra/dev/zyra_offers_preview.dart';
import 'package:zyra/models/zyra_offers_preview.dart';
import 'package:zyra/dev/zyra_draft_journey_bio_presentation.dart';
import 'package:zyra/models/journey_bio.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zyra/dev/zyra_app_language.dart';
import 'package:zyra/dev/zyra_language_catalog.dart';
import 'package:zyra/dev/zyra_language_controller.dart';
import 'package:zyra/dev/zyra_one_journey_guardian_tabs.dart';
import 'package:zyra/widgets/zyra_focus_dashboard.dart';
import 'package:zyra/dev/zyra_language_page.dart';
import 'package:zyra/dev/zyra_translatable_text.dart';
import 'package:zyra/dev/zyra_translation_service.dart';
import 'package:zyra/theme/zyra_text.dart';

// Named fixture only. No SDK/model download or claimed native translation.
class LanguageTranslationFixture implements ZyraTranslationService {
  @override
  bool supported = true;
  String? source = 'ar';
  Set<ZyraAppLanguage> packs = {};
  final calls = <String>[];
  Completer<void>? preparation;
  String? failure;
  bool deletionSucceeds = true;
  @override
  Future<String?> detect(String text) async {
    calls.add('detect');
    return source;
  }

  @override
  Future<Set<ZyraAppLanguage>> downloaded() async => Set.of(packs);
  @override
  Future<void> prepare(ZyraAppLanguage language) async {
    calls.add('prepare:${language.code}');
    if (preparation != null) await preparation!.future;
    if (failure != null) throw PlatformException(code: failure!);
    packs.add(language);
  }

  @override
  Future<String> translate(
    String text,
    ZyraAppLanguage source,
    ZyraAppLanguage target,
  ) async {
    calls.add('translate:${source.code}:${target.code}');
    if (failure != null) throw PlatformException(code: failure!);
    return 'Fixture translated text';
  }

  @override
  Future<bool> remove(ZyraAppLanguage language) async {
    calls.add('remove:${language.code}');
    if (deletionSucceeds) packs.remove(language);
    return deletionSucceeds;
  }
}

class _ChoiceFixtureStore extends ZyraAppLanguageStore {
  ZyraLanguageChoice value = const ZyraLanguageChoice.followPhone();
  @override
  Future<ZyraLanguageChoice> read() async => value;
  @override
  Future<bool> write(ZyraLanguageChoice choice) async {
    value = choice;
    return true;
  }
}

class _RefusingStore extends ZyraAppLanguageStore {
  @override
  Future<bool> write(ZyraLanguageChoice choice) async => false;
}

class _DelayedStore extends ZyraAppLanguageStore {
  final writes = <Completer<bool>>[];
  bool recoveryThrows = false;
  int reads = 0;
  @override
  Future<ZyraLanguageChoice> read() async {
    if (reads++ > 0 && recoveryThrows) throw StateError('Fixture read failure');
    return const ZyraLanguageChoice.followPhone();
  }

  @override
  Future<bool> write(ZyraLanguageChoice choice) {
    final result = Completer<bool>();
    writes.add(result);
    return result.future;
  }
}

class _DelayedRemovalTranslation extends LanguageTranslationFixture {
  final deletion = Completer<bool>();
  int queries = 0;
  @override
  Future<Set<ZyraAppLanguage>> downloaded() async {
    queries++;
    return super.downloaded();
  }

  @override
  Future<bool> remove(ZyraAppLanguage language) => deletion.future;
}

void focusedWidgets(String name, WidgetTesterCallback callback) =>
    testWidgets(name, callback, timeout: const Timeout(Duration(seconds: 45)));

void main() {
  test('gift copy retains exact original offer for every declared input', () {
    for (final eid in ZyraPreviewEid.values) {
      for (final guardian in [false, true]) {
        for (final one in [false, true]) {
          for (final paid in [false, true]) {
            final original = zyraEidGiftPreview(
              eid: eid,
              guardian: guardian,
              one: one,
              paid: paid,
            );
            final copy = ZyraEidGiftCopy.fromInputs(
              eid: eid,
              guardian: guardian,
              one: one,
              paid: paid,
            );
            expect(
              copy == null,
              original == null,
              reason: '$eid/$guardian/$one/$paid',
            );
            if (original == null) continue;
            expect(copy!.title.original, original.title);
            expect(copy.detail.original, original.detail);
          }
        }
      }
    }
  });

  test('Bio copy metadata classifies only the declared selected option', () {
    final choice = journeyBioFieldDefinitions.firstWhere(
      (field) => !field.usesFreeText,
    );
    final free = journeyBioFieldDefinitions.firstWhere(
      (field) => field.usesFreeText,
    );
    ZyraDraftJourneyBioProjection project(String selected) =>
        ZyraDraftJourneyBioProjection.fromJourneyBio(
          subjectId: 'original-subject',
          bio: JourneyBio(
            fieldValues: {choice.id: selected, free.id: 'Language'},
            visibleFieldIds: {choice.id, free.id},
          ),
        );
    final known = project(choice.options.first);
    expect(
      known.fields.firstWhere((field) => field.id == choice.id).valueCopyKey,
      choice.options.first,
    );
    final raw = known.fields.firstWhere((field) => field.id == free.id);
    expect(raw.value, 'Language');
    expect(raw.valueCopyKey, isNull);
    expect(
      project(
        'Language',
      ).fields.firstWhere((field) => field.id == choice.id).valueCopyKey,
      isNull,
    );
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ZyraText.useTestFontStubs = true;
  });
  tearDown(() {
    ZyraText.useTestFontStubs = false;
    debugDefaultTargetPlatformOverride = null;
  });
  Future<ZyraLanguageController> controller([ZyraAppLanguageStore? store]) =>
      ZyraLanguageController.load(
        store: store ?? _ChoiceFixtureStore(),
        preferredPhoneLanguages: const [Locale('xx'), Locale('en', 'GB')],
      );

  testWidgets('Guardian Network distinguishes app fragments from names', (
    tester,
  ) async {
    final c = (await tester.runAsync(() => controller()))!;
    addTearDown(c.dispose);
    await c.choose(const ZyraLanguageChoice.choose(ZyraAppLanguage.arabic));
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final names in <List<String>>[
      [],
      ['your Seekers'],
      ['Adam', 'Yusuf'],
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: ZyraLanguageHost(
            controller: c,
            region: const ZyraPhoneRegionFormat(Locale('en', 'GB')),
            child: Scaffold(
              body: ZyraGuardianTabsPresentation(
                state: ZyraGuardianTabsState(),
                page: 'network',
                paid: false,
                linked: names.isNotEmpty,
                linkedSeekerNames: names,
                seekerGender: 'male',
                photoFor: (_) => null,
                onAction: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final who = names.length == 1 ? names.single : c.text('your Seekers');
      final message = c.text(
        'Everything else you do for {0} stays the same.',
        arguments: {'0': who},
      );
      expect(find.text(message), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Guardian home localizes focus, counts and actions without changing identities', (
    tester,
  ) async {
    final c = (await tester.runAsync(() => controller()))!;
    addTearDown(c.dispose);
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final actions = <String>[];
    final state = ZyraGuardianTabsState(
      const ZyraGuardianTabsSnapshot(connection: ZyraGuardianConnection.pending),
    );
    for (final language in [
      ZyraAppLanguage.arabic,
      ZyraAppLanguage.urdu,
      ZyraAppLanguage.persian,
      ZyraAppLanguage.pashto,
    ]) {
      await c.choose(ZyraLanguageChoice.choose(language));
      await tester.pumpWidget(
        MaterialApp(
          home: ZyraLanguageHost(
            controller: c,
            region: const ZyraPhoneRegionFormat(Locale('en', 'GB')),
            child: Scaffold(
              body: ZyraGuardianTabsPresentation(
                seekerGender: 'male',
                state: state,
                page: 'my_zyra',
                notificationCount: 2,
                photoFor: (_) => null,
                onAction: actions.add,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final target = find.byType(ZyraFocusDashboard);
      final dashboard = tester.widget<ZyraFocusDashboard>(target);
      expect(Directionality.of(tester.element(target)), TextDirection.rtl);
      expect(find.text(c.text('My ZYRA')), findsOneWidget);
      expect(
        dashboard.greeting,
        c.text(
          'Assalamu alaikum, {0}. You support {1} and {2}.',
          arguments: const {'0': 'Hassan', '1': 'Adam', '2': 'Yusuf'},
        ),
      );
      expect(
        dashboard.items.first.title,
        c.text(
          'Family Review for\n{0} and {1}',
          arguments: const {'0': 'Adam', '1': 'Sara'},
        ),
      );
      expect(dashboard.items.first.actionLabel, c.text('Continue'));
      expect(dashboard.items.last.actionLabel, c.text('View request'));
      expect(dashboard.tiles[1].label, c.text('Connect with\nGuardian'));
      expect(
        dashboard.tiles.last.status,
        c.text('{0} new', arguments: const {'0': '2'}),
      );
      dashboard.items.first.onAction();
      dashboard.chips.last.onTap();
      expect(actions, ['continue', 'focus_yusuf']);
      actions.clear();
      expect(tester.takeException(), isNull);
    }
  });

  test(
    'choice persistence is independent of app text and phone-region formatting',
    () async {
      final c = await controller(ZyraAppLanguageStore());
      const region = ZyraPhoneRegionFormat(Locale('en', 'GB'));
      final number = region.number(12345.5),
          date = region.date(DateTime(2026, 12, 6));
      await c.choose(const ZyraLanguageChoice.choose(ZyraAppLanguage.arabic));
      expect(c.language, ZyraAppLanguage.arabic);
      expect(c.text(ZyraLanguageCopy.title), 'اللغة');
      expect(region.number(12345.5), number);
      expect(region.date(DateTime(2026, 12, 6)), date);
      final second = await controller(ZyraAppLanguageStore());
      expect(second.language, ZyraAppLanguage.arabic);
      second.phoneLanguagesChanged(const [Locale('tr')]);
      expect(second.language, ZyraAppLanguage.arabic);
      await second.choose(const ZyraLanguageChoice.followPhone());
      expect(second.language, ZyraAppLanguage.turkish);
      c.dispose();
      second.dispose();
    },
  );
  test(
    'failed local preference write rolls back to actual stored choice',
    () async {
      final c = await controller(_RefusingStore());
      expect(
        await c.choose(const ZyraLanguageChoice.choose(ZyraAppLanguage.urdu)),
        false,
      );
      expect(c.choice.followsPhone, true);
      expect(c.language, ZyraAppLanguage.english);
      c.dispose();
    },
  );
  test(
    'all new message templates interpolate without prototype fixture words or slots',
    () async {
      final c = await controller();
      for (final language in ZyraAppLanguage.values) {
        await c.choose(ZyraLanguageChoice.choose(language));
        for (final key in [
          ZyraLanguageCopy.ready,
          ZyraLanguageCopy.attribution,
          ZyraLanguageCopy.removeTitle,
          ZyraLanguageCopy.removeBody,
          ZyraLanguageCopy.removed,
          ZyraLanguageCopy.offline,
          ZyraLanguageCopy.wifi,
        ]) {
          final value = c.text(
            key,
            arguments: {'language': 'PACK_FIXTURE', '0': '30'},
          );
          expect(value, contains('PACK_FIXTURE'));
          expect(value, isNot(contains('{')));
        }
      }
      c.dispose();
    },
  );
  test(
    'failed recovery read uses confirmed choice and stale writes do not undo newer choice',
    () async {
      final store = _DelayedStore()..recoveryThrows = true;
      final c = await controller(store);
      final failed = c.choose(
        const ZyraLanguageChoice.choose(ZyraAppLanguage.urdu),
      );
      store.writes[0].complete(false);
      expect(await failed, false);
      expect(c.choice.followsPhone, true);
      final older = c.choose(
        const ZyraLanguageChoice.choose(ZyraAppLanguage.urdu),
      );
      final newer = c.choose(
        const ZyraLanguageChoice.choose(ZyraAppLanguage.arabic),
      );
      store.writes[2].complete(true);
      expect(await newer, true);
      store.writes[1].complete(false);
      expect(await older, false);
      expect(c.language, ZyraAppLanguage.arabic);
      c.dispose();
    },
  );

  Future<void> mountPage(
    WidgetTester tester,
    ZyraLanguageController c,
    LanguageTranslationFixture engine, {
    VoidCallback? onFailure,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ZyraLanguageHost(
          controller: c,
          child: ZyraLanguagePage(
            controller: c,
            translation: engine,
            region: const ZyraPhoneRegionFormat(Locale('en', 'GB')),
            canAct: () => true,
            onFailure: onFailure ?? () => fail('Unexpected page failure'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  focusedWidgets(
    'choice applies immediately and retains page and scroll identity',
    (tester) async {
      final c = (await tester.runAsync(controller))!;
      final engine = LanguageTranslationFixture();
      await mountPage(tester, c, engine);
      final page = tester.state(find.byType(ZyraLanguagePage));
      final scroll = tester
          .widget<ListView>(find.byKey(const ValueKey('language_choices')))
          .controller!;
      await tester.tap(find.byKey(const ValueKey('language_ar')));
      await tester.pumpAndSettle();
      expect(c.language, ZyraAppLanguage.arabic);
      expect(tester.state(find.byType(ZyraLanguagePage)), same(page));
      expect(
        tester
            .widget<ListView>(find.byKey(const ValueKey('language_choices')))
            .controller,
        same(scroll),
      );
      expect(
        Directionality.of(
          tester.element(find.byKey(const ValueKey('language_title'))),
        ),
        TextDirection.rtl,
      );
      await tester.tap(find.byKey(const ValueKey('language_follow')));
      await tester.pumpAndSettle();
      expect(c.choice.followsPhone, true);
      expect(c.language, ZyraAppLanguage.english);
      expect(engine.calls.where((x) => x.startsWith('prepare')), isEmpty);
      c.dispose();
    },
  );
  focusedWidgets(
    'Keep preserves the actual pack; confirmed Remove rechecks cache before success',
    (tester) async {
      final c = (await tester.runAsync(controller))!;
      final engine = LanguageTranslationFixture()
        ..packs = {ZyraAppLanguage.arabic};
      await mountPage(tester, c, engine);
      await tester.ensureVisible(
        find.byKey(const ValueKey('language_remove_ar')),
      );
      await tester.tap(find.byKey(const ValueKey('language_remove_ar')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('language_remove_keep')));
      await tester.pumpAndSettle();
      expect(engine.packs, contains(ZyraAppLanguage.arabic));
      expect(engine.calls, isNot(contains('remove:ar')));
      await tester.tap(find.byKey(const ValueKey('language_remove_ar')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('language_remove_confirm')));
      await tester.pumpAndSettle();
      expect(engine.packs, isEmpty);
      expect(engine.calls.where((x) => x == 'remove:ar'), hasLength(1));
      expect(find.text('Arabic removed. About 30 MB freed.'), findsOneWidget);
      await c.choose(const ZyraLanguageChoice.choose(ZyraAppLanguage.arabic));
      await tester.pumpAndSettle();
      expect(
        find.text(
          c.text(
            ZyraLanguageCopy.removed,
            arguments: {'language': c.name(ZyraAppLanguage.arabic), '0': '30'},
          ),
        ),
        findsOneWidget,
      );
      c.dispose();
    },
  );
  focusedWidgets(
    'replacement unsupported service clears stale downloaded pack rows',
    (tester) async {
      final c = (await tester.runAsync(controller))!;
      await mountPage(
        tester,
        c,
        LanguageTranslationFixture()..packs = {ZyraAppLanguage.arabic},
      );
      expect(find.byKey(const ValueKey('language_remove_ar')), findsOneWidget);
      await mountPage(
        tester,
        c,
        LanguageTranslationFixture()..supported = false,
      );
      expect(find.byKey(const ValueKey('language_remove_ar')), findsNothing);
      c.dispose();
    },
  );
  focusedWidgets(
    'pending removal never queries a replacement service or the stale original',
    (tester) async {
      final c = (await tester.runAsync(controller))!;
      final old = _DelayedRemovalTranslation()
        ..packs = {ZyraAppLanguage.arabic};
      final replacement = _DelayedRemovalTranslation()..supported = false;
      await mountPage(tester, c, old);
      await tester.ensureVisible(
        find.byKey(const ValueKey('language_remove_ar')),
      );
      await tester.tap(find.byKey(const ValueKey('language_remove_ar')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ZyraLanguageRemoval.primaryKey));
      await tester.pumpAndSettle();
      expect(old.queries, 1);
      await mountPage(tester, c, replacement);
      old.deletion.complete(true);
      await tester.pumpAndSettle();
      expect(old.queries, 1);
      expect(replacement.queries, 0);
      c.dispose();
    },
  );
  focusedWidgets('failed Remove keeps the pack and does not invent a success', (
    tester,
  ) async {
    final c = (await tester.runAsync(controller))!;
    var errors = 0;
    final engine = LanguageTranslationFixture()
      ..packs = {ZyraAppLanguage.arabic}
      ..deletionSucceeds = false;
    await mountPage(tester, c, engine, onFailure: () => errors++);
    await tester.ensureVisible(
      find.byKey(const ValueKey('language_remove_ar')),
    );
    await tester.tap(find.byKey(const ValueKey('language_remove_ar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language_remove_confirm')));
    await tester.pumpAndSettle();
    expect(errors, 1);
    expect(find.byKey(const ValueKey('language_remove_ar')), findsOneWidget);
    expect(find.text('Arabic removed. About 30 MB freed.'), findsNothing);
    c.dispose();
  });
  Future<void> mountText(
    WidgetTester tester,
    ZyraLanguageController c,
    LanguageTranslationFixture engine, {
    bool Function()? canAct,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ZyraLanguageHost(
          controller: c,
          child: Scaffold(
            body: ZyraTranslatableText(
              original: 'Fixture original text',
              controller: c,
              translation: engine,
              region: const ZyraPhoneRegionFormat(Locale('en', 'GB')),
              canAct: canAct ?? () => true,
              builder: (text) => Text(text),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  focusedWidgets(
    'replacement guard cannot revive a pending translation owned by the old route',
    (tester) async {
      final c = (await tester.runAsync(controller))!;
      final engine = LanguageTranslationFixture()
        ..preparation = Completer<void>();
      var admitted = true;
      await mountText(tester, c, engine, canAct: () => admitted);
      await tester.tap(find.byKey(const ValueKey('translation_start')));
      await tester.pump();
      admitted = false;
      await mountText(tester, c, engine, canAct: () => true);
      engine.preparation!.complete();
      await tester.pumpAndSettle();
      expect(
        engine.calls.where((call) => call.startsWith('translate:')),
        isEmpty,
      );
      expect(find.text('Fixture translated text'), findsNothing);
      c.dispose();
    },
  );

  focusedWidgets(
    'only a tap prepares missing actual models; original remains available',
    (tester) async {
      final c = (await tester.runAsync(controller))!;
      final engine = LanguageTranslationFixture()
        ..preparation = Completer<void>();
      await mountText(tester, c, engine);
      expect(engine.calls, ['detect']);
      await tester.tap(find.byKey(const ValueKey('translation_start')));
      await tester.pump();
      expect(
        find.byKey(const ValueKey('translation_preparing')),
        findsOneWidget,
      );
      expect(engine.calls, ['detect', 'prepare:ar']);
      engine.preparation!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Fixture translated text'), findsOneWidget);
      expect(
        find.textContaining('Translated from Arabic by Google'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('translation_show_original')));
      await tester.pumpAndSettle();
      expect(find.text('Fixture original text'), findsOneWidget);
      expect(engine.calls, ['detect', 'prepare:ar', 'translate:ar:en']);
      c.dispose();
    },
  );
  for (final failure in ['wifi_required', 'offline', 'download_stopped']) {
    focusedWidgets(
      'native $failure uses locked failure copy and retries only on tap',
      (tester) async {
        final c = (await tester.runAsync(controller))!;
        final engine = LanguageTranslationFixture()..failure = failure;
        await mountText(tester, c, engine);
        await tester.tap(find.byKey(const ValueKey('translation_start')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('translation_failure')),
          findsOneWidget,
        );
        final key = switch (failure) {
          'wifi_required' => ZyraLanguageCopy.wifi,
          'offline' => ZyraLanguageCopy.offline,
          _ => ZyraLanguageCopy.downloadFailed,
        };
        expect(
          find.text(c.text(key, arguments: {'language': 'Arabic', '0': '30'})),
          findsOneWidget,
        );
        expect(engine.calls.where((x) => x == 'prepare:ar'), hasLength(1));
        engine.failure = null;
        await tester.tap(find.byKey(const ValueKey('translation_retry')));
        await tester.pumpAndSettle();
        expect(engine.calls.where((x) => x == 'prepare:ar'), hasLength(2));
        c.dispose();
      },
    );
  }
  focusedWidgets(
    'cached translation failure keeps original; disposal prevents a later translate call',
    (tester) async {
      final c = (await tester.runAsync(controller))!;
      final engine = LanguageTranslationFixture()
        ..packs = {ZyraAppLanguage.arabic}
        ..failure = 'translation_failed';
      await mountText(tester, c, engine);
      await tester.tap(find.byKey(const ValueKey('translation_start')));
      await tester.pumpAndSettle();
      expect(find.text('Couldn’t translate this. Try again.'), findsOneWidget);
      expect(find.text('Fixture original text'), findsOneWidget);
      engine.failure = null;
      engine.packs.clear();
      engine.preparation = Completer<void>();
      await tester.tap(find.byKey(const ValueKey('translation_retry')));
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      engine.preparation!.complete();
      await tester.pumpAndSettle();
      expect(
        engine.calls.where((x) => x.startsWith('translate:')),
        hasLength(1),
      );
      c.dispose();
    },
  );
  focusedWidgets(
    'unknown, unsupported and same-language source never offers Translate',
    (tester) async {
      final c = (await tester.runAsync(controller))!;
      for (final source in [null, 'ps', 'en']) {
        await tester.pumpWidget(const SizedBox());
        await mountText(
          tester,
          c,
          LanguageTranslationFixture()..source = source,
        );
        expect(find.byKey(const ValueKey('translation_start')), findsNothing);
      }
      c.dispose();
    },
  );
  focusedWidgets(
    'iOS Dart adapter uses only guarded channel and explicit preparation flag',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final calls = <MethodCall>[];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(ZyraIosTranslationService.channel, (
        call,
      ) async {
        calls.add(call);
        return switch (call.method) {
          'downloaded' => ['ar', 'en', 'ps'],
          'prepare' => true,
          'translate' => 'Native response fixture',
          'remove' => true,
          _ => null,
        };
      });
      final service = ZyraIosTranslationService();
      expect(await service.downloaded(), {ZyraAppLanguage.arabic});
      await service.prepare(ZyraAppLanguage.arabic);
      expect(
        await service.translate(
          'original',
          ZyraAppLanguage.arabic,
          ZyraAppLanguage.english,
        ),
        'Native response fixture',
      );
      expect(await service.remove(ZyraAppLanguage.arabic), true);
      expect(calls.map((x) => x.method), [
        'downloaded',
        'prepare',
        'translate',
        'remove',
      ]);
      expect((calls[1].arguments as Map)['userInitiated'], true);
      messenger.setMockMethodCallHandler(
        ZyraIosTranslationService.channel,
        null,
      );
      debugDefaultTargetPlatformOverride = null;
    },
  );
}
