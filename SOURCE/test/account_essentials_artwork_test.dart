import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zyra/widgets/zyra_onboarding_direction_style.dart';

const accountEssentialsArtworkDirections = <String?>[
  null,
  'current',
  'structured',
  'luma',
  'revolut',
  'headspace',
  'mozi',
  'wise',
  'uber',
  'ahead',
  'howWeFeel',
  'atoms',
];

void main() {
  for (final direction in accountEssentialsArtworkDirections) {
    // Removal brief §3: old comparison directions are absent; retain active
    // ordinary/Luma artwork and require retired variants to fail closed.
    if (direction != null && direction != 'luma') {
      test('retired account artwork direction $direction fails closed', () {
        expect(
          () => OnboardingPreviewStyle(
            directionName: direction,
            child: const SizedBox(),
          ),
          throwsAssertionError,
        );
      });
      continue;
    }
  }
}
