import '../dev/zyra_reference_copy.dart';
import '../dev/zyra_original_text_direction.dart';
import '../dev/zyra_language_controller.dart';
import '../dev/zyra_named_journey_copy_keys.dart';
import '../dev/zyra_app_copy.dart';
import '../dev/zyra_planned_copy_keys.dart';
// Public identity and caller-rendered photo presentation only.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/zyra_membership_catalog.dart';
import '../models/seeker_profile.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../theme/zyra_motion.dart';
import 'zyra_floating_surface.dart';
import 'zyra_profile_image.dart';
import 'zyra_one_pill.dart';
import 'zyra_photo_card_header.dart';

/// LOCK 4 V5. Only the caller's public profile fields and admitted
/// first photo reach this face. No private answers or photo lookup here.
class ZyraProfileDetailsPage extends StatelessWidget {
  const ZyraProfileDetailsPage({
    super.key,
    required this.profile,
    this.firstPhoto,
    this.fixedCard = false,
    this.requestAction,
    this.showUnverifiedRing = true,
    this.onCompatibility,
    this.introductionByline,
    this.familyIntroduction = false,
    this.locationLabel = 'LOCATION',
    this.showCompatibility = true,
    this.mainGuardianDetail = true,
    this.requestActionHeight = 52,
  });

  final SeekerProfile profile;
  final Widget? firstPhoto;
  final bool fixedCard;
  final Widget? requestAction;
  final VoidCallback? onCompatibility;
  final String? introductionByline;
  final bool familyIntroduction, showCompatibility, mainGuardianDetail;
  final String locationLabel;
  final double requestActionHeight;

  /// Other-member cards retain the decorative ring while their authorized
  /// projection lacks a plan (Q84). Own Preview has a verified-plan source.
  final bool showUnverifiedRing;

  static const double _avatarSize = 150;
  static const double _smallerAvatarSize = 72;
  static const double _ringWidth = 1.5;
  static const double _photoGap = 3;
  static const double _tileGap = 10;
  static const double _horizontalInset = 16;
  static const photoAlignment = Alignment(0, -.7);

  static double photoSizeFor(
    ZyraPlan? plan, {
    bool showUnverifiedRing = true,
  }) =>
      _avatarSize -
      (_hasRing(plan, showUnverifiedRing) ? 2 * (_ringWidth + _photoGap) : 0);

  static bool _hasRing(ZyraPlan? plan, bool showUnverifiedRing) =>
      plan == ZyraPlan.one || (plan == null && showUnverifiedRing);

  Widget _photo(Widget rendered, Widget fallback) {
    if (rendered is Image) {
      return Image(
        key: rendered.key,
        image: rendered.image,
        fit: BoxFit.cover,
        alignment: photoAlignment,
        color: rendered.color,
        opacity: rendered.opacity,
        colorBlendMode: rendered.colorBlendMode,
        filterQuality: rendered.filterQuality,
        isAntiAlias: rendered.isAntiAlias,
        excludeFromSemantics: true,
        gaplessPlayback: false,
        frameBuilder: (_, child, frame, synchronous) =>
            frame != null || synchronous ? child : fallback,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return ZyraProfileImageFallback(fallback: fallback, child: rendered);
  }

  Widget _avatar(BuildContext context, double size) {
    final plan = profile.seekerPlan;
    final showRing = _hasRing(plan, showUnverifiedRing);
    final basic = plan == ZyraPlan.basic;
    final fallback = const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF6E5C9), Color(0xFFEFD9C0)],
        ),
      ),
    );
    final avatar = Container(
      key: ValueKey('concept_browse_details_avatar_${profile.id}'),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: showRing ? ZyraColors.ivoryTop : null,
        shape: BoxShape.circle,
        border: showRing
            ? Border.all(
                width: _ringWidth,
                color: const Color.fromRGBO(169, 121, 46, .75),
              )
            : null,
      ),
      padding: EdgeInsets.all(showRing ? _photoGap : 0),
      child: firstPhoto == null
          ? ClipOval(child: fallback)
          : ClipOval(
              key: ValueKey(
                'concept_browse_details_avatar_photo_${profile.id}',
              ),
              child: KeyedSubtree(
                key: ValueKey((profile.id, profile.photos.firstOrNull)),
                child: _photo(firstPhoto!, fallback),
              ),
            ),
    );
    if (plan == null) return ExcludeSemantics(child: avatar);
    return Semantics(
      container: true,
      image: true,
      excludeSemantics: true,
      label: plan == ZyraPlan.one
          ? zyraAppCopy(
              context,
              "Profile photo, {0}",
              arguments: {
                '0': zyraAppCopy(context, ZyraMembershipCatalog.seekerOneTitle),
              },
            )
          : zyraAppCopy(context, "Profile photo"),
      child: basic && firstPhoto == null
          ? ZyraFloatingSurface(circle: true, child: avatar)
          : avatar,
    );
  }

  @override
  Widget build(BuildContext context) {
    final facts = <(String, String)>[
      if (profile.age > 0) ('AGE', '${profile.age}'),
      if (profile.city.trim().isNotEmpty && profile.city != '—')
        (locationLabel, profile.city.trim()),
      if (profile.publicNationality?.trim().isNotEmpty == true)
        (
          'NATIONALITY',
          zyraReferenceCopy(
            context,
            ZyraReferenceCopyKind.nationality,
            profile.publicNationality!.trim(),
          ),
        ),
      if (profile.publicEthnicity?.trim().isNotEmpty == true)
        (
          'ETHNICITY',
          zyraReferenceEthnicitiesCopy(
            context,
            profile.publicEthnicity!.trim(),
          ),
        ),
    ];
    return DecoratedBox(
      key: ValueKey('concept_browse_details_${profile.id}'),
      decoration: const BoxDecoration(color: ZyraColors.cardSurface),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = MediaQuery.textScalerOf(context).scale(1);
          final avatarSize = math.max(
            _smallerAvatarSize,
            math.min(
              _avatarSize,
              constraints.maxHeight * (scale > 1.2 ? .18 : .23),
            ),
          );
          final tileWidth =
              (constraints.maxWidth - 2 * _horizontalInset - _tileGap) / 2;
          final fullWidth = constraints.maxWidth - 2 * _horizontalInset;
          final rows = <({List<(String, String)> facts, bool fullWidth})>[];
          var pending = <(String, String)>[];
          for (final fact in facts) {
            if (ZyraProfileFactTile.needsFullWidth(context, fact, tileWidth)) {
              if (pending.isNotEmpty) {
                rows.add((facts: pending, fullWidth: false));
                pending = [];
              }
              rows.add((facts: [fact], fullWidth: true));
            } else {
              pending.add(fact);
              if (pending.length == 2) {
                rows.add((facts: pending, fullWidth: false));
                pending = [];
              }
            }
          }
          if (pending.isNotEmpty) {
            rows.add((facts: pending, fullWidth: false));
          }
          final name = '${profile.firstName} ${profile.surnameLine ?? ''}'
              .trim();
          final nameStyle = ZyraText.title();
          final byline = familyIntroduction
              ? zyraAppCopy(context, ZyraPlannedCopy.k2aa4b4fadc40)
              : introductionByline == null
              ? null
              : zyraAppCopy(
                  context,
                  ZyraNamedJourneyCopy.kd02b3cd681a9,
                  arguments: {'0': introductionByline!},
                );
          final bylineStyle = ZyraLanguageScope.maybeOf(context) == null
              ? ZyraText.helper(color: ZyraColors.goldText)
              : familyIntroduction
              ? ZyraText.body(size: 12, color: ZyraColors.goldText)
              : ZyraText.body(size: 14, color: ZyraColors.journeyGold);
          final textHeight =
              zyraCardTextHeight(
                context,
                name,
                nameStyle,
                fullWidth,
                textDirection: zyraOriginalTextDirection(context, name),
                preserveWholeWords: ZyraLanguageScope.maybeOf(context) != null,
              ) +
              (profile.seekerPlan == ZyraPlan.one
                  ? 7 + zyraCardOneHeight(context)
                  : 0) +
              (byline == null
                  ? 0
                  : 8 +
                        zyraCardTextHeight(
                          context,
                          byline,
                          bylineStyle,
                          fullWidth,
                        ));
          var bodyHeight = 36.0 + 12;
          for (final row in rows) {
            if (row != rows.first) bodyHeight += _tileGap;
            bodyHeight += row.facts
                .map(
                  (fact) => ZyraProfileFactTile.heightFor(
                    context,
                    fact,
                    row.fullWidth ? fullWidth : tileWidth,
                  ),
                )
                .reduce(math.max);
          }
          if (profile.mainGuardianRelationship case final relation?) {
            bodyHeight +=
                _tileGap +
                _InfoRow.heightFor(
                  context,
                  fullWidth,
                  zyraAppCopy(
                    context,
                    ZyraNamedJourneyCopy.k3c3cb01c0e9c,
                    arguments: {
                      '0': zyraReferenceCopy(
                        context,
                        ZyraReferenceCopyKind.relationship,
                        relation,
                      ),
                    },
                  ),
                  mainGuardianDetail
                      ? zyraAppCopy(
                          context,
                          ZyraPlannedCopy.kced16d4ae9eb,
                          arguments: {'0': profile.firstName},
                        )
                      : null,
                  informationOnly: true,
                );
          }
          if (showCompatibility) {
            bodyHeight +=
                _tileGap +
                _InfoRow.heightFor(
                  context,
                  fullWidth,
                  zyraAppCopy(context, ZyraPlannedCopy.k501f6ef42d73),
                  zyraAppCopy(context, ZyraPlannedCopy.ka7fb31712526),
                );
          }
          if (requestAction != null) bodyHeight += 12 + requestActionHeight;
          return SingleChildScrollView(
            key: ValueKey('concept_browse_details_scroll_${profile.id}'),
            physics: fixedCard ? ZyraMotion.fixedCardScrollPhysics : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    _horizontalInset,
                    20,
                    _horizontalInset,
                    16,
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: ZyraPhotoCardHeader(
                            identity: profile.id,
                            availableHeight: constraints.maxHeight - bodyHeight,
                            width: fullWidth,
                            portraitSize: avatarSize,
                            largeTextHeight: textHeight,
                            portraitBuilder: (size) => _avatar(context, size),
                            textBuilder: (textWidth, compact) => Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: compact
                                  ? CrossAxisAlignment.start
                                  : CrossAxisAlignment.center,
                              children: [
                                zyraCardWords(
                                  context,
                                  name,
                                  ZyraText.title(),
                                  textWidth,
                                  textDirection: zyraOriginalTextDirection(
                                    context,
                                    name,
                                  ),
                                  preserveWholeWords:
                                      ZyraLanguageScope.maybeOf(context) !=
                                      null,
                                  align: compact
                                      ? TextAlign.start
                                      : TextAlign.center,
                                ),
                                if (profile.seekerPlan == ZyraPlan.one) ...[
                                  const SizedBox(height: 7),
                                  const ZyraOnePill(),
                                ],
                                if (familyIntroduction) ...[
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.people_outline,
                                        size: 16,
                                        color: ZyraColors.goldText,
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: ZyraAppText(
                                          ZyraPlannedCopy.k2aa4b4fadc40,
                                          style: ZyraText.body(
                                            size: 12,
                                            color: ZyraColors.goldText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ] else if (introductionByline
                                    case final byline?) ...[
                                  const SizedBox(height: 8),
                                  ZyraAppText(
                                    ZyraNamedJourneyCopy.kd02b3cd681a9,
                                    arguments: {'0': byline},
                                    textAlign: compact
                                        ? TextAlign.start
                                        : TextAlign.center,
                                    softWrap: true,
                                    style: ZyraText.body(
                                      size: 14,
                                      color: ZyraColors.journeyGold,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (var row = 0; row < rows.length; row++) ...[
                        if (row > 0) const SizedBox(height: _tileGap),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ZyraProfileFactTile(
                                rows[row].facts.first,
                                tileWidth: rows[row].fullWidth
                                    ? fullWidth
                                    : tileWidth,
                              ),
                            ),
                            if (!rows[row].fullWidth) ...[
                              const SizedBox(width: _tileGap),
                              Expanded(
                                child: rows[row].facts.length == 2
                                    ? ZyraProfileFactTile(
                                        rows[row].facts[1],
                                        tileWidth: tileWidth,
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ],
                        ),
                      ],
                      if (profile.mainGuardianRelationship
                          case final relation?) ...[
                        const SizedBox(height: _tileGap),
                        _InfoRow(
                          key: const ValueKey(
                            'profile-detail-main-guardian-row',
                          ),
                          icon: Icons.groups_outlined,
                          informationOnly: true,
                          title: zyraAppCopy(
                            context,
                            ZyraNamedJourneyCopy.k3c3cb01c0e9c,
                            arguments: {
                              '0': zyraReferenceCopy(
                                context,
                                ZyraReferenceCopyKind.relationship,
                                relation,
                              ),
                            },
                          ),
                          subtitle: mainGuardianDetail
                              ? zyraAppCopy(
                                  context,
                                  ZyraPlannedCopy.kced16d4ae9eb,
                                  arguments: {'0': profile.firstName},
                                )
                              : null,
                        ),
                      ],
                      if (showCompatibility) ...[
                        const SizedBox(height: _tileGap),
                        _InfoRow(
                          key: const ValueKey(
                            'profile-detail-compatibility-row',
                          ),
                          icon: Icons.auto_graph_outlined,
                          title: zyraAppCopy(
                            context,
                            ZyraPlannedCopy.k501f6ef42d73,
                          ),
                          subtitle: zyraAppCopy(
                            context,
                            ZyraPlannedCopy.ka7fb31712526,
                          ),
                          onTap: onCompatibility,
                        ),
                      ],
                      if (requestAction case final action?) ...[
                        const SizedBox(height: 12),
                        SizedBox(width: double.infinity, child: action),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Shared LOCK 4 portrait, including its approved warm no-photo gradient.
class ZyraProfileDetailsAvatar extends StatelessWidget {
  const ZyraProfileDetailsAvatar({
    super.key,
    required this.profile,
    this.firstPhoto,
    this.size = 150,
    this.showUnverifiedRing = true,
  });
  final SeekerProfile profile;
  final Widget? firstPhoto;
  final double size;
  final bool showUnverifiedRing;

  @override
  Widget build(BuildContext context) => ZyraProfileDetailsPage(
    profile: profile,
    firstPhoto: firstPhoto,
    showUnverifiedRing: showUnverifiedRing,
  )._avatar(context, size);
}

class ZyraProfileFactTile extends StatelessWidget {
  const ZyraProfileFactTile(
    this.fact, {
    super.key,
    required this.tileWidth,
    this.guardianLayout = false,
  });

  final (String, String) fact;
  final double tileWidth;
  // LOCK52 §9: shared fact tiles retain their defaults on all other pages.
  final bool guardianLayout;
  EdgeInsets get _tilePadding => guardianLayout
      ? const EdgeInsets.symmetric(horizontal: 16, vertical: 10)
      : _padding;
  double get _tileGap => guardianLayout ? 3 : _gap;
  TextStyle get _tileValueStyle => guardianLayout
      ? ZyraText.mainText().copyWith(letterSpacing: 0, height: 1.45)
      : _valueStyle;
  static const _padding = EdgeInsets.symmetric(horizontal: 14, vertical: 12);
  static const _gap = 6.0;

  static TextStyle get _labelStyle => ZyraText.label();
  static TextStyle get _valueStyle => ZyraText.helper(
    color: ZyraColors.foregroundBody,
  ).copyWith(letterSpacing: 0, height: 1.2);

  static double heightFor(
    BuildContext context,
    (String, String) fact,
    double width, {
    bool guardianLayout = false,
  }) =>
      (guardianLayout ? 20 : _padding.vertical) +
      (guardianLayout ? 3 : _gap) +
      zyraCardTextHeight(
        context,
        zyraAppCopy(context, fact.$1),
        _labelStyle,
        _textWidth(width, guardianLayout),
      ) +
      zyraCardTextHeight(
        context,
        fact.$2,
        guardianLayout
            ? ZyraText.mainText().copyWith(letterSpacing: 0, height: 1.45)
            : _valueStyle,
        _textWidth(width, guardianLayout),
        textDirection: zyraOriginalTextDirection(context, fact.$2),
      );

  static double _textWidth(double tileWidth, [bool guardianLayout = false]) =>
      math.max(
        1.0,
        tileWidth - (guardianLayout ? 32 : _padding.horizontal) - 2,
      );

  static TextStyle _resolvedStyle(
    BuildContext context,
    TextStyle style,
    String text,
  ) {
    final effective = DefaultTextStyle.of(
      context,
    ).style.merge(zyraAppReadingStyle(context, style, text: text));
    return MediaQuery.boldTextOf(context)
        ? effective.merge(const TextStyle(fontWeight: FontWeight.bold))
        : effective;
  }

  static TextPainter _painter(
    BuildContext context, {
    TextDirection? textDirection,
  }) {
    final inherited = DefaultTextStyle.of(context);
    return TextPainter(
      textDirection: textDirection ?? Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      textHeightBehavior: inherited.textHeightBehavior,
      textWidthBasis: inherited.textWidthBasis,
    );
  }

  static bool needsFullWidth(
    BuildContext context,
    (String, String) fact,
    double tileWidth, {
    bool guardianLayout = false,
  }) {
    final painter = _painter(context);
    try {
      for (final (text, style, original) in [
        (zyraAppCopy(context, fact.$1), _labelStyle, false),
        (fact.$2, guardianLayout ? ZyraText.mainText() : _valueStyle, true),
      ]) {
        painter.textDirection = original
            ? zyraOriginalTextDirection(context, text) ??
                  Directionality.of(context)
            : Directionality.of(context);
        for (final word in text.split(RegExp(r'\s+'))) {
          painter.text = TextSpan(
            text: word,
            style: _resolvedStyle(context, style, text),
          );
          painter.layout();
          if (painter.width > _textWidth(tileWidth, guardianLayout)) {
            return true;
          }
        }
      }
      return false;
    } finally {
      painter.dispose();
    }
  }

  // Keep native wrapping when it already respects whole words. Explicit line
  // breaks prevent the paragraph engine splitting a name at a stored hyphen.
  static ({String text, bool explicitLines}) _wholeWords(
    BuildContext context,
    String text,
    TextStyle style,
    double tileWidth, {
    bool guardianLayout = false,
    bool original = false,
  }) {
    final width = _textWidth(tileWidth, guardianLayout);
    final effective = _resolvedStyle(context, style, text);
    final painter = _painter(
      context,
      textDirection: original ? zyraOriginalTextDirection(context, text) : null,
    );
    try {
      painter.text = TextSpan(text: text, style: effective);
      painter.layout(maxWidth: width);
      final split = RegExp(r'\S+').allMatches(text).any((word) {
        final boxes = painter.getBoxesForSelection(
          TextSelection(baseOffset: word.start, extentOffset: word.end),
        );
        return boxes.any((box) => (box.top - boxes.first.top).abs() > .01);
      });
      if (!split) return (text: text, explicitLines: false);
      final lines = <String>[];
      for (final paragraph in text.split('\n')) {
        var line = '';
        for (final word in paragraph.split(RegExp(r'\s+'))) {
          if (word.isEmpty) continue;
          final candidate = line.isEmpty ? word : '$line $word';
          painter.text = TextSpan(text: candidate, style: effective);
          painter.layout();
          if (line.isNotEmpty && painter.width > width) {
            lines.add(line);
            line = word;
          } else {
            line = candidate;
          }
        }
        lines.add(line);
      }
      return (text: lines.join('\n'), explicitLines: true);
    } finally {
      painter.dispose();
    }
  }

  Text _text(
    BuildContext context,
    String value,
    TextStyle style, {
    bool original = false,
  }) {
    final wrapped = _wholeWords(
      context,
      value,
      style,
      tileWidth,
      guardianLayout: guardianLayout,
      original: original,
    );
    return Text(
      wrapped.text,
      textDirection: original
          ? zyraOriginalTextDirection(context, value)
          : null,
      textAlign: original
          ? zyraOriginalTextAlign(
              context,
              TextAlign.start,
              inheritWhenUnscoped: true,
            )
          : null,
      semanticsLabel: wrapped.explicitLines ? value : null,
      softWrap: wrapped.explicitLines ? false : null,
      overflow: wrapped.explicitLines ? TextOverflow.visible : null,
      style: zyraAppReadingStyle(context, style, text: value),
    );
  }

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      key: ValueKey('profile-detail-tile-${fact.$1}'),
      padding: _tilePadding,
      decoration: BoxDecoration(
        color: ZyraColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: ZyraColors.cardShadows,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _text(context, zyraAppCopy(context, fact.$1), _labelStyle),
          SizedBox(height: _tileGap),
          _text(context, fact.$2, _tileValueStyle, original: true),
        ],
      ),
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.informationOnly = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool informationOnly;

  static double heightFor(
    BuildContext context,
    double width,
    String title,
    String? subtitle, {
    bool informationOnly = false,
  }) {
    final textWidth = width - 60;
    final height =
        math.max(
          informationOnly ? 0.0 : 24.0,
          zyraCardTextHeight(
            context,
            title,
            ZyraText.mainText(),
            textWidth - (informationOnly ? 0 : 28),
          ),
        ) +
        (subtitle == null
            ? 0
            : 3 +
                  zyraCardTextHeight(
                    context,
                    subtitle,
                    ZyraText.helper(),
                    textWidth,
                  ));
    return 24 + math.max(22, height);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    // Information rows consume the card's photo-tap gesture without offering
    // an action to accessibility services. The compatibility row keeps its
    // existing caller-owned action.
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTap: onTap == null ? () {} : null,
    child: ZyraFloatingSurface(
      radius: 16,
      child: Material(
        color: ZyraColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(icon, color: ZyraColors.journeyGold, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              softWrap: true,
                              style: zyraAppReadingStyle(
                                context,
                                ZyraText.mainText(),
                                text: title,
                              ),
                            ),
                          ),
                          if (!informationOnly) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.chevron_right,
                              color: ZyraColors.secondaryText,
                            ),
                          ],
                        ],
                      ),
                      if (subtitle case final detail?) ...[
                        const SizedBox(height: 3),
                        Text(
                          detail,
                          softWrap: true,
                          style: zyraAppReadingStyle(
                            context,
                            ZyraText.helper(),
                            text: detail,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
