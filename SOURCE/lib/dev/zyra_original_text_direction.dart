// Direction for original member strings within the planned language scope.
// No translation, model request, content rewriting or default-app behavior change.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show Bidi;
import 'zyra_language_controller.dart';

TextDirection? zyraOriginalTextDirection(BuildContext context, String text) =>
    ZyraLanguageScope.maybeOf(context) == null
    ? null
    : Bidi.startsWithRtl(text)
    ? TextDirection.rtl
    : TextDirection.ltr;

// Preserve alignment to the app's logical edge when paragraph direction differs.
TextAlign? zyraOriginalTextAlign(
  BuildContext context,
  TextAlign align, {
  bool inheritWhenUnscoped = false,
}) {
  if (ZyraLanguageScope.maybeOf(context) == null) {
    return inheritWhenUnscoped ? null : align;
  }
  final rtl = Directionality.of(context) == TextDirection.rtl;
  return switch (align) {
    TextAlign.start => rtl ? TextAlign.right : TextAlign.left,
    TextAlign.end => rtl ? TextAlign.left : TextAlign.right,
    _ => align,
  };
}
