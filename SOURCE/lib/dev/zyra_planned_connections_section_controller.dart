import 'package:flutter/foundation.dart';

/// One open person card across Journeys, Activity and Introductions.
///
/// Cards keep their own animation and scroll mechanics, while this notifier
/// owns the only piece of shared truth: which stable card id may be open.
class ZyraConnectionsExpansionController extends ValueNotifier<String?> {
  ZyraConnectionsExpansionController() : super(null);

  void open(String cardId) => value = cardId;

  void close(String cardId) {
    if (value == cardId) value = null;
  }

  void collapseAll() => value = null;
}
