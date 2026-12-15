import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/dev/zyra_one_journey_browse_designs.dart';
import 'package:zyra/dev/zyra_one_journey_concept_shell.dart';

enum ZyraPreviewPhotos { first, all }

/// The preview loads language assets before it creates the shell. Image
/// codecs also use the real event loop. A settled test frame proves neither.
Future<void> waitForZyraPreviewShell(
  WidgetTester tester, {
  ZyraPreviewPhotos? photos,
}) async {
  final shell = find.byType(ZyraOneJourneyConceptShell);
  final browse = find.byType(ZyraOneJourneyBrowseDesigns);
  final ready = await tester.runAsync<bool>(() async {
    final deadline = DateTime.now().add(const Duration(seconds: 5));
    while (DateTime.now().isBefore(deadline)) {
      await tester.pump();
      if (shell.evaluate().isNotEmpty) {
        if (photos == null) return true;
        if (browse.evaluate().isNotEmpty) {
          final deck = tester.widget<ZyraOneJourneyBrowseDesigns>(browse);
          if (deck.profiles.isNotEmpty &&
              (photos == ZyraPreviewPhotos.first
                  ? deck.profiles.first.photos.isNotEmpty
                  : deck.profiles.every((person) => person.photos.isNotEmpty))) {
            return true;
          }
        }
      }
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    return false;
  });
  expect(ready, isTrue, reason: 'Preview did not prepare in 5s (photos: $photos).');
  expect(shell, findsOneWidget);
}
