import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

/// Uses the exported pinned-SDK constructors; does not alter SDK/package data.
/// initializeDateFormatting() must already have completed, as in the host.
({
  MaterialLocalizations materialWords,
  CupertinoLocalizations cupertinoWords,
  MaterialLocalizations materialRegion,
  CupertinoLocalizations cupertinoRegion,
  bool regionPatternReviewRequired,
})
zyraFrameworkBases({required Locale appLocale, required Locale phoneRegion}) {
  final fullName = intl.Intl.canonicalizedLocale(phoneRegion.toString());
  final dateLocale = intl.DateFormat.localeExists(fullName)
      ? fullName
      : intl.DateFormat.localeExists(phoneRegion.languageCode)
      ? phoneRegion.languageCode
      : null;
  final numberLocale = intl.NumberFormat.localeExists(fullName)
      ? fullName
      : intl.NumberFormat.localeExists(phoneRegion.languageCode)
      ? phoneRegion.languageCode
      : null;
  // Do not silently present an arbitrary locale as the phone's region.
  if (dateLocale == null || numberLocale == null) {
    throw UnsupportedError('Cached Intl phone-region data requires review');
  }
  final year = intl.DateFormat.y(dateLocale);
  final compact = intl.DateFormat.yMd(dateLocale);
  final short = intl.DateFormat.yMMMd(dateLocale);
  final medium = intl.DateFormat.MMMEd(dateLocale);
  final full = intl.DateFormat.yMMMMEEEEd(dateLocale);
  final monthYear = intl.DateFormat.yMMMM(dateLocale);
  final monthDay = intl.DateFormat.MMMd(dateLocale);
  final decimal = intl.NumberFormat.decimalPattern(numberLocale);
  final zeroPadded = intl.NumberFormat('00', numberLocale);
  MaterialLocalizations material(Locale locale) => getMaterialTranslation(
    locale,
    year,
    compact,
    short,
    medium,
    full,
    monthYear,
    monthDay,
    decimal,
    zeroPadded,
  )!;
  CupertinoLocalizations cupertino(Locale locale) => getCupertinoTranslation(
    locale,
    year,
    intl.DateFormat.d(dateLocale),
    intl.DateFormat.E(dateLocale),
    medium,
    intl.DateFormat('HH', dateLocale),
    intl.DateFormat.m(dateLocale),
    intl.DateFormat('mm', dateLocale),
    intl.DateFormat.s(dateLocale),
    decimal,
  )!;
  final materialApp =
      kMaterialSupportedLanguages.contains(appLocale.languageCode)
      ? appLocale
      : const Locale('en');
  final cupertinoApp =
      kCupertinoSupportedLanguages.contains(appLocale.languageCode)
      ? appLocale
      : const Locale('en');
  final materialPhoneSupported = kMaterialSupportedLanguages.contains(
    phoneRegion.languageCode,
  );
  final cupertinoPhoneSupported = kCupertinoSupportedLanguages.contains(
    phoneRegion.languageCode,
  );
  // Dates/numeric symbols still use actual phone Intl objects in these bases.
  // SDK class-owned time/date order patterns need explicit review when the
  // phone language is not represented by the corresponding SDK locale class.
  final materialPhone = materialPhoneSupported
      ? phoneRegion
      : const Locale('en');
  final cupertinoPhone = cupertinoPhoneSupported
      ? phoneRegion
      : const Locale('en');
  return (
    materialWords: material(materialApp),
    cupertinoWords: cupertino(cupertinoApp),
    materialRegion: material(materialPhone),
    cupertinoRegion: cupertino(cupertinoPhone),
    regionPatternReviewRequired:
        !materialPhoneSupported || !cupertinoPhoneSupported,
  );
}
