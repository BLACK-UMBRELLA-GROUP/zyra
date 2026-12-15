import 'package:flutter/widgets.dart';

import '../data/zyra_reference_data.dart';
import 'zyra_language_controller.dart';

enum ZyraReferenceCopyKind { country, nationality, ethnicity, relationship }

// The accepted signup picker also offers these two original labels. These are
// display aliases only; neither the stored labels nor reference enums change.
List<(String, String)> get _ethnicityDisplayItems => [
  for (final item in zyraEthnicities) (item.code, item.name),
  ('sample_british', 'British'),
  ('sample_nigerian', 'Nigerian'),
];

/// Only controlled picker labels enter this adapter. Country codes, stored
/// choices, member names and typed locations never pass through translation.
String zyraReferenceCopy(
  BuildContext context,
  ZyraReferenceCopyKind kind,
  String original,
) {
  final items = switch (kind) {
    ZyraReferenceCopyKind.country => [
      for (final item in zyraCountries) (item.code, item.name),
    ],
    ZyraReferenceCopyKind.nationality => [
      for (final item in zyraCountries) (item.code, item.nationality),
    ],
    ZyraReferenceCopyKind.ethnicity => _ethnicityDisplayItems,
    ZyraReferenceCopyKind.relationship => [
      for (final item in zyraGuardianRelationships) (item.code, item.name),
    ],
  };
  final item = items.where((item) => item.$2 == original).firstOrNull;
  if (item == null) return original;
  return ZyraLanguageScope.maybeOf(context)?.text('${kind.name}_${item.$1}') ??
      original;
}

/// Signup stores the selected original ethnicity labels joined with ', '.
/// Translate the list only when every part is an exact controlled choice.
/// A mixed, unknown or free-text model value is preserved in its entirety.
String zyraReferenceEthnicitiesCopy(BuildContext context, String original) {
  final parts = original.split(', ');
  final known = {for (final item in _ethnicityDisplayItems) item.$2};
  if (parts.any((part) => !known.contains(part))) return original;
  return parts
      .map(
        (part) =>
            zyraReferenceCopy(context, ZyraReferenceCopyKind.ethnicity, part),
      )
      .join(', ');
}

bool zyraReferenceMatches(
  BuildContext context,
  ZyraReferenceCopyKind kind,
  String original,
  String query,
) {
  final needle = query.trim().toLowerCase();
  return original.toLowerCase().contains(needle) ||
      zyraReferenceCopy(context, kind, original).toLowerCase().contains(needle);
}
