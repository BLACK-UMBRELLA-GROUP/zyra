import 'zyra_language_routes.dart';
import 'zyra_app_copy.dart';
import 'zyra_language_controller.dart';
import 'zyra_planned_copy_keys.dart';
import '../widgets/zyra_confirm_sheet.dart';
import '../widgets/zyra_profile_content_sheet.dart';
import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/material.dart';

import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_tap_feedback.dart';

/// LOCK 40 presentation. The owner supplies sample people and device state;
/// this widget cannot read a member account or sign out a real device.
enum ZyraPrivacySecurityPage { hiddenBlocked, appLock, signIn }

final class ZyraPrivacyPerson {
  const ZyraPrivacyPerson({
    required this.id,
    required this.firstName,
    required this.date,
    this.dateParts,
  });

  final String id;
  final String firstName;
  final String date;
  final ({int month, int day})? dateParts;
}

class ZyraPrivacySecurityPreview extends StatefulWidget {
  const ZyraPrivacySecurityPreview({
    super.key,
    required this.page,
    this.blocked = const [],
    this.hidden = const [],
    this.onUnblock,
    this.onShowAgain,
    this.lockEnabled = false,
    this.lockDelay = 'one_minute',
    this.switcherCover = true,
    this.hideMessageText = true,
    this.onLockChanged,
    this.onDelayChanged,
    this.onSwitcherCoverChanged,
    this.onMessageTextChanged,
    this.signedInWith = 'Apple',
    this.email = 'adam@…',
    this.backupSignInAdded = false,
    this.onAddBackupSignIn,
    this.otherDevicesPresent = true,
    this.onSignOutOtherDevices,
  });

  final ZyraPrivacySecurityPage page;
  final List<ZyraPrivacyPerson> blocked, hidden;
  final ValueChanged<String>? onUnblock, onShowAgain;
  final bool lockEnabled, switcherCover, hideMessageText;
  final String lockDelay;
  final Future<bool> Function(bool)? onLockChanged;
  final ValueChanged<String>? onDelayChanged;
  final ValueChanged<bool>? onSwitcherCoverChanged, onMessageTextChanged;
  final String signedInWith, email;
  final bool backupSignInAdded;
  final VoidCallback? onAddBackupSignIn;
  final bool otherDevicesPresent;
  final VoidCallback? onSignOutOtherDevices;

  @override
  State<ZyraPrivacySecurityPreview> createState() =>
      _ZyraPrivacySecurityPreviewState();
}

class _ZyraPrivacySecurityPreviewState
    extends State<ZyraPrivacySecurityPreview> {
  bool _busy = false;
  static const _activeGreen = Color(0xFF326B4C);

  @override
  Widget build(BuildContext context) {
    final page = widget.page;
    final title = switch (page) {
      ZyraPrivacySecurityPage.hiddenBlocked => 'Hidden and blocked',
      ZyraPrivacySecurityPage.appLock => 'App lock',
      ZyraPrivacySecurityPage.signIn => 'Sign-in & security',
    };
    if (ZyraProfileSheetScope.of(context) &&
        page != ZyraPrivacySecurityPage.signIn) {
      return ZyraProfileSheetBody(
        sourceCopy: true,
        key: ValueKey('privacy_security_${page.name}'),
        title: title,
        children: page == ZyraPrivacySecurityPage.appLock
            ? _appLock()
            : _hiddenBlocked(),
      );
    }
    return Material(
      key: ValueKey('privacy_security_${page.name}'),
      color: ZyraColors.ivoryTop,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ZyraAppText(title, style: ZyraText.pageTitle()),
              const SizedBox(height: 50),
              Expanded(
                child: ListView(
                  key: const ValueKey('concept_account_action_scroll'),
                  physics: const ScrollPhysics(),
                  children: switch (page) {
                    ZyraPrivacySecurityPage.hiddenBlocked => _hiddenBlocked(),
                    ZyraPrivacySecurityPage.appLock => _appLock(),
                    ZyraPrivacySecurityPage.signIn => _signIn(),
                  },
                ),
              ),
              if (page == ZyraPrivacySecurityPage.signIn) ...[
                const SizedBox(height: 8),
                _signOutFooter(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _hiddenBlocked() => [
    _section('BLOCKED'),
    if (widget.blocked.isEmpty)
      _card([_empty('No one is blocked.')])
    else
      _card([
        for (final person in widget.blocked) _personRow(person, blocked: true),
      ]),
    const SizedBox(height: 8),
    _copy(
      "Blocked people can’t see you or contact you, and you won’t see them.",
      size: 12,
    ),
    const SizedBox(height: 36),
    _section('HIDDEN'),
    if (widget.hidden.isEmpty)
      _card([_empty('No one is hidden.')])
    else
      _card([
        for (final person in widget.hidden) _personRow(person, blocked: false),
      ]),
    const SizedBox(height: 8),
    _copy(
      "Hidden people don’t appear in your Profiles. They aren’t told.",
      size: 12,
    ),
  ];

  String _privacyPersonDate(ZyraPrivacyPerson person) {
    final parts = person.dateParts;
    final region = ZyraLanguageScope.previewOf(context)?.region;
    return parts == null || region == null
        ? person.date
        : region.monthDay(parts.month, parts.day);
  }

  Widget _personRow(ZyraPrivacyPerson person, {required bool blocked}) =>
      Padding(
        key: ValueKey('privacy_person_${person.id}'),
        padding: const EdgeInsets.fromLTRB(16, 9, 16, 9),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(person.firstName, style: ZyraText.mainText()),
                  const SizedBox(height: 4),
                  ZyraAppText(
                    blocked
                        ? ZyraPlannedCopy.kad40e372225c
                        : ZyraPlannedCopy.kec2e0b766347,
                    arguments: {'0': _privacyPersonDate(person)},
                    style: ZyraText.helper(),
                  ),
                ],
              ),
            ),
            OutlinedButton(
              key: ValueKey(
                'privacy_${blocked ? 'unblock' : 'show'}_${person.id}',
              ),
              onPressed: ZyraTapFeedback.onTap(
                context,
                blocked
                    ? () => _confirmUnblock(person)
                    : () => widget.onShowAgain?.call(person.id),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: ZyraColors.goldText,
                minimumSize: const Size(0, 46),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                side: BorderSide(color: ZyraColors.journeyGold),
                shape: const StadiumBorder(),
              ),
              child: ZyraAppText(blocked ? 'Unblock' : 'Show again'),
            ),
          ],
        ),
      );

  Future<void> _confirmUnblock(ZyraPrivacyPerson person) async {
    if (widget.onUnblock == null) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ZyraColors.ivoryTop,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: zyraLanguageRouteBuilder(
        context,
        (sheetContext) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: ZyraColors.surfaceBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: 55,
                  height: 55,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: ZyraColors.goldTextStrong),
                  ),
                  child: Text(
                    person.firstName[0],
                    style: ZyraText.heading(
                      size: 27,
                      color: ZyraColors.goldTextStrong,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                ZyraAppText(
                  ZyraPlannedCopy.k2c556511e986,
                  arguments: {"0": zyraAppArgument(context, person.firstName)},
                  style: ZyraText.smallTitle(),
                ),
                const SizedBox(height: 12),
                ZyraAppText(
                  ZyraPlannedCopy.k4449283ce4d2,
                  arguments: {"0": zyraAppArgument(context, person.firstName)},
                  textAlign: TextAlign.center,
                  style: ZyraText.helper(),
                ),
                const SizedBox(height: 20),
                ZyraConfirmActions(
                  sourceCopy: true,
                  primaryLabel: ZyraPlannedCopy.k712da63171e0,
                  secondaryLabel: ZyraPlannedCopy.kbbc5730917af,
                  primaryKey: const ValueKey('privacy_confirm_unblock'),
                  secondaryKey: const ValueKey('privacy_keep_blocked'),
                  onConfirm: () {
                    Navigator.of(sheetContext).pop();
                    widget.onUnblock?.call(person.id);
                  },
                  onKeep: () => Navigator.of(sheetContext).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _appLock() => [
    _section('LOCK'),
    _card([
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ZyraAppText(
                    ZyraPlannedCopy.kadd63e8af41c,
                    style: ZyraText.mainText(),
                  ),
                  const SizedBox(height: 4),
                  ZyraAppText(
                    ZyraPlannedCopy.k2cc0f0bbedd9,
                    style: ZyraText.helper(),
                  ),
                ],
              ),
            ),
            if (_busy)
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              CupertinoSwitch(
                key: const ValueKey('privacy_app_lock_switch'),
                value: widget.lockEnabled,
                onChanged: widget.onLockChanged == null ? null : _toggleLock,
                activeTrackColor: ZyraColors.goldTextFill,
                inactiveTrackColor: const Color(0xFFD8D3CB),
                thumbColor: ZyraColors.ivoryTop,
              ),
          ],
        ),
      ),
    ]),
    if (widget.lockEnabled) ...[
      const SizedBox(height: 34),
      _section('LOCK AFTER LEAVING ZYRA'),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _delay('straight_away', 'Straight away'),
          _delay('one_minute', '1 minute'),
          _delay('fifteen_minutes', '15 minutes'),
          _delay('one_hour', '1 hour'),
        ],
      ),
    ],
    const SizedBox(height: 36),
    _section('PRIVACY ON THIS PHONE'),
    _card([
      _switchRow(
        'Hide ZYRA in the app switcher',
        'Shows a plain ZYRA screen instead of your last page.',
        widget.switcherCover,
        widget.onSwitcherCoverChanged,
        const ValueKey('privacy_switcher_cover'),
      ),
      _switchRow(
        'Hide message text in notifications',
        'Shows “New message” without the words.',
        widget.hideMessageText,
        widget.onMessageTextChanged,
        const ValueKey('privacy_hide_message_text'),
      ),
    ]),
    const SizedBox(height: 8),
    _copy(
      'These settings are for this phone only. Face ID stays on your phone; ZYRA never sees it.',
    ),
  ];

  Future<void> _toggleLock(bool value) async {
    if (_busy || widget.onLockChanged == null) return;
    setState(() => _busy = true);
    await widget.onLockChanged!(value);
    if (mounted) setState(() => _busy = false);
  }

  Widget _delay(String value, String label) => OutlinedButton(
    key: ValueKey('privacy_lock_delay_$value'),
    onPressed: ZyraTapFeedback.onTap(
      context,
      () => widget.onDelayChanged?.call(value),
    ),
    style: OutlinedButton.styleFrom(
      foregroundColor: value == widget.lockDelay
          ? ZyraColors.goldTextStrong
          : ZyraColors.espresso,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      minimumSize: const Size(0, 46),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      side: BorderSide(
        color: value == widget.lockDelay
            ? ZyraColors.goldTextStrong
            : ZyraColors.surfaceBorder,
      ),
      shape: const StadiumBorder(),
    ),
    child: ZyraAppText(label, style: ZyraText.body(size: 13)),
  );

  Widget _switchRow(
    String title,
    String detail,
    bool value,
    ValueChanged<bool>? onChanged,
    Key key,
  ) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ZyraAppText(title, style: ZyraText.mainText()),
              const SizedBox(height: 3),
              ZyraAppText(detail, style: ZyraText.helper()),
            ],
          ),
        ),
        CupertinoSwitch(
          key: key,
          value: value,
          onChanged: onChanged,
          activeTrackColor: ZyraColors.goldTextFill,
          inactiveTrackColor: const Color(0xFFD8D3CB),
          thumbColor: ZyraColors.ivoryTop,
        ),
      ],
    ),
  );

  List<Widget> _signIn() => [
    _section('SIGN-IN'),
    _card([
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: ZyraAppText(
                ZyraPlannedCopy.ka35de47a3e8e,
                arguments: {'0': widget.signedInWith},
                style: ZyraText.mainText(),
              ),
            ),
            Text(
              widget.email,
              style: ZyraText.body(size: 13, color: ZyraColors.secondaryText),
            ),
          ],
        ),
      ),
    ]),
    const SizedBox(height: 8),
    _copy(
      widget.signedInWith == 'Google'
          ? ZyraPlannedCopy.k9ff87e3c5e4e
          : ZyraPlannedCopy.kaf340eae1ca2,
    ),
    if (widget.onAddBackupSignIn != null || widget.backupSignInAdded) ...[
      const SizedBox(height: 31),
      _section('BACKUP SIGN-IN'),
      _card([_backupSignInRow()]),
      const SizedBox(height: 8),
      _copy(
        widget.signedInWith == 'Google'
            ? ZyraPlannedCopy.kf805008acba5
            : ZyraPlannedCopy.k6a64e3791b4f,
        size: 13,
      ),
    ],
    const SizedBox(height: 31),
    _section('SIGNED-IN DEVICES'),
    _card([
      _device('iPhone 15', 'This phone · active now', current: true),
      if (widget.otherDevicesPresent) ...[
        _device(
          'iPad',
          'Last active 18 Nov',
          lastActive: (month: 11, day: 18),
          originalDate: '18 Nov',
        ),
        _device(
          'iPhone 12',
          'Last active 2 Nov',
          lastActive: (month: 11, day: 2),
          originalDate: '2 Nov',
        ),
      ],
    ]),
    const SizedBox(height: 15),
    _copy(
      widget.signedInWith == 'Google'
          ? ZyraPlannedCopy.k538279e54963
          : ZyraPlannedCopy.ka8f7a208f3cf,
    ),
  ];

  String get _backupProvider =>
      widget.signedInWith == 'Google' ? 'Apple' : 'Google';

  Widget _backupSignInRow() {
    final added = widget.backupSignInAdded;
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              added
                  ? _backupProvider
                  : zyraAppCopy(
                      context,
                      ZyraPlannedCopy.k264efaaf927e,
                      arguments: {'0': _backupProvider},
                    ),
              style: ZyraText.mainText(),
            ),
          ),
          const SizedBox(width: 8),
          if (added)
            ZyraAppText(
              ZyraPlannedCopy.k6b02e0d363a4,
              style: ZyraText.body(size: 13, color: _activeGreen),
            )
          else
            const Icon(
              Icons.chevron_right,
              color: ZyraColors.secondaryText,
              size: 18,
            ),
        ],
      ),
    );
    if (added) return row;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const ValueKey('privacy_add_backup_sign_in'),
        borderRadius: BorderRadius.circular(20),
        onTap: ZyraTapFeedback.onTap(context, widget.onAddBackupSignIn),
        child: row,
      ),
    );
  }

  Widget _device(
    String name,
    String detail, {
    bool current = false,
    ({int month, int day})? lastActive,
    String? originalDate,
  }) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 2, 16, 2),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: ZyraText.mainText()),
        const SizedBox(height: 4),
        Text(
          lastActive == null
              ? zyraAppCopy(context, detail)
              : zyraAppCopy(
                  context,
                  ZyraPlannedCopy.k1fd91d6c2a09,
                  arguments: {
                    '0':
                        ZyraLanguageScope.previewOf(
                          context,
                        )?.region?.monthDay(lastActive.month, lastActive.day) ??
                        originalDate!,
                  },
                ),
          style: ZyraText.helper(
            color: current ? _activeGreen : ZyraColors.secondaryText,
          ),
        ),
      ],
    ),
  );

  Widget _signOutFooter() => widget.otherDevicesPresent
      ? OutlinedButton(
          key: const ValueKey('privacy_sign_out_other_devices'),
          onPressed: ZyraTapFeedback.onTap(
            context,
            widget.onSignOutOtherDevices,
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: ZyraColors.dangerTextStrong,
            minimumSize: const Size.fromHeight(52),
            side: const BorderSide(color: ZyraColors.dangerTextStrong),
            shape: const StadiumBorder(),
          ),
          child: const ZyraAppText(ZyraPlannedCopy.ke323425f8856),
        )
      : Center(
          child: ZyraAppText(
            ZyraPlannedCopy.kf047e4f0a15f,
            style: ZyraText.body(size: 14, color: _activeGreen),
          ),
        );

  Widget _section(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: ZyraAppText(
      text,
      style: ZyraText.chapterLabel(color: ZyraColors.secondaryText),
    ),
  );

  Widget _empty(String text) => Padding(
    padding: const EdgeInsets.all(16),
    child: ZyraAppText(text, style: ZyraText.body(size: 14)),
  );

  Widget _copy(String text, {double size = 13}) => ZyraAppText(
    text,
    style: ZyraText.body(size: size, color: ZyraColors.secondaryText),
  );

  Widget _card(List<Widget> children) => DecoratedBox(
    decoration: BoxDecoration(
      color: ZyraColors.cardSurface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: ZyraColors.surfaceBorder),
      boxShadow: const [
        BoxShadow(
          color: Color(0x10000000),
          blurRadius: 16,
          offset: Offset(0, 5),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[children[i]],
      ],
    ),
  );
}
