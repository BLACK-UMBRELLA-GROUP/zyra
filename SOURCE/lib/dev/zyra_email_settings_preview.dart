import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import 'package:flutter/material.dart';

import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import 'zyra_email_templates.dart';

/// LOCK 39 em90. The caller owns sample values; toggling does not request
/// device permission, change a live account, or send email.
class ZyraEmailSettingsPreview extends StatelessWidget {
  const ZyraEmailSettingsPreview({
    super.key,
    required this.settings,
    required this.onChanged,
  });

  final ZyraPreviewEmailSettings settings;
  final void Function(ZyraEmailSetting setting, bool enabled) onChanged;

  @override
  Widget build(BuildContext context) => Material(
    key: const ValueKey('zyra_email_settings_preview'),
    color: ZyraColors.ivoryTop,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [ZyraColors.ivoryTop, ZyraColors.ivoryBottom],
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, bounds) => SingleChildScrollView(
            key: const ValueKey('zyra_email_settings_scroll'),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
            physics: const ScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (bounds.maxHeight - 52).clamp(0.0, double.infinity),
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ZyraAppText(
                      ZyraPlannedCopy.k29749070fb6d,
                      style: ZyraText.pageTitle(),
                    ),
                    const SizedBox(height: 49),
                    _sectionLabel('ON YOUR PHONE'),
                    const SizedBox(height: 12),
                    Expanded(
                      flex: 4,
                      child: _card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _stretchRows([
                            _switchRow(
                              'Journey requests',
                              ZyraEmailSetting.journeyRequests,
                            ),
                            _switchRow(
                              'Journey stages and updates',
                              ZyraEmailSetting.journeyStages,
                            ),
                            _switchRow('Messages', ZyraEmailSetting.messages),
                            _switchRow(
                              'Guardian activity',
                              ZyraEmailSetting.guardianActivity,
                            ),
                          ]),
                        ),
                      ),
                    ),
                    const SizedBox(height: 35),
                    _sectionLabel('EMAILS'),
                    const SizedBox(height: 12),
                    Expanded(
                      flex: 3,
                      child: _card(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: _stretchRows([
                            _switchRow(
                              'Journey emails',
                              ZyraEmailSetting.journeyEmails,
                              detail:
                                  'New Journey requests and Journeys that begin',
                            ),
                            _fixedRow(
                              'Membership reminders',
                              'Before a free trial ends and before renewals',
                            ),
                            _fixedRow(
                              'Account and safety',
                              'Sign-up, identity check, reports, your data, closing your account',
                            ),
                          ]),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    ZyraAppText(
                      ZyraPlannedCopy.k4cfd1e06154a,
                      style: ZyraText.detail().copyWith(height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _card({required Widget child}) => DecoratedBox(
    decoration: BoxDecoration(
      color: ZyraColors.cardSurface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: ZyraColors.edgeSoft),
      boxShadow: ZyraColors.cardShadows,
    ),
    child: child,
  );

  Widget _stretchRows(List<Widget> rows) =>
      Column(children: [for (final row in rows) Expanded(child: row)]);

  Widget _sectionLabel(String label) => ZyraAppText(
    label,
    style: ZyraText.label(color: ZyraColors.secondaryText),
  );

  Widget _switchRow(String label, ZyraEmailSetting setting, {String? detail}) =>
      ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 51),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ZyraAppText(
                      label,
                      style: ZyraText.body(
                        size: 14,
                        color: ZyraColors.espresso,
                      ),
                    ),
                    if (detail != null)
                      ZyraAppText(
                        detail,
                        style: ZyraText.body(
                          size: 12,
                          color: ZyraColors.secondaryText,
                        ).copyWith(height: 1.35),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                label: label,
                toggled: settings.value(setting),
                onTap: () => onChanged(setting, !settings.value(setting)),
                child: GestureDetector(
                  key: ValueKey('email_setting_${setting.name}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(setting, !settings.value(setting)),
                  child: Container(
                    width: 46,
                    height: 28,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: settings.value(setting)
                          ? ZyraColors.goldTextFill
                          : const Color(0x2E3E2E1E),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Align(
                      alignment: settings.value(setting)
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          color: ZyraColors.ivoryTop,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Color(0x33000000), blurRadius: 3),
                          ],
                        ),
                        child: SizedBox(width: 22, height: 22),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _fixedRow(String label, String detail) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 51),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ZyraAppText(label, style: ZyraText.body(size: 14)),
                ZyraAppText(
                  detail,
                  style: ZyraText.body(
                    size: 12,
                    color: ZyraColors.secondaryText,
                  ).copyWith(height: 1.35),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ZyraAppText(
            ZyraPlannedCopy.k044ba8a9ae43,
            style: ZyraText.body(size: 13, color: ZyraColors.secondaryText),
          ),
        ],
      ),
    ),
  );
}
