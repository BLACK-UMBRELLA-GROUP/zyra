import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_one_journey_guardian_tabs.dart';
import 'package:zyra/models/seeker_profile.dart';
import 'package:zyra/widgets/zyra_profile_details_page.dart';
import 'package:zyra/widgets/zyra_profiles_components.dart';

const people = [
  SeekerProfile(id: 'draft-aisha', firstName: 'Aisha', surnameLine: 'Khan',
    age: 29, city: 'London', photos: ['photo-a1', 'photo-a2', 'photo-a3'],
    gender: 'female', seekerPlan: ZyraPlan.one, mainGuardianRelationship: 'Father',
    publicNationality: 'British', publicEthnicity: 'Mixed'),
  SeekerProfile(id: 'draft-noor', firstName: 'Noor', surnameLine: 'Ali',
    age: 25, city: 'Nottingham', photos: ['photo-n1'], gender: 'female',
    seekerPlan: ZyraPlan.basic, mainGuardianRelationship: 'Mother'),
];
Widget renderPhoto(BuildContext context, String source, {
  required double width, required double height, required Alignment alignment,
}) => SizedBox(width: width, height: height,
    child: ColoredBox(key: ValueKey(source), color: Colors.teal));

Future<void> mount(WidgetTester tester, List<String> actions, {
  String page = 'network', bool unverified = false, int family = 0,
  int seeker = 0, bool main = true, bool canAct = true,
  Size size = const Size(430, 932), double scale = 1,
  List<String> names = const ['Adam', 'Yusuf'],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        padding: const EdgeInsets.only(top: 59, bottom: 34),
        textScaler: TextScaler.linear(scale)), child: child!),
    home: Scaffold(body: ZyraGuardianTabsPresentation(
      key: ValueKey((page, seeker, family, unverified)),
      state: ZyraGuardianTabsState(ZyraGuardianTabsSnapshot(
        networkIndex: family, seeker: seeker)),
      page: page, onAction: actions.add, photoFor: (_) => null,
      seekerGender: 'male', unverified: unverified, adamMain: main,
      familyIntroductions: const [],
      networkProfiles: people, networkPhotoBuilder: renderPhoto,
      linkedSeekerNames: names, canInteract: () => canAct,
    )),
  ));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    final font = FontLoader('Poppins');
    for (final weight in ['Light', 'Regular', 'Medium']) {
      font.addFont(rootBundle.load('assets/fonts/Poppins-$weight.ttf'));
    }
    await font.load();
  });
  for (final size in [const Size(375, 812), const Size(430, 932)]) {
    for (final scale in [1.0, 1.3]) {
      for (final unverified in [false, true]) {
        testWidgets('PF8 ${size.width} @$scale verified=${!unverified}', (t) async {
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          final actions = <String>[];
          await mount(t, actions, size: size, scale: scale, unverified: unverified);
          expect(find.byType(ZyraProfileDetailsPage), findsWidgets);
          expect(find.text(unverified ? 'Aisha' : 'Aisha Khan'), findsOneWidget);
          expect(find.text(unverified ? 'Verify to see' : 'London'), findsOneWidget);
          expect(find.text('Main Guardian · Father'), findsOneWidget);
          expect(find.text('Answers when you Connect with Guardian'), findsNothing);
          expect(find.byKey(const ValueKey('guardian_previous')), findsNothing);
          expect(find.byKey(const ValueKey('guardian_next')), findsNothing);
          expect(find.text('Compatibility score'), findsNothing);
          final dots = t.widget<ZyraProfilesDots>(
            find.byKey(const ValueKey('guardian_network_photo_dots')));
          expect(dots.count, 4);
          final avatar = find.byKey(const ValueKey('guardian_network_initial_photo_draft-aisha'));
          expect(find.descendant(of: avatar, matching: find.byType(ImageFiltered)),
            unverified ? findsOneWidget : findsNothing);
          final tap = find.byKey(const ValueKey('guardian_network_family_draft-aisha'));
          await t.tapAt(t.getRect(tap).topLeft + const Offset(120, 50));
          await t.pumpAndSettle();
          expect(t.widget<ZyraProfilesDots>(find.byKey(
            const ValueKey('guardian_network_photo_dots'))).index, 1);
          expect(actions, isEmpty);
          expect(find.byKey(const ValueKey('photo-a1')), findsOneWidget);
          final photo = find.byKey(const ValueKey('guardian_network_full_photo_draft-aisha_1'));
          expect(find.descendant(of: photo, matching: find.byType(ImageFiltered)),
            unverified ? findsOneWidget : findsNothing);
          expect(t.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('PF8 swipe changes family and never consumes a photo tap', (t) async {
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final actions = <String>[];
    await mount(t, actions);
    await t.drag(find.byKey(const ValueKey('guardian_network_family_swipe')),
      const Offset(-330, 0));
    await t.pumpAndSettle();
    expect(actions, ['network_select_draft-noor']);
    await mount(t, actions, family: 1, seeker: 1);
    expect(find.text('Noor Ali'), findsOneWidget);
    final button = find.byKey(const ValueKey('guardian_connect_confirm'));
    await t.ensureVisible(button);
    await t.tap(button);
    await t.pumpAndSettle();
    expect(actions.last, 'network_connect_draft-yusuf:draft-noor');
    expect(t.takeException(), isNull);
  });

  for (final page in ['introduce_confirm', 'connect_confirm']) {
    for (final main in [true, false]) {
      testWidgets('PF8 $page main=$main photo and addressed send', (t) async {
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        final actions = <String>[];
        await mount(t, actions, page: page, main: main, seeker: main ? 0 : 1,
          family: 1, unverified: true);
        expect(find.byKey(const ValueKey('guardian_action_photo_blur')), findsOneWidget);
        expect(find.byKey(const ValueKey('photo-n1')), findsOneWidget);
        if (page == 'connect_confirm') {
          expect(find.text(main ? 'Sent to her Main Guardian'
              : 'Yusuf’s Main Guardian approves first'), findsOneWidget);
        }
        final button = find.byKey(ValueKey(page == 'introduce_confirm'
          ? 'guardian_introduce_send' : 'guardian_connect_send'));
        await t.ensureVisible(button);
        await t.tap(button);
        await t.pumpAndSettle();
        expect(actions.single,
          '${page == 'introduce_confirm' ? 'introduce' : 'connect'}_${main ? 'draft-self' : 'draft-yusuf'}:draft-noor');
        expect(t.takeException(), isNull);
      });
    }
  }

  testWidgets('PF19 single Seeker chooser is name-only and static', (t) async {
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final actions = <String>[];
    await mount(t, actions, names: const ['Adam']);
    final chooser = find.byKey(const ValueKey('guardian_seeker'));
    expect(t.getSize(chooser).height, 38);
    expect(find.text('for Adam'), findsNothing);
    expect(find.text('Adam'), findsOneWidget);
    expect(find.byKey(const ValueKey('guardian_seeker_chevron')), findsNothing);
    expect(t.widget<GestureDetector>(chooser).onTap, isNull);
    expect(actions, isEmpty);
  });

  testWidgets('PF8 revoked old photo/action callbacks do nothing', (t) async {
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final actions = <String>[];
    await mount(t, actions);
    final oldTap = t.widget<GestureDetector>(
      find.byKey(const ValueKey('guardian_network_family_draft-aisha'))).onTap!;
    await mount(t, actions, canAct: false);
    oldTap();
    await t.pumpAndSettle();
    expect(actions, isEmpty);
    expect(t.widget<ZyraProfilesDots>(find.byKey(
      const ValueKey('guardian_network_photo_dots'))).index, 0);
    expect(t.takeException(), isNull);
  });
}
