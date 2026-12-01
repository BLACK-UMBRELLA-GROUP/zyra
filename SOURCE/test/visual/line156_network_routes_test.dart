// PF-8/19/20: actual admitted Founder shell, shared Network and confirmation routes.
import 'dart:convert';
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zyra/config/zyra_internal_founder_policy.dart';
import 'package:zyra/dev/zyra_family_introduction_preview.dart';
import 'package:zyra/dev/zyra_one_journey_guardian_action.dart';
import 'package:zyra/dev/zyra_one_journey_guardian_tabs.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/main.dart' show supabase;
import 'package:zyra/services/zyra_account_state.dart';
import 'package:zyra/services/zyra_app_lock.dart';
import 'package:zyra/services/zyra_developer_access.dart';
import 'package:zyra/services/zyra_internal_preview_client.dart';
import 'package:zyra/services/zyra_local_prefs.dart';
import 'package:zyra/services/zyra_session_router.dart';
import 'package:zyra/state/zyra_developer_samples.dart';
import 'package:zyra/widgets/zyra_developer_title.dart';
import 'package:zyra/widgets/zyra_profiles_components.dart';
import 'baseline_capture_support.dart';
import 'line156_text_audit.dart';

const _capture = bool.fromEnvironment('ZYRA_LINE156_CAPTURE');
const _out = 'build/line156/network_routes';
const _owner = ZyraInternalFounderPolicy.approvedFounderUserId;
const _project = ZyraInternalFounderPolicy.approvedSupabaseUrl;
final _samples = ZyraDeveloperSamples.instance;
Finder key(String id) => find.byKey(ValueKey(id));
ZyraGuardianTabsPresentation view(WidgetTester t) =>
    t.widget(find.byType(ZyraGuardianTabsPresentation));
Map<String, Object?> session(int version) {
  String part(Object value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  const metadata = {'zyra_role': 'founder'};
  return {
    'access_token':
        '${part({'alg': 'HS256'})}.${part({'iss': '$_project/auth/v1', 'sub': _owner, 'exp': 4102444800, 'session_id': 'line156-network-synthetic-session', 'app_metadata': metadata, 'jti': 'fixture-$version'})}.${part([1])}',
    'refresh_token': 'synthetic-line156-network-refresh-$version',
    'token_type': 'bearer',
    'user': {
      'id': _owner,
      'aud': 'authenticated',
      'email': 'sample-admin@example.org',
      'created_at': '2026-11-12T00:00:00Z',
      'app_metadata': metadata,
    },
  };
}

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.runAsync(() => Future<void>.delayed(Duration.zero));
    await t.pump(const Duration(milliseconds: 80));
  }
}

Future<void> tap(WidgetTester t, String id) async {
  final target = key(id);
  expect(target, findsOneWidget);
  await t.ensureVisible(target);
  await t.tap(target);
  await settle(t);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  var refreshes = 0;
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final channel in [
      'com.llfbandit.app_links/messages',
      'com.llfbandit.app_links/events',
    ]) {
      messenger.setMockMethodCallHandler(
        MethodChannel(channel),
        (_) async => null,
      );
    }
    await Supabase.initialize(
      url: _project,
      publishableKey: 'synthetic-test-only',
      authOptions: const FlutterAuthClientOptions(
        autoRefreshToken: false,
        detectSessionInUri: false,
        localStorage: EmptyLocalStorage(),
      ),
      httpClient: MockClient((request) async {
        Object response = const [];
        if (request.url.path == '/auth/v1/token') {
          response = session(++refreshes);
        } else if (request.url.path == '/rest/v1/profiles') {
          response = [
            {
              'role': 'seeker',
              'first_name': 'Sample Admin',
              'gender': 'male',
              'location_text': 'Leeds',
            },
          ];
        } else if (request.url.path == '/rest/v1/subscriptions') {
          response = [
            {'plan_type': 'seeker_premium', 'expires_at': null},
          ];
        } else if (request.url.path.endsWith('/ages_for_one')) {
          response = 29;
        }
        return http.Response(
          jsonEncode(response),
          200,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    await baselineSetUp(evidenceRoot: null);
  });
  tearDownAll(() async {
    await baselineTearDown();
    await Supabase.instance.dispose();
  });
  setUp(() async {
    _samples.resetForAccountChange();
    // Match the established admission fixture: ordinary session resolution
    // precedes beginning the detached local preview, whose gate denies member routing.
    ZyraInternalPreviewClient.finishSignOut();
    ZyraAccountState.resetForTesting();
    ZyraAccountState.clearImagesForTesting = () async {};
    ZyraDeveloperAccess.setAuthorizedForTesting(true);
    await ZyraLocalPrefs.init();
    await supabase.auth.setInitialSession(jsonEncode(session(++refreshes)));
    await ZyraAccountState.synchronize(_owner);
  });
  tearDown(() {
    _samples.resetForAccountChange();
    ZyraAppLock.instance.clearForSignOut();
  });

  for (final size in [const Size(375, 812), const Size(430, 932)]) {
    for (final scale in [1.0, 1.3]) {
      final suffix = '${size.width.toInt()}x${size.height.toInt()}_s$scale';
      testWidgets('LINE156 Network normal routes and named masters $suffix', (
        t,
      ) async {
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        await t.runAsync(() async {
          debugDefaultTargetPlatformOverride = TargetPlatform.linux;
          try {
            await ZyraSessionRouter.resolveHome();
          } finally {
            debugDefaultTargetPlatformOverride = null;
          }
        });
        ZyraInternalPreviewClient.beginPreview();
        final access = ZyraDeveloperPanelAccess();
        final h = BaselineHarness(
          t,
          group: 'line156_network_$suffix',
          logicalSize: size,
          textScale: scale,
          flatOutput: true,
          outputRoot: _out,
          evidenceRoot: _out,
          reduceMotion: true,
        );
        await h.mount(
          guardian: true,
          shellWrapper: (shell) => ZyraDeveloperPanelHost(
            access: access,
            child: ZyraDeveloperSeekerScope(preview: true, child: shell),
          ),
          checkpoint: ZyraPreviewNavigationCheckpoint(
            guardian: true,
            tab: 0,
            pages: const [],
            model: ViewRequestDraftModel(capacity: 3).snapshot(),
          ),
        );
        await settle(t);
        await tap(t, 'dev_page_title');
        await tap(t, 'dev_view_as_2');
        await tap(t, 'dev_active_0');
        await tap(t, 'dev_done');
        await h.flush();

        Future<void> shot(String master) async {
          if (master.startsWith('g06')) {
            expect(find.text('Network'), findsOneWidget);
            expect(key('guardian_network_photo_dots'), findsOneWidget);
            final title = t.getRect(find.text('Network'));
            expect(title.top, greaterThanOrEqualTo(0));
            expect(title.bottom, lessThan(size.height));
          } else {
            expect(key('guardian_action_photo'), findsOneWidget);
            expect(
              t.getSize(key('guardian_action_monogram')),
              const Size(96, 96),
            );
            // The shared head keeps its 1 pt ring inside the 96 pt footprint.
            expect(t.getSize(key('guardian_action_photo')), const Size(94, 94));
          }
          if (_capture) {
            final old = debugDisableShadows;
            debugDisableShadows = false;
            try {
              void repaint(RenderObject object) {
                object.markNeedsPaint();
                object.visitChildren(repaint);
              }

              repaint(t.renderObject(key('zyra-founder-baseline-boundary')));
              await t.pump();
              await h.capture(
                'line156',
                master,
                suffix,
                'Actual verified Founder scope and normal Guardian Network route; synthetic auth HTTP only.',
                fileName: '${master}_$suffix.png',
              );
            } finally {
              debugDisableShadows = old;
            }
          }
          await line156Audit(h, '${master}_$suffix');
        }

        expect(find.text('Aisha Khan'), findsOneWidget);
        expect(find.text('London'), findsOneWidget);
        expect(find.text('Main Guardian · Father'), findsOneWidget);
        expect(key('guardian_previous'), findsNothing);
        expect(key('guardian_next'), findsNothing);
        final dots = t.widget<ZyraProfilesDots>(
          key('guardian_network_photo_dots'),
        );
        expect(dots.count, view(t).networkProfiles!.first.photos.length + 1);
        expect(dots.count, greaterThan(1));
        await shot('g06_network__for_adam');
        // A tap changes only the photo; the family stays Aisha.
        await t.tapAt(
          t.getRect(key('guardian_network_family_draft-aisha')).topLeft +
              const Offset(110, 50),
        );
        await h.flush();
        expect(h.latest.guardianTabs.networkIndex, 0);
        expect(
          t.widget<ZyraProfilesDots>(key('guardian_network_photo_dots')).index,
          1,
        );
        await shot('g06b_network__photo_2');
        await t.tapAt(
          t.getRect(key('guardian_network_family_draft-aisha')).topLeft +
              const Offset(110, 50),
        );
        await h.flush();
        // Return to details through the public photo dot, never a fixture route.
        await tap(t, 'guardian_network_photo_target_0');
        await tap(t, 'guardian_introduce_confirm');
        expect(find.byType(ZyraGuardianActionPage), findsOneWidget);
        expect(key('guardian_action_photo'), findsOneWidget);
        expect(find.text('Put Aisha forward to Adam?'), findsOneWidget);
        await shot('g07_introduce_to_adam__confirm');
        await tap(t, 'guardian_action_back');
        await tap(t, 'guardian_connect_confirm');
        expect(find.text('Sent to her Main Guardian'), findsOneWidget);
        await shot('fi05_connect__confirm_main');
        await tap(t, 'guardian_action_back');
        await tap(t, 'guardian_seeker');
        expect(find.text('Yusuf'), findsOneWidget);
        await tap(t, 'guardian_connect_confirm');
        expect(
          find.text('Yusuf’s Main Guardian approves first'),
          findsOneWidget,
        );
        await shot('fi06_connect__confirm_needs_approval');
        // The addressed callback carries Yusuf/Aisha. A mismatched family is refused.
        final current = view(t).onAction;
        current('connect_draft-yusuf:draft-noor');
        await h.flush();
        expect(_samples.familyIntroductions, isEmpty);
        await tap(t, 'guardian_connect_send');
        final sent = _samples.familyIntroductions.single;
        expect(sent.senderSeekerId, 'draft-yusuf');
        expect(sent.receiverSeekerId, 'draft-aisha');
        expect(sent.phase, ZyraFamilyIntroductionPhase.needsApproval);
        // A retained callback cannot send a second time from the returned page.
        current('connect_draft-yusuf:draft-aisha');
        await h.flush();
        expect(_samples.familyIntroductions, hasLength(1));
        await t.drag(
          key('guardian_network_family_swipe'),
          const Offset(-330, 0),
        );
        await h.flush();
        expect(h.latest.guardianTabs.networkIndex, 1);
        expect(find.text('Noor Patel'), findsOneWidget);
        final before = view(t).onAction;
        await tap(t, 'guardian_introduce_confirm');
        final confirm = view(t).onAction;
        await tap(t, 'guardian_action_back');
        confirm('introduce_draft-yusuf:draft-noor');
        before('network_introduce_draft-yusuf:draft-noor');
        await h.flush();
        expect(h.latest.pages, isEmpty);
        expect(h.latest.guardianTabs.introduced, isEmpty);
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox.shrink());
        await settle(t);
        access.dispose();
      });
    }
  }
}
