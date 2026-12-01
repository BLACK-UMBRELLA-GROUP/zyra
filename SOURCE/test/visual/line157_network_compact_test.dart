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
import 'package:zyra/widgets/zyra_photo_card_header.dart';
import 'baseline_capture_support.dart';
import 'line156_text_audit.dart';

const _capture = bool.fromEnvironment('ZYRA_LINE157_CAPTURE');
const _out = 'build/line157/network_compact';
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

  for (final size in [const Size(375, 667), const Size(430, 932)]) {
    for (final scale in [1.0, 1.3]) {
      final suffix = '${size.width.toInt()}x${size.height.toInt()}_s$scale';
      testWidgets('LINE157 actual Network compact $suffix', (t) async {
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

        final header = t.widget<ZyraPhotoCardHeader>(
          find.byType(ZyraPhotoCardHeader),
        );
        expect(
          header.compact,
          header.availableHeight <
              header.portraitSize + 12 + header.largeTextHeight,
        );
        if (size.height == 667) {
          expect(header.compact, isTrue);
          final avatar = key(
            'concept_browse_details_avatar_${header.identity}',
          );
          expect(t.getSize(avatar), const Size(64, 64));
        }
        if (size.height == 932 && scale == 1) expect(header.compact, isFalse);
        expect(find.text('Aisha Khan'), findsOneWidget);
        if (_capture) {
          final old = debugDisableShadows;
          debugDisableShadows = false;
          try {
            await h.prepareRasterFrame();
            await h.flush(auditText: false);
            await t.pumpAndSettle();
            await t.pump(const Duration(milliseconds: 2600));
            void repaint(RenderObject o) {
              o.markNeedsPaint();
              o.visitChildren(repaint);
            }

            repaint(t.renderObject(key('zyra-founder-baseline-boundary')));
            await t.pump();
            await h.capture(
              'line157',
              'network',
              suffix,
              'Actual admitted Network card. Local synthetic auth only.',
              fileName: 'network_$suffix.png',
            );
          } finally {
            debugDisableShadows = old;
          }
        }
        await line156Audit(h, 'network', outputRoot: '$_out/audit');
        final dots = t.widget<ZyraProfilesDots>(
          key('guardian_network_photo_dots'),
        );
        expect(dots.index, 0);
        await t.tapAt(
          t.getRect(key('guardian_network_family_draft-aisha')).topLeft +
              const Offset(120, 50),
        );
        await h.flush();
        expect(
          t.widget<ZyraProfilesDots>(key('guardian_network_photo_dots')).index,
          1,
        );
        expect(t.takeException(), isNull);
      });
    }
  }
}
