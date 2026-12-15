import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show Bidi;

import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_tap_feedback.dart';
import 'zyra_app_language.dart';
import 'zyra_language_catalog.dart';
import 'zyra_language_controller.dart';
import 'zyra_translation_service.dart';

/// Presentation-only translation. Reports, safety actions and model owners keep
/// [original]; only this widget's temporary display can contain a translation.
class ZyraTranslatableText extends StatefulWidget {
  const ZyraTranslatableText({
    super.key,
    required this.original,
    required this.controller,
    required this.translation,
    required this.region,
    required this.canAct,
    required this.builder,
  });
  final String original;
  final ZyraLanguageController controller;
  final ZyraTranslationService translation;
  final ZyraPhoneRegionFormat region;
  final bool Function() canAct;
  final Widget Function(String shownText) builder;
  @override
  State<ZyraTranslatableText> createState() => _ZyraTranslatableTextState();
}

class _ZyraTranslatableTextState extends State<ZyraTranslatableText> {
  ZyraAppLanguage? _source, _pack;
  String? _translated, _failure;
  var _busy = false;
  var _generation = 0;
  ZyraLanguageController get c => widget.controller;
  @override
  void initState() {
    super.initState();
    c.addListener(_reset);
    _detect();
  }

  @override
  void didUpdateWidget(ZyraTranslatableText old) {
    super.didUpdateWidget(old);
    if (old.controller != c) {
      old.controller.removeListener(_reset);
      c.addListener(_reset);
    }
    if (old.original != widget.original ||
        old.controller != c ||
        old.translation != widget.translation) {
      _reset();
    }
  }

  void _reset() {
    _generation++;
    setState(() {
      _source = null;
      _pack = null;
      _translated = null;
      _failure = null;
      _busy = false;
    });
    _detect();
  }

  Future<void> _detect() async {
    final generation = _generation;
    if (!widget.translation.supported || widget.original.isEmpty) return;
    try {
      final code = await widget.translation.detect(widget.original);
      if (mounted && generation == _generation) {
        setState(() => _source = ZyraAppLanguage.forCode(code));
      }
    } catch (_) {
      /* Unknown/detection failure has no supported pair to offer. */
    }
  }

  String _text(String key) => c.text(
    key,
    arguments: {
      '0': widget.region.number(30),
      if (_pack ?? _source case final language?) 'language': c.name(language),
    },
  );
  Future<void> _translate() async {
    final source = _source, target = c.language, generation = _generation;
    final controller = c,
        service = widget.translation,
        original = widget.original;
    final canActAtTap = widget.canAct;
    bool current() =>
        mounted &&
        generation == _generation &&
        identical(c, controller) &&
        identical(widget.translation, service) &&
        widget.original == original &&
        canActAtTap() &&
        controller.language == target;
    if (source == null ||
        !target.canTranslateFrom(source.code) ||
        _busy ||
        !current()) {
      return;
    }
    setState(() {
      _busy = true;
      _failure = null;
      _pack = null;
    });
    var preparing = false;
    try {
      final downloaded = await service.downloaded();
      if (!current()) return;
      for (final language in [source, target]) {
        if (language == ZyraAppLanguage.english ||
            downloaded.contains(language)) {
          continue;
        }
        preparing = true;
        setState(() => _pack = language);
        // This is the sole presenter path to prepare: an explicit Translate tap.
        await service.prepare(language);
        if (!current()) return;
      }
      preparing = false;
      final translated = await service.translate(original, source, target);
      if (current()) {
        setState(() {
          _translated = translated;
          _pack = null;
        });
      }
    } catch (error) {
      if (!current()) return;
      final code = error is PlatformException ? error.code : '';
      setState(
        () => _failure = switch (code) {
          'wifi_required' => ZyraLanguageCopy.wifi,
          'offline' => ZyraLanguageCopy.offline,
          _ when preparing => ZyraLanguageCopy.downloadFailed,
          _ => ZyraLanguageCopy.translationFailed,
        },
      );
    } finally {
      if (mounted && generation == _generation) setState(() => _busy = false);
    }
  }

  Widget _link(
    String label,
    VoidCallback action,
    Key key, {
    bool underline = false,
  }) => TextButton(
    key: key,
    onPressed: ZyraTapFeedback.onTap(context, action, canAct: widget.canAct),
    style: TextButton.styleFrom(
      foregroundColor: ZyraColors.goldText,
      padding: EdgeInsets.zero,
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: ZyraText.body(size: 11),
    ),
    child: Text(
      label,
      style: underline
          ? const TextStyle(decoration: TextDecoration.underline)
          : null,
    ),
  );
  @override
  Widget build(BuildContext context) {
    final source = _source;
    final eligible =
        source != null &&
        c.language.canTranslateFrom(source.code) &&
        widget.translation.supported;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        widget.builder(_translated ?? widget.original),
        if (eligible) ...[
          const SizedBox(height: 4),
          if (_translated != null)
            Builder(
              builder: (context) {
                final full = _text(ZyraLanguageCopy.attribution),
                    split = full.lastIndexOf(' · ');
                final caption = split < 0 ? full : full.substring(0, split);
                return Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '$caption · ',
                      style: ZyraText.body(
                        size: 11,
                        color: ZyraColors.goldText,
                      ),
                    ),
                    _link(
                      _text(ZyraLanguageCopy.original),
                      () => setState(() => _translated = null),
                      const ValueKey('translation_show_original'),
                    ),
                  ],
                );
              },
            )
          else if (_busy)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  button: true,
                  enabled: false,
                  child: Text(
                    _text(ZyraLanguageCopy.translate),
                    style: ZyraText.body(size: 11, color: ZyraColors.goldText),
                  ),
                ),
                if (_pack != null)
                  Text(
                    _text(ZyraLanguageCopy.ready),
                    key: const ValueKey('translation_preparing'),
                    style: ZyraText.body(
                      size: 11,
                      color: ZyraColors.secondaryText,
                    ),
                  ),
              ],
            )
          else if (_failure != null)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                Text(
                  _text(_failure!),
                  key: const ValueKey('translation_failure'),
                  style: ZyraText.body(size: 11, color: ZyraColors.dangerText),
                ),
                _link(
                  _text(ZyraLanguageCopy.retry),
                  _translate,
                  const ValueKey('translation_retry'),
                  underline: true,
                ),
              ],
            )
          else if (!_busy)
            _link(
              _text(ZyraLanguageCopy.translate),
              _translate,
              const ValueKey('translation_start'),
            ),
        ],
      ],
    );
  }

  @override
  void dispose() {
    _generation++;
    c.removeListener(_reset);
    super.dispose();
  }
}

/// A narrow seam for already-admitted member text. Without an explicit preview
/// scope and current read predicate it remains the original text widget.
class ZyraMemberText extends StatelessWidget {
  const ZyraMemberText({
    super.key,
    required this.original,
    required this.style,
    required this.identity,
    required this.canTranslate,
    this.scope,
    this.textKey,
    this.textAlign = TextAlign.start,
  });
  final String original;
  final TextStyle style;
  final Object identity;
  final bool Function()? canTranslate;
  final ZyraLanguageScope? scope;
  final Key? textKey;
  final TextAlign textAlign;
  @override
  Widget build(BuildContext context) {
    final selected = scope ?? ZyraLanguageScope.previewOf(context);
    final service = selected?.translation, region = selected?.region;
    if (selected == null ||
        service == null ||
        region == null ||
        canTranslate == null) {
      return Text(
        original,
        key: textKey,
        style: selected == null
            ? style
            : zyraLanguageReadingStyle(
                style,
                selected.controller.language,
                text: original,
              ),
        textAlign: textAlign,
        textDirection: selected == null
            ? null
            : Bidi.detectRtlDirectionality(original)
            ? TextDirection.rtl
            : TextDirection.ltr,
      );
    }
    return ZyraTranslatableText(
      key: ValueKey(identity),
      original: original,
      controller: selected.controller,
      translation: service,
      region: region,
      canAct: () => (selected.canAct?.call() ?? false) && canTranslate!(),
      builder: (shown) => Text(
        shown,
        key: textKey,
        style: zyraLanguageReadingStyle(
          style,
          selected.controller.language,
          text: shown,
        ),
        textAlign: TextAlign.start,
        textDirection: Bidi.detectRtlDirectionality(shown)
            ? TextDirection.rtl
            : TextDirection.ltr,
      ),
    );
  }
}
