import 'zyra_language_controller.dart';
import 'zyra_reference_copy.dart';
import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../widgets/zyra_developer_title.dart';
// LOCK 8 V7: presentation only. The admitted shell owns action/route leases.
import 'package:flutter/material.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_floating_surface.dart';
import '../widgets/zyra_tap_feedback.dart';
import '../widgets/zyra_profile_image.dart';
import '../widgets/zyra_browse_designs.dart' show ZyraBrowsePhotoBuilder;
import '../theme/zyra_button_style.dart';
import 'dart:ui' as ui;
import 'zyra_one_journey_monogram_presentation.dart';
import 'zyra_guardian_family_preview.dart';

class ZyraGuardianActionPage extends StatelessWidget {
  const ZyraGuardianActionPage({
    super.key,
    required this.introduction,
    required this.personName,
    required this.seekerName,
    required this.seekerGender,
    required this.onAction,
    this.canAct,
    this.familyInvite,
    this.familyIntroduction = false,
    this.ownMainGuardian = true,
    this.personPhoto,
    this.photoBuilder,
    this.unverified = false,
  });

  final bool introduction, familyIntroduction, ownMainGuardian;
  final String personName, seekerName, seekerGender;
  final ValueChanged<String> onAction;
  final bool Function()? canAct;
  final ZyraGuardianFamilyInvite? familyInvite;
  final String? personPhoto;
  final ZyraBrowsePhotoBuilder? photoBuilder;
  final bool unverified;

  Widget _text(ZyraSourceCopy value, {bool muted = false}) => Builder(
    builder: (context) => Text(
      value.display(context),
      style: zyraAppReadingStyle(
        context,
        ZyraText.body(
          size: muted ? 12 : 14,
          color: muted ? ZyraColors.ink(.55) : ZyraColors.foreground,
        ).copyWith(height: 1.45),
        text: value.display(context),
      ),
    ),
  );

  Widget _row(IconData icon, ZyraSourceCopy title, ZyraSourceCopy detail) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(icon, size: 18, color: ZyraColors.journeyGold),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [_text(title), _text(detail, muted: true)],
              ),
            ),
          ],
        ),
      );

  Widget _card(BuildContext context) {
    final female = seekerGender.toLowerCase() == 'female';
    final invite = familyInvite;
    final rows = invite != null
        ? [
            (
              Icons.workspace_premium_outlined,
              const ZyraSourceCopy("What Guardian One adds"),
              invite.seekerGender.toLowerCase() == 'female'
                  ? ZyraSourceCopy.capture(
                      "Chat in {0}’s Journeys when she turns it on, plus Connect with Guardian and Introductions.",
                      arguments: {"0": invite.seekerName},
                    )
                  : ZyraSourceCopy.capture(
                      "Chat in {0}’s Journeys when he turns it on, plus Connect with Guardian and Introductions.",
                      arguments: {"0": invite.seekerName},
                    ),
            ),
            (
              Icons.payments,
              ZyraSourceCopy.capture(
                "{0} pays",
                arguments: {"0": invite.seekerName},
              ),
              ZyraSourceCopy.capture(
                "It’s a place in {0}’s ZYRA Family. You pay nothing.",
                arguments: {"0": invite.seekerName},
              ),
            ),
            (
              Icons.people,
              const ZyraSourceCopy("Your role stays the same"),
              ZyraSourceCopy.capture(
                "You stay {0}’s {1} and {2}. Chat stays off until {0} turns it on.",
                arguments: {
                  "0": invite.seekerName,
                  "1": zyraReferenceCopy(
                    context,
                    ZyraReferenceCopyKind.relationship,
                    invite.relationship,
                  ),
                  "2": invite.main
                      ? const ZyraSourceCopy('Main Guardian')
                      : const ZyraSourceCopy('Additional Guardian'),
                },
              ),
            ),
            (
              Icons.history_outlined,
              ZyraSourceCopy.capture(
                "Choose by {0}",
                arguments: {
                  "0":
                      ZyraLanguageScope.previewOf(context)?.region?.monthDay(
                        invite.expiresAt.month,
                        invite.expiresAt.day,
                      ) ??
                      invite.chooseBy,
                },
              ),
              ZyraSourceCopy.capture(
                "If you don’t accept, the place stays free for {0}.",
                arguments: {"0": invite.seekerName},
              ),
            ),
          ]
        : introduction
        ? [
            (
              Icons.person_outline,
              female
                  ? ZyraSourceCopy.capture(
                      "{0} sees {1} in her Introductions",
                      arguments: {"0": seekerName, "1": personName},
                    )
                  : ZyraSourceCopy.capture(
                      "{0} sees {1} in his Introductions",
                      arguments: {"0": seekerName, "1": personName},
                    ),
              ZyraSourceCopy.capture(
                "Marked “Put forward by {0}”.",
                arguments: {"0": 'Hassan'},
              ),
            ),
            (
              Icons.send,
              ZyraSourceCopy.capture(
                "{0} decides",
                arguments: {"0": seekerName},
              ),
              female
                  ? const ZyraSourceCopy(
                      "Whether to send a Journey request is her choice.",
                    )
                  : const ZyraSourceCopy(
                      "Whether to send a Journey request is his choice.",
                    ),
            ),
            (
              Icons.lock_outline,
              ZyraSourceCopy.capture(
                "{0} and her family are not told",
                arguments: {"0": personName},
              ),
              const ZyraSourceCopy("Nothing is sent to them."),
            ),
          ]
        : familyIntroduction
        ? [
            if (ownMainGuardian)
              (
                Icons.send,
                const ZyraSourceCopy("Sent to her Main Guardian"),
                ZyraSourceCopy.capture(
                  "To the Main Guardian supporting {0}.",
                  arguments: {"0": personName},
                ),
              )
            else
              (
                Icons.send,
                ZyraSourceCopy.capture(
                  "{0}’s Main Guardian approves first",
                  arguments: {"0": seekerName},
                ),
                ZyraSourceCopy.capture(
                  "You are not {0}’s Main Guardian, so they approve before it goes to {1}’s family.",
                  arguments: {"0": seekerName, "1": personName},
                ),
              ),
            (
              Icons.people_outline,
              const ZyraSourceCopy("They answer with a set reply"),
              const ZyraSourceCopy(
                "“We’re open to this”, “Let us think about it” or “Not at this time”. No messages and no numbers are shared.",
              ),
            ),
            (
              Icons.lock_outline,
              const ZyraSourceCopy("If both families are open"),
              ZyraSourceCopy.capture(
                "{0} and {1} are each asked privately. A Journey begins only if both say yes.",
                arguments: {"0": seekerName, "1": personName},
              ),
            ),
          ]
        : [
            (
              Icons.send,
              const ZyraSourceCopy("Send a request"),
              ZyraSourceCopy.capture(
                "To the Main Guardian supporting {0}.",
                arguments: {"0": personName},
              ),
            ),
            (
              Icons.people,
              const ZyraSourceCopy("They choose"),
              const ZyraSourceCopy("Whether to respond is up to them."),
            ),
            (
              Icons.lock_outline,
              const ZyraSourceCopy("If they accept"),
              const ZyraSourceCopy(
                "A private chat opens between the two of you.",
              ),
            ),
          ];
    return ZyraMonogramCard(
      key: const ValueKey('guardian_action_card'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 36),
                child: Divider(height: 1, color: ZyraColors.surfaceBorder),
              ),
            _row(rows[i].$1, rows[i].$2, rows[i].$3),
          ],
        ],
      ),
    );
  }

  Widget _head(BuildContext context) => ZyraMonogramHead(
    monogramKey: const ValueKey('guardian_action_monogram'),
    name: familyInvite?.seekerName ?? personName,
    portrait: familyInvite == null ? _portrait(context) : null,
    title: familyInvite != null
        ? '${familyInvite!.seekerName} has given you Guardian One'
        : introduction
        ? 'Put $personName forward to $seekerName?'
        : '$personName’s Main Guardian',
    titleCopy: familyInvite != null
        ? ZyraSourceCopy.capture(
            "{0} has given you Guardian One",
            arguments: {"0": familyInvite!.seekerName},
          )
        : introduction
        ? ZyraSourceCopy.capture(
            "Put {0} forward to {1}?",
            arguments: {"0": personName, "1": seekerName},
          )
        : ZyraSourceCopy.capture(
            "{0}’s Main Guardian",
            arguments: {"0": personName},
          ),
    eyebrowCopy: familyInvite != null
        ? const ZyraSourceCopy("ZYRA FAMILY PLACE")
        : introduction
        ? const ZyraSourceCopy("INTRODUCTION")
        : const ZyraSourceCopy("CONNECT WITH GUARDIAN"),
    eyebrow: familyInvite != null
        ? 'ZYRA FAMILY PLACE'
        : introduction
        ? 'INTRODUCTION'
        : 'CONNECT WITH GUARDIAN',
  );

  Widget _portrait(BuildContext context) {
    final source = personPhoto;
    const fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF6E5C9), Color(0xFFEFD9C0)],
        ),
      ),
    );
    final image = source == null || source.isEmpty
        ? fallback
        : photoBuilder?.call(
                context,
                source,
                width: 96,
                height: 96,
                alignment: const Alignment(0, -.7),
              ) ??
              ZyraProfileImage(
                source,
                width: 96,
                height: 96,
                alignment: const Alignment(0, -.7),
              );
    return SizedBox.square(
      dimension: 96,
      child: ZyraProfileImageFallback(
        fallback: fallback,
        child: ClipOval(
          key: const ValueKey('guardian_action_photo'),
          child: unverified && source != null
              ? ImageFiltered(
                  key: const ValueKey('guardian_action_photo_blur'),
                  imageFilter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: image,
                )
              : image,
        ),
      ),
    );
  }

  Widget _actions(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ZyraFloatingSurface(
        gold: true,
        radius: 28,
        child: TextButton(
          key: ValueKey(
            'guardian_${familyInvite != null
                ? 'family_accept'
                : introduction
                ? 'introduce_send'
                : 'connect_send'}',
          ),
          onPressed: ZyraTapFeedback.onTap(
            context,
            () => onAction(
              familyInvite != null
                  ? 'family_accept'
                  : introduction
                  ? 'introduce_send'
                  : 'connect_send',
            ),
            canAct: canAct,
          ),
          style: ZyraButtonStyle.main(
            TextButton.styleFrom(
              minimumSize: const Size(0, 48),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              backgroundColor: ZyraColors.primaryAction,
              foregroundColor: ZyraColors.foreground,
              shape: const StadiumBorder(),
            ),
          ),
          child: ZyraAppText(
            familyInvite != null
                ? 'Accept Guardian One'
                : introduction
                ? 'Introduce'
                : 'Send request',
            style: ZyraText.body(size: 14, color: ZyraColors.foreground),
          ),
        ),
      ),
      const SizedBox(height: 12),
      TextButton(
        key: ValueKey(
          familyInvite != null
              ? 'guardian_family_decline'
              : 'guardian_action_back',
        ),
        onPressed: ZyraTapFeedback.onTap(
          context,
          () => onAction(familyInvite != null ? 'family_decline' : 'back'),
          canAct: canAct,
        ),
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 38),
          padding: const EdgeInsets.symmetric(vertical: 8),
        ),
        child: familyInvite != null
            ? ZyraAppText(
                ZyraPlannedCopy.ka2d285b35287,
                style: ZyraText.body(
                  size: 14,
                  color: ZyraColors.dangerText,
                ).copyWith(height: 1.45),
              )
            : _text(
                introduction
                    ? const ZyraSourceCopy("Not now")
                    : const ZyraSourceCopy("Not yet"),
              ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final scroll =
            MediaQuery.textScalerOf(context).scale(14) > 16 ||
            constraints.maxWidth < 360 ||
            constraints.maxHeight < 740;
        final content = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: scroll ? MainAxisSize.min : MainAxisSize.max,
          children: [
            Text(
              familyInvite != null
                  ? zyraAppCopy(context, "Guardian One")
                  : introduction
                  ? zyraAppCopy(
                      context,
                      "Introduce to {0}",
                      arguments: {"0": zyraAppArgument(context, seekerName)},
                    )
                  : zyraAppCopy(context, "Connect with Guardian"),
              style: ZyraText.heading(
                size: 28,
              ).copyWith(fontWeight: FontWeight.w300, height: 1.2),
            ),
            const SizedBox(height: 28),
            _head(context),
            const SizedBox(height: 20),
            _card(context),
            if (scroll) const SizedBox(height: 32) else const Spacer(),
            _actions(context),
          ],
        );
        return scroll
            ? ZyraShadowScrollView(
                key: const PageStorageKey('guardian_action_scroll'),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
                child: content,
              )
            : Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
                child: content,
              );
      },
    ),
  );
}

/// LOCK 19 V11 presentation for a detached Founder invitation fixture.
class ZyraGuardianFreePlacePage extends StatelessWidget {
  const ZyraGuardianFreePlacePage({
    super.key,
    required this.canAct,
    required this.onJoin,
    required this.onDismiss,
  });

  final bool Function() canAct;
  final VoidCallback onJoin, onDismiss;

  static const _rows = [
    (
      Icons.people_outline,
      ZyraSourceCopy("{0} is on Seeker Basic", arguments: {"0": 'Adam'}),
      ZyraSourceCopy(
        "One of his Guardians can join on Guardian Basic. That place is already used.",
      ),
    ),
    (
      Icons.workspace_premium_outlined,
      ZyraSourceCopy("Join on Guardian One"),
      ZyraSourceCopy(
        "Become {0}’s Guardian now. Chat in his Journeys when he turns it on, plus Connect with Guardian and Introductions.",
        arguments: {"0": 'Adam'},
      ),
    ),
    (
      Icons.history_outlined,
      ZyraSourceCopy("Or wait for {0}", arguments: {"0": 'Adam'}),
      ZyraSourceCopy(
        "If {0} moves to Seeker One, his Guardians can join on any plan. Your invitation stays open for {1} days.",
        arguments: {"0": 'Adam', "1": 14},
      ),
    ),
  ];

  Widget _infoRow(
    BuildContext context,
    IconData icon,
    ZyraSourceCopy title,
    ZyraSourceCopy detail,
    double padding,
  ) => Padding(
    padding: EdgeInsets.symmetric(vertical: padding),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: ZyraColors.journeyGold),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.display(context),
                style: zyraAppReadingStyle(
                  context,
                  ZyraText.body(size: 14),
                  text: title.display(context),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                detail.display(context),
                style: zyraAppReadingStyle(
                  context,
                  ZyraText.subtext(size: 12).copyWith(height: 1.4),
                  text: detail.display(context),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => SafeArea(
    child: LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 680;
        final gap = compact ? 12.0 : 20.0;
        return ZyraShadowScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ZyraDeveloperTitle(
                      child: ZyraAppText(
                        ZyraPlannedCopy.kaf4ea02852eb,
                        style: ZyraText.pageTitle(),
                      ),
                    ),
                    SizedBox(height: gap),
                    const ZyraMonogramHead(
                      name: 'Adam',
                      title: 'Adam’s free place is taken',
                      titleCopy: ZyraSourceCopy(
                        '{0}’s free place is taken',
                        arguments: {'0': 'Adam'},
                      ),
                      eyebrowCopy: ZyraSourceCopy('GUARDIAN INVITATION'),
                      eyebrow: 'GUARDIAN INVITATION',
                      monogramKey: ValueKey('guardian_free_place_monogram'),
                    ),
                    SizedBox(height: gap),
                    Expanded(
                      child: ZyraMonogramCard(
                        key: const ValueKey('guardian_free_place_card'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            for (final (index, (icon, title, detail))
                                in _rows.indexed) ...[
                              if (index > 0)
                                Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: 38,
                                  ),
                                  child: Divider(
                                    height: 1,
                                    color: ZyraColors.surfaceBorder,
                                  ),
                                ),
                              _infoRow(
                                context,
                                icon,
                                title,
                                detail,
                                compact ? 10 : 12,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ZyraFloatingSurface(
                      gold: true,
                      radius: 28,
                      child: TextButton(
                        key: const ValueKey('guardian_free_place_join'),
                        onPressed: ZyraTapFeedback.onTap(
                          context,
                          onJoin,
                          canAct: canAct,
                        ),
                        style: ZyraButtonStyle.main(
                          TextButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            shape: const StadiumBorder(),
                            backgroundColor: ZyraColors.primaryAction,
                            foregroundColor: ZyraColors.foreground,
                          ),
                        ),
                        child: ZyraAppText(
                          ZyraPlannedCopy.k33fdd5b0a727,
                          style: ZyraText.body(
                            size: 14,
                          ).copyWith(fontWeight: FontWeight.w400),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      key: const ValueKey('guardian_free_place_dismiss'),
                      onPressed: ZyraTapFeedback.onTap(
                        context,
                        onDismiss,
                        canAct: canAct,
                      ),
                      style: TextButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      child: ZyraAppText(
                        ZyraPlannedCopy.ka0e63d7c7125,
                        style: ZyraText.body(size: 13),
                      ),
                    ),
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
