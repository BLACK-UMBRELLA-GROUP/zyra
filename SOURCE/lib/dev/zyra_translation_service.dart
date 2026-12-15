import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_language_id/google_mlkit_language_id.dart';

import 'zyra_app_language.dart';

/// No method changes the original member text. Detection/translation stay local;
/// models/results are never inferred from preferences or persisted by Dart.
abstract interface class ZyraTranslationService {
  bool get supported;
  Future<String?> detect(String text);
  Future<Set<ZyraAppLanguage>> downloaded();
  Future<void> prepare(ZyraAppLanguage language);
  Future<String> translate(
    String text,
    ZyraAppLanguage source,
    ZyraAppLanguage target,
  );
  Future<bool> remove(ZyraAppLanguage language);
}

class ZyraIosTranslationService implements ZyraTranslationService {
  static const channel = MethodChannel('app.zyraconnect.zyra/translation');
  @override
  bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
  void _requireIos() {
    if (!supported) throw PlatformException(code: 'unavailable');
  }

  @override
  Future<String?> detect(String text) async {
    _requireIos();
    final detector = LanguageIdentifier(confidenceThreshold: .5);
    try {
      final code = await detector.identifyLanguage(text);
      return ZyraAppLanguage.forCode(code)?.translation == true ? code : null;
    } finally {
      await detector.close();
    }
  }

  @override
  Future<Set<ZyraAppLanguage>> downloaded() async {
    _requireIos();
    final codes =
        await channel.invokeListMethod<String>('downloaded') ?? const [];
    return {
      for (final code in codes)
        if (ZyraAppLanguage.forCode(code) case final language?)
          if (language.translation && language != ZyraAppLanguage.english)
            language,
    };
  }

  @override
  Future<void> prepare(ZyraAppLanguage language) async {
    _requireIos();
    if (!language.translation) {
      throw PlatformException(code: 'unavailable');
    }
    final ready = await channel.invokeMethod<bool>('prepare', {
      'language': language.code,
      'userInitiated': true,
    });
    if (ready != true) throw PlatformException(code: 'download_stopped');
  }

  @override
  Future<String> translate(
    String text,
    ZyraAppLanguage source,
    ZyraAppLanguage target,
  ) async {
    _requireIos();
    if (!target.canTranslateFrom(source.code) || text.isEmpty) {
      throw PlatformException(code: 'unavailable');
    }
    final translated = await channel.invokeMethod<String>('translate', {
      'source': source.code,
      'target': target.code,
      'text': text,
    });
    if (translated == null || translated.isEmpty) {
      throw PlatformException(code: 'translation_failed');
    }
    return translated;
  }

  @override
  Future<bool> remove(ZyraAppLanguage language) async {
    _requireIos();
    if (!language.translation || language == ZyraAppLanguage.english) {
      return false;
    }
    return await channel.invokeMethod<bool>('remove', {
          'language': language.code,
        }) ==
        true;
  }
}
