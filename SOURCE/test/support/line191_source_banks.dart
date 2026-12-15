import 'dart:io';

import 'line191_source_scan.dart';

/// Fresh, bounded source banks whose readers explicitly declare app-copy
/// ownership. Member names, answers, IDs and formatted display text are never
/// promoted to keys by this collector.
List<Map<String, String>> line191ControlledBanks(Directory root) {
  final rows = <Map<String, String>>[];
  String read(String file) => File('${root.path}/$file').readAsStringSync();
  String between(String file, String start, String end) {
    final source = read(file);
    final begin = source.indexOf(start);
    if (begin < 0 || source.indexOf(start, begin + start.length) >= 0) {
      throw FormatException('Controlled bank start changed: $file $start');
    }
    final finish = source.indexOf(end, begin + start.length);
    if (finish < 0) {
      throw FormatException('Controlled bank end changed: $file $end');
    }
    return source.substring(begin, finish);
  }

  void add(
    String bank,
    String file,
    String source, {
    bool rightHandSide = false,
    Set<String> originalStatusIds = const {},
  }) {
    for (final row in Scan(file, source).literals) {
      final value = row['value'];
      if (value is! String ||
          value.isEmpty ||
          RegExp(r'^\d+$').hasMatch(value)) {
        continue; // Explicit positional argument names and numeric source data.
      }
      if (originalStatusIds.contains(value)) continue;
      if (rightHandSide &&
          !RegExp(
            r'=>\s*$',
          ).hasMatch(source.substring(0, row['offset'] as int))) {
        continue; // Stored event/stage identifiers on the switch's left side.
      }
      rows.add({'bank': bank, 'file': file, 'key': value});
    }
  }

  const profileDetails = 'lib/widgets/zyra_profile_details_page.dart';
  add(
    'Profile-details location-label API default',
    profileDetails,
    between(profileDetails, 'this.locationLabel =', 'this.showCompatibility ='),
  );
  const signup = 'lib/dev/zyra_one_journey_switch_signup_preview.dart';
  add(
    'Signup role choices',
    signup,
    between(signup, 'String get _current', 'IconData get _targetIcon'),
  );
  add(
    'Signup setup title/detail tuples',
    signup,
    between(signup, 'final steps = guardian', 'return _card('),
  );
  const policy = 'lib/widgets/zyra_account_switch_sheet.dart';
  add(
    'Shared account-context policy',
    policy,
    between(
      policy,
      'class ZyraAccountContextPolicy',
      'class ZyraAccountSwitchOption',
    ),
  );
  const guardian = 'lib/dev/zyra_one_journey_guardian_info_presentation.dart';
  add(
    'Guardian education card title/subtitle/typed rows',
    guardian,
    between(guardian, 'final cards =', 'final dots ='),
  );
  const tour = 'lib/dev/zyra_first_tour_steps.dart';
  for (final call in Scan(
    tour,
    read(tour),
  ).calls.where((call) => call['name'] == 'ZyraFirstTourStep')) {
    for (final arg
        in (call['arguments'] as List).cast<Map<String, Object?>>()) {
      if (!{'title', 'body'}.contains(arg['name'])) continue;
      for (final key in line191StaticCopyKeys(
        arg['expression'] as String,
        const {},
      )) {
        rows.add({'bank': 'First-tour title/body', 'file': tour, 'key': key});
      }
    }
  }
  const overlay = 'lib/dev/zyra_first_tour_overlay.dart';
  add(
    'First-tour page names',
    overlay,
    between(overlay, 'final page = (widget.guardian', 'return KeyedSubtree('),
  );
  const options = 'lib/dev/zyra_one_journey_options.dart';
  add(
    'Journey option title/detail',
    options,
    between(options, 'List<_JourneyOptionEntry> get _entries', 'Widget _row'),
  );
  add(
    'Journey option explanation',
    options,
    between(options, 'final explanation = switch', 'if ('),
  );
  const timeline = 'lib/data/zyra_timeline_milestones.dart';
  add(
    'Timeline milestone labels',
    timeline,
    between(timeline, 'static String labelFor', 'static bool isQuiet'),
    rightHandSide: true,
  );
  const chapters = 'lib/dev/zyra_draft_timeline_presentation.dart';
  add(
    'Timeline chapter headings',
    chapters,
    between(chapters, 'static String? _chapter', 'Widget _chapterHeading'),
    rightHandSide: true,
  );
  const phone = 'lib/dev/zyra_one_journey_phone_access.dart';
  add(
    'Phone-access row name/reason',
    phone,
    between(phone, 'static const rows =', '@override'),
  );
  add(
    'Phone permission display status',
    phone,
    between(
      phone,
      'String label(ZyraPhonePermission permission)',
      'bool allowed(',
    ),
    originalStatusIds: const {'allowed', 'limited', 'denied', 'restricted'},
  );
  const family = 'lib/dev/zyra_planned_family_messaging_screens.dart';
  add(
    'Circle read-only access explanation',
    family,
    between(family, 'final text = switch (access)', 'return Container('),
  );
  add(
    'Family context group headings',
    family,
    between(
      family,
      'final groups = <(ZyraFamilyMessageContextKind, String)>',
      'return SafeArea(',
    ),
  );
  return rows;
}
