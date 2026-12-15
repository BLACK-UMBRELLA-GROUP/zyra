import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoLocalizations;

import 'zyra_language_controller.dart';

/// Capture at the admitted field's build, before the root Overlay is opened.
/// The default remains the same native/adaptive selection used by TextField.
EditableTextContextMenuBuilder zyraPreviewTextFieldContextMenu(
  BuildContext sourceContext,
) {
  final scope = ZyraLanguageScope.previewOf(sourceContext);
  final direction = Directionality.of(sourceContext);
  return (context, state) {
    final native = SystemContextMenu.isSupportedByField(state);
    if (scope == null) {
      return native
          ? SystemContextMenu.editableText(editableTextState: state)
          : AdaptiveTextSelectionToolbar.editableText(editableTextState: state);
    }
    if (native) {
      return zyraCarryLanguage(
        scope,
        direction,
        Builder(
          builder: (context) {
            final words = CupertinoLocalizations.of(context);
            final items = SystemContextMenu.getDefaultItems(state)
                .map<IOSSystemContextMenuItem>(
                  (item) => switch (item) {
                    IOSSystemContextMenuItemLookUp() =>
                      IOSSystemContextMenuItemLookUp(
                        title: words.lookUpButtonLabel,
                      ),
                    IOSSystemContextMenuItemSearchWeb() =>
                      IOSSystemContextMenuItemSearchWeb(
                        title: words.searchWebButtonLabel,
                      ),
                    IOSSystemContextMenuItemShare() =>
                      IOSSystemContextMenuItemShare(
                        title: words.shareButtonLabel,
                      ),
                    _ => item,
                  },
                )
                .toList();
            // Native Copy/Cut/Paste/Select All/Live Text do not expose titles.
            return SystemContextMenu.editableText(
              editableTextState: state,
              items: items,
            );
          },
        ),
      );
    }
    return zyraCarryLanguage(
      scope,
      direction,
      Builder(
        builder: (context) {
          // Keep every existing action, enablement decision and third-party label.
          // Cupertino's default label for Live Text is empty; provide its explicit
          // framework word for the existing Flutter fallback in an admitted preview.
          final items = state.contextMenuButtonItems
              .map(
                (item) =>
                    item.type == ContextMenuButtonType.liveTextInput &&
                        item.label == null
                    ? item.copyWith(
                        label: MaterialLocalizations.of(
                          context,
                        ).scanTextButtonLabel,
                      )
                    : item,
              )
              .toList();
          return AdaptiveTextSelectionToolbar.buttonItems(
            anchors: state.contextMenuAnchors,
            buttonItems: items,
          );
        },
      ),
    );
  };
}

/// SelectableText already uses the Flutter toolbar, including on iOS.
EditableTextContextMenuBuilder zyraPreviewSelectableContextMenu(
  BuildContext sourceContext,
) {
  final scope = ZyraLanguageScope.previewOf(sourceContext);
  final direction = Directionality.of(sourceContext);
  return (context, state) {
    final toolbar = AdaptiveTextSelectionToolbar.editableText(
      editableTextState: state,
    );
    return scope == null
        ? toolbar
        : zyraCarryLanguage(scope, direction, toolbar);
  };
}

/// Supplying null outside the preview preserves TextField's default counter.
/// Do not opt in fields whose approved counterText is deliberately empty.
InputCounterWidgetBuilder? zyraPreviewPhoneRegionCounter(
  BuildContext sourceContext,
) {
  final scope = ZyraLanguageScope.previewOf(sourceContext);
  if (scope == null) return null;
  return (context, {required currentLength, required isFocused, maxLength}) {
    final format = scope.region;
    String number(int value) => format?.number(value) ?? '$value';
    final shown = maxLength != null && maxLength > 0
        ? '${number(currentLength)}/${number(maxLength)}'
        : number(currentLength);
    final remaining = maxLength != null && maxLength > 0
        ? (maxLength - currentLength).clamp(0, maxLength).toInt()
        : null;
    return Text(
      shown,
      textDirection: TextDirection.ltr,
      semanticsLabel: remaining == null
          ? null
          : MaterialLocalizations.of(
              context,
            ).remainingTextFieldCharacterCount(remaining),
    );
  };
}
