// PF-22 final B: actual Founder routes, retained authority, Q250 avatars.
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_one_journey_monogram_presentation.dart';
import 'package:zyra/dev/zyra_guardian_circle_preview.dart';
import 'package:zyra/dev/zyra_one_journey_guardian_family_sheet.dart';
import 'package:zyra/services/zyra_family_messaging_service.dart';
import 'package:zyra/dev/zyra_planned_family_messaging_screens.dart';
import 'package:zyra/dev/zyra_one_journey_guardian_tabs.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/widgets/zyra_seeker_avatar.dart';
import 'baseline_capture_support.dart';
import 'line156_text_audit.dart';

const _capture = bool.fromEnvironment('ZYRA_LINE157_CAPTURE');
const _out = 'build/line157/circle';
Finder _key(String key) => find.byKey(ValueKey(key));
const _hassan = 'draft-guardian-hassan';

void main() {
  setUpAll(() => baselineSetUp(evidenceRoot: null));
  tearDownAll(baselineTearDown);
  for (final size in [const Size(375, 667), const Size(430, 932)]) {
    for (final scale in [1.0, 1.3]) {
      final suffix = '${size.width.toInt()}x${size.height.toInt()}_s$scale';
      for (final role in [
        'seeker',
        'seeker_basic',
        'guardian',
        'guardian_basic',
      ]) {
        testWidgets('LINE157 Circle B $role $suffix', (t) async {
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          final h = BaselineHarness(
            t,
            group: 'line157_circle',
            outputRoot: _out,
            evidenceRoot: _out,
            flatOutput: true,
            logicalSize: size,
            textScale: scale,
            reduceMotion: true,
          );
          final guardian = role.startsWith('guardian');
          final basic = role.endsWith('basic');
          final model = ViewRequestDraftModel(
            capacity: !guardian && basic ? 1 : 3,
          )..seedJourneys(1);
          model.setSampleGuardianMembership(
            'draft-guardian-yusuf',
            DraftGuardianMembership.basic,
          );
          if (guardian && basic) {
            model.setSampleGuardianMembership(
              _hassan,
              DraftGuardianMembership.basic,
            );
          }
          await h.mount(
            guardian: guardian,
            initialSeekerBasic: !guardian && basic,
            checkpoint: ZyraPreviewNavigationCheckpoint(
              guardian: guardian,
              model: model.snapshot(),
              tab: 3,
              pages: const [],
              guardianMembership: guardian && basic
                  ? 'Guardian Basic'
                  : 'Guardian One',
              seekerMembership: !guardian && basic
                  ? 'Seeker Basic'
                  : 'Seeker One',
              guardianTabs: const ZyraGuardianTabsSnapshot(seeker: 0),
            ),
          );
          if (guardian) {
            await t.ensureVisible(_key('guardian_seekers_circle_0'));
            await h.tap('guardian_seekers_circle_0');
          } else {
            await h.tap('guardian-family-messages-top');
          }
          await h.tap('circle_topics_menu');
          expect(_key('circle_topics_avatar_stack'), findsOneWidget);
          expect(_key('circle_topics_members_card'), findsOneWidget);
          final title = find.descendant(
            of: _key('circle_topics_options_scroll'),
            matching: find.text('Guardian Circle'),
          );
          expect(t.widget<Text>(title).style!.fontWeight, FontWeight.w300);
          expect(find.text('Mute chat'), findsOneWidget);
          expect(find.text('Mute Circle'), findsOneWidget);
          expect(
            _key('circle_topics_manage'),
            guardian ? findsNothing : findsOneWidget,
          );
          final avatars = t
              .widgetList<ZyraGoldRingMonogram>(
                find.byType(ZyraGoldRingMonogram),
              )
              .where((w) => w.gradient != null)
              .toList();
          expect(avatars, isNotEmpty);
          for (final avatar in avatars) {
            expect(avatar.initialColor, Colors.white);
            final colors = (avatar.gradient! as LinearGradient).colors;
            for (final color in colors) {
              expect(
                1.05 / (color.computeLuminance() + .05),
                greaterThanOrEqualTo(3),
              );
            }
          }
          final photo = find.descendant(
            of: _key('circle_topics_member_draft-self'),
            matching: find.byType(ZyraSeekerAvatar),
          );
          expect(photo, findsOneWidget);
          expect(
            find.descendant(
              of: _key('circle_topics_avatar_stack'),
              matching: find.byType(ZyraSeekerAvatar),
            ),
            findsOneWidget,
          );
          final master = guardian
              ? 'actual_gc12_guardian__menu${basic ? '_basic' : ''}'
              : basic
              ? 'actual_gc08_seeker_basic__menu'
              : 'actual_gc02_seeker__menu_members';
          if (_capture) {
            await h.capture(
              'line157',
              master,
              suffix,
              'PF22 actual Circle B',
              fileName: '${master}_$suffix.png',
            );
          }
          await line156Audit(
            h,
            master,
            outputRoot: 'build/line157/circle_audit',
          );
          await t.ensureVisible(_key('circle_topics_mute_chat'));
          await h.tap('circle_topics_mute_chat');
          expect(find.text('Unmute chat'), findsOneWidget);
          await h.tap('circle_topics_mute_chat');
          expect(find.text('Mute chat'), findsOneWidget);
          await h.tap('circle_topics_mute');
          expect(find.text('Unmute Circle'), findsOneWidget);
          await h.tap('circle_topics_mute');
          expect(find.text('Mute Circle'), findsOneWidget);
          await h.tap('circle_topics_report');
          expect(
            find.text('Press and hold a message, then choose Report.'),
            findsOneWidget,
          );
          await t.pump(const Duration(seconds: 3));
          await h.flush();
          await h.tap('circle_topics_past');
          await h.tap('circle_topics_menu');
          expect(_key('circle_topics_mute_chat'), findsNothing);
          await t.ensureVisible(_key('circle_topics_done'));
          await h.tap('circle_topics_done');
          if (!guardian && !basic) {
            await h.tap('circle_topics_menu');
            await t.ensureVisible(
              _key('circle_topics_member_draft-guardian-yusuf'),
            );
            await h.tap('circle_topics_member_draft-guardian-yusuf');
            expect(find.textContaining('Yusuf'), findsWidgets);
            expect(find.byType(ZyraGuardianFamilySheet), findsOneWidget);
          }
          expect(t.takeException(), isNull);
        });
      }
    }
  }
  for (final role in ['seeker', 'seeker_basic', 'guardian', 'many']) {
    testWidgets('LINE157 Circle named master fixture $role', (t) async {
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final h = BaselineHarness(
        t,
        group: 'line157_master',
        outputRoot: _out,
        evidenceRoot: _out,
        flatOutput: true,
        logicalSize: role == 'many'
            ? const Size(375, 667)
            : const Size(430, 932),
        textScale: role == 'many' ? 1.3 : 1,
        reduceMotion: true,
      );
      final guardian = role == 'guardian';
      final basic = role == 'seeker_basic';
      final many = role == 'many';
      final people = [
        ZyraFamilyCircleParticipant(
          userId: 'draft-self',
          firstName: 'Adam',
          memberRole: 'seeker',
          isMainGuardian: false,
          isCurrentUser: !guardian,
        ),
        ZyraFamilyCircleParticipant(
          userId: _hassan,
          firstName: 'Hassan',
          memberRole: 'guardian',
          isMainGuardian: true,
          isCurrentUser: guardian,
        ),
        if (!basic)
          const ZyraFamilyCircleParticipant(
            userId: 'draft-guardian-ibrahim',
            firstName: 'Ibrahim',
            memberRole: 'guardian',
            isMainGuardian: false,
            isCurrentUser: false,
          ),
        if (many)
          for (var i = 0; i < 8; i++)
            ZyraFamilyCircleParticipant(
              userId: 'draft-extra-$i',
              firstName: 'Guardian $i',
              memberRole: 'guardian',
              isMainGuardian: false,
              isCurrentUser: false,
            ),
      ];
      final data = ZyraGuardianCirclePreviewData(
        seekerId: 'draft-self',
        senderId: guardian ? _hassan : 'draft-self',
        participants: people,
        canSend: true,
      );
      var managed = 0;
      final topics = ZyraCircleTopicsPreview(
        tiles: const [],
        readOnlyParticipantIds: basic
            ? const {}
            : const {'draft-guardian-ibrahim'},
        guardianBasic: false,
        oneParticipantIds: const {_hassan},
        onManageGuardians: () => managed++,
        onMembership: () => fail('not a membership action'),
      );
      expect(data.validFor('draft-self', viewerIsSeeker: !guardian), isTrue);
      await h.mountPresentation(
        child: ZyraGuardianCircleScreen(
          key: UniqueKey(),
          seekerId: 'draft-self',
          seekerFirstName: 'Adam',
          viewerIsSeeker: !guardian,
          preview: true,
          previewData: data,
          previewTopics: topics,
          previewSeekerAvatar: (size) => ZyraSeekerAvatar(
            size: size,
            photo: 'assets/dev/one_journey_photos/seeker_self.jpg',
          ),
          canAct: () => true,
        ),
        checkpoint: ZyraPreviewNavigationCheckpoint(
          guardian: guardian,
          model: ViewRequestDraftModel(capacity: basic ? 1 : 3).snapshot(),
          tab: 3,
          pages: const [],
        ),
      );
      await h.tap('circle_topics_menu');
      final semantics = t.ensureSemantics();
      try {
        final mute = t.getSemantics(_key('circle_topics_mute_chat'));
        expect(
          mute.getSemanticsData().hasAction(ui.SemanticsAction.tap),
          isTrue,
        );
        mute.owner!.performAction(mute.id, ui.SemanticsAction.tap);
        await h.flush();
        expect(find.text('Unmute chat'), findsOneWidget);
        final stale = find.ancestor(
          of: _key('circle_topics_mute_chat'),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Semantics && w.properties.label == 'Unmute the Main chat',
          ),
        );
        final staleAction = t.widget<Semantics>(stale.first).properties.onTap!;
        staleAction();
        await h.flush();
        expect(find.text('Mute chat'), findsOneWidget);
        staleAction();
        await h.flush();
        expect(find.text('Mute chat'), findsOneWidget);
        await t.pump(const Duration(seconds: 2));
        await h.flush();
        final master = many
            ? 'many_guardians'
            : guardian
            ? 'gc12_guardian__menu'
            : basic
            ? 'gc08_seeker_basic__menu'
            : 'gc02_seeker__menu_members';
        expect(
          find.text(
            many
                ? '11 in this circle'
                : basic
                ? '2 in this circle'
                : '3 in this circle',
          ),
          findsOneWidget,
        );
        expect(find.text('Ibrahim'), basic ? findsNothing : findsOneWidget);
        if (!basic) {
          expect(find.text('Reads only'), findsOneWidget);
        }
        if (_capture) {
          final suffix = many ? '375x667_s1.3' : '430x932_s1.0';
          await h.capture(
            'line157',
            master,
            suffix,
            'PF22 exact master fixture public Circle',
            fileName: '${master}_$suffix.png',
          );
        }
        await line156Audit(h, master, outputRoot: 'build/line157/circle_audit');
        if (many) {
          final scroll = find.descendant(
            of: _key('circle_topics_avatar_viewport'),
            matching: find.byType(Scrollable),
          );
          expect(
            t.state<ScrollableState>(scroll).position.maxScrollExtent,
            greaterThan(0),
          );
          await t.drag(
            _key('circle_topics_avatar_viewport'),
            const Offset(-350, 0),
          );
          await h.flush();
          await t.ensureVisible(_key('circle_topics_member_draft-extra-7'));
          await h.flush();
          expect(
            _key('circle_topics_member_draft-extra-7').hitTestable(),
            findsOneWidget,
          );
          await line156Audit(
            h,
            'many_guardians_last_member',
            outputRoot: 'build/line157/circle_audit',
          );
        } else if (!guardian && !basic) {
          await h.tap('circle_topics_member_draft-guardian-ibrahim');
          expect(find.byType(ZyraGuardianFamilySheet), findsOneWidget);
          expect(find.textContaining('Ibrahim'), findsWidgets);
        } else if (!guardian) {
          final manage = t.getSemantics(_key('circle_topics_manage'));
          expect(
            manage.getSemanticsData().hasAction(ui.SemanticsAction.tap),
            isTrue,
          );
          manage.owner!.performAction(manage.id, ui.SemanticsAction.tap);
          await h.flush();
          expect(managed, 1);
        } else {
          expect(_key('circle_topics_manage'), findsNothing);
        }
        expect(t.takeException(), isNull);
      } finally {
        semantics.dispose();
      }
    });
  }
  testWidgets('LINE157 Circle photo1 shared in header and own row', (t) async {
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final h = BaselineHarness(
      t,
      group: 'line157_photo',
      outputRoot: _out,
      evidenceRoot: _out,
      flatOutput: true,
    );
    final asset = await rootBundle.load(
      'assets/dev/one_journey_photos/seeker_self.jpg',
    );
    final photo =
        'data:image/jpeg;base64,${base64Encode(asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes))}';
    await h.mount(
      tab: 3,
      seekerPhotos: [photo],
      model: ViewRequestDraftModel(capacity: 3)..seedJourneys(1),
    );
    await h.tap('guardian-family-messages-top');
    await h.tap('circle_topics_menu');
    for (final key in [
      'circle_topics_avatar_stack',
      'circle_topics_member_draft-self',
    ]) {
      final avatar = t.widget<ZyraSeekerAvatar>(
        find.descendant(of: _key(key), matching: find.byType(ZyraSeekerAvatar)),
      );
      expect(avatar.photo, photo);
      expect(avatar.size, key == 'circle_topics_avatar_stack' ? 58 : 40);
    }
  });
}
