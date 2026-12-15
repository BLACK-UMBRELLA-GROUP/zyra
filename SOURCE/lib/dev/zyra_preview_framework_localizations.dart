// Generated from the pinned cached Flutter interface, never SDK mutation.
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart'
    show CupertinoLocalizations, DatePickerDateOrder, DatePickerDateTimeOrder;

class ZyraPreviewMaterialLocalizations implements MaterialLocalizations {
  const ZyraPreviewMaterialLocalizations({
    required this.words,
    required this.region,
    this.overrideWord,
    this.overrideMethod,
  });
  final MaterialLocalizations words;
  final MaterialLocalizations region;
  final String Function(String member, String source)? overrideWord;
  final String Function(String member, List<Object?> arguments, String source)?
  overrideMethod;
  @override
  String get openAppDrawerTooltip =>
      overrideWord?.call('openAppDrawerTooltip', words.openAppDrawerTooltip) ??
      words.openAppDrawerTooltip;
  @override
  String get backButtonTooltip =>
      overrideWord?.call('backButtonTooltip', words.backButtonTooltip) ??
      words.backButtonTooltip;
  @override
  String get clearButtonTooltip =>
      overrideWord?.call('clearButtonTooltip', words.clearButtonTooltip) ??
      words.clearButtonTooltip;
  @override
  String get closeButtonTooltip =>
      overrideWord?.call('closeButtonTooltip', words.closeButtonTooltip) ??
      words.closeButtonTooltip;
  @override
  String get deleteButtonTooltip =>
      overrideWord?.call('deleteButtonTooltip', words.deleteButtonTooltip) ??
      words.deleteButtonTooltip;
  @override
  String get moreButtonTooltip =>
      overrideWord?.call('moreButtonTooltip', words.moreButtonTooltip) ??
      words.moreButtonTooltip;
  @override
  String get nextMonthTooltip => words.nextMonthTooltip;
  @override
  String get previousMonthTooltip => words.previousMonthTooltip;
  @override
  String get firstPageTooltip => words.firstPageTooltip;
  @override
  String get lastPageTooltip => words.lastPageTooltip;
  @override
  String get nextPageTooltip => words.nextPageTooltip;
  @override
  String get previousPageTooltip => words.previousPageTooltip;
  @override
  String get showMenuTooltip =>
      overrideWord?.call('showMenuTooltip', words.showMenuTooltip) ??
      words.showMenuTooltip;
  @override
  String aboutListTileTitle(String applicationName) =>
      words.aboutListTileTitle(applicationName);
  @override
  String get licensesPageTitle => words.licensesPageTitle;
  @override
  String licensesPackageDetailText(int licenseCount) =>
      words.licensesPackageDetailText(licenseCount);
  @override
  String pageRowsInfoTitle(
    int firstRow,
    int lastRow,
    int rowCount,
    bool rowCountIsApproximate,
  ) => words.pageRowsInfoTitle(
    firstRow,
    lastRow,
    rowCount,
    rowCountIsApproximate,
  );
  @override
  String get rowsPerPageTitle => words.rowsPerPageTitle;
  @override
  String tabLabel({required int tabIndex, required int tabCount}) =>
      words.tabLabel(tabIndex: tabIndex, tabCount: tabCount);
  @override
  String selectedRowCountTitle(int selectedRowCount) =>
      words.selectedRowCountTitle(selectedRowCount);
  @override
  String get cancelButtonLabel =>
      overrideWord?.call('cancelButtonLabel', words.cancelButtonLabel) ??
      words.cancelButtonLabel;
  @override
  String get closeButtonLabel =>
      overrideWord?.call('closeButtonLabel', words.closeButtonLabel) ??
      words.closeButtonLabel;
  @override
  String get continueButtonLabel =>
      overrideWord?.call('continueButtonLabel', words.continueButtonLabel) ??
      words.continueButtonLabel;
  @override
  String get copyButtonLabel =>
      overrideWord?.call('copyButtonLabel', words.copyButtonLabel) ??
      words.copyButtonLabel;
  @override
  String get cutButtonLabel =>
      overrideWord?.call('cutButtonLabel', words.cutButtonLabel) ??
      words.cutButtonLabel;
  @override
  String get scanTextButtonLabel =>
      overrideWord?.call('scanTextButtonLabel', words.scanTextButtonLabel) ??
      words.scanTextButtonLabel;
  @override
  String get okButtonLabel =>
      overrideWord?.call('okButtonLabel', words.okButtonLabel) ??
      words.okButtonLabel;
  @override
  String get pasteButtonLabel =>
      overrideWord?.call('pasteButtonLabel', words.pasteButtonLabel) ??
      words.pasteButtonLabel;
  @override
  String get selectAllButtonLabel =>
      overrideWord?.call('selectAllButtonLabel', words.selectAllButtonLabel) ??
      words.selectAllButtonLabel;
  @override
  String get lookUpButtonLabel =>
      overrideWord?.call('lookUpButtonLabel', words.lookUpButtonLabel) ??
      words.lookUpButtonLabel;
  @override
  String get searchWebButtonLabel =>
      overrideWord?.call('searchWebButtonLabel', words.searchWebButtonLabel) ??
      words.searchWebButtonLabel;
  @override
  String get shareButtonLabel =>
      overrideWord?.call('shareButtonLabel', words.shareButtonLabel) ??
      words.shareButtonLabel;
  @override
  String get viewLicensesButtonLabel => words.viewLicensesButtonLabel;
  @override
  String get anteMeridiemAbbreviation => region.anteMeridiemAbbreviation;
  @override
  String get postMeridiemAbbreviation => region.postMeridiemAbbreviation;
  @override
  String get timePickerHourModeAnnouncement =>
      words.timePickerHourModeAnnouncement;
  @override
  String get timePickerMinuteModeAnnouncement =>
      words.timePickerMinuteModeAnnouncement;
  @override
  String get modalBarrierDismissLabel =>
      overrideWord?.call(
        'modalBarrierDismissLabel',
        words.modalBarrierDismissLabel,
      ) ??
      words.modalBarrierDismissLabel;
  @override
  String get menuDismissLabel =>
      overrideWord?.call('menuDismissLabel', words.menuDismissLabel) ??
      words.menuDismissLabel;
  @override
  String get drawerLabel => words.drawerLabel;
  @override
  String get popupMenuLabel =>
      overrideWord?.call('popupMenuLabel', words.popupMenuLabel) ??
      words.popupMenuLabel;
  @override
  String get menuBarMenuLabel => words.menuBarMenuLabel;
  @override
  String get dialogLabel =>
      overrideWord?.call('dialogLabel', words.dialogLabel) ?? words.dialogLabel;
  @override
  String get alertDialogLabel =>
      overrideWord?.call('alertDialogLabel', words.alertDialogLabel) ??
      words.alertDialogLabel;
  @override
  String get searchFieldLabel =>
      overrideWord?.call('searchFieldLabel', words.searchFieldLabel) ??
      words.searchFieldLabel;
  @override
  String get currentDateLabel => words.currentDateLabel;
  @override
  String get selectedDateLabel => words.selectedDateLabel;
  @override
  String get scrimLabel =>
      overrideWord?.call('scrimLabel', words.scrimLabel) ?? words.scrimLabel;
  @override
  String get bottomSheetLabel =>
      overrideWord?.call('bottomSheetLabel', words.bottomSheetLabel) ??
      words.bottomSheetLabel;
  @override
  String scrimOnTapHint(String modalRouteContentName) =>
      overrideMethod?.call('scrimOnTapHint', [
        modalRouteContentName,
      ], words.scrimOnTapHint(modalRouteContentName)) ??
      words.scrimOnTapHint(modalRouteContentName);
  @override
  TimeOfDayFormat timeOfDayFormat({bool alwaysUse24HourFormat = false}) =>
      region.timeOfDayFormat(alwaysUse24HourFormat: alwaysUse24HourFormat);
  @override
  ScriptCategory get scriptCategory => words.scriptCategory;
  @override
  String formatDecimal(int number) => region.formatDecimal(number);
  @override
  String formatHour(
    TimeOfDay timeOfDay, {
    bool alwaysUse24HourFormat = false,
  }) => region.formatHour(
    timeOfDay,
    alwaysUse24HourFormat: alwaysUse24HourFormat,
  );
  @override
  String formatMinute(TimeOfDay timeOfDay) => region.formatMinute(timeOfDay);
  @override
  String formatTimeOfDay(
    TimeOfDay timeOfDay, {
    bool alwaysUse24HourFormat = false,
  }) => region.formatTimeOfDay(
    timeOfDay,
    alwaysUse24HourFormat: alwaysUse24HourFormat,
  );
  @override
  String formatYear(DateTime date) => region.formatYear(date);
  @override
  String formatCompactDate(DateTime date) => region.formatCompactDate(date);
  @override
  String formatShortDate(DateTime date) => region.formatShortDate(date);
  @override
  String formatMediumDate(DateTime date) => region.formatMediumDate(date);
  @override
  String formatFullDate(DateTime date) => region.formatFullDate(date);
  @override
  String formatMonthYear(DateTime date) => region.formatMonthYear(date);
  @override
  String formatShortMonthDay(DateTime date) => region.formatShortMonthDay(date);
  @override
  DateTime? parseCompactDate(String? inputString) =>
      region.parseCompactDate(inputString);
  @override
  List<String> get narrowWeekdays => region.narrowWeekdays;
  @override
  int get firstDayOfWeekIndex => region.firstDayOfWeekIndex;
  @override
  String get dateSeparator => region.dateSeparator;
  @override
  String get dateHelpText => region.dateHelpText;
  @override
  String get selectYearSemanticsLabel => words.selectYearSemanticsLabel;
  @override
  String get unspecifiedDate => words.unspecifiedDate;
  @override
  String get unspecifiedDateRange => words.unspecifiedDateRange;
  @override
  String get dateInputLabel => words.dateInputLabel;
  @override
  String get dateRangeStartLabel => words.dateRangeStartLabel;
  @override
  String get dateRangeEndLabel => words.dateRangeEndLabel;
  @override
  String dateRangeStartDateSemanticLabel(String formattedDate) =>
      words.dateRangeStartDateSemanticLabel(formattedDate);
  @override
  String dateRangeEndDateSemanticLabel(String formattedDate) =>
      words.dateRangeEndDateSemanticLabel(formattedDate);
  @override
  String get invalidDateFormatLabel => words.invalidDateFormatLabel;
  @override
  String get invalidDateRangeLabel => words.invalidDateRangeLabel;
  @override
  String get dateOutOfRangeLabel => words.dateOutOfRangeLabel;
  @override
  String get saveButtonLabel => words.saveButtonLabel;
  @override
  String get datePickerHelpText => words.datePickerHelpText;
  @override
  String get dateRangePickerHelpText => words.dateRangePickerHelpText;
  @override
  String get calendarModeButtonLabel => words.calendarModeButtonLabel;
  @override
  String get inputDateModeButtonLabel => words.inputDateModeButtonLabel;
  @override
  String get timePickerDialHelpText => words.timePickerDialHelpText;
  @override
  String get timePickerInputHelpText => words.timePickerInputHelpText;
  @override
  String get timePickerHourLabel => words.timePickerHourLabel;
  @override
  String get timePickerMinuteLabel => words.timePickerMinuteLabel;
  @override
  String get invalidTimeLabel => words.invalidTimeLabel;
  @override
  String get dialModeButtonLabel => words.dialModeButtonLabel;
  @override
  String get inputTimeModeButtonLabel => words.inputTimeModeButtonLabel;
  @override
  String get signedInLabel => words.signedInLabel;
  @override
  String get hideAccountsLabel => words.hideAccountsLabel;
  @override
  String get showAccountsLabel => words.showAccountsLabel;
  @Deprecated('Use the corresponding WidgetsLocalizations member.')
  @override
  String get reorderItemToStart => words.reorderItemToStart;
  @Deprecated('Use the corresponding WidgetsLocalizations member.')
  @override
  String get reorderItemToEnd => words.reorderItemToEnd;
  @Deprecated('Use the corresponding WidgetsLocalizations member.')
  @override
  String get reorderItemUp => words.reorderItemUp;
  @Deprecated('Use the corresponding WidgetsLocalizations member.')
  @override
  String get reorderItemDown => words.reorderItemDown;
  @Deprecated('Use the corresponding WidgetsLocalizations member.')
  @override
  String get reorderItemLeft => words.reorderItemLeft;
  @Deprecated('Use the corresponding WidgetsLocalizations member.')
  @override
  String get reorderItemRight => words.reorderItemRight;
  @override
  String get expandedIconTapHint => words.expandedIconTapHint;
  @override
  String get collapsedIconTapHint => words.collapsedIconTapHint;
  @override
  String get expansionTileExpandedHint => words.expansionTileExpandedHint;
  @override
  String get expansionTileCollapsedHint => words.expansionTileCollapsedHint;
  @override
  String get expansionTileExpandedTapHint => words.expansionTileExpandedTapHint;
  @override
  String get expansionTileCollapsedTapHint =>
      words.expansionTileCollapsedTapHint;
  @override
  String get expandedHint => words.expandedHint;
  @override
  String get collapsedHint => words.collapsedHint;
  @override
  String remainingTextFieldCharacterCount(int remaining) =>
      overrideMethod?.call(
        'remainingTextFieldCharacterCount',
        [remaining],
        words.remainingTextFieldCharacterCount(remaining),
      ) ??
      words.remainingTextFieldCharacterCount(remaining);
  @override
  String get refreshIndicatorSemanticLabel =>
      words.refreshIndicatorSemanticLabel;
  @override
  String get keyboardKeyAlt => words.keyboardKeyAlt;
  @override
  String get keyboardKeyAltGraph => words.keyboardKeyAltGraph;
  @override
  String get keyboardKeyBackspace => words.keyboardKeyBackspace;
  @override
  String get keyboardKeyCapsLock => words.keyboardKeyCapsLock;
  @override
  String get keyboardKeyChannelDown => words.keyboardKeyChannelDown;
  @override
  String get keyboardKeyChannelUp => words.keyboardKeyChannelUp;
  @override
  String get keyboardKeyControl => words.keyboardKeyControl;
  @override
  String get keyboardKeyDelete => words.keyboardKeyDelete;
  @override
  String get keyboardKeyEject => words.keyboardKeyEject;
  @override
  String get keyboardKeyEnd => words.keyboardKeyEnd;
  @override
  String get keyboardKeyEscape => words.keyboardKeyEscape;
  @override
  String get keyboardKeyFn => words.keyboardKeyFn;
  @override
  String get keyboardKeyHome => words.keyboardKeyHome;
  @override
  String get keyboardKeyInsert => words.keyboardKeyInsert;
  @override
  String get keyboardKeyMeta => words.keyboardKeyMeta;
  @override
  String get keyboardKeyMetaMacOs => words.keyboardKeyMetaMacOs;
  @override
  String get keyboardKeyMetaWindows => words.keyboardKeyMetaWindows;
  @override
  String get keyboardKeyNumLock => words.keyboardKeyNumLock;
  @override
  String get keyboardKeyNumpad1 => words.keyboardKeyNumpad1;
  @override
  String get keyboardKeyNumpad2 => words.keyboardKeyNumpad2;
  @override
  String get keyboardKeyNumpad3 => words.keyboardKeyNumpad3;
  @override
  String get keyboardKeyNumpad4 => words.keyboardKeyNumpad4;
  @override
  String get keyboardKeyNumpad5 => words.keyboardKeyNumpad5;
  @override
  String get keyboardKeyNumpad6 => words.keyboardKeyNumpad6;
  @override
  String get keyboardKeyNumpad7 => words.keyboardKeyNumpad7;
  @override
  String get keyboardKeyNumpad8 => words.keyboardKeyNumpad8;
  @override
  String get keyboardKeyNumpad9 => words.keyboardKeyNumpad9;
  @override
  String get keyboardKeyNumpad0 => words.keyboardKeyNumpad0;
  @override
  String get keyboardKeyNumpadAdd => words.keyboardKeyNumpadAdd;
  @override
  String get keyboardKeyNumpadComma => words.keyboardKeyNumpadComma;
  @override
  String get keyboardKeyNumpadDecimal => words.keyboardKeyNumpadDecimal;
  @override
  String get keyboardKeyNumpadDivide => words.keyboardKeyNumpadDivide;
  @override
  String get keyboardKeyNumpadEnter => words.keyboardKeyNumpadEnter;
  @override
  String get keyboardKeyNumpadEqual => words.keyboardKeyNumpadEqual;
  @override
  String get keyboardKeyNumpadMultiply => words.keyboardKeyNumpadMultiply;
  @override
  String get keyboardKeyNumpadParenLeft => words.keyboardKeyNumpadParenLeft;
  @override
  String get keyboardKeyNumpadParenRight => words.keyboardKeyNumpadParenRight;
  @override
  String get keyboardKeyNumpadSubtract => words.keyboardKeyNumpadSubtract;
  @override
  String get keyboardKeyPageDown => words.keyboardKeyPageDown;
  @override
  String get keyboardKeyPageUp => words.keyboardKeyPageUp;
  @override
  String get keyboardKeyPower => words.keyboardKeyPower;
  @override
  String get keyboardKeyPowerOff => words.keyboardKeyPowerOff;
  @override
  String get keyboardKeyPrintScreen => words.keyboardKeyPrintScreen;
  @override
  String get keyboardKeyScrollLock => words.keyboardKeyScrollLock;
  @override
  String get keyboardKeySelect => words.keyboardKeySelect;
  @override
  String get keyboardKeyShift => words.keyboardKeyShift;
  @override
  String get keyboardKeySpace => words.keyboardKeySpace;
}

class ZyraPreviewCupertinoLocalizations implements CupertinoLocalizations {
  const ZyraPreviewCupertinoLocalizations({
    required this.words,
    required this.region,
    this.overrideWord,
    this.overrideMethod,
  });
  final CupertinoLocalizations words;
  final CupertinoLocalizations region;
  final String Function(String member, String source)? overrideWord;
  final String Function(String member, List<Object?> arguments, String source)?
  overrideMethod;
  @override
  String datePickerYear(int yearIndex) => region.datePickerYear(yearIndex);
  @override
  String datePickerMonth(int monthIndex) => region.datePickerMonth(monthIndex);
  @override
  String datePickerStandaloneMonth(int monthIndex) =>
      region.datePickerStandaloneMonth(monthIndex);
  @override
  String datePickerDayOfMonth(int dayIndex, [int? weekDay]) =>
      region.datePickerDayOfMonth(dayIndex, weekDay);
  @override
  String datePickerMediumDate(DateTime date) =>
      region.datePickerMediumDate(date);
  @override
  String datePickerHour(int hour) => region.datePickerHour(hour);
  @override
  String? datePickerHourSemanticsLabel(int hour) =>
      words.datePickerHourSemanticsLabel(hour);
  @override
  String datePickerMinute(int minute) => region.datePickerMinute(minute);
  @override
  String? datePickerMinuteSemanticsLabel(int minute) =>
      words.datePickerMinuteSemanticsLabel(minute);
  @override
  DatePickerDateOrder get datePickerDateOrder => region.datePickerDateOrder;
  @override
  DatePickerDateTimeOrder get datePickerDateTimeOrder =>
      region.datePickerDateTimeOrder;
  @override
  String get anteMeridiemAbbreviation => region.anteMeridiemAbbreviation;
  @override
  String get postMeridiemAbbreviation => region.postMeridiemAbbreviation;
  @override
  String get todayLabel => words.todayLabel;
  @override
  String get alertDialogLabel =>
      overrideWord?.call('alertDialogLabel', words.alertDialogLabel) ??
      words.alertDialogLabel;
  @override
  String tabSemanticsLabel({required int tabIndex, required int tabCount}) =>
      words.tabSemanticsLabel(tabIndex: tabIndex, tabCount: tabCount);
  @override
  String timerPickerHour(int hour) => region.timerPickerHour(hour);
  @override
  String timerPickerMinute(int minute) => region.timerPickerMinute(minute);
  @override
  String timerPickerSecond(int second) => region.timerPickerSecond(second);
  @override
  String? timerPickerHourLabel(int hour) => words.timerPickerHourLabel(hour);
  @override
  List<String> get timerPickerHourLabels => words.timerPickerHourLabels;
  @override
  String? timerPickerMinuteLabel(int minute) =>
      words.timerPickerMinuteLabel(minute);
  @override
  List<String> get timerPickerMinuteLabels => words.timerPickerMinuteLabels;
  @override
  String? timerPickerSecondLabel(int second) =>
      words.timerPickerSecondLabel(second);
  @override
  List<String> get timerPickerSecondLabels => words.timerPickerSecondLabels;
  @override
  String get cutButtonLabel =>
      overrideWord?.call('cutButtonLabel', words.cutButtonLabel) ??
      words.cutButtonLabel;
  @override
  String get copyButtonLabel =>
      overrideWord?.call('copyButtonLabel', words.copyButtonLabel) ??
      words.copyButtonLabel;
  @override
  String get pasteButtonLabel =>
      overrideWord?.call('pasteButtonLabel', words.pasteButtonLabel) ??
      words.pasteButtonLabel;
  @override
  String get clearButtonLabel =>
      overrideWord?.call('clearButtonLabel', words.clearButtonLabel) ??
      words.clearButtonLabel;
  @override
  String get noSpellCheckReplacementsLabel =>
      overrideWord?.call(
        'noSpellCheckReplacementsLabel',
        words.noSpellCheckReplacementsLabel,
      ) ??
      words.noSpellCheckReplacementsLabel;
  @override
  String get selectAllButtonLabel =>
      overrideWord?.call('selectAllButtonLabel', words.selectAllButtonLabel) ??
      words.selectAllButtonLabel;
  @override
  String get lookUpButtonLabel =>
      overrideWord?.call('lookUpButtonLabel', words.lookUpButtonLabel) ??
      words.lookUpButtonLabel;
  @override
  String get searchWebButtonLabel =>
      overrideWord?.call('searchWebButtonLabel', words.searchWebButtonLabel) ??
      words.searchWebButtonLabel;
  @override
  String get shareButtonLabel =>
      overrideWord?.call('shareButtonLabel', words.shareButtonLabel) ??
      words.shareButtonLabel;
  @override
  String get searchTextFieldPlaceholderLabel =>
      overrideWord?.call(
        'searchTextFieldPlaceholderLabel',
        words.searchTextFieldPlaceholderLabel,
      ) ??
      words.searchTextFieldPlaceholderLabel;
  @override
  String get modalBarrierDismissLabel =>
      overrideWord?.call(
        'modalBarrierDismissLabel',
        words.modalBarrierDismissLabel,
      ) ??
      words.modalBarrierDismissLabel;
  @override
  String get menuDismissLabel =>
      overrideWord?.call('menuDismissLabel', words.menuDismissLabel) ??
      words.menuDismissLabel;
  @override
  String get cancelButtonLabel =>
      overrideWord?.call('cancelButtonLabel', words.cancelButtonLabel) ??
      words.cancelButtonLabel;
  @override
  String get backButtonLabel =>
      overrideWord?.call('backButtonLabel', words.backButtonLabel) ??
      words.backButtonLabel;
  @override
  String get expansionTileExpandedHint => words.expansionTileExpandedHint;
  @override
  String get expansionTileCollapsedHint => words.expansionTileCollapsedHint;
  @override
  String get expansionTileExpandedTapHint => words.expansionTileExpandedTapHint;
  @override
  String get expansionTileCollapsedTapHint =>
      words.expansionTileCollapsedTapHint;
  @override
  String get expandedHint => words.expandedHint;
  @override
  String get collapsedHint => words.collapsedHint;
}
