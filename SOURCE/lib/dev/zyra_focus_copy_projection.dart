import 'zyra_focus_copy_keys.dart';
import 'zyra_planned_copy_keys.dart';
// LOCK54 source-owned Focus copy. This file projects display only and never
// changes fixture/event IDs, raw member text, target permissions or actions.
import 'package:flutter/material.dart';
import 'zyra_app_copy.dart';
import 'zyra_my_zyra_activity_preview.dart';

String zyraLocalizedFocusRequestNames(
  BuildContext context,
  List<String> names,
) => switch (names.length) {
  0 => '',
  1 => names.first,
  2 => zyraAppCopy(
    context,
    ZyraPlannedCopy.k8bfee7217ac5,
    arguments: {'0': names[0], '1': names[1]},
  ),
  3 => zyraAppCopy(
    context,
    ZyraFocusCopy.kd528eb4cf685,
    arguments: {'0': names[0], '1': names[1], '2': names[2]},
  ),
  _ => zyraAppCopy(
    context,
    ZyraFocusCopy.k924f178e9013,
    arguments: {
      '0': names[0],
      '1': names[1],
      '2': zyraAppArgument(context, names.length - 2),
    },
  ),
};

({String title, String detail, String action}) zyraActivityFocusDisplayCopy(
  BuildContext context,
  ZyraMyZyraActivityExample example, {
  String? personName,
}) => switch (example) {
  ZyraMyZyraActivityExample.requestReceived => (
    title: zyraAppCopy(
      context,
      ZyraPlannedCopy.k9e94d62beea0,
      arguments: {'0': personName!},
    ),
    detail: zyraAppCopy(
      context,
      ZyraPlannedCopy.k8f192c4202b0,
      arguments: {'0': personName},
    ),
    action: zyraAppCopy(context, ZyraPlannedCopy.k9c9c3275d4f0),
  ),
  ZyraMyZyraActivityExample.requestAccepted => (
    title: zyraAppCopy(
      context,
      ZyraPlannedCopy.kec837babcb03,
      arguments: {'0': personName!},
    ),
    detail: zyraAppCopy(context, ZyraPlannedCopy.k904a082b4abc),
    action: zyraAppCopy(context, ZyraPlannedCopy.k00013e1aae2d),
  ),
  ZyraMyZyraActivityExample.requestDeclined => (
    title: zyraAppCopy(
      context,
      ZyraFocusCopy.k1c9db3f924be,
      arguments: {'0': personName!},
    ),
    detail: zyraAppCopy(context, ZyraPlannedCopy.k52720dac1111),
    action: zyraAppCopy(context, ZyraPlannedCopy.k9c9c3275d4f0),
  ),
  ZyraMyZyraActivityExample.introductionReceived => (
    title: zyraAppCopy(
      context,
      ZyraFocusCopy.kcd863af0d0ad,
      arguments: {'0': 'Hassan', '1': personName!},
    ),
    detail: zyraAppCopy(context, ZyraPlannedCopy.k49043d6799f9),
    action: zyraAppCopy(context, ZyraPlannedCopy.kf7eb3b9d9c2a),
  ),
  ZyraMyZyraActivityExample.journeyReady => (
    title: zyraAppCopy(
      context,
      ZyraFocusCopy.k61ac56dd998f,
      arguments: {'0': personName!},
    ),
    detail: zyraAppCopy(context, ZyraPlannedCopy.k940f453afe89),
    action: zyraAppCopy(context, ZyraPlannedCopy.k3f72465ed8ee),
  ),
  ZyraMyZyraActivityExample.journeyEnded => (
    title: zyraAppCopy(
      context,
      ZyraPlannedCopy.keffd45424f79,
      arguments: {'0': personName!},
    ),
    detail: zyraAppCopy(context, ZyraPlannedCopy.k0878e8fb57cf),
    action: zyraAppCopy(context, ZyraFocusCopy.k6e9357c28424),
  ),
  ZyraMyZyraActivityExample.guardianUpdate => (
    title: zyraAppCopy(
      context,
      ZyraFocusCopy.k4fb2c8dd7a03,
      arguments: {'0': 'Yusuf'},
    ),
    detail: zyraAppCopy(context, ZyraPlannedCopy.kef3545870d47),
    action: zyraAppCopy(context, ZyraPlannedCopy.k09ec543e602f),
  ),
  ZyraMyZyraActivityExample.familyReviewOpened => (
    title: zyraAppCopy(context, ZyraPlannedCopy.k44cdf28883cd),
    detail: zyraAppCopy(
      context,
      ZyraFocusCopy.k8606ef41e932,
      arguments: {'0': personName!},
    ),
    action: zyraAppCopy(context, ZyraPlannedCopy.k00013e1aae2d),
  ),
  ZyraMyZyraActivityExample.milestoneToConfirm => (
    title: zyraAppCopy(context, ZyraPlannedCopy.ka6b70c79c7d9),
    detail: zyraAppCopy(
      context,
      ZyraFocusCopy.kd0d3c89c7997,
      arguments: {'0': personName!},
    ),
    action: zyraAppCopy(context, ZyraPlannedCopy.ka9621f36ab4f),
  ),
  ZyraMyZyraActivityExample.guardianInvitationExpiring => (
    title: zyraAppCopy(context, ZyraPlannedCopy.k80ff00194f06),
    detail: zyraAppCopy(
      context,
      ZyraFocusCopy.ka0c0121e7712,
      arguments: {'0': 'Yusuf'},
    ),
    action: zyraAppCopy(context, ZyraPlannedCopy.k09ec543e602f),
  ),
  ZyraMyZyraActivityExample.circleMessage => (
    title: zyraAppCopy(context, ZyraPlannedCopy.kb2304282eb01),
    detail: zyraAppCopy(
      context,
      ZyraPlannedCopy.k7ed020c3e7b8,
      arguments: {'0': 'Hassan'},
    ),
    action: zyraAppCopy(context, ZyraPlannedCopy.k044ba1b647d9),
  ),
  ZyraMyZyraActivityExample.severalRequests => throw StateError(
    'Several-request rows use the source-owned names projection',
  ),
  ZyraMyZyraActivityExample.quiet => throw StateError(
    'Quiet has no Focus event to project',
  ),
};

({String title, String detail, String action}) zyraPresetFocusDisplayCopy(
  BuildContext context,
  String id,
) => switch (id) {
  "leftj" => (
    title: zyraAppCopy(context, ZyraPlannedCopy.kd2f2959f87f7),
    detail: zyraAppCopy(context, ZyraPlannedCopy.k322c4e63df89),
    action: zyraAppCopy(context, ZyraPlannedCopy.k410819c1106a),
  ),
  "inact" => (
    title: zyraAppCopy(
      context,
      ZyraPlannedCopy.k9dc02ef6254b,
      arguments: {'0': 'Adam'},
    ),
    detail: zyraAppCopy(context, ZyraPlannedCopy.k21b8afe7d169),
    action: zyraAppCopy(context, ZyraFocusCopy.k6e9357c28424),
  ),
  "req" => (
    title: zyraAppCopy(
      context,
      ZyraPlannedCopy.k9e94d62beea0,
      arguments: {'0': 'Amira'},
    ),
    detail: zyraAppCopy(
      context,
      ZyraPlannedCopy.k8f192c4202b0,
      arguments: {'0': 'Amira'},
    ),
    action: zyraAppCopy(context, ZyraPlannedCopy.k9c9c3275d4f0),
  ),
  "reqs" => (
    title: zyraAppCopy(
      context,
      ZyraPlannedCopy.k63fd9fdd4700,
      arguments: {'0': zyraAppArgument(context, 3)},
    ),
    detail: zyraAppCopy(
      context,
      ZyraPlannedCopy.k8f192c4202b0,
      arguments: {
        '0': zyraLocalizedFocusRequestNames(context, const [
          'Amira',
          'Sara',
          'Noor',
        ]),
      },
    ),
    action: zyraAppCopy(context, ZyraPlannedCopy.k47b9133042ef),
  ),
  "acc" => (
    title: zyraAppCopy(
      context,
      ZyraPlannedCopy.kec837babcb03,
      arguments: {'0': 'Sara'},
    ),
    detail: zyraAppCopy(context, ZyraPlannedCopy.k904a082b4abc),
    action: zyraAppCopy(context, ZyraPlannedCopy.k00013e1aae2d),
  ),
  "dec" => (
    title: zyraAppCopy(
      context,
      ZyraFocusCopy.k1c9db3f924be,
      arguments: {'0': 'Aisha'},
    ),
    detail: zyraAppCopy(context, ZyraPlannedCopy.k52720dac1111),
    action: zyraAppCopy(context, ZyraPlannedCopy.k9c9c3275d4f0),
  ),
  "intro" => (
    title: zyraAppCopy(
      context,
      ZyraFocusCopy.kcd863af0d0ad,
      arguments: {'0': 'Hassan', '1': 'Noor'},
    ),
    detail: zyraAppCopy(context, ZyraPlannedCopy.k49043d6799f9),
    action: zyraAppCopy(context, ZyraPlannedCopy.kf7eb3b9d9c2a),
  ),
  "ready" => (
    title: zyraAppCopy(
      context,
      ZyraFocusCopy.k61ac56dd998f,
      arguments: {'0': 'Maryam'},
    ),
    detail: zyraAppCopy(context, ZyraPlannedCopy.k940f453afe89),
    action: zyraAppCopy(context, ZyraPlannedCopy.k3f72465ed8ee),
  ),
  "review" => (
    title: zyraAppCopy(context, ZyraPlannedCopy.k44cdf28883cd),
    detail: zyraAppCopy(
      context,
      ZyraFocusCopy.k8606ef41e932,
      arguments: {'0': 'Sara'},
    ),
    action: zyraAppCopy(context, ZyraPlannedCopy.k00013e1aae2d),
  ),
  "mile" => (
    title: zyraAppCopy(context, ZyraPlannedCopy.ka6b70c79c7d9),
    detail: zyraAppCopy(
      context,
      ZyraFocusCopy.kd0d3c89c7997,
      arguments: {'0': 'Sara'},
    ),
    action: zyraAppCopy(context, ZyraPlannedCopy.ka9621f36ab4f),
  ),
  "circle" => (
    title: zyraAppCopy(context, ZyraPlannedCopy.kb2304282eb01),
    detail: zyraAppCopy(
      context,
      ZyraPlannedCopy.k7ed020c3e7b8,
      arguments: {'0': 'Hassan'},
    ),
    action: zyraAppCopy(context, ZyraPlannedCopy.k044ba1b647d9),
  ),
  "gjoin" => (
    title: zyraAppCopy(
      context,
      ZyraFocusCopy.k4fb2c8dd7a03,
      arguments: {'0': 'Yusuf'},
    ),
    detail: zyraAppCopy(context, ZyraPlannedCopy.kef3545870d47),
    action: zyraAppCopy(context, ZyraPlannedCopy.k09ec543e602f),
  ),
  "ginv" => (
    title: zyraAppCopy(context, ZyraPlannedCopy.k80ff00194f06),
    detail: zyraAppCopy(
      context,
      ZyraFocusCopy.ka0c0121e7712,
      arguments: {'0': 'Yusuf'},
    ),
    action: zyraAppCopy(context, ZyraPlannedCopy.k09ec543e602f),
  ),
  "ended" => (
    title: zyraAppCopy(
      context,
      ZyraPlannedCopy.keffd45424f79,
      arguments: {'0': 'Noor'},
    ),
    detail: zyraAppCopy(context, ZyraPlannedCopy.k0878e8fb57cf),
    action: zyraAppCopy(context, ZyraFocusCopy.k6e9357c28424),
  ),
  _ => throw StateError('Unknown source Focus preset id'),
};
