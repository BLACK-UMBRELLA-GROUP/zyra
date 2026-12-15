import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoLocalizations;
import 'zyra_app_language.dart';
import 'zyra_language_catalog.dart';
import 'zyra_language_controller.dart';
import 'zyra_framework_bases.dart';
import 'zyra_preview_framework_localizations.dart';

const _materialContextKeys = <String, String>{
  "backButtonTooltip": "framework.material.backButtonTooltip",
  "deleteButtonTooltip": "framework.material.deleteButtonTooltip",
  "moreButtonTooltip": "framework.material.moreButtonTooltip",
  "copyButtonLabel": "framework.material.copyButtonLabel",
  "cutButtonLabel": "framework.material.cutButtonLabel",
  "scanTextButtonLabel": "framework.material.scanTextButtonLabel",
  "pasteButtonLabel": "framework.material.pasteButtonLabel",
  "selectAllButtonLabel": "framework.material.selectAllButtonLabel",
  "lookUpButtonLabel": "framework.material.lookUpButtonLabel",
  "searchWebButtonLabel": "framework.material.searchWebButtonLabel",
  "shareButtonLabel": "framework.material.shareButtonLabel",
  "modalBarrierDismissLabel": "framework.material.modalBarrierDismissLabel",
  "menuDismissLabel": "framework.material.menuDismissLabel",
  "popupMenuLabel": "framework.material.popupMenuLabel",
  "scrimLabel": "framework.material.scrimLabel",
  "bottomSheetLabel": "framework.material.bottomSheetLabel",
};
const _cupertinoContextKeys = <String, String>{
  "cutButtonLabel": "framework.cupertino.cutButtonLabel",
  "copyButtonLabel": "framework.cupertino.copyButtonLabel",
  "pasteButtonLabel": "framework.cupertino.pasteButtonLabel",
  "selectAllButtonLabel": "framework.cupertino.selectAllButtonLabel",
  "lookUpButtonLabel": "framework.cupertino.lookUpButtonLabel",
  "searchWebButtonLabel": "framework.cupertino.searchWebButtonLabel",
  "shareButtonLabel": "framework.cupertino.shareButtonLabel",
};

/// Immutable per-load catalogue and region; no rendered-word matching.
class ZyraPreviewMaterialDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  ZyraPreviewMaterialDelegate({required this.catalog, required this.region})
    : phoneRegion = region.locale;
  final ZyraLanguageCatalog catalog;
  final ZyraPhoneRegionFormat region;
  final Locale phoneRegion;
  @override
  bool isSupported(Locale locale) =>
      ZyraAppLanguage.forCode(locale.languageCode) != null;
  @override
  Future<MaterialLocalizations> load(Locale locale) {
    final base = zyraFrameworkBases(
      appLocale: locale,
      phoneRegion: phoneRegion,
    );
    return SynchronousFuture(
      ZyraPreviewMaterialLocalizations(
        words: base.materialWords,
        region: base.materialRegion,
        overrideWord: (member, original) {
          final key = _materialContextKeys[member];
          return key == null
              ? original
              : catalog.text(key, formatNumber: region.number);
        },
        overrideMethod: (member, arguments, original) {
          if (member == 'scrimOnTapHint') {
            return catalog.text(
              "framework.material.scrimOnTapHint {0}",
              arguments: {'0': arguments.single as String},
            );
          }
          if (member == 'remainingTextFieldCharacterCount') {
            final count = arguments.single as int;
            final key = count == 0
                ? "framework.material.remainingTextFieldCharacterCount.zero"
                : count == 1
                ? "framework.material.remainingTextFieldCharacterCount.one {0}"
                : "framework.material.remainingTextFieldCharacterCount.other {0}";
            return catalog.text(key, arguments: {'0': region.number(count)});
          }
          return original;
        },
      ),
    );
  }

  @override
  bool shouldReload(ZyraPreviewMaterialDelegate old) =>
      !identical(catalog, old.catalog) || phoneRegion != old.phoneRegion;
}

class ZyraPreviewCupertinoDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  ZyraPreviewCupertinoDelegate({required this.catalog, required this.region})
    : phoneRegion = region.locale;
  final ZyraLanguageCatalog catalog;
  final ZyraPhoneRegionFormat region;
  final Locale phoneRegion;
  @override
  bool isSupported(Locale locale) =>
      ZyraAppLanguage.forCode(locale.languageCode) != null;
  @override
  Future<CupertinoLocalizations> load(Locale locale) {
    final base = zyraFrameworkBases(
      appLocale: locale,
      phoneRegion: phoneRegion,
    );
    return SynchronousFuture(
      ZyraPreviewCupertinoLocalizations(
        words: base.cupertinoWords,
        region: base.cupertinoRegion,
        overrideWord: (member, original) {
          final key = _cupertinoContextKeys[member];
          return key == null
              ? original
              : catalog.text(key, formatNumber: region.number);
        },
      ),
    );
  }

  @override
  bool shouldReload(ZyraPreviewCupertinoDelegate old) =>
      !identical(catalog, old.catalog) || phoneRegion != old.phoneRegion;
}
