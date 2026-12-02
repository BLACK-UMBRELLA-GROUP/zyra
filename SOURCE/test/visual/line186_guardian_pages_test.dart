// LOCK52 §9 / Q258: actual Guardian and Seekers entry points, no live services.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/dev/zyra_conversation_unread_badge.dart';
import 'package:zyra/services/zyra_family_messaging_service.dart';
import 'package:zyra/theme/zyra_text.dart';
import 'package:zyra/widgets/zyra_profiles_components.dart';
import 'package:zyra/dev/zyra_planned_family_messaging_screens.dart';

import '../support/zyra_hidden_dev_controls_driver.dart';
import 'baseline_capture_support.dart';
import 'line156_text_audit.dart';

const _capture = bool.fromEnvironment('ZYRA_LINE186_CAPTURE');
const _out = 'build/line186/guardian';
Finder _key(String id) => find.byKey(ValueKey(id));

Future<void> _shot(BaselineHarness h, String name) async {
  if (!_capture) return;
  final previous = debugDisableShadows;
  try {
    debugDisableShadows = false;
    await h.prepareRasterFrame();
    void repaint(RenderObject node) {
      node.markNeedsPaint();
      node.visitChildren(repaint);
    }

    repaint(h.tester.renderObject(_key('zyra-founder-baseline-boundary')));
    await h.tester.pump(const Duration(milliseconds: 2600));
    await h.capture(
      'line186_guardian',
      name,
      name,
      'Actual admitted preview, LOCK52 §9 and Q258',
      fileName: '$name.png',
    );
    _compareMaster(h, name);
  } finally {
    debugDisableShadows = previous;
  }
}

const _masterNames = {
  'dr14_guardian_tab__main_one_journey',
  'dr15_guardian_tab__main_three_journeys',
  'dr16_guardian_tab__add_card',
  'dr17_seekers_tab__guardian_one',
  'dr18_seekers_tab__guardian_basic',
};
const _evidence = '../PRODUCT/APPROVED/DESIGN_RULES/BUILT/LINE186/guardian';

void _compareMaster(BaselineHarness h, String name) {
  if (!_masterNames.contains(name)) return;
  final masterFile = File('../PRODUCT/APPROVED/DESIGN_RULES/MASTERS/$name.png');
  final builtFile = File('$_out/screens/$name.png');
  final before = masterFile.readAsBytesSync();
  final after = builtFile.readAsBytesSync();
  final left = img.decodePng(before)!;
  final right = img.decodePng(after)!;
  expect([right.width, right.height], [left.width, left.height]);
  var count = 0, maxChannel = 0;
  var minX = left.width, minY = left.height, maxX = 0, maxY = 0;
  var squared = 0.0;
  for (var y = 0; y < left.height; y++) {
    for (var x = 0; x < left.width; x++) {
      final a = left.getPixel(x, y), b = right.getPixel(x, y);
      var differs = false;
      for (final pair in [(a.r, b.r), (a.g, b.g), (a.b, b.b), (a.a, b.a)]) {
        final delta = (pair.$1 - pair.$2).abs().toInt();
        squared += delta * delta;
        if (delta > maxChannel) maxChannel = delta;
        if (delta != 0) differs = true;
      }
      if (differs) {
        count++;
        if (x < minX) minX = x;
        if (y < minY) minY = y;
        if (x > maxX) maxX = x;
        if (y > maxY) maxY = y;
      }
    }
  }
  final comparison = img.Image(
    width: left.width * 2,
    height: left.height,
    numChannels: 4,
  );
  img.compositeImage(comparison, left);
  img.compositeImage(comparison, right, dstX: left.width);
  final pair = File(
    '$_evidence/comparisons/${name}__master_left_build_right.png',
  );
  pair.parent.createSync(recursive: true);
  pair.writeAsBytesSync(img.encodePng(comparison));
  final geometry = <String, Object?>{};
  for (final id in [
    'guardian-manager-title',
    'guardian-family-messages-top',
    'guardian-add-top',
    'guardian-card-draft-guardian-hassan',
    'guardian-card-add',
    'guardian_seekers_title_block',
    'guardian_seekers_chat',
    'guardian_invite',
    'guardian_seekers_card_0',
    'guardian-card-journey-label',
    'guardian-card-tile-draft-sara',
    'guardian-card-free-place-2',
    'guardian-card-summary-row',
    'guardian_seekers_journey_0_draft-sara',
    'guardian_seekers_summary_0',
  ]) {
    final target = _key(id);
    if (target.evaluate().length != 1) continue;
    final box = h.tester.getRect(target);
    geometry[id] = [box.left, box.top, box.width, box.height];
  }
  final words = <Map<String, Object?>>[];
  for (final element in find.byType(Text).evaluate()) {
    final text = element.widget as Text;
    final style = DefaultTextStyle.of(element).style.merge(text.style);
    final finder = find.byElementPredicate((e) => identical(e, element));
    final box = h.tester.getRect(finder);
    words.add({
      'text': text.data ?? text.textSpan?.toPlainText(),
      'font_size': style.fontSize,
      'font_weight': style.fontWeight?.value,
      'bounds': [box.left, box.top, box.width, box.height],
      'max_lines': text.maxLines,
      'overflow': text.overflow?.name,
    });
  }
  final notes = <String>[
    'Shared line185 header, navigation, text jobs, surfaces, shadows and contrast fallback retained; pixel differences are reported, never marked MATCH.',
    'Reference HTML rendering and actual Flutter glyph/anti-aliasing differ; actual text and geometry listed individually below.',
    if (name != 'dr16_guardian_tab__add_card')
      'Actual existing model stage fixtures differ from prototype: actual Sara Stage1 Salam Exchange; prototype dr14 Stage4 Faith & Values, dr17/dr18 Stage4 Family Review. Three-Journey capture retains each model person/stage.',
    'Header unread is actual state0 in this fixture; prototype pictures2. Separate real-arrival test proves selected-Seeker2→0→Invite-disabled→2 and consumption.',
    if (name == 'dr18_seekers_tab__guardian_basic')
      'Guardian Basic Chat has the required disabled dashed lock (Q258(2)); no enabled Chat action exists.',
    'All Guardian cards are flat with normal glass border; no Main gold edge or Add dashed/gold edge, as DR-ZYRA-440. Only plus/One monogram rings remain gold.',
  ];
  final result = {
    'master': masterFile.path,
    'master_sha256': sha256.convert(before).toString(),
    'build': builtFile.path,
    'build_sha256': sha256.convert(after).toString(),
    'comparison': pair.path,
    'size': [left.width, left.height],
    'pixel_result': count == 0 ? 'MATCH' : 'DIFFERENT',
    'different_pixels': count,
    'pixel_count': left.width * left.height,
    'different_pixel_fraction': count / (left.width * left.height),
    'difference_bounds_px': [minX, minY, maxX, maxY],
    'maximum_channel_difference': maxChannel,
    'mean_squared_channel_difference': squared / (left.width * left.height * 4),
    'golden_refreshed': false,
    'notes': notes,
    'logical_geometry': geometry,
    'rendered_text': words,
  };
  File('$_evidence/comparisons/$name.json').writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(result)}\n',
  );
}

void main() {
  setUpAll(() => baselineSetUp(evidenceRoot: '$_out/environment'));
  tearDownAll(baselineTearDown);

  testWidgets(
    'LINE186 whole-Circle mute suppresses attention while header keeps unread count',
    (t) async {
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final arrivals = <ZyraFamilyMessage>[];
      final model = ViewRequestDraftModel(capacity: 3)..seedJourneys(1);
      final h = BaselineHarness(
        t,
        group: 'line186_muted_header',
        reduceMotion: true,
        circleArrivalsFor: (seeker, viewer) =>
            seeker == 'draft-self' && viewer == 'draft-guardian-hassan'
            ? arrivals
            : const [],
      );
      await h.mount(
        guardian: true,
        previewClock: () => DateTime.utc(2026, 11, 12, 13),
        checkpoint: ZyraPreviewNavigationCheckpoint(
          guardian: true,
          model: model.snapshot(),
          tab: 3,
          pages: const [],
          circleMuteKeys: const [('draft-self', 'draft-guardian-hassan', null)],
        ),
      );
      ZyraConversationUnreadBadge badge() =>
          t.widget<ZyraConversationUnreadBadge>(
            find.ancestor(
              of: _key('guardian_seekers_chat'),
              matching: find.byType(ZyraConversationUnreadBadge),
            ),
          );
      expect(badge().unreadCount, 0);
      for (var i = 0; i < 2; i++) {
        arrivals.add(
          ZyraFamilyMessage(
            id: 'line186-muted-$i',
            senderId: 'draft-self',
            senderFirstName: 'Adam',
            body: 'Muted real Circle delivery $i',
            createdAt: DateTime.utc(2026, 11, 12, 12, i),
            unreadForMe: true,
          ),
        );
      }
      h.shellFixture.circleArrivalsChanged();
      await h.flush();
      expect(badge().unreadCount, 2);
      expect(h.latest.circleReadMessageKeys, isEmpty);
      // Selection emits the current checkpoint after arrival-only repaint.
      await h.tap('guardian_seekers_dot_target_1');
      await h.flush();
      expect(badge().unreadCount, 0);
      expect(h.latest.circleSuppressedAttentionKeys, {
        'draft-self:draft-guardian-hassan:line186-muted-0:draft-self',
        'draft-self:draft-guardian-hassan:line186-muted-1:draft-self',
      });
      await h.tap('guardian_seekers_dot_target_0');
      await h.flush();
      expect(badge().unreadCount, 2);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'LINE186 header unread follows selected Seeker and disables on Invite',
    (t) async {
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final arrivals = [
        for (var i = 0; i < 2; i++)
          ZyraFamilyMessage(
            id: 'line186-header-$i',
            senderId: 'draft-self',
            senderFirstName: 'Adam',
            body: 'Existing Circle delivery $i',
            createdAt: DateTime.utc(2026, 11, 12, 12, i),
            unreadForMe: true,
          ),
      ];
      final h = BaselineHarness(
        t,
        group: 'line186_header_unread',
        reduceMotion: true,
        circleArrivalsFor: (seeker, viewer) =>
            seeker == 'draft-self' && viewer == 'draft-guardian-hassan'
            ? arrivals
            : const [],
      );
      await h.mount(
        guardian: true,
        tab: 3,
        previewClock: () => DateTime.utc(2026, 11, 12, 13),
        model: ViewRequestDraftModel(capacity: 3)..seedJourneys(1),
      );
      ZyraConversationUnreadBadge badge() =>
          t.widget<ZyraConversationUnreadBadge>(
            find.ancestor(
              of: _key('guardian_seekers_chat'),
              matching: find.byType(ZyraConversationUnreadBadge),
            ),
          );
      expect(badge().unreadCount, 2);
      final previous = t
          .widget<IconButton>(_key('guardian_seekers_chat'))
          .onPressed!;
      await h.tap('guardian_seekers_dot_target_1');
      await h.flush();
      expect(badge().unreadCount, 0);
      previous();
      await h.flush();
      expect(h.latest.pages, isEmpty);
      await h.tap('guardian_seekers_dot_target_2');
      await h.flush();
      expect(badge().unreadCount, 0);
      expect(
        t.widget<IconButton>(_key('guardian_seekers_chat')).onPressed,
        isNull,
      );
      await h.tap('guardian_seekers_dot_target_0');
      await h.flush();
      expect(badge().unreadCount, 2);
      await h.tap('guardian_seekers_chat');
      h.assertPage('guardian_circle');
      final circle = t.widget<ZyraGuardianCircleScreen>(
        find.byType(ZyraGuardianCircleScreen),
      );
      expect(circle.seekerId, 'draft-self');
      expect(h.latest.circleReadMessageKeys, hasLength(2));
      expect(t.takeException(), isNull);
    },
  );

  for (final size in [const Size(430, 932), const Size(375, 667)]) {
    for (final scale in [1.0, 23 / 17]) {
      final suffix = size.width == 430 && scale == 1
          ? ''
          : '_${size.width.toInt()}_${scale == 1 ? 'normal' : 'cap'}';
      BaselineHarness harness(WidgetTester t) {
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        return BaselineHarness(
          t,
          group: 'line186_guardian$suffix',
          outputRoot: '$_out/screens',
          evidenceRoot: '$_out/environment',
          flatOutput: true,
          logicalSize: size,
          devicePixelRatio: 3,
          textScale: ZyraText.limitScaler(TextScaler.linear(scale)).scale(1),
          safePadding: size.width == 375
              ? const EdgeInsets.only(top: 20)
              : const EdgeInsets.only(top: 59, bottom: 34),
          reduceMotion: true,
        );
      }

      testWidgets('LINE186 Guardian cards and Add $suffix', (t) async {
        final h = harness(t);
        for (final count in [1, 3]) {
          final model = ViewRequestDraftModel(capacity: 3)..seedJourneys(count);
          await h.mount(tab: 3, model: model);
          expect(find.text('YOUR MAIN GUARDIAN'), findsOneWidget);
          expect(find.text('Hassan Khan'), findsOneWidget);
          final dots = t.widget<ZyraProfilesDots>(
            find.byType(ZyraProfilesDots),
          );
          expect(dots.count, 4);
          expect(_key('guardian-family-messages-top'), findsOneWidget);
          expect(find.text('Guardian Circle'), findsNothing);
          expect(find.text('Always shared'), findsOneWidget);
          await _shot(
            h,
            '${count == 1 ? 'dr14_guardian_tab__main_one_journey' : 'dr15_guardian_tab__main_three_journeys'}$suffix',
          );
          await line156Audit(
            h,
            'guardian_$count$suffix',
            outputRoot: '$_out/audit',
          );
        }
        await h.tap('guardian-card-dot-target-3');
        await h.flush();
        expect(find.text('Add a Guardian'), findsOneWidget);
        expect(
          t.widget<ZyraProfilesDots>(find.byType(ZyraProfilesDots)).index,
          3,
        );
        await _shot(h, 'dr16_guardian_tab__add_card$suffix');
        await line156Audit(h, 'guardian_add$suffix', outputRoot: '$_out/audit');
        await h.tap('guardian-card-add-button');
        h.assertPage('guardian_invite');
        expect(t.takeException(), isNull);
      });
      for (final basic in [false, true]) {
        testWidgets('LINE186 Seekers ${basic ? 'Basic' : 'One'} $suffix', (
          t,
        ) async {
          final h = harness(t);
          final model = ViewRequestDraftModel(capacity: 3)..seedJourneys(1);
          if (basic) {
            model.setSampleGuardianMembership(
              'draft-guardian-hassan',
              DraftGuardianMembership.basic,
            );
          }
          await h.mount(
            guardian: true,
            checkpoint: ZyraPreviewNavigationCheckpoint(
              guardian: true,
              model: model.snapshot(),
              tab: 3,
              pages: const [],
              guardianMembership: basic ? 'Guardian Basic' : 'Guardian One',
            ),
          );
          expect(_key('guardian_seekers_chat'), findsOneWidget);
          expect(find.text('Adam Khan'), findsOneWidget);
          expect(find.text('Past Journey summaries'), findsOneWidget);
          expect(find.text('Always shared'), findsOneWidget);
          expect(_key('guardian_seekers_circle_0'), findsNothing);
          expect(_key('guardian_seekers_journey_0_draft-sara'), findsOneWidget);
          await _shot(
            h,
            '${basic ? 'dr18_seekers_tab__guardian_basic' : 'dr17_seekers_tab__guardian_one'}$suffix',
          );
          await line156Audit(
            h,
            'seekers_${basic ? 'basic' : 'one'}$suffix',
            outputRoot: '$_out/audit',
          );
          await h.tap('guardian_seekers_chat');
          var circle = t.widget<ZyraGuardianCircleScreen>(
            find.byType(ZyraGuardianCircleScreen),
          );
          expect(circle.seekerFirstName, 'Adam');
          expect(circle.previewData!.canSend, !basic);
          await returnZyraPreviewPage(t);
          await h.flush();
          await h.tap('guardian_seekers_dot_target_1');
          await h.flush();
          await h.tap('guardian_seekers_chat');
          circle = t.widget<ZyraGuardianCircleScreen>(
            find.byType(ZyraGuardianCircleScreen),
          );
          expect(circle.seekerId, 'draft-linked-yusuf');
          expect(circle.previewData!.contexts, isEmpty);
          await returnZyraPreviewPage(t);
          await h.flush();
          await h.tap('guardian_seekers_menu_1');
          h.assertPage('guardian_seeker');
          expect(_key('guardian_circle'), findsNothing);
          expect(find.text('Not shared'), findsOneWidget);
          expect(t.takeException(), isNull);
        });
      }
    }
  }
}
