/// LOCK 52 §4 / §4b: shared corners, card padding and gaps by surface job.
/// Thumbnail dimensions remain independent from the reading/surface ladder.
library;

class ZyraCardMetrics {
  ZyraCardMetrics._();

  /// Square. A square thumbnail is the only shape that stays consistent
  /// whether the row carries one line of text or three — the 56×64
  /// portrait used on suggestions is what made those cards taller than
  /// everything around them.
  static const double thumb = 52;
  // LOCK 52: corners are selected by the surface's job.
  static const double requestRadius = 26;
  static const double photoRadius = 22;
  static const double floatingRadius = 20;
  static const double tileRadius = 16;
  static const double innerRadius = 12;
  static const double thumbRadius = innerRadius;
  static const double padding = 16;
  static const double cardRadius = floatingRadius;
  static const double gap = 12;

  /// Vertical space between consecutive cards in a list.
  static const double spacing = 12;
}
