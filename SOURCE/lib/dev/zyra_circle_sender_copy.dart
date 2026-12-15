import 'package:flutter/widgets.dart';

import '../data/zyra_reference_data.dart';
import '../services/zyra_family_messaging_service.dart';
import 'zyra_app_copy.dart';
import 'zyra_reference_copy.dart';

/// This is the canonical RPC column, before sender identity is concatenated.
/// Its closed cases and sender placeholders come from the current v3 projection
/// in 20260926233533_message_read_receipts.sql lines 76–111. It is never applied to a rendered label, member name or message.
/// Unknown/future values remain original until their source contract is added.
ZyraSourceCopy? zyraCircleSenderRoleCopy(String? canonicalRole) =>
    switch (canonicalRole?.trim()) {
      'Seeker' => const ZyraSourceCopy('Seeker'),
      'Main Guardian' => const ZyraSourceCopy('Main Guardian'),
      'Additional Guardian' => const ZyraSourceCopy('Additional Guardian'),
      'Former Guardian' => const ZyraSourceCopy('Former Guardian'),
      _ => null,
    };

/// Only the two canonical RPC placeholder shapes can replace a name. A real
/// member whose original name resembles a catalog key remains original.
ZyraSourceCopy? zyraCircleSenderPlaceholderCopy({
  required String? senderId,
  required String name,
  required String? canonicalRole,
}) {
  if (senderId == null && name == 'Deleted member') {
    return const ZyraSourceCopy('Deleted member');
  }
  if (canonicalRole == 'Former Guardian' && name == 'Former Guardian') {
    return const ZyraSourceCopy('Former Guardian');
  }
  return null;
}

String? zyraCircleSenderIdentityCopy(
  BuildContext context,
  ZyraFamilyMessage message,
) {
  final name = message.senderFirstName?.trim();
  if (name == null || name.isEmpty) return null;
  final relationship = zyraRelationshipLabel(message.senderRelationship);
  final role = message.senderRoleLabel?.trim();
  final shownName =
      zyraCircleSenderPlaceholderCopy(
        senderId: message.senderId,
        name: name,
        canonicalRole: role,
      )?.display(context) ??
      name;
  final parts = <String>[
    shownName,
    if (relationship != null && relationship.isNotEmpty)
      zyraReferenceCopy(
        context,
        ZyraReferenceCopyKind.relationship,
        relationship,
      ),
    if (role != null && role.isNotEmpty && role != name)
      zyraCircleSenderRoleCopy(role)?.display(context) ?? role,
  ];
  return switch (parts.length) {
    1 => shownName,
    2 => zyraAppCopy(
      context,
      '{0} · {1}',
      arguments: {'0': parts[0], '1': parts[1]},
    ),
    _ => zyraAppCopy(
      context,
      '{0} · {1} · {2}',
      arguments: {'0': parts[0], '1': parts[1], '2': parts[2]},
    ),
  };
}
