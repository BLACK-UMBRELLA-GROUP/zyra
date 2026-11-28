import 'zyra_compatibility_artwork.dart';
import 'zyra_view_request_draft_model.dart';
import 'zyra_one_journey_sample_photos.dart';

/// Exact V387 family fixtures. Called only after the sample owner admits a
/// named fictional profile; shared/live readers have no fictional fallback.
List<ZyraCompatibilityGuardian> draftCompatibilityGuardians(
  DraftProfile person,
) {
  if (!draftProfiles.contains(person)) return const [];
  return [
    ZyraCompatibilityGuardian(
      initial: 'Y',
      surname: person.surname,
      relation: 'Father',
      main: true,
    ),
    ZyraCompatibilityGuardian(
      initial: 'K',
      surname: person.surname,
      relation: 'Mother',
    ),
    ZyraCompatibilityGuardian(
      initial: 'O',
      surname: person.surname,
      relation: 'Brother',
    ),
  ];
}

String? draftCompatibilityPhoto(DraftProfile person) {
  final index = draftProfiles.indexOf(person);
  if (index < 0) return null;
  return 'assets/dev/one_journey_photos/${ZyraOneJourneySamplePhotos.seeds[index].first}.jpg';
}
