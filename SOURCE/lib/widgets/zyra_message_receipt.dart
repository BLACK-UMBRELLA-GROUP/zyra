import '../dev/zyra_language_routes.dart';
import '../dev/zyra_original_text_direction.dart';
import '../dev/zyra_language_controller.dart';
import 'package:intl/intl.dart' as intl;
import '../dev/zyra_app_copy.dart';
import '../dev/zyra_planned_copy_keys.dart';
import 'zyra_tap_feedback.dart';
import 'package:flutter/material.dart';

import '../theme/zyra_card_metrics.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';

class ZyraMessageReader {
  final String userId;
  final String firstName;
  final String? roleLabel;
  final DateTime? readAt;
  final String? roleCopyKey;
  final Map<String, String> roleCopyArguments;

  const ZyraMessageReader({
    required this.userId,
    required this.firstName,
    this.roleLabel,
    this.readAt,
    this.roleCopyKey,
    this.roleCopyArguments = const {},
  });

  String get identityLabel {
    final role = roleLabel?.trim();
    return role == null || role.isEmpty ? firstName : '$firstName · $role';
  }
}

/// A deliberately compact receipt shown only under the latest message sent by
/// the current member. Group chats name readers instead of using ambiguous
/// double ticks.
class ZyraMessageReceipt extends StatelessWidget {
  final List<ZyraMessageReader> readBy;
  final int recipientCount;
  // Optional caller-owned lifetime boundary. Defaults keep ordinary receipts
  // unchanged; a protected local preview must guard its already-open sheet.
  final bool Function()? canOpenReaders;
  final Widget Function(BuildContext context, Widget sheet)?
  readersSheetWrapper;
  final Widget? Function(ZyraMessageReader)? readerAvatar;
  final VoidCallback? onOpenReaders;
  final AlignmentGeometry alignment;
  final EdgeInsetsGeometry contentPadding;
  final bool sourceCopy;

  const ZyraMessageReceipt({
    super.key,
    required this.readBy,
    required this.recipientCount,
    this.canOpenReaders,
    this.readersSheetWrapper,
    this.readerAvatar,
    this.onOpenReaders,
    this.alignment = Alignment.centerRight,
    this.contentPadding = const EdgeInsets.fromLTRB(8, 4, 3, 4),
    this.sourceCopy = false,
  });

  String get summary {
    if (readBy.isEmpty) return 'Sent';
    if (recipientCount > 1 && readBy.length >= recipientCount) {
      return 'Seen by everyone';
    }
    if (readBy.length == 1) return 'Seen by ${readBy.first.firstName}';
    return 'Seen by ${readBy.first.firstName} + ${readBy.length - 1}';
  }

  String _displaySummary(BuildContext context) {
    if (!sourceCopy) return summary;
    if (readBy.isEmpty) return zyraAppCopy(context, 'Sent');
    if (recipientCount > 1 && readBy.length >= recipientCount) {
      return zyraAppCopy(context, 'Seen by everyone');
    }
    if (readBy.length == 1) {
      return zyraAppCopy(
        context,
        'Seen by {0}',
        arguments: {'0': readBy.first.firstName},
      );
    }
    return zyraAppCopy(
      context,
      'Seen by {0} + {1}',
      arguments: {
        '0': readBy.first.firstName,
        '1': zyraAppArgument(context, readBy.length - 1),
      },
    );
  }

  String _readerIdentity(BuildContext context, ZyraMessageReader reader) {
    final key = reader.roleCopyKey;
    if (!sourceCopy || key == null || key.isEmpty) return reader.identityLabel;
    return zyraAppCopy(
      context,
      '{0} · {1}',
      arguments: {
        '0': reader.firstName,
        '1': zyraAppCopy(context, key, arguments: reader.roleCopyArguments),
      },
    );
  }

  @override
  Widget build(BuildContext context) => Align(
    alignment: alignment,
    child: Semantics(
      button: readBy.isNotEmpty,
      label: _displaySummary(context),
      child: InkWell(
        key: const ValueKey('message-read-receipt'),
        borderRadius: BorderRadius.circular(18),
        onTap: ZyraTapFeedback.onTap(
          context,
          readBy.isEmpty ? null : () => _showReaders(context),
        ),
        child: Padding(
          padding: contentPadding,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                readBy.isEmpty ? Icons.check_rounded : Icons.done_all_rounded,
                size: 14,
                color: readBy.isEmpty
                    ? ZyraColors.foregroundSecondary
                    : ZyraColors.surfaceSignal,
              ),
              const SizedBox(width: 4),
              Text(
                _displaySummary(context),
                style: zyraAppReadingStyle(
                  context,
                  (ZyraText.detail(
                    color: readBy.isEmpty
                        ? ZyraColors.foregroundSecondary
                        : ZyraColors.goldText,
                  )),
                  text: (_displaySummary(context)),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  String _displayReceiptTime(BuildContext context, DateTime value) {
    final region = sourceCopy
        ? ZyraLanguageScope.previewOf(context)?.region
        : null;
    if (region == null) return _receiptTime(value);
    final format = MediaQuery.alwaysUse24HourFormatOf(context)
        ? intl.DateFormat.Hm(region.locale.toString())
        : intl.DateFormat.jm(region.locale.toString());
    return format.format(value.toLocal());
  }

  Future<void> _showReaders(BuildContext context) async {
    if (canOpenReaders?.call() == false) return;
    onOpenReaders?.call();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: zyraLanguageRouteBuilder(context, (context) {
        final sheet = SafeArea(
          child: Container(
            key: const ValueKey('message-readers-sheet'),
            margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
            decoration: BoxDecoration(
              color: ZyraColors.waliSheetBg,
              borderRadius: BorderRadius.circular(
                ZyraCardMetrics.requestRadius,
              ),
              border: Border.all(color: ZyraColors.surfaceBorder),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: ZyraColors.ink(0.22),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  sourceCopy ? zyraAppCopy(context, 'Read by') : 'Read by',
                  style: zyraAppReadingStyle(
                    context,
                    (ZyraText.smallTitle()),
                    text: (sourceCopy
                        ? zyraAppCopy(context, 'Read by')
                        : 'Read by'),
                  ),
                ),
                const SizedBox(height: 14),
                for (final reader in readBy)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        readerAvatar?.call(reader) ??
                            CircleAvatar(
                              radius: 19,
                              backgroundColor: ZyraColors.actionFill.withValues(
                                alpha: 0.14,
                              ),
                              child: Text(
                                reader.firstName.substring(0, 1).toUpperCase(),
                                textDirection: sourceCopy
                                    ? zyraOriginalTextDirection(
                                        context,
                                        reader.firstName,
                                      )
                                    : null,
                                style: zyraAppReadingStyle(
                                  context,
                                  (ZyraText.body(
                                    size: 13,
                                    color: ZyraColors.goldText,
                                  )),
                                  text: (reader.firstName
                                      .substring(0, 1)
                                      .toUpperCase()),
                                ),
                              ),
                            ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            _readerIdentity(context, reader),
                            textDirection:
                                sourceCopy &&
                                    (reader.roleCopyKey == null ||
                                        reader.roleCopyKey!.isEmpty)
                                ? zyraOriginalTextDirection(
                                    context,
                                    reader.identityLabel,
                                  )
                                : null,
                            style: zyraAppReadingStyle(
                              context,
                              (ZyraText.body(size: 14)),
                              text: (_readerIdentity(context, reader)),
                            ),
                          ),
                        ),
                        if (reader.readAt case final readAt?)
                          Text(
                            _displayReceiptTime(context, readAt),
                            style: zyraAppReadingStyle(
                              context,
                              (ZyraText.detail()),
                              text: (_displayReceiptTime(context, readAt)),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
        return readersSheetWrapper?.call(context, sheet) ?? sheet;
      }),
    );
  }
}

class ZyraUnreadMessagesDivider extends StatelessWidget {
  const ZyraUnreadMessagesDivider({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    key: const ValueKey('unread-messages-divider'),
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      children: [
        Expanded(
          child: Divider(color: ZyraColors.actionFill.withValues(alpha: 0.42)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: ZyraAppText(
            ZyraPlannedCopy.keeb08fb7d3dc,
            style: ZyraText.chapterLabel(color: ZyraColors.goldText),
          ),
        ),
        Expanded(
          child: Divider(color: ZyraColors.actionFill.withValues(alpha: 0.42)),
        ),
      ],
    ),
  );
}

String _receiptTime(DateTime value) {
  final local = value.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${local.hour < 12 ? 'AM' : 'PM'}';
}
