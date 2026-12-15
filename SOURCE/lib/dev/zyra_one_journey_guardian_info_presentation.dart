import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../widgets/zyra_developer_title.dart';
// LOCK 3: local Founder preview education, using current Profiles components.
import '../widgets/zyra_tap_feedback.dart';
import 'package:flutter/material.dart';
import '../theme/zyra_card_metrics.dart';
import '../theme/zyra_button_style.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_profiles_components.dart';
import '../widgets/zyra_floating_surface.dart';
import '../widgets/zyra_swipe_track.dart';

class ZyraGuardianInfoPresentation extends StatefulWidget {
  const ZyraGuardianInfoPresentation({
    super.key,
    required this.mainGuardian,
    required this.canAct,
    required this.onManage,
    required this.onMove,
  });
  final String mainGuardian;
  final bool Function() canAct;
  final VoidCallback onManage, onMove;
  @override
  State<ZyraGuardianInfoPresentation> createState() =>
      _ZyraGuardianInfoPresentationState();
}

class _ZyraGuardianInfoPresentationState
    extends State<ZyraGuardianInfoPresentation> {
  final _controller = ZyraSwipeController();
  int _index = 0;
  int _render = 0;
  void _move(int next) => _controller.animateTo(next);

  @override
  Widget build(BuildContext context) {
    final render = ++_render, authority = widget.canAct;
    bool current() => mounted && render == _render && authority();
    final cards =
        <
          ({
            IconData icon,
            String title,
            String subtitle,
            List<ZyraSourceCopy> rows,
          })
        >[
          (
            icon: Icons.verified_user_outlined,
            title: 'Your Main Guardian',
            subtitle: widget.mainGuardian,
            rows: [
              const ZyraSourceCopy('Is part of every Journey you begin'),
              const ZyraSourceCopy(
                'Sees your Journey requests — sent and received — and who each is with',
              ),
              const ZyraSourceCopy(
                'Sees that person’s profile as anyone browsing would',
              ),
              ZyraSourceCopy.capture(
                'Decides each {0}-hour Family Review',
                arguments: {'0': 48},
              ),
            ],
          ),
          (
            icon: Icons.groups_outlined,
            title: 'Your Additional Guardians',
            subtitle: 'You choose, Journey by Journey',
            rows: [
              const ZyraSourceCopy('See a Journey only if you switch View on'),
              const ZyraSourceCopy(
                'Write in it only if you switch Chat on and they have Guardian One',
              ),
              const ZyraSourceCopy('Don’t see your Journey requests'),
            ],
          ),
          (
            icon: Icons.people_outline,
            title: 'Other Seekers’ Guardians',
            subtitle: 'When you send someone a request',
            rows: [
              const ZyraSourceCopy(
                'Their Main Guardian sees that you asked to begin a Journey',
              ),
              const ZyraSourceCopy(
                'They see your profile as anyone browsing would',
              ),
              const ZyraSourceCopy('Nothing more'),
            ],
          ),
          (
            icon: Icons.visibility_off_outlined,
            title: 'No Guardian ever sees',
            subtitle: 'Yours stays yours',
            rows: [
              const ZyraSourceCopy('Your private answers'),
              const ZyraSourceCopy('Your Compatibility Unlock details'),
              const ZyraSourceCopy(
                'Your past Journey summaries — except your Main Guardian, and Guardians you switch it on for',
              ),
            ],
          ),
        ];
    final dots = ZyraProfilesDots(
      count: 4,
      index: _index,
      dotKey: (i) => ValueKey('guardian_info_dot_$i'),
      targetKey: (i) => ValueKey('guardian_info_dot_target_$i'),
      canAct: current,
      itemLabel: (i) => zyraAppCopy(
        context,
        "Show {0}, card {1} of {2}",
        arguments: {
          "0": zyraAppCopy(context, cards[i].title),
          "1": zyraAppArgument(context, i + 1),
          "2": zyraAppArgument(context, 4),
        },
      ),
      exposeSemanticAction: true,
      onSelected: (i) {
        if (current()) _move(i);
      },
    );
    final pager = ZyraSwipeTrack(
      key: const ValueKey('guardian_info_cards'),
      controller: _controller,
      index: _index,
      itemCount: cards.length,
      canAct: current,
      onSettled: (index) {
        setState(() => _index = index);
        widget.onMove();
      },
      itemBuilder: (context, index) {
        final card = cards[index];
        return Semantics(
          label: zyraAppCopy(
            context,
            "{0}, card {1} of {2}",
            arguments: {
              "0": zyraAppCopy(context, card.title),
              "1": zyraAppArgument(context, index + 1),
              "2": zyraAppArgument(context, 4),
            },
          ),
          container: true,
          child: LayoutBuilder(
            builder: (context, constraints) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: ZyraTapFeedback.onChanged(context, (details) {
                if (current()) {
                  _move(
                    index +
                        (details.localPosition.dx >= constraints.maxWidth / 2
                            ? 1
                            : -1),
                  );
                }
              }),
              child: ZyraProfilesDetailsContent(
                borderRadius: BorderRadius.circular(
                  ZyraCardMetrics.floatingRadius,
                ),
                scrollKey: ValueKey('guardian_info_scroll_$index'),
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: ZyraColors.edgeGold),
                        boxShadow: [
                          BoxShadow(
                            color: ZyraColors.journeyGold.withValues(
                              alpha: .07,
                            ),
                            blurRadius: 24,
                          ),
                        ],
                      ),
                      child: Icon(
                        card.icon,
                        size: 34,
                        color: ZyraColors.journeyGold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  ExcludeSemantics(
                    child: ZyraAppText(
                      card.title,
                      textAlign: TextAlign.center,
                      style: ZyraText.title(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    index == 0
                        ? card.subtitle
                        : zyraAppCopy(context, card.subtitle),
                    textAlign: TextAlign.center,
                    style: ZyraText.helper(
                      color: index == 0
                          ? ZyraColors.goldText
                          : ZyraColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 24),
                  for (final row in card.rows)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: ZyraColors.surfaceBorder),
                        ),
                      ),
                      child: Text(
                        row.display(context),
                        style: zyraAppReadingStyle(
                          context,
                          ZyraText.mainText(),
                          text: row.display(context),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
    final actions = OutlinedButton(
      key: const ValueKey('guardian_info_manage'),
      style: ZyraButtonStyle.main(),
      onPressed: ZyraTapFeedback.onTap(context, () {
        if (current()) widget.onManage();
      }),
      child: const ZyraAppText(
        ZyraPlannedCopy.k647c7472a32d,
        textAlign: TextAlign.center,
      ),
    );
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, viewport) {
          // Keep the approved normal layouts. On the retained 320pt screen
          // with larger type, the fixed title leaves too little room for
          // both the card and actions. Their body scrolls beneath the title.
          final scrollBody =
              viewport.maxWidth < 360 &&
              MediaQuery.textScalerOf(context).scale(14) > 18.21;
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZyraDeveloperTitle(
                  child: ZyraAppText(
                    ZyraPlannedCopy.k6195163cb60c,
                    style: ZyraText.pageTitle(),
                  ),
                ),
                const SizedBox(height: 20),
                if (scrollBody)
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, body) => ZyraShadowScrollView(
                        key: const ValueKey('guardian_info_body_scroll'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            dots,
                            SizedBox(height: body.maxHeight, child: pager),
                            const SizedBox(height: 16),
                            actions,
                          ],
                        ),
                      ),
                    ),
                  )
                else ...[
                  dots,
                  Expanded(child: pager),
                  const SizedBox(height: 16),
                  actions,
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
