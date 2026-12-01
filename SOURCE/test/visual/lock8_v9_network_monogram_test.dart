// LOCK8 V9: actual admitted offline Network card; public identity only.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_one_journey_guardian_tabs.dart';
import 'package:zyra/widgets/zyra_profile_details_page.dart';
import 'package:zyra/models/seeker_profile.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/services/zyra_developer_access.dart';
import 'package:zyra/services/zyra_internal_preview_client.dart';
import 'package:zyra/theme/zyra_colors.dart';
import 'baseline_capture_support.dart';

// PF-8 supersedes the V9 initial-only rendering; retained captures stay local.
const output = 'build/line156/retained/v9';
const evidence = 'build/line156/retained/v9/audit';
const capture = bool.fromEnvironment('ZYRA_LOCK8_V9_CAPTURE');
Finder key(String id) => find.byKey(ValueKey(id));
ZyraGuardianTabsPresentation view(WidgetTester t) =>
    t.widget(find.byType(ZyraGuardianTabsPresentation));

Future<BaselineHarness> mount(
  WidgetTester t, {
  double scale = 1,
  int family = 0,
  int seeker = 0,
}) async {
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  final h = BaselineHarness(
    t,
    group: 'lock8_v9',
    outputRoot: output,
    evidenceRoot: evidence,
    flatOutput: true,
    textScale: scale,
  );
  await h.mount(
    guardian: true,
    checkpoint: ZyraPreviewNavigationCheckpoint(
      guardian: true,
      tab: 0,
      pages: const [],
      model: ViewRequestDraftModel(capacity: 3).snapshot(),
      guardianTabs: ZyraGuardianTabsSnapshot(
        networkIndex: family,
        seeker: seeker,
      ),
    ),
  );
  return h;
}

void publicIdentity(WidgetTester t, String id, String name) {
  final details = t.widget<ZyraProfileDetailsPage>(
    find.byType(ZyraProfileDetailsPage),
  );
  expect(details.profile.id, id);
  expect(details.profile.surnameLine, id == 'draft-aisha' ? 'Khan' : 'Patel');
  expect(details.profile.age, id == 'draft-aisha' ? 29 : 25);
  expect(details.profile.photos, isNotEmpty);
  expect(details.locationLabel, 'TOWN');
  expect(details.showCompatibility, isFalse);
  expect(details.mainGuardianDetail, isFalse);
  final avatar = key('concept_browse_details_avatar_$id');
  final compact = key('compact_photo_header_$id').evaluate().isNotEmpty;
  expect(
    key('${compact ? 'compact' : 'stacked'}_photo_header_$id'),
    findsOneWidget,
  );
  // PF-22–24 permits the 64pt portrait only in the actual measured compact
  // header. Fitting stacked cards retain their previous 72–150pt bounds.
  expect(t.getSize(avatar).width, compact ? 64 : inInclusiveRange(72, 150));
  final decoration = t.widget<Container>(avatar).decoration! as BoxDecoration;
  final isOne = id == 'draft-noor';
  expect(details.profile.seekerPlan, isOne ? ZyraPlan.one : ZyraPlan.basic);
  if (isOne) {
    final ring = decoration.border! as Border;
    expect(ring.top.width, 1.5);
    expect(ring.top.color, const Color.fromRGBO(169, 121, 46, .75));
    expect(find.text('ONE'), findsOneWidget);
  } else {
    expect(decoration.border, isNull);
    expect(find.text('ONE'), findsNothing);
  }
  final text = t.widget<Text>(find.text(name));
  expect(text.style!.fontSize, compact ? 24 : 28);
  expect(text.textAlign, compact ? TextAlign.start : TextAlign.center);
  expect(
    find.descendant(of: avatar, matching: find.byType(Image)),
    findsOneWidget,
  );
  expect(find.byKey(const ValueKey('guardian_network_monogram')), findsNothing);
}

Future<void> swipeFamily(BaselineHarness h, bool forward) async {
  await h.tester.drag(
    key('guardian_network_family_swipe'),
    Offset(forward ? -330 : 330, 0),
  );
  await h.flush();
}

Future<void> cap(BaselineHarness h, String name, double scale) async {
  if (!capture) return;
  await h.flush();
  await h.tester.runAsync(() async {
    final boundary = h.tester.renderObject<RenderRepaintBoundary>(
      key('zyra-founder-baseline-boundary'),
    );
    final image = await boundary.toImage(pixelRatio: 3);
    try {
      final file = File('$output/$name.png');
      await file.parent.create(recursive: true);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await file.writeAsBytes(bytes!.buffer.asUint8List());
      await File('$output/$name.json').writeAsString(
        const JsonEncoder.withIndent('  ').convert({
          'file': '$name.png',
          'width': image.width,
          'height': image.height,
          'logical_width': h.tester.view.physicalSize.width / 3,
          'logical_height': h.tester.view.physicalSize.height / 3,
          'text_scale': scale,
          'route': h.latest.pages,
          'tab': h.latest.tab,
          'reached': 'Actual admitted offline Founder Guardian Network shell.',
          'privacy':
              'PF-8 verified-viewer full public identity and admitted local photos.',
        }),
      );
    } finally {
      image.dispose();
    }
  });
}

Future<void> shadows(WidgetTester t, Future<void> Function() body) async {
  final semantics = t.ensureSemantics();
  final previous = debugDisableShadows;
  debugDisableShadows = false;
  try {
    await body();
  } finally {
    debugDisableShadows = previous;
    semantics.dispose();
  }
}

void main() {
  setUpAll(() => baselineSetUp(evidenceRoot: evidence));
  tearDownAll(baselineTearDown);
  setUp(() {
    ZyraDeveloperAccess.setMainAppFounderPreviewForTesting(true);
    ZyraInternalPreviewClient.beginPreview();
  });
  for (final family in [0, 1]) {
    testWidgets(
      'V9 family $family public monogram and semantics preserve card details',
      (t) => shadows(t, () async {
        final h = await mount(t, family: family, seeker: family);
        publicIdentity(
          t,
          family == 0 ? 'draft-aisha' : 'draft-noor',
          family == 0 ? 'Aisha Khan' : 'Noor Patel',
        );
        expect(
          find.text(family == 0 ? 'London' : 'Nottingham'),
          findsOneWidget,
        );
        for (final text in [
          'AGE',
          'TOWN',
          'NATIONALITY',
          'ETHNICITY',
          'Main Guardian · Father',
        ]) {
          expect(find.text(text), findsOneWidget);
        }
        expect(
          find.text(family == 0 ? 'British' : 'Bangladeshi'),
          findsWidgets,
        );
        expect(
          find.text(family == 0 ? 'Mixed heritage' : 'Bangladeshi'),
          findsWidgets,
        );
        expect(key('guardian_network_verified_check'), findsNothing);
        expect(find.text(family == 0 ? 'Adam' : 'Yusuf'), findsOneWidget);
        expect(key('guardian_seeker_chevron'), findsOneWidget);
        expect(
          ZyraGuardianTabsState.network.every((p) => p.guardianOne),
          isTrue,
        );
        final nav = t.getRect(key('compact-nav-surface'));
        for (final action in ['introduce_confirm', 'connect_confirm']) {
          final button = key('guardian_$action');
          expect(button.hitTestable(), findsOneWidget);
          expect(t.getRect(button).bottom + 8, lessThanOrEqualTo(nav.top));
        }
        expect(key('guardian_previous'), findsNothing);
        expect(key('guardian_next'), findsNothing);
        if (family == 0) await cap(h, 'g06_network_normal', 1);
      }),
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }
  for (final width in [430.0, 390.0]) {
    testWidgets(
      'V9 ${width.toInt()}pt at 200 percent text keeps details and actions reachable',
      (t) => shadows(t, () async {
        final h = await mount(t, scale: 2);
        t.view.physicalSize = Size(width * 3, 2532);
        await h.flush();
        publicIdentity(t, 'draft-aisha', 'Aisha Khan');
        await cap(h, 'g06_network_large_${width.toInt()}_top', 2);
        await t.ensureVisible(key('guardian_connect_confirm'));
        await h.flush();
        for (final action in ['introduce_confirm', 'connect_confirm']) {
          expect(key('guardian_$action').hitTestable(), findsOneWidget);
        }
        await cap(h, 'g06_network_large_${width.toInt()}_actions', 2);
        await h.tap('guardian_connect_confirm');
        await t.ensureVisible(key('guardian_action_back'));
        await h.flush();
        expect(key('guardian_connect_send').hitTestable(), findsOneWidget);
        await h.tap('guardian_action_back');
        expect(view(t).state.sent, isEmpty);
        expect(view(t).state.introduced, isEmpty);
      }),
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }
  testWidgets(
    'V9 existing introduction, connect and family navigation still use selected identity',
    (t) => shadows(t, () async {
      final h = await mount(t);
      await h.tap('guardian_introduce_confirm');
      await h.tap('guardian_introduce_send');
      expect(view(t).state.introduced, {'adam:aisha'});
      expect(find.text('Introduced'), findsOneWidget);
      await h.tap('guardian_connect_confirm');
      await h.tap('guardian_connect_send');
      expect(view(t).state.sent, {'aisha'});
      final sentLabel = find.text('Request sent');
      expect(sentLabel, findsOneWidget);
      expect(t.widget<Text>(sentLabel).style!.color, ZyraColors.goldText);
      await swipeFamily(h, true);
      expect(find.text('Noor Patel'), findsOneWidget);
      expect(find.text('Introduced'), findsNothing);
      expect(find.text('Request sent'), findsNothing);
      await swipeFamily(h, false);
      expect(find.text('Aisha Khan'), findsOneWidget);
      expect(find.text('Introduced'), findsOneWidget);
      expect(find.text('Request sent'), findsOneWidget);
    }),
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
