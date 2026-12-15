// THE NAME BLOCK — one definition, every surface that shows a person.
//
// DR-ZYRA-163, 2026-08-13 (Founder: "in Connections, in profile cards
// when there's the photo it says name, age and underneath location, but
// it's not matching the Browse design. Make it copy the Browse style.
// That applies to all profile views in Connections, in card format or
// full profile").
//
// ── WHY A WIDGET AND NOT A COPY OF BROWSE'S LAYOUT.
//
// The obvious reading of "make it copy the Browse style" is to go and
// retype Browse's block in three more places. That is what this session
// already did with the nav bar, four times, before DR-ZYRA-159 deleted
// the copy: a replica converges on the thing it copies and never
// arrives, because every later change to the original has to be noticed
// and mirrored by hand.
//
// The name block has already drifted exactly that way. Before this file
// there were four versions of one idea:
//
//   Browse            Arif Iqbal      /  36 · Derby
//   Full profile      Arif / Iqbal    /  36 · Derby      (surname own line)
//   Card hero         Arif, 36        /  📍 Derby        (comma, pin icon)
//   Journey hero      Arif, 36        /  📍 Derby        (same again)
//
// Nobody decided on four. They accumulated, because each was written
// where it was needed. One widget is the only version of "copy the
// Browse style" that is still true next month.
//
// ── THREE LINES: FIRST NAME · SURNAME · AGE · LOCATION.
//
// REVERTED 2026-08-13, same day (DR-ZYRA-164, Founder: "revert the name
// surname age area back to old design... line one first name, line 2
// middle surname, line 3 age dot location"). The one-line version
// (DR-ZYRA-162, option C of five) lasted a few hours on device.
//
// THE MIDDLE DOT SURVIVES THE REVERT, and it is the only part of that
// pass that does — "the only small difference is instead of | keep the
// centre dot separating age and location". So the layout goes back and
// the separator stays forward, which is a narrower change than either
// "revert it" or "keep it" on its own.
//
// The reversal costs nothing structural, and that is the point of the
// widget existing: one file changed, and Browse, the full profile and
// both Connections heroes all moved together. Before DR-ZYRA-163 this
// would have been four edits with four chances to leave one behind.
//
// LOCK52: the profile name is a page title, the surname a small title,
// and the age/location line a Helper. LOCK33 name fitting remains intact.

import '../dev/zyra_language_controller.dart';
import 'zyra_photo_card_header.dart';
import '../dev/zyra_app_copy.dart';
import '../dev/zyra_original_text_direction.dart';
import 'package:flutter/material.dart';

import '../models/seeker_profile.dart';
import '../theme/zyra_text.dart';

/// Two-layer shadow for any text sitting directly on a photograph.
///
/// MOVED HERE from browse_screen.dart, 2026-08-13. It was private to
/// that file, so every other surface drawing text on a photo either did
/// without it or invented its own — which is why the Connections heroes
/// leant on a scrim alone and read as flatter than Browse.
///
/// Two layers on purpose: a tight dark shadow for edge definition
/// against a pale photo, and a wide soft one that lifts the whole block
/// off a busy background without looking like a drop shadow.
const List<Shadow> kZyraOnPhotoTextShadows = [
  Shadow(color: Color(0xCC000000), blurRadius: 3, offset: Offset(0, 1)),
  Shadow(color: Color(0x99000000), blurRadius: 14),
];

class ZyraProfileNameBlock extends StatelessWidget {
  final SeekerProfile profile;

  /// The name job; the shared surname and metadata jobs remain fixed.
  final double nameSize;

  /// Applies [kZyraOnPhotoTextShadows]. True wherever the block sits on
  /// a photograph; false on a solid or frosted surface, where a shadow
  /// is smudge rather than legibility.
  final bool onPhoto;

  /// Drops the surname. For narrow surfaces where a wrapped name would
  /// change the row's height — not a style choice, a space one.
  final bool showSurname;

  const ZyraProfileNameBlock({
    super.key,
    required this.profile,
    this.nameSize = 28,
    this.onPhoto = true,
    this.showSurname = true,
  });

  double get _surnameSize => 20;
  double get _metaSize => 13;

  @override
  Widget build(BuildContext context) {
    final shadows = onPhoto ? kZyraOnPhotoTextShadows : const <Shadow>[];
    final surname = (profile.surnameLine ?? '').trim();
    final hasSurname = showSurname && surname.isNotEmpty;

    // The city can legitimately be withheld rather than missing — a
    // counterpart card returns '—' by design (clause 3, 2026-08-08). Show
    // the age alone rather than "36 · —", which reads as a bug.
    final city = profile.city.trim();
    final hasCity = city.isNotEmpty && city != '—';
    final age = zyraAppArgument(context, profile.age);
    final meta = profile.age > 0
        ? (hasCity ? '$age · $city' : age)
        : (hasCity ? city : '');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // LINE 1 — the first name.
        ZyraFittedProfileFirstName(
          profile.firstName,
          semanticsLabel: '${profile.firstName} $surname'.trim(),
          style: ZyraText.heading(
            size: nameSize,
            color: onPhoto ? Colors.white : null,
          ).copyWith(fontWeight: FontWeight.w600, shadows: shadows),
        ),
        // LINE 2 — the surname, on its own line (Founder, 2026-07-26:
        // "first line is Bilal, second line is Abdul Malik", restored
        // 2026-08-13 after the inline version was tried on device).
        //
        // LIGHTER WEIGHT, NOT A DIMMER COLOUR — measured 2026-08-01:
        // dimming white on a white photo subtracts from nothing, and
        // weight is what was making the surname read as secondary all
        // along. w500 against the name's w600, at 0.6 of its size.
        if (hasSurname) ...[
          const SizedBox(height: 2),
          Text(
            surname,
            textDirection: zyraOriginalTextDirection(context, surname),
            textAlign: zyraOriginalTextAlign(
              context,
              TextAlign.start,
              inheritWhenUnscoped: true,
            ),
            maxLines: ZyraLanguageScope.maybeOf(context) == null ? 2 : null,
            overflow: ZyraLanguageScope.maybeOf(context) == null
                ? TextOverflow.ellipsis
                : TextOverflow.visible,
            semanticsLabel: '',
            style: zyraAppReadingStyle(
              context,
              ZyraText.heading(size: _surnameSize).copyWith(
                color: Colors.white.withValues(alpha: 0.95),
                fontWeight: FontWeight.w500,
                shadows: shadows,
              ),
              text: surname,
            ),
          ),
        ],
        if (meta.isNotEmpty) ...[
          const SizedBox(height: 4),
          // LINE 3 — a MIDDLE DOT, not a drawn rule and not a pin icon.
          // The one part of the 2026-08-13 layout pass the Founder kept
          // when the rest was reverted.
          //
          // The rule it replaced (Browse) could take no text shadow, so
          // it needed its own alpha raised to stay visible on a bright
          // photo. The pin it replaced (the Connections heroes) said
          // "this is a location" to someone who could already tell.
          // Punctuation sits on the baseline, takes the same shadow as
          // the words either side, and scales with them.
          Text(
            meta,
            textDirection: zyraOriginalTextDirection(context, meta),
            textAlign: zyraOriginalTextAlign(
              context,
              TextAlign.start,
              inheritWhenUnscoped: true,
            ),
            style: zyraAppReadingStyle(
              context,
              ZyraText.body(
                size: _metaSize,
                color: Colors.white,
              ).copyWith(shadows: shadows),
              text: meta,
            ),
            maxLines: ZyraLanguageScope.maybeOf(context) == null ? 1 : null,
            overflow: ZyraLanguageScope.maybeOf(context) == null
                ? TextOverflow.ellipsis
                : TextOverflow.visible,
          ),
        ],
      ],
    );
  }
}

/// LOCK 33: a profile first name stays on one line, down to 75% of its
/// original font size, then ellipsises. Text scaling remains caller-owned.
class ZyraFittedProfileFirstName extends StatelessWidget {
  const ZyraFittedProfileFirstName(
    this.name, {
    super.key,
    required this.style,
    this.textAlign = TextAlign.start,
    this.semanticsLabel,
    this.maxWidth,
  });

  final String name;
  final TextStyle style;
  final TextAlign textAlign;
  final String? semanticsLabel;

  // Intrinsic-height profile cards already know their content width. Supplying
  // it avoids asking a LayoutBuilder for intrinsic dimensions.
  final double? maxWidth;

  Widget _text(BuildContext context, double width) {
    final readingStyle = zyraAppReadingStyle(context, style, text: name);
    var effective = DefaultTextStyle.of(context).style.merge(readingStyle);
    if (MediaQuery.boldTextOf(context)) {
      effective = effective.copyWith(fontWeight: FontWeight.bold);
    }
    if (ZyraLanguageScope.maybeOf(context) != null) {
      // LOCK54 keeps the stored name, point size and full words. The older
      // app's LOCK33 shrink/ellipsis path below remains unchanged.
      return zyraCardWords(
        context,
        name,
        readingStyle,
        width,
        align: zyraOriginalTextAlign(context, textAlign) ?? textAlign,
        textDirection: zyraOriginalTextDirection(context, name),
        preserveWholeWords: true,
        semanticsLabel: semanticsLabel,
      );
    }
    final base = effective.fontSize!;
    final scaler = MediaQuery.textScalerOf(context);
    bool fits(double size) {
      final painter = TextPainter(
        text: TextSpan(
          text: name,
          style: effective.copyWith(fontSize: size),
        ),
        textDirection:
            zyraOriginalTextDirection(context, name) ??
            Directionality.of(context),
        textScaler: scaler,
        locale: Localizations.maybeLocaleOf(context),
        maxLines: 1,
      )..layout(maxWidth: width);
      final fits = !painter.didExceedMaxLines;
      painter.dispose();
      return fits;
    }

    var size = base;
    if (width.isFinite && !fits(base)) {
      var lower = base * .75;
      var upper = base;
      for (var i = 0; i < 12; i++) {
        final middle = (lower + upper) / 2;
        if (fits(middle)) {
          lower = middle;
        } else {
          upper = middle;
        }
      }
      size = lower;
    }
    return Text(
      name,
      style: readingStyle.copyWith(fontSize: size),
      textDirection: zyraOriginalTextDirection(context, name),
      textAlign: zyraOriginalTextAlign(context, textAlign),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      semanticsLabel: semanticsLabel,
    );
  }

  @override
  Widget build(BuildContext context) => maxWidth != null
      ? _text(context, maxWidth!)
      : LayoutBuilder(
          builder: (context, constraints) =>
              _text(context, constraints.maxWidth),
        );
}
