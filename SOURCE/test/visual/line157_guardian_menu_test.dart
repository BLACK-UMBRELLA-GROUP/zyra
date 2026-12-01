// PF-24: the actual Guardian tab menu keeps the existing LOCK 28 decisions.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/data/zyra_journey_stages.dart';
import 'package:zyra/dev/zyra_one_journey_monogram_presentation.dart';
import 'package:zyra/dev/zyra_one_journey_guardian_cards.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/services/zyra_wali_link_service.dart';

import 'baseline_capture_support.dart';
import 'line156_text_audit.dart';

const _capture = bool.fromEnvironment('ZYRA_LINE157_CAPTURE');
const _out = 'build/line157/guardian_menu';
Finder _key(String value) => find.byKey(ValueKey(value));

Future<void> _geometry(WidgetTester t, String file) async {
  Map<String, double> rect(Finder finder) {
    final r = t.getRect(finder);
    return {'left': r.left, 'top': r.top, 'width': r.width, 'height': r.height};
  }

  final data = {
    'sheet': rect(_key('guardian-card-menu-sheet')),
    'avatar': rect(_key('guardian-card-menu-avatar')),
    'cancel': rect(_key('guardian-card-menu-cancel')),
    'role': rect(find.textContaining('GUARDIAN ·').last),
    'first_row': rect(
      _key('guardian-clear-main').evaluate().isNotEmpty
          ? _key('guardian-clear-main')
          : _key('guardian-make-main'),
    ),
    'second_row': rect(_key('guardian-remove')),
  };
  await t.runAsync(
    () => File('$_out/$file.geometry.json').writeAsString(jsonEncode(data)),
  );
}

void main() {
  setUpAll(() => baselineSetUp(evidenceRoot: null));
  tearDownAll(baselineTearDown);

  testWidgets('LINE157 PF24 explicit k24 prototype member fixture', (t) async {
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final h = BaselineHarness(
      t,
      group: 'line157_pf24_k24_fixture',
      outputRoot: _out,
      evidenceRoot: _out,
      flatOutput: true,
      reduceMotion: true,
    );
    final model = ViewRequestDraftModel(capacity: 3)..seedJourneys(1);
    final checkpoint = ZyraPreviewNavigationCheckpoint(
      guardian: false,
      model: model.snapshot(),
      tab: 3,
      pages: const [],
    );
    var current = true;
    final identity = Object();
    final epoch = Object();
    final actions = <String>[];
    await h.mountPresentation(
      checkpoint: checkpoint,
      child: Scaffold(
        body: ZyraOneJourneyGuardianCards(
          people: [
            ZyraGuardianCardPerson(
              person: WaliLinkedPerson(
                id: 'line157-master-ibrahim',
                firstName: 'Ibrahim',
                isMain: false,
                relationship: 'uncle',
                linkedAt: DateTime(2026, 10, 2),
              ),
              membership: 'Guardian Basic',
              history: false,
            ),
          ],
          journeysFor: (_) => const [],
          capacity: 3,
          basic: false,
          canAct: () => current,
          interactionEpoch: () => epoch,
          contextIdentity: identity,
          renderIdentity: identity,
          onPage: (_) {},
          onHistory: (_, _) {},
          onPermission: (_, _, {view, chat}) {},
          makeMain: (id) async {
            actions.add('main:$id');
            return true;
          },
          clearMain: (id) async {
            actions.add('clear:$id');
            return true;
          },
          remove: (id) async {
            actions.add('remove:$id');
            return null;
          },
          onAdd: () {},
          onCircle: () {},
          unread: 0,
        ),
      ),
    );
    await h.tap('guardian-card-menu');
    expect(find.text('Ibrahim walks every Journey with you'), findsOneWidget);
    expect(find.text('ADDITIONAL GUARDIAN · PATERNAL UNCLE'), findsOneWidget);
    if (_capture) {
      final shadows = debugDisableShadows;
      debugDisableShadows = false;
      try {
        await h.prepareRasterFrame();
        await h.capture(
          'line157',
          'k24_card_menu__ibrahim_additional',
          '430x932_s1.0',
          'Explicit prototype member fixture in actual guarded card presenter; compare menu region only.',
          fileName: 'k24_card_menu__ibrahim_additional_430x932_s1.0.png',
        );
        await _geometry(t, 'k24_card_menu__ibrahim_additional_430x932_s1.0');
      } finally {
        debugDisableShadows = shadows;
      }
    }
    await line156Audit(
      h,
      'k24_prototype_fixture',
      outputRoot: 'build/line157/audit/guardian_menu',
    );
    await h.tap('guardian-make-main');
    expect(find.text('Ibrahim will be your Main Guardian'), findsOneWidget);
    await h.tap('guardian-make-main-confirmation-keep');
    expect(actions, isEmpty);
    await h.tap('guardian-card-menu');
    current = false;
    final row = find.descendant(
      of: _key('guardian-make-main'),
      matching: find.byType(InkWell),
    );
    t.widget<InkWell>(row).onTap!();
    await h.flush();
    expect(_key('guardian-make-main-confirmation'), findsNothing);
    expect(actions, isEmpty);
  });

  for (final size in [const Size(430, 932), const Size(375, 667)]) {
    for (final scale in [1.0, 1.3]) {
      for (final main in [true, false]) {
        final suffix = '${size.width.toInt()}x${size.height.toInt()}_s$scale';
        final master = main
            ? 'k23_card_menu__hassan_main'
            : 'k24_actual_yusuf__additional';
        testWidgets('LINE157 PF24 $master $suffix', (t) async {
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          final h = BaselineHarness(
            t,
            group: 'line157_pf24_$suffix',
            outputRoot: _out,
            evidenceRoot: _out,
            flatOutput: true,
            logicalSize: size,
            safePadding: size.height == 667
                ? const EdgeInsets.only(top: 20)
                : const EdgeInsets.only(top: 59, bottom: 34),
            textScale: scale,
            reduceMotion: true,
          );
          final model = ViewRequestDraftModel(capacity: 3)..seedJourneys(1);
          expect(
            model.setPreviewJourneyStage(
              'draft-sara',
              ZyraJourneyStages.all
                  .firstWhere((s) => s.label == 'Faith & Values')
                  .value,
            ),
            isTrue,
          );
          await h.mount(
            checkpoint: ZyraPreviewNavigationCheckpoint(
              guardian: false,
              model: model.snapshot(),
              tab: 3,
              guardianPage: main ? 0 : 1,
              pages: const [],
            ),
          );
          await h.tap('guardian-card-menu');
          final menu = _key('guardian-card-menu-sheet');
          expect(menu, findsOneWidget);
          final avatar = t.widget<ZyraGoldRingMonogram>(
            _key('guardian-card-menu-avatar'),
          );
          expect(avatar.size, 64);
          expect(avatar.fontSize, 24);
          expect(avatar.initialColor, Colors.white);
          final gradient = avatar.gradient! as LinearGradient;
          for (final color in gradient.colors) {
            final contrast = 1.05 / (color.computeLuminance() + .05);
            expect(contrast, greaterThanOrEqualTo(3));
          }
          expect(
            find.text(
              main
                  ? 'You choose who takes over'
                  : 'Yusuf walks every Journey with you',
            ),
            findsOneWidget,
          );
          expect(find.text('They leave your Guardian Circle'), findsOneWidget);
          final cancel = _key('guardian-card-menu-cancel');
          final bounds = t.getRect(cancel);
          expect(bounds.left, closeTo(18, .01));
          expect(bounds.right, closeTo(size.width - 18, .01));
          expect(bounds.bottom, closeTo(size.height - 26, .01));
          expect(cancel.hitTestable(), findsOneWidget);
          if (_capture) {
            final shadows = debugDisableShadows;
            debugDisableShadows = false;
            try {
              await h.prepareRasterFrame();
              await h.flush(auditText: false);
              await h.capture(
                'line157',
                master,
                suffix,
                'Actual guarded Seeker Guardian card menu.',
                fileName: '${master}_$suffix.png',
              );
              await _geometry(t, '${master}_$suffix');
            } finally {
              debugDisableShadows = shadows;
            }
          }
          await line156Audit(
            h,
            master,
            outputRoot: 'build/line157/audit/guardian_menu',
          );
          await h.tap(main ? 'guardian-clear-main' : 'guardian-make-main');
          expect(
            _key(
              main
                  ? 'guardian-clear-main-confirmation'
                  : 'guardian-make-main-confirmation',
            ),
            findsOneWidget,
          );
          expect(
            find.text(
              main
                  ? 'Remove Hassan as Main Guardian?'
                  : 'Yusuf will be your Main Guardian',
            ),
            findsOneWidget,
          );
          await h.tap(
            main
                ? 'guardian-clear-main-confirmation-keep'
                : 'guardian-make-main-confirmation-keep',
          );
          expect(h.latest.mainGuardianId, 'draft-guardian-hassan');
          await h.tap('guardian-card-menu');
          await h.tap('guardian-remove');
          expect(
            find.text(main ? 'Remove Hassan?' : 'Remove Yusuf?'),
            findsOneWidget,
          );
          await h.tap('guardian-remove-confirmation-keep');
          await h.tap('guardian-card-menu');
          await h.tap('guardian-card-menu-cancel');
          expect(menu, findsNothing);
          expect(t.takeException(), isNull);
        });
      }
    }
  }
}
