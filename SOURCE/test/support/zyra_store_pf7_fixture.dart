// UNITY_PASS V7 PF-7 / fixed V388: expectations for the actual store pager.
import 'package:flutter/services.dart';

const zyraStorePf7Font = 'PoppinsStorePf7';

Future<void> loadZyraStorePf7Font() async {
  final loader = FontLoader(zyraStorePf7Font);
  for (final weight in ['ExtraLight', 'Light', 'Regular', 'Medium']) {
    loader.addFont(rootBundle.load('assets/fonts/Poppins-$weight.ttf'));
  }
  await loader.load();
}

const zyraStorePf7Pages = [
  ('Your match, revealed', 'One profile. Every score.'),
  ('Overall', '76%'),
  ('Deen & Islamic Practice', 'Strong'),
  ('Marriage Intentions & Structure', 'Good'),
  ('Children & Parenting', 'Strong'),
  ('Family & In-Laws', 'Strong'),
  ('Finances & Provision', 'Good'),
  ('Education, Career & Work', 'Some differences'),
  ('Home Life & Household Roles', 'Strong'),
  ('Communication & Conflict', 'Good'),
  ('Personality & Connection', 'Strong'),
  ('Lifestyle, Health & Well-being', 'Good'),
  ('Digital Life, Privacy & Boundaries', 'Some differences'),
  ('Culture & Language', 'Good'),
];
