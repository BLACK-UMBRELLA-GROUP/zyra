import '../dev/zyra_preview_context_menu.dart';
import '../dev/zyra_app_copy.dart';
import '../dev/zyra_input_reading_metrics.dart';
import '../dev/zyra_original_text_direction.dart';
// Simple searchable single/multi picker over a static list — stands in
// for a real country/language/ethnicity search backend (mock_reference_
// lists.dart). Opens as a bottom sheet; good enough for today's testable
// build, per the same scope note used elsewhere in this app.

import 'zyra_tap_feedback.dart';
import '../dev/zyra_language_controller.dart';
import 'package:flutter/material.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import 'zyra_state_widgets.dart';

Future<String?> showSingleSearchPicker(
  BuildContext context,
  List<String> items, {
  String? current,
  String Function(String)? displayLabel,
  String Function(String)? copyText,
}) {
  final language = ZyraLanguageScope.previewOf(context);
  final direction = Directionality.of(context);
  final sheet = _PickerSheet(
    items: items,
    multi: false,
    initialSelection: current == null ? const [] : [current],
    displayLabel: displayLabel,
    copyText: copyText,
  );
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: ZyraColors.modalSheetSurface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => language == null
        ? sheet
        : zyraCarryLanguage(language, direction, sheet),
  );
}

Future<List<String>?> showMultiSearchPicker(
  BuildContext context,
  List<String> items, {
  List<String> current = const [],
}) {
  return showModalBottomSheet<List<String>>(
    context: context,
    backgroundColor: ZyraColors.modalSheetSurface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) =>
        _PickerSheet(items: items, multi: true, initialSelection: current),
  );
}

class _PickerSheet extends StatefulWidget {
  final List<String> items;
  final bool multi;
  final List<String> initialSelection;
  final String Function(String)? displayLabel;
  final String Function(String)? copyText;

  const _PickerSheet({
    required this.items,
    required this.multi,
    required this.initialSelection,
    this.displayLabel,
    this.copyText,
  });

  @override
  State<_PickerSheet> createState() => _PickerSheetState();
}

class _PickerSheetState extends State<_PickerSheet> {
  final TextEditingController _search = TextEditingController();
  late final List<String> _selected = List<String>.from(
    widget.initialSelection,
  );

  @override
  Widget build(BuildContext context) {
    // This sheet owns a display dependency, not its selection identities.
    if (widget.displayLabel != null || widget.copyText != null) {
      ZyraLanguageScope.maybeOf(context);
    }
    String label(String value) => widget.displayLabel?.call(value) ?? value;
    String copy(String value) => widget.copyText?.call(value) ?? value;
    final ownedDisplay = widget.displayLabel != null || widget.copyText != null;
    TextStyle reading(TextStyle style, String text) =>
        ownedDisplay ? zyraAppReadingStyle(context, style, text: text) : style;
    final filtered = widget.items
        .where(
          (i) =>
              i.toLowerCase().contains(_search.text.toLowerCase()) ||
              label(i).toLowerCase().contains(_search.text.toLowerCase()),
        )
        .toList();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                child: TextField(
                  contextMenuBuilder: zyraPreviewTextFieldContextMenu(context),
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  style: reading(
                    ZyraText.body(size: 16, color: Colors.white),
                    _search.text,
                  ),
                  strutStyle: ownedDisplay
                      ? zyraInputStrut(context, _search.text)
                      : null,
                  textDirection: !ownedDisplay || _search.text.isEmpty
                      ? null
                      : zyraOriginalTextDirection(context, _search.text),
                  textAlign: ownedDisplay
                      ? zyraOriginalTextAlign(context, TextAlign.start) ??
                            TextAlign.start
                      : TextAlign.start,
                  decoration: InputDecoration(
                    hintText: copy('Search…'),
                    hintStyle: reading(
                      ZyraText.body(size: 16, color: ZyraColors.ink(0.38)),
                      copy('Search…'),
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: ZyraColors.ink(0.38),
                      size: 18,
                    ),
                    filled: true,
                    fillColor: ZyraColors.iconButtonBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? ZyraEmptyState(
                        icon: Icons.search_off,
                        message: copy(
                          "No matches for that — try a different spelling.",
                        ),
                      )
                    : ListView.builder(
                        physics: const ScrollPhysics(),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          final selected = _selected.contains(item);
                          final shownLabel = label(item);
                          return ListTile(
                            title: Text(
                              shownLabel,
                              style: reading(
                                ZyraText.body(size: 14, color: Colors.white),
                                shownLabel,
                              ),
                            ),
                            trailing: selected
                                ? Icon(
                                    Icons.check,
                                    color: ZyraColors.ink(0.70),
                                    size: 18,
                                  )
                                : null,
                            onTap: ZyraTapFeedback.onTap(context, () {
                              if (widget.multi) {
                                setState(
                                  () => selected
                                      ? _selected.remove(item)
                                      : _selected.add(item),
                                );
                              } else {
                                Navigator.of(context).pop(item);
                              }
                            }),
                          );
                        },
                      ),
              ),
              if (widget.multi)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: ZyraTapFeedback.onTap(
                        context,
                        () => Navigator.of(context).pop(_selected),
                      ),
                      child: Text('Done (${_selected.length})'),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
