import 'dart:ui' show Locale;

import 'package:shared_preferences/shared_preferences.dart';

/// LOCK54's language policy. This does not enable a locale or translate text.
/// Region formatting remains the responsibility of the phone's region locale.
enum ZyraAppLanguage {
  english('en', 'English', 'English'),
  arabic('ar', 'العربية', 'Arabic', rtl: true),
  urdu('ur', 'اردو', 'Urdu', rtl: true),
  persian('fa', 'فارسی', 'Persian', rtl: true),
  pashto('ps', 'پښتو', 'Pashto', rtl: true, translation: false),
  turkish('tr', 'Türkçe', 'Turkish'),
  indonesian('id', 'Bahasa Indonesia', 'Indonesian'),
  malay('ms', 'Bahasa Melayu', 'Malay'),
  bengali('bn', 'বাংলা', 'Bengali'),
  hindi('hi', 'हिन्दी', 'Hindi'),
  french('fr', 'Français', 'French'),
  german('de', 'Deutsch', 'German'),
  spanish('es', 'Español', 'Spanish'),
  dutch('nl', 'Nederlands', 'Dutch'),
  italian('it', 'Italiano', 'Italian'),
  russian('ru', 'Русский', 'Russian'),
  somali('so', 'Soomaali', 'Somali', translation: false),
  swahili('sw', 'Kiswahili', 'Swahili'),
  hausa('ha', 'Hausa', 'Hausa', translation: false),
  albanian('sq', 'Shqip', 'Albanian'),
  bosnian('bs', 'Bosanski', 'Bosnian', translation: false),
  azerbaijani('az', 'Azərbaycan', 'Azerbaijani', translation: false),
  uzbek('uz', 'Oʻzbek', 'Uzbek', translation: false),
  kazakh('kk', 'Қазақ', 'Kazakh', translation: false);

  const ZyraAppLanguage(
    this.code,
    this.nativeName,
    this.englishName, {
    this.rtl = false,
    this.translation = true,
  });

  final String code;
  final String nativeName;
  final String englishName;
  final bool rtl;
  final bool translation;

  static ZyraAppLanguage? forCode(String? code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return null;
  }

  /// Eligibility only: the eventual detector must supply its actual result.
  /// No engine, download, confidence inference or successful result is faked.
  bool canTranslateFrom(String? detectedCode) {
    final source = forCode(detectedCode);
    return translation &&
        source != null &&
        source.translation &&
        source != this;
  }
}

/// Device-only preference, independent of location and account lifecycle.
class ZyraLanguageChoice {
  const ZyraLanguageChoice.followPhone() : override = null;
  const ZyraLanguageChoice.choose(ZyraAppLanguage language)
    : override = language;

  final ZyraAppLanguage? override;
  bool get followsPhone => override == null;

  ZyraAppLanguage resolve(Iterable<Locale> preferredPhoneLanguages) {
    if (override case final language?) return language;
    for (final locale in preferredPhoneLanguages) {
      final language = ZyraAppLanguage.forCode(locale.languageCode);
      if (language != null) return language;
    }
    return ZyraAppLanguage.english;
  }

  static ZyraLanguageChoice fromStored(Object? value) {
    final language = value is String ? ZyraAppLanguage.forCode(value) : null;
    return language == null
        ? const ZyraLanguageChoice.followPhone()
        : ZyraLanguageChoice.choose(language);
  }
}

/// Uses the already-installed preferences package; never touches auth caches.
/// Calls across instances are ordered so rapid changes persist in tap order.
class ZyraAppLanguageStore {
  static const preferenceKey = 'zyra.app_language_v1';
  static Future<void>? _pending;

  Future<ZyraLanguageChoice> read() => _serialized(() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.reload();
    return ZyraLanguageChoice.fromStored(preferences.get(preferenceKey));
  });

  Future<bool> write(ZyraLanguageChoice choice) => _serialized(() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.setString(
      preferenceKey,
      choice.override?.code ?? 'phone',
    );
  });

  static Future<T> _serialized<T>(Future<T> Function() action) {
    final previous = _pending;
    final result = previous == null
        ? Future<T>.sync(action)
        : previous.then((_) => action());
    final tail = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    _pending = tail;
    tail.whenComplete(() {
      if (identical(_pending, tail)) _pending = null;
    });
    return result;
  }
}
