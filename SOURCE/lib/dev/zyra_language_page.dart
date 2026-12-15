import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_confirm_sheet.dart';
import '../widgets/zyra_developer_title.dart';
import '../widgets/zyra_floating_surface.dart';
import '../widgets/zyra_tap_feedback.dart';
import 'zyra_app_language.dart';
import 'zyra_language_catalog.dart';
import 'zyra_language_controller.dart';
import 'zyra_translation_service.dart';

class ZyraLanguageRemoval {
  const ZyraLanguageRemoval({
    required this.title,
    required this.body,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.personName,
    required this.canCommit,
  });
  final String title, body, primaryLabel, secondaryLabel, personName;
  final bool Function() canCommit;
  static const sheetKey = ValueKey('language_remove_sheet');
  static const primaryKey = ValueKey('language_remove_confirm');
  static const secondaryKey = ValueKey('language_remove_keep');
}

class ZyraLanguageRemovalLease {
  const ZyraLanguageRemovalLease({
    required this.canAct,
    required this.onFailure,
  });
  final bool Function() canAct;
  final VoidCallback onFailure;
}

/// LOCK54 lg02–04/lg10–11. All facts/actions belong to the admitted caller.
/// This presenter creates neither a member account nor model-download consent.
class ZyraLanguagePage extends StatefulWidget {
  const ZyraLanguagePage({
    super.key,
    required this.controller,
    required this.translation,
    required this.region,
    required this.canAct,
    required this.onFailure,
    this.confirmRemoval,
  });
  final ZyraLanguageController controller;
  final ZyraTranslationService translation;
  final ZyraPhoneRegionFormat region;
  final bool Function() canAct;
  final VoidCallback onFailure;
  final Future<ZyraLanguageRemovalLease?> Function(ZyraLanguageRemoval request)?
  confirmRemoval;
  @override
  State<ZyraLanguagePage> createState() => _ZyraLanguagePageState();
}

class _ZyraLanguagePageState extends State<ZyraLanguagePage> {
  Set<ZyraAppLanguage> _packs = const {};
  ZyraAppLanguage? _removedPack;
  int _choiceEpoch = 0;
  final _removing = <ZyraAppLanguage>{};
  int _generation = 0;
  final _languagesScroll = ScrollController();
  final _pageScroll = ScrollController();
  ZyraLanguageController get c => widget.controller;
  String t(String key, {ZyraAppLanguage? pack}) => c.text(
    key,
    arguments: {
      '0': widget.region.number(30),
      if (pack != null) 'language': c.name(pack),
    },
  );
  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void didUpdateWidget(ZyraLanguagePage old) {
    super.didUpdateWidget(old);
    if (!identical(old.translation, widget.translation) ||
        old.controller != c) {
      _choiceEpoch++;
      _removedPack = null;
      _packs = const {};
      _removing.clear();
      _generation++;
      _refresh();
    }
  }

  Future<void> _refresh() async {
    final generation = _generation;
    if (!widget.translation.supported) return;
    try {
      final packs = await widget.translation.downloaded();
      if (mounted && generation == _generation) setState(() => _packs = packs);
    } catch (_) {
      if (mounted && generation == _generation && widget.canAct()) {
        widget.onFailure();
      }
    }
  }

  Future<void> _choose(ZyraLanguageChoice choice) async {
    if (!widget.canAct()) return;
    final controller = c, epoch = ++_choiceEpoch;
    final pending = controller.choose(choice);
    final revision = controller.revision;
    final saved = await pending;
    if (!saved &&
        mounted &&
        epoch == _choiceEpoch &&
        identical(controller, c) &&
        controller.revision == revision &&
        widget.canAct()) {
      widget.onFailure();
    }
  }

  Future<void> _remove(ZyraAppLanguage pack) async {
    if (!widget.canAct() ||
        !_packs.contains(pack) ||
        _removing.contains(pack)) {
      return;
    }
    final generation = _generation;
    final service = widget.translation, controller = c;
    bool valid() =>
        mounted &&
        generation == _generation &&
        identical(service, widget.translation) &&
        identical(controller, c) &&
        _packs.contains(pack) &&
        !_removing.contains(pack);
    final request = ZyraLanguageRemoval(
      title: t(ZyraLanguageCopy.removeTitle, pack: pack),
      body: t(ZyraLanguageCopy.removeBody, pack: pack),
      primaryLabel: t(ZyraLanguageCopy.remove),
      secondaryLabel: t(ZyraLanguageCopy.keep),
      personName: c.name(pack),
      canCommit: valid,
    );
    ZyraLanguageRemovalLease? lease;
    if (widget.confirmRemoval != null) {
      lease = await widget.confirmRemoval!(request);
    } else {
      final yes = await showZyraConfirm(
        context: context,
        title: request.title,
        body: request.body,
        primaryLabel: request.primaryLabel,
        secondaryLabel: request.secondaryLabel,
        personName: request.personName,
        sheetKey: ZyraLanguageRemoval.sheetKey,
        primaryKey: ZyraLanguageRemoval.primaryKey,
        secondaryKey: ZyraLanguageRemoval.secondaryKey,
        canConfirm: () => valid() && widget.canAct(),
      );
      if (yes == true) {
        lease = ZyraLanguageRemovalLease(
          canAct: widget.canAct,
          onFailure: widget.onFailure,
        );
      }
    }
    if (lease == null || !valid() || !lease.canAct()) return;
    final authority = lease;
    if (_removing.contains(pack)) return;
    setState(() => _removing.add(pack));
    try {
      final removed = await service.remove(pack);
      if (!mounted || generation != _generation || !authority.canAct()) return;
      final packs = await service.downloaded();
      if (!mounted || generation != _generation || !authority.canAct()) return;
      if (!removed || packs.contains(pack)) {
        authority.onFailure();
        return;
      }
      setState(() {
        _packs = packs;
        _removedPack = pack;
      });
    } catch (_) {
      if (mounted && generation == _generation && authority.canAct()) {
        authority.onFailure();
      }
    } finally {
      if (mounted && generation == _generation) {
        setState(() => _removing.remove(pack));
      }
    }
  }

  TextStyle _style(
    double size, {
    Color? color,
    ZyraAppLanguage? language,
    String? text,
  }) => zyraLanguageReadingStyle(
    ZyraText.body(size: size, color: color ?? ZyraColors.espresso),
    language ?? c.language,
    text: text,
  );
  Widget _label(String value) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(2, 26, 2, 12),
    child: Text(
      value,
      style: _style(
        11,
        color: ZyraColors.secondaryText,
        text: value,
      ).copyWith(letterSpacing: c.language.rtl ? 0 : 1.3),
    ),
  );
  Widget _card(Widget child) => ZyraFloatingSurface(
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFBF7F0),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ZyraColors.ink(.04)),
      ),
      child: child,
    ),
  );
  Widget _choice({
    required Key key,
    required String name,
    required String english,
    required bool selected,
    required VoidCallback onTap,
    TextDirection? script,
    ZyraAppLanguage? fontLanguage,
  }) => Material(
    color: Colors.transparent,
    child: InkWell(
      key: key,
      onTap: ZyraTapFeedback.onTap(context, onTap, canAct: widget.canAct),
      child: Semantics(
        selected: selected,
        button: true,
        child: Container(
          // V521's two-line rows are 51 pt at normal text size. A minimum,
          // rather than a fixed height, preserves script metrics and Larger
          // Text without pushing every normal row to the old 61 pt density.
          constraints: const BoxConstraints(minHeight: 51),
          alignment: AlignmentDirectional.centerStart,
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        name,
                        textDirection: script,
                        style: _style(14, language: fontLanguage, text: name),
                      ),
                    ),
                    if (name != english) ...[
                      const SizedBox(height: 1),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          english,
                          textDirection: TextDirection.ltr,
                          style: _style(
                            12,
                            color: ZyraColors.secondaryText,
                            language: ZyraAppLanguage.english,
                            text: english,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (selected)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 12),
                  child: Icon(
                    Icons.check,
                    key: ValueKey('${(key as ValueKey).value}_tick'),
                    size: 22,
                    color: ZyraColors.goldText,
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: c,
    builder: (context, _) {
      final packs = ZyraAppLanguage.values.where(_packs.contains).toList();
      return Directionality(
        textDirection: c.language.rtl ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, bounds) {
                final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
                final width = math.max(1.0, bounds.maxWidth - 40);
                double measure(
                  String value,
                  TextStyle style,
                  double maxWidth, {
                  TextHeightBehavior? behavior,
                }) {
                  final painter = TextPainter(
                    text: TextSpan(text: value, style: style),
                    textDirection: c.language.rtl
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    textScaler: MediaQuery.textScalerOf(context),
                    textHeightBehavior: behavior,
                  )..layout(maxWidth: math.max(1.0, maxWidth));
                  final height = painter.height;
                  painter.dispose();
                  return height;
                }

                final followEnglish =
                    c.phoneLanguage.nativeName == c.phoneLanguage.englishName
                    ? c.phoneLanguage.nativeName
                    : '${c.phoneLanguage.nativeName} · ${c.phoneLanguage.englishName}';
                final note =
                    '${t(ZyraLanguageCopy.note)}${packs.isEmpty ? '' : ' ${t(ZyraLanguageCopy.downloaded)} ${packs.map(c.name).join(', ')}.'}';
                final titleBehavior = c.language == ZyraAppLanguage.urdu
                    ? const TextHeightBehavior(
                        applyHeightToFirstAscent: false,
                        applyHeightToLastDescent: false,
                      )
                    : null;
                final titleStyle = ZyraText.pageTitle().copyWith(
                  fontFamilyFallback: _style(26).fontFamilyFallback,
                );
                final noteStyle = _style(12, color: ZyraColors.secondaryText)
                    .copyWith(
                      height: c.language == ZyraAppLanguage.urdu ? 2.5 : 1.5,
                    );
                // Let the page scroll before script metrics can squeeze the
                // independently scrolling language list to a single row.
                // Measure actual translated text at the current scaler; no
                // font shrinking, truncation or fixed Urdu screen height.
                final measuredMinimum =
                    30 +
                    measure(
                      t(ZyraLanguageCopy.title),
                      titleStyle,
                      width,
                      behavior: titleBehavior,
                    ) +
                    12 +
                    measure(
                      t(ZyraLanguageCopy.explanation),
                      _style(12, text: t(ZyraLanguageCopy.explanation)),
                      width,
                    ) +
                    18 +
                    math.max(
                      51.0,
                      measure(
                            t(ZyraLanguageCopy.follow),
                            _style(14, text: t(ZyraLanguageCopy.follow)),
                            width - 66,
                          ) +
                          1 +
                          measure(
                            followEnglish,
                            _style(12, language: ZyraAppLanguage.english),
                            width - 66,
                          ) +
                          12,
                    ) +
                    4 +
                    38 +
                    measure(
                      t(ZyraLanguageCopy.choose),
                      _style(11, text: t(ZyraLanguageCopy.choose)),
                      width - 4,
                    ) +
                    3 * 51 * scale +
                    12 +
                    measure(note, noteStyle, width);
                final packMinimum = packs.isEmpty
                    ? 0.0
                    : 38 +
                          measure(
                            t(ZyraLanguageCopy.downloadedSection),
                            _style(
                              11,
                              text: t(ZyraLanguageCopy.downloadedSection),
                            ),
                            width - 4,
                          ) +
                          packs.fold<double>(
                            0,
                            (height, pack) =>
                                height +
                                21 +
                                math.max(
                                  measure(
                                        c.name(pack),
                                        _style(14, text: c.name(pack)),
                                        width - 140,
                                      ) +
                                      measure(
                                        t(ZyraLanguageCopy.size),
                                        _style(
                                          12,
                                          text: t(ZyraLanguageCopy.size),
                                        ),
                                        width - 140,
                                      ),
                                  math.max(
                                    34,
                                    measure(
                                      t(ZyraLanguageCopy.remove),
                                      _style(
                                        13,
                                        text: t(ZyraLanguageCopy.remove),
                                      ),
                                      100,
                                    ),
                                  ),
                                ),
                          );
                final minimum =
                    math.max(570 * scale, measuredMinimum) + packMinimum;
                return SingleChildScrollView(
                  controller: _pageScroll,
                  child: SizedBox(
                    height: math.max(bounds.maxHeight, minimum),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ZyraDeveloperTitle(
                            child: Text(
                              t(ZyraLanguageCopy.title),
                              key: const ValueKey('language_title'),
                              style: titleStyle,
                              textHeightBehavior: titleBehavior,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            t(ZyraLanguageCopy.explanation),
                            style: _style(
                              12,
                              color: ZyraColors.secondaryText,
                              text: t(ZyraLanguageCopy.explanation),
                            ),
                          ),
                          const SizedBox(height: 18),
                          _card(
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 2,
                              ),
                              child: _choice(
                                key: const ValueKey('language_follow'),
                                name: t(ZyraLanguageCopy.follow),
                                english: followEnglish,
                                selected: c.choice.followsPhone,
                                onTap: () => _choose(
                                  const ZyraLanguageChoice.followPhone(),
                                ),
                              ),
                            ),
                          ),
                          _label(t(ZyraLanguageCopy.choose)),
                          Expanded(
                            child: _card(
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Scrollbar(
                                  controller: _languagesScroll,
                                  child: ListView.separated(
                                    key: const ValueKey('language_choices'),
                                    controller: _languagesScroll,
                                    padding: EdgeInsets.zero,
                                    itemCount: ZyraAppLanguage.values.length,
                                    separatorBuilder: (_, index) => Divider(
                                      height: 1,
                                      color: ZyraColors.ink(.06),
                                    ),
                                    itemBuilder: (context, index) {
                                      final language =
                                          ZyraAppLanguage.values[index];
                                      return _choice(
                                        key: ValueKey(
                                          'language_${language.code}',
                                        ),
                                        name: language.nativeName,
                                        english: language.englishName,
                                        fontLanguage: language,
                                        script: language.rtl
                                            ? TextDirection.rtl
                                            : TextDirection.ltr,
                                        selected: c.choice.override == language,
                                        onTap: () => _choose(
                                          ZyraLanguageChoice.choose(language),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (packs.isNotEmpty) ...[
                            _label(t(ZyraLanguageCopy.downloadedSection)),
                            _card(
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Column(
                                  children: [
                                    for (final pack in packs) ...[
                                      if (pack != packs.first)
                                        Divider(
                                          height: 1,
                                          color: ZyraColors.ink(.06),
                                        ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 10,
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    c.name(pack),
                                                    style: _style(
                                                      14,
                                                      text: c.name(pack),
                                                    ),
                                                  ),
                                                  Text(
                                                    t(ZyraLanguageCopy.size),
                                                    style: _style(
                                                      12,
                                                      color: ZyraColors
                                                          .secondaryText,
                                                      text: t(
                                                        ZyraLanguageCopy.size,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            OutlinedButton(
                                              key: ValueKey(
                                                'language_remove_${pack.code}',
                                              ),
                                              onPressed:
                                                  _removing.contains(pack)
                                                  ? null
                                                  : ZyraTapFeedback.onTap(
                                                      context,
                                                      () => _remove(pack),
                                                      canAct: widget.canAct,
                                                    ),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor:
                                                    ZyraColors.goldText,
                                                side: const BorderSide(
                                                  color: ZyraColors.goldText,
                                                ),
                                                shape: const StadiumBorder(),
                                                minimumSize: const Size(0, 34),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 14,
                                                    ),
                                                textStyle: _style(
                                                  13,
                                                  text: t(
                                                    ZyraLanguageCopy.remove,
                                                  ),
                                                ),
                                              ),
                                              child: Text(
                                                t(ZyraLanguageCopy.remove),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Text(note, style: noteStyle),
                          if (_removedPack != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Semantics(
                                liveRegion: true,
                                child: Text(
                                  t(
                                    ZyraLanguageCopy.removed,
                                    pack: _removedPack,
                                  ),
                                  style: _style(
                                    12,
                                    text: t(
                                      ZyraLanguageCopy.removed,
                                      pack: _removedPack,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
    },
  );
  @override
  void dispose() {
    _generation++;
    _languagesScroll.dispose();
    _pageScroll.dispose();
    super.dispose();
  }
}
