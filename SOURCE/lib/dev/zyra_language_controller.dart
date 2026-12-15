import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;
import 'package:intl/date_symbol_data_local.dart';

import 'zyra_additional_intl_data.dart';
import 'zyra_app_language.dart';
import 'zyra_framework_delegates.dart';
import 'zyra_language_catalog.dart';
import 'zyra_translation_service.dart';

/// Preview-owned choice and catalogs. It never changes MaterialApp, auth,
/// member names, member text, or the platform's preferred/region locales.
class ZyraLanguageController extends ChangeNotifier {
  ZyraLanguageController._(
    this._store,
    this._catalogs,
    this._choice,
    this._phone,
  ) : _confirmedChoice = _choice;
  final ZyraAppLanguageStore _store;
  final Map<ZyraAppLanguage, ZyraLanguageCatalog> _catalogs;
  ZyraLanguageChoice _choice;
  ZyraLanguageChoice _confirmedChoice;
  List<Locale> _phone;
  var _revision = 0;
  var _disposed = false;

  static Future<ZyraLanguageController> load({
    ZyraAppLanguageStore? store,
    required List<Locale> preferredPhoneLanguages,
  }) async {
    final actualStore = store ?? ZyraAppLanguageStore();
    final choice = await actualStore.read();
    final catalogs = await Future.wait(
      ZyraAppLanguage.values.map(ZyraLanguageCatalog.load),
    );
    await initializeDateFormatting();
    initializeZyraAdditionalIntlData();
    return ZyraLanguageController._(
      actualStore,
      Map.unmodifiable({
        for (final catalog in catalogs) catalog.language: catalog,
      }),
      choice,
      List.unmodifiable(preferredPhoneLanguages),
    );
  }

  ZyraLanguageChoice get choice => _choice;
  int get revision => _revision;
  ZyraAppLanguage get language => _choice.resolve(_phone);
  ZyraAppLanguage get phoneLanguage =>
      const ZyraLanguageChoice.followPhone().resolve(_phone);
  ZyraLanguageCatalog get catalog => _catalogs[language]!;
  String text(
    String key, {
    Map<String, String> arguments = const {},
    ZyraPhoneRegionFormat? region,
  }) => catalog.text(
    key,
    arguments: arguments,
    formatNumber:
        (region ??
                ZyraPhoneRegionFormat(
                  _phone.isEmpty ? const Locale('en') : _phone.first,
                ))
            .number,
  );
  String name(ZyraAppLanguage language) => text(language.englishName);

  void phoneLanguagesChanged(List<Locale> preferred) {
    if (_disposed || listEquals(_phone, preferred)) return;
    _phone = List.unmodifiable(preferred);
    notifyListeners();
  }

  Future<bool> choose(ZyraLanguageChoice choice) async {
    if (_disposed) return false;
    final revision = ++_revision;
    _choice = choice;
    notifyListeners();
    bool saved;
    try {
      saved = await _store.write(choice);
    } catch (_) {
      saved = false;
    }
    if (saved) _confirmedChoice = choice;
    if (!saved && !_disposed && revision == _revision) {
      // Re-read the serialized store after all queued writes, rather than
      // reverting to another optimistic choice that may also have failed.
      ZyraLanguageChoice stored;
      try {
        stored = await _store.read();
      } catch (_) {
        stored = _confirmedChoice;
      }
      if (!_disposed && revision == _revision) {
        _choice = stored;
        notifyListeners();
      }
    }
    return saved;
  }

  @override
  void dispose() {
    _disposed = true;
    _revision++;
    super.dispose();
  }
}

List<String> zyraLanguageFontFallback(ZyraAppLanguage language) => [
  if (language == ZyraAppLanguage.urdu) ...const [
    'Noto Nastaliq Urdu',
    'NotoNastaliqUrdu',
  ],
  if (language == ZyraAppLanguage.bengali) 'Kohinoor Bangla',
  if (language == ZyraAppLanguage.hindi) 'Kohinoor Devanagari',
  'Geeza Pro',
  'SF Arabic',
  'Arial',
  if (language != ZyraAppLanguage.bengali) 'Kohinoor Bangla',
  if (language != ZyraAppLanguage.hindi) 'Kohinoor Devanagari',
  if (language != ZyraAppLanguage.urdu) ...const [
    'Noto Nastaliq Urdu',
    'NotoNastaliqUrdu',
  ],
];

/// The existing Nastaliq face has 1.904 em ascent and .596 em descent.
/// A Latin 1.2/1.5 line box cuts its ink and overlaps adjacent reading lines.
/// Keep the locked point sizes and allow the selected script's real metrics.
TextStyle zyraLanguageReadingStyle(
  TextStyle original,
  ZyraAppLanguage language, {
  String? text,
}) {
  final arabicScript =
      text?.runes.any(
        (rune) =>
            (rune >= 0x0600 && rune <= 0x06FF) ||
            (rune >= 0x0750 && rune <= 0x077F) ||
            (rune >= 0x08A0 && rune <= 0x08FF) ||
            (rune >= 0xFB50 && rune <= 0xFDFF) ||
            (rune >= 0xFE70 && rune <= 0xFEFF),
      ) ??
      false;
  final needsNastaliqMetrics = language == ZyraAppLanguage.urdu && arabicScript;
  return original.copyWith(
    fontFamilyFallback: zyraLanguageFontFallback(language),
    height:
        needsNastaliqMetrics &&
            (original.height == null || original.height! < 2.5)
        ? 2.5
        : original.height,
    letterSpacing: language.rtl && arabicScript ? 0 : original.letterSpacing,
  );
}

TextTheme _languageTextTheme(TextTheme original, ZyraAppLanguage language) {
  TextStyle? fallback(TextStyle? style) =>
      style == null ? null : zyraLanguageReadingStyle(style, language);
  return original.copyWith(
    displayLarge: fallback(original.displayLarge),
    displayMedium: fallback(original.displayMedium),
    displaySmall: fallback(original.displaySmall),
    headlineLarge: fallback(original.headlineLarge),
    headlineMedium: fallback(original.headlineMedium),
    headlineSmall: fallback(original.headlineSmall),
    titleLarge: fallback(original.titleLarge),
    titleMedium: fallback(original.titleMedium),
    titleSmall: fallback(original.titleSmall),
    bodyLarge: fallback(original.bodyLarge),
    bodyMedium: fallback(original.bodyMedium),
    bodySmall: fallback(original.bodySmall),
    labelLarge: fallback(original.labelLarge),
    labelMedium: fallback(original.labelMedium),
    labelSmall: fallback(original.labelSmall),
  );
}

/// Region comes from the phone, independently of the selected app language.
/// The native number-system override still needs the protected native route;
/// this formatter does not claim to read iOS custom numbering preferences.
class ZyraPhoneRegionFormat {
  const ZyraPhoneRegionFormat(Locale locale)
    : _fixedLocale = locale,
      _readLocale = null;
  ZyraPhoneRegionFormat.live(Locale Function() readLocale)
    : _fixedLocale = null,
      _readLocale = readLocale;
  final Locale? _fixedLocale;
  final Locale Function()? _readLocale;
  Locale get locale => _readLocale?.call() ?? _fixedLocale!;
  String number(num value, {int? decimalPlaces}) {
    final formatter = intl.NumberFormat.decimalPattern(locale.toString());
    if (decimalPlaces != null) {
      formatter.minimumFractionDigits = decimalPlaces;
      formatter.maximumFractionDigits = decimalPlaces;
    }
    return formatter.format(value);
  }

  String date(DateTime value) =>
      intl.DateFormat.yMMMd(locale.toString()).format(value);
  String monthDay(int month, int day) =>
      // The reference year only validates month/day (including 29 February).
      // It is never shown or supplied as a sample/event year.
      intl.DateFormat.MMMd(
        locale.toString(),
      ).format(DateTime(2000, month, day));
}

class ZyraLanguageScope extends InheritedNotifier<ZyraLanguageController> {
  const ZyraLanguageScope({
    super.key,
    required ZyraLanguageController controller,
    required super.child,
    this.translation,
    this.region,
    this.canAct,
  }) : super(notifier: controller);
  final ZyraTranslationService? translation;
  final ZyraPhoneRegionFormat? region;
  final bool Function()? canAct;
  ZyraLanguageController get controller => notifier!;
  static ZyraLanguageController? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ZyraLanguageScope>()
      ?.controller;
  static ZyraLanguageScope? previewOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ZyraLanguageScope>();
  @override
  bool updateShouldNotify(ZyraLanguageScope oldWidget) =>
      super.updateShouldNotify(oldWidget) ||
      translation != oldWidget.translation ||
      region?.locale != oldWidget.region?.locale ||
      canAct != oldWidget.canAct;
}

/// Place only inside the admitted Founder preview. Stable child identity keeps
/// page, scroll, form and route state across an immediate language change.
class ZyraLanguageHost extends StatelessWidget {
  const ZyraLanguageHost({
    super.key,
    required this.controller,
    required this.child,
    this.translation,
    this.region,
    this.canAct,
  });
  final ZyraLanguageController controller;
  final Widget child;
  final ZyraTranslationService? translation;
  final ZyraPhoneRegionFormat? region;
  final bool Function()? canAct;
  @override
  Widget build(BuildContext context) => ZyraLanguageScope(
    controller: controller,
    translation: translation,
    region: region,
    canAct: canAct,
    child: AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, child) => Localizations.override(
        context: context,
        locale: Locale(controller.language.code),
        delegates: [
          ZyraPreviewMaterialDelegate(
            catalog: controller.catalog,
            region:
                region ??
                ZyraPhoneRegionFormat(
                  WidgetsBinding.instance.platformDispatcher.locale,
                ),
          ),
          ZyraPreviewCupertinoDelegate(
            catalog: controller.catalog,
            region:
                region ??
                ZyraPhoneRegionFormat(
                  WidgetsBinding.instance.platformDispatcher.locale,
                ),
          ),
          const _PreviewWidgetsDelegate(),
        ],
        child: Directionality(
          textDirection: controller.language.rtl
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: Theme(
            data: Theme.of(context).copyWith(
              textTheme: _languageTextTheme(
                Theme.of(context).textTheme,
                controller.language,
              ),
            ),
            child: child!,
          ),
        ),
      ),
    ),
  );
}

// App words use exact cached SDK/context values and explicit unsupported
// language additions. Phone-region formatting is independent of app language.
class _PreviewWidgetsDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const _PreviewWidgetsDelegate();
  @override
  bool isSupported(Locale locale) =>
      ZyraAppLanguage.forCode(locale.languageCode) != null;
  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      GlobalWidgetsLocalizations.delegate.load(
        GlobalWidgetsLocalizations.delegate.isSupported(locale)
            ? locale
            : const Locale('en'),
      );
  @override
  bool shouldReload(_PreviewWidgetsDelegate old) => false;
}

Widget zyraCarryLanguage(
  ZyraLanguageScope? scope,
  TextDirection fallback,
  Widget child,
) => scope == null
    ? Directionality(textDirection: fallback, child: child)
    : ZyraLanguageHost(
        controller: scope.controller,
        translation: scope.translation,
        region: scope.region,
        canAct: scope.canAct,
        child: child,
      );
