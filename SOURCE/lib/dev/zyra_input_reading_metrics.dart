// Scoped editable-text metrics. Never translates or modifies the draft.
import 'package:flutter/material.dart';
import 'zyra_app_copy.dart';
import 'zyra_language_controller.dart';

bool _arabicScript(String text) => text.runes.any(
  (rune) =>
      (rune >= 0x0600 && rune <= 0x06FF) ||
      (rune >= 0x0750 && rune <= 0x077F) ||
      (rune >= 0x08A0 && rune <= 0x08FF) ||
      (rune >= 0xFB50 && rune <= 0xFDFF) ||
      (rune >= 0xFE70 && rune <= 0xFEFF),
);

// Flutter normally forces a Latin base-font strut. Let actual Arabic-script
// fallback glyphs set their natural line box, preserving the locked font size.
StrutStyle? zyraInputStrut(BuildContext context, String actualText) =>
    ZyraLanguageScope.maybeOf(context) != null && _arabicScript(actualText)
    ? StrutStyle.disabled
    : null;

TextStyle? zyraInputHintStyle(BuildContext context, String actualHint) =>
    ZyraLanguageScope.maybeOf(context) == null
    ? null
    : zyraAppReadingStyle(
        context,
        Theme.of(context).inputDecorationTheme.hintStyle ?? const TextStyle(),
        text: actualHint,
      );
