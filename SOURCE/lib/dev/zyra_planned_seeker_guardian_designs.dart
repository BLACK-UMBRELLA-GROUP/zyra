import 'package:flutter/material.dart';

import '../services/zyra_wali_link_service.dart';
import '../widgets/zyra_confirm_sheet.dart';

typedef GuardianMakeMainAction = Future<bool> Function(String guardianId);
typedef GuardianClearMainAction = Future<bool> Function(String guardianId);
typedef GuardianRemoveAction = Future<String?> Function(String guardianId);

enum ZyraGuardianManagementAction { makeMain, clearMain, remove }

Future<bool?> showZyraGuardianManagementConfirm({
  required BuildContext context,
  required ZyraGuardianManagementAction action,
  required WaliLinkedPerson person,
  bool Function()? canConfirm,
  void Function(ModalRoute<bool> route)? onOpening,
  VoidCallback? onConfirmedPop,
  bool founderMakeMain = false,
}) {
  final name = person.firstName;
  final (title, body, confirm, keep, key) = switch (action) {
    ZyraGuardianManagementAction.makeMain when founderMakeMain => (
      '$name will be your Main Guardian',
      '$name is part of every Journey you begin. $name will also see your Journey requests (the ones you send and the ones you receive) and who each is with. $name sees that person’s profile as anyone browsing would. Nothing more.',
      'Make $name Main',
      'Cancel',
      'guardian-make-main-confirmation',
    ),
    ZyraGuardianManagementAction.makeMain => (
      'Make $name your Main Guardian?',
      '$name will become your Main Guardian for your Journeys.',
      'Make Main Guardian',
      'Keep current Guardian',
      'guardian-make-main-confirmation',
    ),
    ZyraGuardianManagementAction.clearMain => (
      'Remove $name as Main Guardian?',
      'Without a Main Guardian no Journey can move on. You can choose a new Main Guardian at any time.',
      'Remove as Main Guardian',
      'Keep as Main Guardian',
      'guardian-clear-main-confirmation',
    ),
    ZyraGuardianManagementAction.remove => (
      'Remove $name?',
      '$name loses all access to your Journeys and the Guardian Circle. You can invite $name again later.',
      'Remove $name',
      'Keep $name',
      'guardian-remove-confirmation',
    ),
  };
  return showZyraConfirm(
    destructive: action != ZyraGuardianManagementAction.makeMain,
    context: context,
    title: title,
    body: body,
    primaryLabel: confirm,
    secondaryLabel: keep,
    personName: name,
    goldPrimary:
        founderMakeMain && action == ZyraGuardianManagementAction.makeMain,
    sheetKey: ValueKey(key),
    primaryKey: ValueKey('$key-approve'),
    secondaryKey: ValueKey('$key-keep'),
    canConfirm: canConfirm,
    onOpening: onOpening,
    onConfirmedPop: onConfirmedPop,
  );
}
