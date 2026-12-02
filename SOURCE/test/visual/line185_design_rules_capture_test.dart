// LOCK52 §§1–8: focused real Founder routes, isolated captures and cap checks.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:zyra/dev/zyra_limits_preview.dart';
import 'package:zyra/dev/zyra_guardian_circle_preview.dart';
import 'package:zyra/dev/zyra_circle_topics_presentation.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/main.dart' show ZyraApp;
import 'package:zyra/models/zyra_error_state.dart';
import 'package:zyra/services/zyra_family_messaging_service.dart';
import 'package:zyra/theme/zyra_colors.dart';
import 'package:zyra/theme/zyra_text.dart';
import 'package:zyra/widgets/zyra_confirm_sheet.dart';
import 'package:zyra/widgets/zyra_full_screen_error.dart';

import '../support/zyra_rendered_text_contrast.dart';
import 'baseline_capture_support.dart';

const _capture = bool.fromEnvironment('ZYRA_LINE185_CAPTURE');
const _headerDiagnostics = bool.fromEnvironment(
  'ZYRA_LINE185_HEADER_DIAGNOSTICS',
);
const _root = String.fromEnvironment(
  'ZYRA_LINE185_CAPTURE_DIR',
  defaultValue: 'build/line185',
);
const _sara = 'draft-sara';
const _amira = 'draft-amira';
const _captureSources = [
  'lib/dev/zyra_circle_discussion_archive.dart',
  'lib/dev/zyra_circle_topics_presentation.dart',
  'lib/dev/zyra_compatibility_artwork.dart',
  'lib/dev/zyra_draft_browse_utility_presentation.dart',
  'lib/dev/zyra_draft_compatibility_presentation.dart',
  'lib/dev/zyra_draft_compatibility_score_designs.dart',
  'lib/dev/zyra_draft_compatibility_store_presentation.dart',
  'lib/dev/zyra_draft_journey_bio_presentation.dart',
  'lib/dev/zyra_draft_local_code_page.dart',
  'lib/dev/zyra_draft_safety_advice_presentation.dart',
  'lib/dev/zyra_draft_timeline_presentation.dart',
  'lib/dev/zyra_email_settings_preview.dart',
  'lib/dev/zyra_first_tour_overlay.dart',
  'lib/dev/zyra_full_profile_preview.dart',
  'lib/dev/zyra_guardian_before_pay_preview.dart',
  'lib/dev/zyra_guardian_circle_topic_options.dart',
  'lib/dev/zyra_guardian_history_presentation.dart',
  'lib/dev/zyra_help_safety_preview.dart',
  'lib/dev/zyra_journey_peer_guardians_presentation.dart',
  'lib/dev/zyra_legal_reader_preview.dart',
  'lib/dev/zyra_limits_preview.dart',
  'lib/dev/zyra_membership_preview.dart',
  'lib/dev/zyra_offers_preview.dart',
  'lib/dev/zyra_one_journey_account_presentation.dart',
  'lib/dev/zyra_one_journey_browse_designs.dart',
  'lib/dev/zyra_one_journey_card_content.dart',
  'lib/dev/zyra_one_journey_circle_topics_state.dart',
  'lib/dev/zyra_one_journey_concept_shell.dart',
  'lib/dev/zyra_one_journey_discovery_presentation.dart',
  'lib/dev/zyra_one_journey_filters_presentation.dart',
  'lib/dev/zyra_one_journey_guardian_action.dart',
  'lib/dev/zyra_one_journey_guardian_cards.dart',
  'lib/dev/zyra_one_journey_guardian_family_sheet.dart',
  'lib/dev/zyra_one_journey_guardian_info_presentation.dart',
  'lib/dev/zyra_one_journey_guardian_seeker.dart',
  'lib/dev/zyra_one_journey_guardian_seekers.dart',
  'lib/dev/zyra_one_journey_guardian_tabs.dart',
  'lib/dev/zyra_one_journey_journey_presentation.dart',
  'lib/dev/zyra_one_journey_location_sheet.dart',
  'lib/dev/zyra_one_journey_monogram_presentation.dart',
  'lib/dev/zyra_one_journey_options.dart',
  'lib/dev/zyra_one_journey_options_page.dart',
  'lib/dev/zyra_one_journey_phone_access.dart',
  'lib/dev/zyra_one_journey_settings_details.dart',
  'lib/dev/zyra_one_journey_switch_signup_preview.dart',
  'lib/dev/zyra_one_journey_tab.dart',
  'lib/dev/zyra_pause_private_preview.dart',
  'lib/dev/zyra_planned_bio_onboarding_flow.dart',
  'lib/dev/zyra_planned_compatibility_editors.dart',
  'lib/dev/zyra_planned_edit_photos_screen.dart',
  'lib/dev/zyra_planned_family_messaging_screens.dart',
  'lib/dev/zyra_planned_help_support_screen.dart',
  'lib/dev/zyra_planned_identity_verification_screen.dart',
  'lib/dev/zyra_planned_my_profile_preview_screen.dart',
  'lib/dev/zyra_planned_seeker_guardian_designs.dart',
  'lib/dev/zyra_planned_zyra_code_screen.dart',
  'lib/dev/zyra_planned_zyra_one_upgrade_page.dart',
  'lib/dev/zyra_planned_zyra_sample_activity.dart',
  'lib/dev/zyra_privacy_security_preview.dart',
  'lib/dev/zyra_profile_small_pages_preview.dart',
  'lib/dev/zyra_request_activity_presentation.dart',
  'lib/dev/zyra_request_capacity_choice.dart',
  'lib/dev/zyra_signup_preferences_preview.dart',
  'lib/dev/zyra_signup_preview.dart',
  'lib/dev/zyra_subscription_wallet_preview.dart',
  'lib/main.dart',
  'lib/screens/journey/journey_flow_screen.dart',
  'lib/screens/wali/wali_gn_shared.dart',
  'lib/screens/wali/wali_seekers_screen.dart',
  'lib/theme/zyra_button_style.dart',
  'lib/theme/zyra_card_metrics.dart',
  'lib/theme/zyra_colors.dart',
  'lib/theme/zyra_text.dart',
  'lib/widgets/floating_nav_bar.dart',
  'lib/widgets/onboarding_scaffold.dart',
  'lib/widgets/searchable_list_picker.dart',
  'lib/widgets/zyra_account_switch_sheet.dart',
  'lib/widgets/zyra_browse_designs.dart',
  'lib/widgets/zyra_compatibility_area_row.dart',
  'lib/widgets/zyra_confirm_sheet.dart',
  'lib/widgets/zyra_edit_profile_presentation.dart',
  'lib/widgets/zyra_floating_surface.dart',
  'lib/widgets/zyra_focus_dashboard.dart',
  'lib/widgets/zyra_full_screen_error.dart',
  'lib/widgets/zyra_full_screen_profile_gallery.dart',
  'lib/widgets/zyra_glass_dialog.dart',
  'lib/widgets/zyra_guardian_add_card.dart',
  'lib/widgets/zyra_guardian_dashboard_profile_card.dart',
  'lib/widgets/zyra_help_support_page.dart',
  'lib/widgets/zyra_info_row.dart',
  'lib/widgets/zyra_invitation_outline.dart',
  'lib/widgets/zyra_known_person_code_content.dart',
  'lib/widgets/zyra_membership_choices.dart',
  'lib/widgets/zyra_menu_sheet.dart',
  'lib/widgets/zyra_message_receipt.dart',
  'lib/widgets/zyra_onboarding_account_exit.dart',
  'lib/widgets/zyra_onboarding_direction_style.dart',
  'lib/widgets/zyra_photo_rules_card.dart',
  'lib/widgets/zyra_profile_content_sheet.dart',
  'lib/widgets/zyra_profile_details_page.dart',
  'lib/widgets/zyra_profile_name_block.dart',
  'lib/widgets/zyra_profiles_components.dart',
  'lib/widgets/zyra_purchase_fine_print.dart',
  'lib/widgets/zyra_request_tab_pill.dart',
  'lib/widgets/zyra_state_widgets.dart',
  'test/browse_options_menu_test.dart',
  'test/browse_screen_invitation_frame_test.dart',
  'test/draft_journey_end_presentation_test.dart',
  'test/family_circle_preview_authority_test.dart',
  'test/family_messaging_foundation_test.dart',
  'test/filters_lock10_accessibility_test.dart',
  'test/filters_lock10_v7_test.dart',
  'test/floating_nav_confirmation_layout_test.dart',
  'test/full_screen_error_test.dart',
  'test/global_app_surface_test.dart',
  'test/guardian_card_interaction_test.dart',
  'test/guardian_circle_close_integration_test.dart',
  'test/guardian_circle_discussion_bubble_test.dart',
  'test/guardian_circle_picker_styles_test.dart',
  'test/guardian_circle_topic_options_test.dart',
  'test/guardian_dashboard_greeting_test.dart',
  'test/guardian_focus_dashboard_test.dart',
  'test/guardian_info_lock3_test.dart',
  'test/help_support_preview_reuse_test.dart',
  'test/inline_invitation_presentation_test.dart',
  'test/journey_options_v3_layout_test.dart',
  'test/journey_peer_guardians_presentation_test.dart',
  'test/journey_ui_round_identity_fit_test.dart',
  'test/line121_signup_preview_widget_test.dart',
  'test/line126_filter_segments_fit_test.dart',
  'test/line146_q241_disclosure_test.dart',
  'test/line149_accepted_integration_test.dart',
  'test/line156_shared_style_test.dart',
  'test/local_code_page_lock9_test.dart',
  'test/lock15_quick_access_and_swipe_test.dart',
  'test/lock33_other_names_test.dart',
  'test/lock33_profile_names_test.dart',
  'test/membership_wallet_visual_test.dart',
  'test/menu_sheet_sizing_test.dart',
  'test/one_journey_current_presentation_test.dart',
  'test/one_journey_ended_card_test.dart',
  'test/one_journey_guardian_agreement_flow_test.dart',
  'test/one_journey_monthly_capacity_widget_test.dart',
  'test/one_journey_portrait_card_layout_test.dart',
  'test/one_journey_theme_actions_test.dart',
  'test/popup_style_consistency_test.dart',
  'test/profile_photo_aperture_test.dart',
  'test/profile_tab_monogram_contract_test.dart',
  'test/request_shell_titles_circle_test.dart',
  'test/requests_guardians_lock2_shell_test.dart',
  'test/support/lock52_card_navigation_driver.dart',
  'test/support/zyra_natural_scroll_expectation.dart',
  'test/timeline_introductions_truth_test.dart',
  'test/view_request_draft_widget_test.dart',
  'test/visual/baseline_capture_support.dart',
  'test/visual/compatibility_loop_capture_test.dart',
  'test/visual/guardian_dashboard_profile_card_visual_test.dart',
  'test/visual/line103_circle_unread_and_mute_test.dart',
  'test/visual/line114_card_surface_visual_test.dart',
  'test/visual/line144_help_safety_audit_test.dart',
  'test/visual/line146_limits_capture_test.dart',
  'test/visual/line148_lock50_rebase_proof_test.dart',
  'test/visual/line151_phone_batch_capture_test.dart',
  'test/visual/line185_design_rules_capture_test.dart',
  'test/visual/line81_compatibility_topics_test.dart',
  'test/visual/line81_profiles_swipe_test.dart',
  'test/visual/line82_swipe_edges_test.dart',
  'test/visual/line88_guardian_compatibility_test.dart',
  'test/visual/lock10_filters_capture_test.dart',
  'test/visual/lock10_v7fix_capture_test.dart',
  'test/visual/lock11_location_capture_test.dart',
  'test/visual/lock13_journey_tab_test.dart',
  'test/visual/lock14_ivory_capture_test.dart',
  'test/visual/lock15_focus_capture_test.dart',
  'test/visual/lock19_guardian_card_capture_test.dart',
  'test/visual/lock22_safety_advice_v6_capture_test.dart',
  'test/visual/lock22_v3_empty_states_test.dart',
  'test/visual/lock24_tab_spacing_test.dart',
  'test/visual/lock8_v9_network_monogram_test.dart',
  'test/visual/zyra_compatibility_choices_visual_test.dart',
  'test/visual/zyra_draft_compatibility_reveal_visual_test.dart',
  'test/zyra_browse_gallery_design_test.dart',
  'test/zyra_browse_photo_renderer_test.dart',
  'test/zyra_clearer_text_label_fit_test.dart',
  'test/zyra_clearer_text_profile_fact_fit_test.dart',
  'test/zyra_clearer_text_theme_test.dart',
  'test/zyra_code_capture_lifetime_test.dart',
  'test/zyra_compatibility_design_choices_test.dart',
  'test/zyra_developer_panel_entry_test.dart',
  'test/zyra_draft_browse_utility_presentation_test.dart',
  'test/zyra_draft_compatibility_presentation_test.dart',
  'test/zyra_draft_compatibility_route_test.dart',
  'test/zyra_draft_compatibility_score_designs_test.dart',
  'test/zyra_draft_journey_bio_presentation_test.dart',
  'test/zyra_invitation_outline_test.dart',
  'test/zyra_ivory_lock14_test.dart',
  'test/zyra_membership_choices_test.dart',
  'test/zyra_one_upgrade_fit_test.dart',
  'test/zyra_photo_text_fade_test.dart',
  'test/zyra_profile_details_first_test.dart',
  'test/zyra_request_activity_presentation_test.dart',
  'test/zyra_request_capacity_choice_test.dart',
  'test/zyra_request_page_titles_test.dart',
  'test/zyra_subscription_wallet_preview_test.dart',
  'test/zyra_unlock_score_disclosure_test.dart',
];
Map<String, String> _sourceHashes() => {
  for (final path in _captureSources)
    path: sha256.convert(File(path).readAsBytesSync()).toString(),
};
List<Map<String, Object?>> _captureInventory() {
  final folder = Directory('$_root/screens');
  if (!folder.existsSync()) return [];
  final files = folder.listSync().whereType<File>().toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  return [
    for (final file in files)
      {
        'path': file.path,
        'bytes': file.lengthSync(),
        'sha256': sha256.convert(file.readAsBytesSync()).toString(),
      },
  ];
}

Map<String, String> _masterHashes() => {
  for (final file
      in Directory(
        '../PRODUCT/APPROVED/DESIGN_RULES/MASTERS',
      ).listSync().whereType<File>().where(
        (file) => RegExp(r'/dr(0[1-9]|1[0-3])_.*\.png$').hasMatch(file.path),
      ))
    file.path: sha256.convert(file.readAsBytesSync()).toString(),
};
late Map<String, String> _masterBefore;
late Map<String, String> _sourceBefore;
late List<Map<String, Object?>> _inventoryBefore;
final _comparisons = <String, Map<String, Object?>>{};

Finder _key(String id) => find.byKey(ValueKey(id));

Widget _limited(Widget child) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      textScaler: ZyraText.limitScaler(MediaQuery.textScalerOf(context)),
    ),
    child: child,
  ),
);

BaselineHarness _harness(
  WidgetTester tester,
  String id,
  double scale, {
  Size size = const Size(430, 932),
  ZyraCirclePreviewArrivals? circleArrivalsFor,
}) {
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  return BaselineHarness(
    tester,
    group:
        'line185_${id}_${size.width.toInt()}_${scale == 1 ? 'normal' : 'large'}',
    outputRoot: '$_root/screens',
    evidenceRoot: '$_root/screens',
    flatOutput: true,
    textScale: ZyraText.limitScaler(TextScaler.linear(scale)).scale(1),
    logicalSize: size,
    devicePixelRatio: 3,
    safePadding: size.width == 375
        ? const EdgeInsets.only(top: 20)
        : const EdgeInsets.only(top: 59, bottom: 34),
    reduceMotion: true,
    circleArrivalsFor: circleArrivalsFor,
  );
}

Future<void> _mount(
  BaselineHarness h, {
  int tab = 0,
  List<String> pages = const [],
  ViewRequestDraftModel? model,
  String personId = _sara,
  int requestsTab = 0,
  int waiting = 0,
}) => h.mount(
  shellWrapper: _limited,
  tab: tab,
  pages: pages,
  model: model ?? ViewRequestDraftModel(capacity: 3),
  personId: personId,
  requestsTab: requestsTab,
  seededWaitingRequests: waiting,
);

void _repaint(RenderObject node) {
  node.visitChildren(_repaint);
  node.markNeedsPaint();
}

Map<String, Object?> _compare(String master) {
  final masterFile = File(
    '../PRODUCT/APPROVED/DESIGN_RULES/MASTERS/$master.png',
  );
  final buildFile = File('$_root/screens/$master.png');
  final left = img.decodePng(masterFile.readAsBytesSync())!;
  final right = img.decodePng(buildFile.readAsBytesSync())!;
  expect([right.width, right.height], [left.width, left.height]);
  var differentPixels = 0;
  var maxChannel = 0.0, squared = 0.0;
  for (var y = 0; y < left.height; y++) {
    for (var x = 0; x < left.width; x++) {
      final a = left.getPixel(x, y), b = right.getPixel(x, y);
      var differs = false;
      for (final delta in [
        (a.r - b.r).abs(),
        (a.g - b.g).abs(),
        (a.b - b.b).abs(),
        (a.a - b.a).abs(),
      ]) {
        if (delta != 0) differs = true;
        if (delta > maxChannel) maxChannel = delta.toDouble();
        squared += delta * delta;
      }
      if (differs) differentPixels++;
    }
  }
  final output = img.Image(
    width: left.width * 2,
    height: left.height,
    numChannels: 4,
  );
  img.compositeImage(output, left);
  img.compositeImage(output, right, dstX: left.width);
  final file = File(
    '$_root/comparisons/${master}__master_left_build_right.png',
  );
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(img.encodePng(output));
  return {
    'master': masterFile.path,
    'build': buildFile.path,
    'comparison': file.path,
    'different_pixels': differentPixels,
    'pixel_count': left.width * left.height,
    'different_pixel_fraction': differentPixels / (left.width * left.height),
    'maximum_channel_difference': maxChannel,
    'mean_squared_channel_difference': squared / (left.width * left.height * 4),
    'pixel_result': differentPixels == 0 ? 'MATCH' : 'DIFFERENT',
    'threshold': 'exact pixels; no tolerance changed',
  };
}

List<Map<String, Object?>> _textMetrics(WidgetTester tester) {
  final rows = <Map<String, Object?>>[];
  for (final element in find.byType(Text).evaluate()) {
    final text = element.widget as Text;
    final style = DefaultTextStyle.of(element).style.merge(text.style);
    final scaler = text.textScaler ?? MediaQuery.textScalerOf(element);
    final paragraphs = find.descendant(
      of: find.byElementPredicate((candidate) => identical(candidate, element)),
      matching: find.byType(RichText),
    );
    final paragraph = paragraphs.evaluate().isEmpty
        ? null
        : tester.renderObject<RenderParagraph>(paragraphs.first);
    final top = paragraph?.localToGlobal(Offset.zero);
    final baseline = paragraph?.getDryBaseline(
      paragraph.constraints,
      TextBaseline.alphabetic,
    );
    rows.add({
      'text': text.data ?? text.textSpan?.toPlainText(),
      'size': style.fontSize,
      'scaled_size': style.fontSize == null
          ? null
          : scaler.scale(style.fontSize!),
      'weight': style.fontWeight?.value,
      'colour': style.color?.toARGB32(),
      'letter_spacing': style.letterSpacing,
      'line_height': style.height,
      'max_lines': text.maxLines,
      'overflow': text.overflow?.name,
      'paragraph_left': top?.dx,
      'paragraph_top': top?.dy,
      'baseline_method': 'RenderParagraph.getDryBaseline(actualconstraints)',
      'paragraph_width': paragraph?.size.width,
      'paragraph_height': paragraph?.size.height,
      'alphabetic_baseline': top == null || baseline == null
          ? null
          : top.dy + baseline,
      'exceeds_max_lines': paragraph?.didExceedMaxLines,
    });
  }
  return rows;
}

final _headerRows = <String, Object?>{};

const _pageHeaderNames = {
  'dr01_sheet__privacy_data': 'Settings',
  'dr02_full__notifications_emails': 'Notifications & emails',
  'dr03_buttons__journey_options': 'Journey',
  'dr04_buttons__request_card_open': 'Journey requests',
  'dr06_text__compatibility_page1': 'Compatibility score',
  'dr07_text__settings': 'Settings',
  'dr08_tabs__journey_requests': 'Journey requests',
  'dr09_tabs__guardian_circle': 'Guardian Circle',
  'dr10_filters__show_profiles': 'Filters',
  'dr11_what_guardians_can_do': 'What Guardians can do',
  'dr12_sheet__confirm_hide': 'Profiles',
  'dr13_sheet__requests_full': 'Profiles',
};

Future<void> _frame(BaselineHarness h, String master, double scale) async {
  final tester = h.tester;
  await h.flush();
  expect(tester.takeException(), isNull, reason: '$master layout');
  final title = _pageHeaderNames[master];
  if (h.logicalSize == const Size(430, 932) && scale == 1 && title != null) {
    await h.prepareRasterFrame();
    final headers = _textMetrics(
      tester,
    ).where((row) => row['text'] == title && row['size'] == 28).toList();
    expect(headers, hasLength(1), reason: '$master exact page header');
    expect(
      headers.single['alphabetic_baseline'],
      closeTo(101.7, 1),
      reason: 'Q256 one page header baseline at 430×932 normal',
    );
    expect(
      headers.single['paragraph_left'],
      closeTo(20, .01),
      reason: 'LOCK52 shared page side spacing',
    );
    expect(headers.single['weight'], 300);
    expect(headers.single['line_height'], 1.2);
  }
  if (_headerDiagnostics) {
    await h.prepareRasterFrame();
    final headers = _textMetrics(
      tester,
    ).where((row) => row['size'] == 28).toList();
    _headerRows['${master}__$scale'] = headers;
    debugPrint(
      'LINE185_HEADER_JSON ${jsonEncode({'master': master, 'scale': scale, 'headers': headers})}',
    );
  }
  if (!_capture) return;
  final name = scale == 1 ? master : '${master}__large';
  final old = debugDisableShadows;
  try {
    debugDisableShadows = false;
    await tester.pump(const Duration(milliseconds: 2600));
    await h.prepareRasterFrame();
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      _key('zyra-founder-baseline-boundary'),
    );
    _repaint(boundary);
    await tester.pump();
    await h.capture(
      'design_rules',
      master,
      'line185',
      'Actual offline Founder route with shared locked text/surface rules.',
      fileName: '$name.png',
    );
    final audit = await auditZyraRenderedText(tester, boundary);
    expect(
      audit.failures,
      isEmpty,
      reason: '$master actual-background text contrast',
    );
    final typography = _textMetrics(tester);
    await tester.runAsync(() async {
      final comparison = scale == 1 ? _compare(master) : null;
      if (comparison != null) _comparisons[master] = comparison;
      final file = File('$_root/reports/$name.json');
      await file.parent.create(recursive: true);
      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert({
          'master': master,
          'capture': 'screens/$name.png',
          'logical_size': [h.logicalSize.width, h.logicalSize.height],
          'device_pixel_ratio': 3,
          'text_scale': h.textScale,
          'locked_maximum_scale': ZyraText.maximumTextScale,
          'pages': h.latest.pages,
          'tab': h.latest.tab,
          'typography': typography,
          'page_header': [
            for (final row in typography)
              if (row['text'] == title && row['size'] == 28) row,
          ],
          'normal_header_target_baseline_pt': 101.7,
          'normal_header_tolerance_pt': 1,
          'rendered_text_audit': audit.toJson(),
          'comparison': comparison,
          'audit_scope':
              'Observed exact frame; Q255/Q256 and Q257(1)-(4) applied; Q259 full-page card headlines use Title28; only the Basic Requests full ending remains held. Pixel comparison has no tolerance or golden refresh.',
        }),
      );
    });
  } finally {
    debugDisableShadows = old;
  }
  expect(tester.takeException(), isNull, reason: '$master raster');
}

Future<void> _openPrivacy(BaselineHarness h) async {
  await _mount(h, tab: 4, pages: const ['settings']);
  await h.tap('concept_settings_privacyData');
  expect(_key('profile_content_sheet'), findsOneWidget);
  expect(find.text('Privacy & data'), findsOneWidget);
}

Future<void> _openCircle(BaselineHarness h) async {
  final model = ViewRequestDraftModel(capacity: 3);
  expect(model.seedJourneys(1), isTrue);
  await _mount(h, tab: 3, pages: const ['guardian_circle'], model: model);
  expect(_key('circle_topics_all'), findsOneWidget);
}

void main() {
  setUpAll(() async {
    await baselineSetUp(evidenceRoot: null);
    _sourceBefore = _sourceHashes();
    _masterBefore = _capture ? _masterHashes() : <String, String>{};
    if (_capture) {
      expect(_masterBefore, hasLength(13));
    }
    _inventoryBefore = _captureInventory();
  });
  tearDownAll(() async {
    final sourceAfter = _sourceHashes();
    final masterAfter = _capture ? _masterHashes() : <String, String>{};
    expect(
      masterAfter,
      _masterBefore,
      reason: 'Locked masters must stay unchanged during capture.',
    );
    if (_headerDiagnostics) {
      final file = File('$_root/HEADER_DIAGNOSTICS.json');
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert(_headerRows),
      );
    }
    if (_capture) {
      final receipt = File('$_root/CAPTURE_MANIFEST.json');
      receipt.parent.createSync(recursive: true);
      receipt.writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert({
          'masters_before': _masterBefore,
          'masters_after': masterAfter,
          'masters_unchanged_during_capture': mapEquals(
            _masterBefore,
            masterAfter,
          ),
          'source_before': _sourceBefore,
          'source_after': sourceAfter,
          'source_unchanged_during_capture': mapEquals(
            _sourceBefore,
            sourceAfter,
          ),
          'inventory_before': _inventoryBefore,
          'inventory_after': _captureInventory(),
          'comparisons': _comparisons,
          'goldens_refreshed': <String>[],
        }),
      );
    }
    await baselineTearDown();
    expect(
      sourceAfter,
      _sourceBefore,
      reason: 'Every captured frame must have one unchanged source snapshot.',
    );
  });
  testWidgets('nested Profile sheets restore their original parent backdrop', (
    tester,
  ) async {
    final h = _harness(tester, 'nested_sheets', 1);
    await _openPrivacy(h);
    await h.tap('help_row_Download my data');
    expect(h.latest.pages.last, 'help_data');
    expect(find.text('Privacy & data'), findsOneWidget);
    await tester.tapAt(const Offset(215, 130));
    await h.flush();
    expect(h.latest.pages.last, 'help_privacy');
    expect(find.text('Privacy & data'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    await tester.tapAt(const Offset(215, 130));
    await h.flush();
    expect(h.latest.pages.last, 'settings');
    expect(_key('profile_content_sheet'), findsNothing);
  });
  for (final scale in [1.0, ZyraText.maximumTextScale]) {
    final suffix = scale == 1 ? 'normal' : 'maximum';
    testWidgets('dr01 Privacy content sheet and dismissal $suffix', (
      tester,
    ) async {
      final h = _harness(tester, 'dr01', scale);
      await _openPrivacy(h);
      await _frame(h, 'dr01_sheet__privacy_data', scale);
      await tester.tapAt(const Offset(10, 30));
      await h.flush();
      h.assertPage('settings');
      await h.tap('concept_settings_privacyData');
      await tester.drag(
        _key('profile_content_sheet_handle'),
        const Offset(0, 220),
      );
      await h.flush();
      h.assertPage('settings');
    });
    testWidgets('dr02 Notifications and emails full page $suffix', (
      tester,
    ) async {
      final h = _harness(tester, 'dr02', scale);
      await _mount(h, tab: 4, pages: const ['settings']);
      await h.tap('concept_settings_notificationSettings');
      expect(_key('profile_content_sheet'), findsNothing);
      expect(find.text('Notifications & emails'), findsOneWidget);
      await _frame(h, 'dr02_full__notifications_emails', scale);
    });
    testWidgets('dr03 Journey options real navigation $suffix', (tester) async {
      final h = _harness(tester, 'dr03', scale);
      final model = ViewRequestDraftModel(capacity: 3);
      expect(model.seedJourneys(1), isTrue);
      await _mount(h, tab: 1, model: model);
      await h.tap('draft_journey_options_$_sara');
      h.assertPage('journey_options');
      await _frame(h, 'dr03_buttons__journey_options', scale);
    });
    testWidgets('dr04 Open received request card $suffix', (tester) async {
      final h = _harness(tester, 'dr04', scale);
      final model = ViewRequestDraftModel(capacity: 3);
      expect(model.seedReceived(_amira), isTrue);
      await _mount(h, tab: 2, model: model);
      await h.tap('concept-my-requests');
      h.assertPage('requests');
      await h.tap('concept_request_${_amira}_header');
      await _frame(h, 'dr04_buttons__request_card_open', scale);
    });
    testWidgets('dr05 Actual offline error and working action $suffix', (
      tester,
    ) async {
      final h = _harness(tester, 'dr05', scale);
      var attempts = 0;
      await h.mountPresentation(
        child: _limited(
          ZyraFullScreenError(
            kind: ZyraErrorKind.offline,
            referenceCode: 'ZS-48213',
            onPrimary: () async {
              attempts++;
            },
          ),
        ),
        checkpoint: ZyraPreviewNavigationCheckpoint(
          guardian: false,
          model: ViewRequestDraftModel(capacity: 3).snapshot(),
          tab: 0,
          pages: const [],
        ),
      );
      await _frame(h, 'dr05_error__offline', scale);
      await h.tap('zyra_error_primary');
      expect(attempts, 1);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
    testWidgets('dr06 Revealed Compatibility score $suffix', (tester) async {
      final h = _harness(tester, 'dr06', scale);
      await _mount(h, pages: const ['compatibility']);
      await h.tap('draft_compatibility_reveal');
      expect(find.text('OVERALL COMPATIBILITY'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('OVERALL COMPATIBILITY')).style,
        ZyraText.label(),
      );
      await _frame(h, 'dr06_text__compatibility_page1', scale);
    });
    testWidgets('dr07 Actual Settings rows $suffix', (tester) async {
      final h = _harness(tester, 'dr07', scale);
      await _mount(h, tab: 4, pages: const ['settings']);
      await _frame(h, 'dr07_text__settings', scale);
    });
    testWidgets('dr08 Journey request tabs preserve endpoints $suffix', (
      tester,
    ) async {
      final h = _harness(tester, 'dr08', scale);
      final model = ViewRequestDraftModel(capacity: 3);
      expect(model.seedReceived(_amira), isTrue);
      await _mount(h, tab: 2, model: model);
      await h.tap('concept-my-requests');
      h.assertPage('requests');
      await _frame(h, 'dr08_tabs__journey_requests', scale);
      await h.tapText('Sent');
      expect(h.latest.requestsTab, 1);
      await h.tapText('Past');
      expect(h.latest.requestsTab, 2);
      await h.tapText('Received');
      expect(h.latest.requestsTab, 0);
    });
    testWidgets('dr09 Guardian Circle real tabs and composer $suffix', (
      tester,
    ) async {
      final h = _harness(
        tester,
        'dr09',
        scale,
        circleArrivalsFor: (seeker, viewer) => [
          ZyraFamilyMessage(
            id: 'line187-unread-control',
            senderId: 'draft-guardian-hassan',
            senderFirstName: 'Hassan',
            body: 'Wa alaikum assalam. We’re here to support you.',
            createdAt: DateTime.utc(2026, 12, 2, 1, 12),
            unreadForMe: true,
          ),
        ],
      );
      await _openCircle(h);
      final controller = tester
          .widget<ZyraCircleTopicsPresentation>(
            find.byType(ZyraCircleTopicsPresentation),
          )
          .scrollController;
      await tester.scrollUntilVisible(
        find.text('UNREAD MESSAGES'),
        -200,
        scrollable: find.byWidgetPredicate(
          (widget) => widget is Scrollable && widget.controller == controller,
        ),
      );
      expect(
        tester.widget<Text>(find.text('UNREAD MESSAGES')).style!.color,
        ZyraColors.goldText,
      );
      await _frame(h, 'dr09_tabs__guardian_circle', scale);
      await h.tap('circle_topics_topic_$_sara');
      expect(find.text('Sara'), findsWidgets);
      await h.tap('circle_topics_all');
      expect(find.byType(EditableText), findsOneWidget);
    });
    testWidgets('dr10 Filters Show profiles real endpoint $suffix', (
      tester,
    ) async {
      final h = _harness(tester, 'dr10', scale);
      await _mount(h);
      await h.tap('concept_browse_menu');
      final filters = find.descendant(
        of: _key('concept_browse_options_navigation'),
        matching: _key('floating-nav-item-2'),
      );
      await tester.tapAt(tester.getCenter(filters));
      await h.flush();
      h.assertPage('filters');
      expect(find.text('Show profiles'), findsOneWidget);
      expect(
        tester.widget<Text>(_key('filter_current_choice')).style,
        ZyraText.label(),
      );
      await _frame(h, 'dr10_filters__show_profiles', scale);
      await h.tap('concept_apply_filter');
      expect(h.latest.pages, isEmpty);
      expect(h.latest.tab, 0);
    });
    testWidgets('dr11 Guardian guide Manage endpoint $suffix', (tester) async {
      final h = _harness(tester, 'dr11', scale);
      await _mount(h, tab: 4, pages: const ['guardian_info']);
      expect(find.text('Manage your Guardians'), findsOneWidget);
      await _frame(h, 'dr11_what_guardians_can_do', scale);
      await h.tap('guardian_info_manage');
      expect(h.latest.tab, 3);
      expect(h.latest.pages, isEmpty);
    });
    testWidgets('dr12 Hide confirmation keeps profile $suffix', (tester) async {
      final h = _harness(tester, 'dr12', scale);
      await _mount(h);
      await h.tap('concept_browse_menu');
      final hide = find.descendant(
        of: _key('concept_browse_options_navigation'),
        matching: _key('floating-nav-item-1'),
      );
      await tester.tapAt(tester.getCenter(hide));
      await h.flush();
      expect(find.byType(ZyraConfirmSheet), findsOneWidget);
      await _frame(h, 'dr12_sheet__confirm_hide', scale);
      await h.tap('browse-hide-cancel');
      expect(h.shellFixture.model.isHidden(_sara), isFalse);
      expect(find.byType(ZyraConfirmSheet), findsNothing);
    });
    testWidgets(
      'dr13 Actual Requests full guard preserves sent route $suffix',
      (tester) async {
        final h = _harness(tester, 'dr13', scale);
        await _mount(h, waiting: 20);
        await h.tap('draft_profile_$_sara');
        expect(find.byType(ZyraRequestsFullSheet), findsOneWidget);
        expect(h.shellFixture.model.stateFor(_sara), isNull);
        await _frame(h, 'dr13_sheet__requests_full', scale);
        await h.tapText('See sent requests');
        h.assertPage('requests');
        expect(h.latest.requestsTab, 1);
        expect(h.shellFixture.model.stateFor(_sara), isNull);
      },
    );
  }
  testWidgets(
    '375 maximum Privacy sheet scroll and Circle keyboard remain reachable',
    (tester) async {
      final h = _harness(
        tester,
        'small',
        ZyraText.maximumTextScale,
        size: const Size(375, 667),
      );
      await _openPrivacy(h);
      final panel = _key('profile_content_sheet');
      final sheetMaterial = find
          .ancestor(
            of: _key('profile_content_sheet_handle'),
            matching: find.byType(Material),
          )
          .first;
      expect(tester.getRect(sheetMaterial).height, lessThanOrEqualTo(667 * .9));
      await tester.drag(panel, const Offset(0, -220));
      await h.flush();
      expect(tester.takeException(), isNull);
      await tester.tapAt(const Offset(10, 25));
      await h.flush();
      await _openCircle(h);
      final input = find.byType(EditableText);
      await tester.showKeyboard(input);
      tester.view.viewInsets = const FakeViewPadding(bottom: 750);
      addTearDown(tester.view.resetViewInsets);
      await tester.pump();
      await tester.enterText(input, 'Review draft');
      await h.flush();
      expect(input.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'production MaterialApp builder caps platform accessibility scaling',
    (tester) async {
      double? observed;
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(3)),
            child: Builder(
              builder: (context) {
                final source =
                    const ZyraApp().build(context) as ListenableBuilder;
                final production = source.builder(context, null) as MaterialApp;
                return production.builder!(context, child);
              },
            ),
          ),
          home: Builder(
            builder: (context) {
              observed = MediaQuery.textScalerOf(context).scale(17);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      await tester.pump();
      expect(observed, closeTo(23, .000001));
      expect(tester.takeException(), isNull);
    },
  );
}
