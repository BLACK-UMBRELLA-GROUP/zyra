import '../dev/zyra_language_controller.dart';
import '../dev/zyra_app_copy.dart';
import 'package:flutter/widgets.dart';

/// Keeps the printed identifier together while the prefix may wrap normally.
class ZyraReferenceLabel extends StatelessWidget {
  const ZyraReferenceLabel({
    super.key,
    required this.prefix,
    required this.code,
    required this.style,
    this.textAlign,
    this.sourceCopy = false,
  });

  final String prefix;
  final String code;
  final TextStyle style;
  final TextAlign? textAlign;
  final bool sourceCopy;

  @override
  Widget build(BuildContext context) {
    final displayPrefix = sourceCopy && prefix.isNotEmpty
        ? zyraAppCopy(context, prefix)
        : prefix;
    final opaqueCode = code.replaceAll('-', '\u2060-\u2060');
    final isolate =
        sourceCopy &&
        ZyraLanguageScope.maybeOf(context) != null &&
        Directionality.of(context) == TextDirection.rtl;
    final displayCode = isolate ? '\u2068$opaqueCode\u2069' : opaqueCode;
    return Text(
      '$displayPrefix $displayCode',
      semanticsLabel: '$displayPrefix $code',
      textAlign: textAlign,
      style: zyraAppReadingStyle(
        context,
        (style),
        text: ('$displayPrefix $displayCode'),
      ),
    );
  }
}
