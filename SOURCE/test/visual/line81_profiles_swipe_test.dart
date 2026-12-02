import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_browse_filter.dart';
import 'package:zyra/dev/zyra_one_journey_browse_designs.dart';
import 'package:zyra/dev/zyra_preview_navigation_checkpoint.dart';
import 'package:zyra/dev/zyra_view_request_draft_model.dart';
import 'package:zyra/theme/zyra_preview_spacing.dart';
import 'package:zyra/dev/zyra_planned_zyra_one_upgrade_page.dart';
import 'package:zyra/widgets/floating_nav_bar.dart';
import 'package:zyra/widgets/zyra_photo_card_header.dart';
import 'baseline_capture_support.dart';

// Derive the tile from Label11/Helper13, 12 pt vertical padding and a 6 pt gap.
double _factHeight(WidgetTester tester, Finder tile) {
  final texts = find.descendant(of: tile, matching: find.byType(Text));
  expect(texts, findsNWidgets(2));
  var content = 0.0;
  final widgets = tester.widgetList<Text>(texts).toList();
  expect(widgets[0].style!.fontSize, 11);
  expect(widgets[1].style!.fontSize, 13);
  for (final text in widgets) {
    final context = tester.element(find.byWidget(text));
    final inherited = DefaultTextStyle.of(context);
    final painter = TextPainter(
      text: TextSpan(text: text.data, style: inherited.style.merge(text.style)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      textHeightBehavior: inherited.textHeightBehavior,
      textWidthBasis: inherited.textWidthBasis,
    )..layout(maxWidth: tester.getSize(tile).width - 2 * 14 - 2);
    content += painter.height;
    painter.dispose();
  }
  return 2 * 12 + 6 + content;
}

const _captures = String.fromEnvironment('ZYRA_LINE81_PROFILES_CAPTURE_DIR');
const _card = ValueKey('concept_browse_portrait_card');

ZyraOneJourneyBrowseDesigns _browse(WidgetTester tester) =>
    tester.widget(find.byType(ZyraOneJourneyBrowseDesigns));

String _selectedId(WidgetTester tester) {
  final view = _browse(tester);
  return view.profiles[view.selectedIndex].id;
}

Finder _request(String id) => find.byKey(ValueKey('draft_profile_$id'));

ZyraPreviewNavigationCheckpoint _savedBasic({
  ZyraBrowseFilter filter = const ZyraBrowseFilter(),
}) => ZyraPreviewNavigationCheckpoint(
  guardian: false,
  model: ViewRequestDraftModel(capacity: 1).snapshot(),
  tab: 0,
  pages: const [],
  seekerMembership: 'Seeker Basic',
  browseId: 'draft-aisha',
  browseHistory: const ['draft-sara', 'draft-aisha', 'draft-maryam'],
  browseCursor: 1,
  seenBrowseProfiles: const {'draft-hana'},
  browseFilter: filter,
);

void main() {
  setUpAll(() => baselineSetUp(evidenceRoot: null));
  tearDownAll(baselineTearDown);

  for (final viewport in [
    (const Size(430, 932), const EdgeInsets.only(top: 59, bottom: 34)),
    (const Size(375, 667), const EdgeInsets.only(top: 20)),
  ]) {
    final (size, padding) = viewport;
    final dimensions = '${size.width.round()}x${size.height.round()}';
    testWidgets(
      'Profiles locked geometry and first-page action at $dimensions',
      (tester) async {
        final harness = BaselineHarness(
          tester,
          group: 'line81_profiles_$dimensions',
          outputRoot: _captures,
          evidenceRoot: _captures,
          flatOutput: true,
          logicalSize: size,
          safePadding: padding,
          reduceMotion: true,
        );
        await harness.mount();
        final id = _selectedId(tester);
        final card = tester.getRect(find.byKey(_card));
        Rect tile(String label) =>
            tester.getRect(harness.key('profile-detail-tile-$label'));
        final age = tile('AGE');
        final location = tile('LOCATION');
        final nationality = tile('NATIONALITY');
        final ethnicity = tile('ETHNICITY');
        final request = tester.getRect(_request(id));
        final value = tester.widget<Text>(find.text('Birmingham'));
        final expectedFactHeight =
            ['AGE', 'LOCATION', 'NATIONALITY', 'ETHNICITY']
                .map(
                  (label) => _factHeight(
                    tester,
                    harness.key('profile-detail-tile-$label'),
                  ),
                )
                .reduce((a, b) => a > b ? a : b);
        expect(age.height, closeTo(expectedFactHeight, .01));
        expect(age.height, closeTo(nationality.height, .01));
        expect(age.height, closeTo(location.height, .01));
        expect(age.height, closeTo(ethnicity.height, .01));
        expect(location.top, age.top);
        expect(location.left - age.right, closeTo(10, .01));
        expect(nationality.top - age.bottom, closeTo(10, .01));
        expect(nationality.top, ethnicity.top);
        expect(ethnicity.left - nationality.right, closeTo(10, .01));
        expect(value.style!.fontSize, 13);
        expect(value.style!.height, 1.2);
        expect(request.left, age.left);
        expect(request.right, location.right);
        final compatibility = tester.getRect(
          harness.key('profile-detail-compatibility-row'),
        );
        expect(request.top - compatibility.bottom, closeTo(12, .01));
        expect(request.height, 52);
        final header = tester.widget<ZyraPhotoCardHeader>(
          find.byWidgetPredicate(
            (widget) => widget is ZyraPhotoCardHeader && widget.identity == id,
          ),
        );
        final avatar = tester.getSize(
          harness.key('concept_browse_details_avatar_$id'),
        );
        if (header.compact) {
          // Line 157 uses the measured compact header when its photo and
          // text block cannot fit the height left above the facts/actions.
          expect(harness.key('compact_photo_header_$id'), findsOneWidget);
          expect(avatar, const Size.square(64));
        } else {
          expect(
            avatar,
            isA<Size>()
                .having(
                  (size) => size.width,
                  'width',
                  inInclusiveRange(72, 150),
                )
                .having(
                  (size) => size.height,
                  'height',
                  inInclusiveRange(72, 150),
                ),
          );
        }
        expect(
          tester.getRect(find.byType(FloatingNavBar)).top - card.bottom,
          closeTo(16, .01),
        );
        expect(harness.key('concept_previous_profile'), findsNothing);
        expect(harness.key('concept_next_profile'), findsNothing);
        if (_captures.isNotEmpty) {
          await harness.capture(
            'profiles',
            'profiles',
            'first_page_$dimensions',
            'Admitted Founder Profiles route, first gallery page',
          );
        }
        final retainedRequest = tester.widget<InkWell>(_request(id)).onTap!;
        await harness.tap('concept_browse_dot_target_1');
        final photo = tester.getRect(
          harness.key('concept_browse_photo_${id}_0'),
        );
        expect(photo, card);
        final headerBounds = tester.getRect(
          harness.key('concept_browse_header'),
        );
        final title = tester.getSize(harness.key('concept_browse_title'));
        final browseContext = tester.element(
          find.byType(ZyraOneJourneyBrowseDesigns),
        );
        final safeTop = MediaQuery.paddingOf(browseContext).top;
        final footer = ZyraNavBarMetrics.contentBottomClearance(browseContext);
        expect(
          headerBounds.height,
          closeTo(title.height + ZyraPreviewSpacing.titleToDots + 24, .000001),
        );
        final expectedPhoto = Size(
          size.width - 2 * ZyraPreviewSpacing.pageMargin,
          size.height - safeTop - 16 - headerBounds.height - 3 - footer,
        );
        expect(photo.width, closeTo(expectedPhoto.width, .000001));
        expect(photo.height, closeTo(expectedPhoto.height, .000001));
        expect(
          photo.size.aspectRatio,
          closeTo(expectedPhoto.aspectRatio, .000001),
        );
        expect(photo.top, closeTo(headerBounds.bottom + 3, .000001));
        expect(photo.bottom, closeTo(size.height - footer, .000001));
        expect(_request(id).hitTestable(), findsNothing);
        retainedRequest();
        await harness.flush();
        expect(find.text('Request sent'), findsNothing);
        if (_captures.isNotEmpty) {
          await harness.capture(
            'profiles',
            'profiles',
            'photo_page_$dimensions',
            'Admitted Founder Profiles route, first photo via header dot',
          );
        }
        await harness.tap('concept_browse_dot_target_0');
        final action = _request(id);
        await tester.ensureVisible(action);
        await tester.pump();
        expect(action.hitTestable(), findsOneWidget);
        if (_captures.isNotEmpty && size.height < 700) {
          await harness.capture(
            'profiles',
            'profiles',
            'first_page_scrolled_$dimensions',
            'Admitted Founder Profiles route scrolled to the request action',
          );
        }
        await tester.tap(action);
        await harness.flush();
        expect(find.text('Request sent'), findsOneWidget);
        if (_captures.isNotEmpty && size.width == 430) {
          await harness.capture(
            'profiles',
            'profiles',
            'sent_page_$dimensions',
            'Admitted Founder Profiles route after tapping the in-card action',
          );
        }
        await tester.tap(action);
        await harness.flush();
        expect(find.text('Request a Journey'), findsOneWidget);
      },
    );
  }

  testWidgets('Profiles drags show the next card before committing selection', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final harness = BaselineHarness(tester, group: 'line81_profile_drag');
    await harness.mount();
    final start = _selectedId(tester);
    final next = _browse(tester).profileSwipe!.nextIndex!;
    final nextId = _browse(tester).profiles[next].id;
    final nextDetails = harness.key('concept_browse_details_$nextId');
    final card = find.byKey(_card);
    final frame = tester.getRect(card);
    final gesture = await tester.startGesture(
      tester.getCenter(_request(start)),
    );
    await gesture.moveBy(const Offset(-155, 0));
    await tester.pump();
    expect(_selectedId(tester), start);
    expect(nextDetails, findsOneWidget);
    expect(tester.getRect(nextDetails).intersect(frame).width, greaterThan(0));
    expect(_request(nextId).hitTestable(), findsNothing);
    expect(find.bySemanticsLabel('Request a Journey'), findsOneWidget);
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_selectedId(tester), start);
    await harness.flush();
    expect(_selectedId(tester), nextId);
    expect(_request(nextId).hitTestable(), findsOneWidget);
    await tester.drag(card, const Offset(150, 0));
    await harness.flush();
    expect(_selectedId(tester), start);
    expect(find.text('Request sent'), findsNothing);
    semantics.dispose();
  });

  testWidgets(
    'Basic backward swipe opens the upgrade sheet without changing profile',
    (tester) async {
      final harness = BaselineHarness(
        tester,
        group: 'line81_profiles_basic',
        outputRoot: _captures,
        evidenceRoot: _captures,
        flatOutput: true,
        reduceMotion: true,
      );
      await harness.mount(
        initialSeekerBasic: true,
        seekerMembership: 'Seeker Basic',
      );
      final card = find.byKey(_card);
      final start = _selectedId(tester);
      await tester.drag(card, const Offset(-160, 0));
      await tester.pump();
      final viewed = _selectedId(tester);
      expect(
        viewed,
        isNot(start),
        reason: 'Reduce Motion settles without a slide.',
      );
      await tester.drag(card, const Offset(120, 0));
      await harness.flush();
      expect(_selectedId(tester), viewed);
      expect(find.text('Going back comes with Seeker One'), findsOneWidget);
      if (_captures.isNotEmpty) {
        await harness.capture(
          'profiles',
          'profiles',
          'basic_back_sheet_430x932',
          'Seeker Basic swiped backwards from the next admitted profile',
        );
      }
      await tester.tap(find.text('Not now'));
      await harness.flush();
      expect(_selectedId(tester), viewed);
      expect(find.text('Going back comes with Seeker One'), findsNothing);
      await tester.drag(card, const Offset(120, 0));
      await harness.flush();
      await tester.tap(find.text('See Seeker One'));
      await harness.flush();
      expect(find.byType(ZyraOneUpgradePage), findsOneWidget);
    },
  );

  for (final restore in [true, false]) {
    testWidgets(
      'Basic checkpoint keeps seen people after location restore=$restore',
      (tester) async {
        final harness = BaselineHarness(
          tester,
          group: 'line81_basic_restore_$restore',
          reduceMotion: true,
        );
        await harness.mount(
          checkpoint: _savedBasic(),
          restoreLocation: restore,
        );
        if (restore) {
          expect(_selectedId(tester), 'draft-aisha');
          await tester.drag(find.byKey(_card), const Offset(-160, 0));
          await harness.flush();
        } else {
          await harness.tap('floating-nav-item-0');
        }
        final selected = _selectedId(tester);
        expect(
          selected,
          isNot(
            isIn(['draft-sara', 'draft-aisha', 'draft-maryam', 'draft-hana']),
          ),
        );
        await tester.drag(find.byKey(_card), const Offset(110, 0));
        await harness.flush();
        expect(_selectedId(tester), selected);
        expect(find.text('Going back comes with Seeker One'), findsOneWidget);
      },
    );
  }

  testWidgets('Basic clearing an empty filter does not revive a seen person', (
    tester,
  ) async {
    final harness = BaselineHarness(
      tester,
      group: 'line81_basic_filter',
      reduceMotion: true,
    );
    await harness.mount(
      checkpoint: _savedBasic(
        filter: const ZyraBrowseFilter(minAge: 26, maxAge: 26),
      ),
    );
    expect(find.text('No profiles in this view.'), findsOneWidget);
    await harness.tap('concept_clear_filters');
    expect(
      _selectedId(tester),
      isNot(isIn(['draft-sara', 'draft-aisha', 'draft-maryam', 'draft-hana'])),
    );
  });
}
