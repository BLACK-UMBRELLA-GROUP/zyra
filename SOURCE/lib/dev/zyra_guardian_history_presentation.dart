import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
// PF-12/PF-15/Q249: detached client history, never membership authority.
import 'package:flutter/material.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_floating_surface.dart';

class ZyraGuardianEndedRow {
  const ZyraGuardianEndedRow({
    required this.id,
    required this.seekerId,
    required this.seekerName,
    required this.otherFirstName,
    required this.startedAt,
    required this.endedAt,
  });
  final String id, seekerId, seekerName, otherFirstName;
  final DateTime? startedAt;
  final DateTime endedAt;

  String get dates {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    String date(DateTime d, {bool year = false}) =>
        '${d.day} ${months[d.month - 1]}${year ? ' ${d.year}' : ''}';
    final start = startedAt;
    return start == null
        ? date(endedAt, year: true)
        : '${date(start, year: start.year != endedAt.year)} – ${date(endedAt, year: true)}';
  }
}

class ZyraGuardianSeekerHistory {
  const ZyraGuardianSeekerHistory({
    required this.seekerId,
    required this.main,
    required this.shared,
    this.linked = true,
    this.rows = const [],
  });
  final String seekerId;
  final bool linked, main, shared;
  final List<ZyraGuardianEndedRow> rows;
  bool get canRead => linked && (main || shared);
}

List<ZyraGuardianEndedRow> zyraVisibleGuardianEndedRows(
  Iterable<ZyraGuardianSeekerHistory> seekers,
) {
  final rows =
      <ZyraGuardianEndedRow>[
        for (final seeker in seekers)
          if (seeker.canRead)
            ...seeker.rows.where((row) => row.seekerId == seeker.seekerId),
      ]..sort((a, b) {
        final order = b.endedAt.compareTo(a.endedAt);
        return order == 0 ? a.id.compareTo(b.id) : order;
      });
  return List.unmodifiable(rows);
}

class ZyraGuardianEndedHistoryRow extends StatelessWidget {
  const ZyraGuardianEndedHistoryRow(this.row, {super.key});
  final ZyraGuardianEndedRow row;
  @override
  Widget build(BuildContext context) => ZyraFloatingSurface(
    radius: 20,
    child: Container(
      key: ValueKey('guardian_ended_${row.id}'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ZyraColors.surfaceFill,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ZyraColors.surfaceBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: ZyraColors.journeyGold.withValues(alpha: .35),
              ),
            ),
            child: const Icon(
              Icons.history,
              color: ZyraColors.journeyGold,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${row.seekerName} & ${row.otherFirstName}',
                  style: ZyraText.smallTitle(),
                ),
                const SizedBox(height: 3),
                Text(
                  row.dates,
                  style: ZyraText.body(size: 12, color: ZyraColors.ink(.65)),
                ),
                const SizedBox(height: 4),
                ZyraAppText(
                  ZyraPlannedCopy.ke518efa41a77,
                  style: ZyraText.body(size: 12, color: ZyraColors.ink(.65)),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
