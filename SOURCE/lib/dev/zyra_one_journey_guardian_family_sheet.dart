import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../theme/zyra_button_style.dart';
import 'package:flutter/material.dart';

import '../data/zyra_membership_catalog.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../widgets/zyra_floating_surface.dart';
import '../widgets/zyra_purchase_fine_print.dart';
import '../widgets/zyra_tap_feedback.dart';
import 'zyra_one_journey_monogram_presentation.dart';

enum ZyraGuardianFamilyState { noFamily, freePlace, full }

enum _FamilyStep { introduction, price, invited }

/// LOCK 19 §6. Caller-owned, local preview only: this sheet never purchases,
/// allocates a paid place, changes access, or contacts a service.
class ZyraGuardianFamilySheet extends StatefulWidget {
  const ZyraGuardianFamilySheet({
    super.key,
    required this.guardianName,
    required this.canAct,
    required this.invited,
    this.familyState = ZyraGuardianFamilyState.noFamily,
    this.seekers = 1,
    this.guardians = 1,
    required this.onInvite,
    required this.onCancelInvite,
    required this.onClose,
    this.onPurchaseNotice,
    this.onSourceNotice,
    this.canRetainLegal,
    this.onLegalReturn,
  });

  final String guardianName;
  final bool Function() canAct;
  final bool invited;
  final ZyraGuardianFamilyState familyState;
  final int seekers;
  final int guardians;
  final VoidCallback onInvite;
  final VoidCallback onCancelInvite;
  final VoidCallback onClose;
  final ValueChanged<String>? onPurchaseNotice;
  final ValueChanged<ZyraSourceCopy>? onSourceNotice;
  final bool Function()? canRetainLegal;
  final VoidCallback? onLegalReturn;

  @override
  State<ZyraGuardianFamilySheet> createState() =>
      _ZyraGuardianFamilySheetState();
}

class _ZyraGuardianFamilySheetState extends State<ZyraGuardianFamilySheet> {
  late _FamilyStep _step;
  int _renderRevision = 0;
  bool _closed = false;
  bool _revoked = false;

  @override
  void initState() {
    super.initState();
    _step = widget.invited ? _FamilyStep.invited : _FamilyStep.introduction;
  }

  @override
  void didUpdateWidget(covariant ZyraGuardianFamilySheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    _renderRevision++;
    if (oldWidget.guardianName != widget.guardianName ||
        oldWidget.familyState != widget.familyState ||
        oldWidget.seekers != widget.seekers ||
        oldWidget.guardians != widget.guardians ||
        oldWidget.invited != widget.invited) {
      _step = widget.invited ? _FamilyStep.invited : _FamilyStep.introduction;
    }
  }

  bool _current(int revision, bool Function() authority) {
    if (!mounted || _closed || _revoked || revision != _renderRevision) {
      return false;
    }
    if (!authority() || !widget.canAct()) {
      _revoked = true;
      return false;
    }
    return true;
  }

  VoidCallback _handler(
    BuildContext context,
    int revision,
    VoidCallback action,
  ) {
    final authority = widget.canAct;
    final feedback = ZyraTapFeedback.onTap(context, () {
      if (_current(revision, authority)) action();
    }, canAct: () => _current(revision, authority));
    return () {
      // A retained physical or semantic callback must deny before feedback.
      if (_current(revision, authority)) feedback?.call();
    };
  }

  void _changeStep(_FamilyStep next) {
    _renderRevision++;
    setState(() => _step = next);
  }

  void _sendInvite() {
    _changeStep(_FamilyStep.invited);
    widget.onInvite();
  }

  void _close({bool cancelInvite = false}) {
    _closed = true;
    _renderRevision++;
    if (cancelInvite) widget.onCancelInvite();
    widget.onClose();
  }

  @override
  void dispose() {
    _closed = true;
    _renderRevision++;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final revision = ++_renderRevision;
    final name = widget.guardianName;
    final title = switch (_step) {
      _FamilyStep.introduction => ZyraSourceCopy(
        '{0} can view, but not chat',
        arguments: {'0': name},
      ),
      _FamilyStep.price => ZyraSourceCopy(
        'Cover {0} with ZYRA Family',
        arguments: {'0': name},
      ),
      _FamilyStep.invited => ZyraSourceCopy(
        'Invite sent to {0}',
        arguments: {'0': name},
      ),
    };
    final subtitle = switch (_step) {
      _FamilyStep.introduction => ZyraSourceCopy(
        '{0} is on Guardian Basic',
        arguments: {'0': name},
      ),
      _FamilyStep.price => ZyraSourceCopy(
        'Guardian One for {0}, in your monthly plan',
        arguments: {'0': name},
      ),
      _FamilyStep.invited => const ZyraSourceCopy(
        'Guardian One · ZYRA Family place',
      ),
    };
    return Material(
      key: const ValueKey('guardian-family-sheet'),
      color: ZyraColors.cardSurface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 14),
        child: SingleChildScrollView(
          key: const ValueKey('guardian-family-sheet-scroll'),
          padding: const EdgeInsets.fromLTRB(23, 14, 23, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: ZyraColors.ink(0.2),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 17),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ZyraGoldRingMonogram(
                    name: name,
                    guardianOne: false,
                    size: 44,
                    fontSize: 18,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title.display(context),
                          style: zyraAppReadingStyle(
                            context,
                            ZyraText.heading(size: 20).copyWith(height: 1.25),
                            text: title.display(context),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          subtitle.display(context),
                          style: zyraAppReadingStyle(
                            context,
                            ZyraText.subtext(
                              size: 13,
                              color: ZyraColors.secondaryStrong,
                            ),
                            text: subtitle.display(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              switch (_step) {
                _FamilyStep.introduction => _introduction(name),
                _FamilyStep.price => _price(name),
                _FamilyStep.invited => _invited(name),
              },
              const SizedBox(height: 16),
              _primary(context, revision),
              if (_step == _FamilyStep.price) ...[
                const SizedBox(height: 8),
                ZyraPurchaseFinePrint(
                  offer: ZyraPurchaseOffer.zyraFamily,
                  familyMonthlyPence: _nextQuote.formulaMonthlyPence,
                  onNotice: _previewNotice,
                  onSourceNotice: _previewSourceNotice,
                  canAct: () => _current(revision, widget.canAct),
                  canRetainLegal: widget.canRetainLegal,
                  onLegalReturn: widget.onLegalReturn,
                ),
              ],
              const SizedBox(height: 5),
              TextButton(
                key: ValueKey('guardian-family-${_step.name}-secondary'),
                onPressed: _handler(context, revision, () {
                  switch (_step) {
                    case _FamilyStep.introduction:
                      _close();
                      return;
                    case _FamilyStep.price:
                      _changeStep(_FamilyStep.introduction);
                      return;
                    case _FamilyStep.invited:
                      _close(cancelInvite: true);
                      return;
                  }
                }),
                style: TextButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  foregroundColor: ZyraColors.mutedText,
                ),
                child: Text(
                  switch (_step) {
                    _FamilyStep.introduction => zyraAppCopy(context, 'Not now'),
                    _FamilyStep.price => zyraAppCopy(context, 'Back'),
                    _FamilyStep.invited => zyraAppCopy(
                      context,
                      'Cancel invite',
                    ),
                  },
                  style: ZyraText.body(
                    size: 14,
                    color: ZyraColors.secondaryStrong,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _group(List<Widget> children) => ZyraFloatingSurface(
    radius: 22,
    child: Container(
      decoration: BoxDecoration(
        color: ZyraColors.cardSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: ZyraColors.surfaceBorder),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    ),
  );

  Widget _divider() => Divider(height: 1, color: ZyraColors.divider);

  Widget _row(IconData icon, ZyraSourceCopy title, ZyraSourceCopy body) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(icon, size: 17, color: ZyraColors.goldTextFill),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title.display(context),
                    style: zyraAppReadingStyle(
                      context,
                      ZyraText.body(size: 14).copyWith(height: 1.3),
                      text: title.display(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    body.display(context),
                    style: zyraAppReadingStyle(
                      context,
                      ZyraText.helper().copyWith(height: 1.3),
                      text: body.display(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _introduction(String name) => _group([
    _row(
      Icons.visibility_outlined,
      ZyraSourceCopy('What {0} can do now', arguments: {'0': name}),
      const ZyraSourceCopy(
        'See the Journeys you let them view, follow each stage, and read your Guardian Circle.',
      ),
    ),
    _divider(),
    _row(
      Icons.forum_outlined,
      const ZyraSourceCopy('Chat comes with Guardian One'),
      ZyraSourceCopy(
        'With Guardian One, {0} can also chat in your Journeys when you turn Chat on.',
        arguments: {'0': name},
      ),
    ),
    _divider(),
    _row(
      Icons.add,
      switch (widget.familyState) {
        ZyraGuardianFamilyState.noFamily => ZyraSourceCopy(
          'Pay for {0} with ZYRA Family',
          arguments: {'0': name},
        ),
        ZyraGuardianFamilyState.freePlace => ZyraSourceCopy(
          'Give {0} your free Guardian place',
          arguments: {'0': name},
        ),
        ZyraGuardianFamilyState.full => ZyraSourceCopy(
          'Add a Guardian place for {0}',
          arguments: {'0': name},
        ),
      },
      switch (widget.familyState) {
        ZyraGuardianFamilyState.noFamily => ZyraSourceCopy(
          "Put your membership and {0}'s Guardian One in one monthly plan. You'll see the price first.",
          arguments: {'0': name},
        ),
        ZyraGuardianFamilyState.freePlace => const ZyraSourceCopy(
          'Your ZYRA Family has a Guardian One place free. It costs you nothing more.',
        ),
        ZyraGuardianFamilyState.full => const ZyraSourceCopy(
          "Your ZYRA Family has no free Guardian place. You'll see the new price first.",
        ),
      },
    ),
    _divider(),
    _row(
      Icons.person_outline,
      ZyraSourceCopy('Or {0} upgrades', arguments: {'0': name}),
      ZyraSourceCopy(
        "Guardian One is also in Profile → Membership in {0}'s app.",
        arguments: {'0': name},
      ),
    ),
  ]);

  Widget _price(String name) {
    final noFamily = widget.familyState == ZyraGuardianFamilyState.noFamily;
    final current = noFamily
        ? null
        : ZyraMembershipCatalog.familyQuote(widget.seekers, widget.guardians);
    final next = _nextQuote;
    return _group([
      _priceLine(
        noFamily
            ? const ZyraSourceCopy('Now · Your membership')
            : ZyraSourceCopy(
                'Now · ZYRA Family · {0} places',
                arguments: {'0': current!.members},
              ),
        noFamily
            ? ZyraMembershipCatalog.seekerOneMonthlyPence
            : current!.formulaMonthlyPence,
      ),
      _divider(),
      _priceLine(
        ZyraSourceCopy(
          'New · ZYRA Family · {0} places',
          arguments: {'0': next.members},
        ),
        next.formulaMonthlyPence,
        next: true,
      ),
      _divider(),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: ZyraAppText(
          noFamily
              ? "You keep Seeker One as your own Family place; your current membership is replaced. Starts today; Apple adjusts this month's charge. {0} still has to accept."
              : "Starts today; Apple adjusts this month's charge. {0} still has to accept.",
          arguments: {'0': zyraAppArgument(context, name)},
          style: ZyraText.subtext(size: 12),
        ),
      ),
    ]);
  }

  Widget _priceLine(ZyraSourceCopy label, int pence, {bool next = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: LayoutBuilder(
          builder: (context, box) {
            final price = zyraAppCopy(
              context,
              '£{0} a month',
              arguments: {
                '0': zyraAppArgument(context, ZyraPoundsArgument(pence)),
              },
            );
            final labelText = Text(
              label.display(context),
              style: ZyraText.body(
                size: 14,
                color: next ? ZyraColors.foreground : ZyraColors.mutedText,
              ),
            );
            final priceText = Text(
              price,
              key: ValueKey(
                next
                    ? 'guardian-family-new-price'
                    : 'guardian-family-current-price',
              ),
              style: ZyraText.body(
                size: 14,
                color: next ? ZyraColors.goldText : ZyraColors.mutedText,
              ),
            );
            if (box.maxWidth < 320 ||
                MediaQuery.textScalerOf(context).scale(14) > 18) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [labelText, const SizedBox(height: 6), priceText],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: labelText),
                const SizedBox(width: 8),
                priceText,
              ],
            );
          },
        ),
      );

  Widget _invited(String name) => _group([
    _row(
      Icons.mail_outline,
      ZyraSourceCopy('{0} accepts in their app', arguments: {'0': name}),
      ZyraSourceCopy(
        "{0} has {1} days to accept. If they don't, the place stays free for you.",
        arguments: {'0': name, '1': 14},
      ),
    ),
    _divider(),
    _row(
      Icons.forum_outlined,
      const ZyraSourceCopy('Then you choose Chat'),
      ZyraSourceCopy(
        'Once {0} accepts, the Chat switch opens here. It stays off until you turn it on.',
        arguments: {'0': name},
      ),
    ),
  ]);

  bool get _wouldExceedLimit =>
      _step == _FamilyStep.introduction &&
      widget.familyState == ZyraGuardianFamilyState.full &&
      widget.seekers + widget.guardians >=
          ZyraMembershipCatalog.familyMaxPlaces;

  Widget _primary(BuildContext context, int revision) => ZyraFloatingSurface(
    gold: true,
    radius: 25,
    child: FilledButton(
      key: ValueKey('guardian-family-${_step.name}-primary'),
      onPressed: _wouldExceedLimit
          ? null
          : _handler(context, revision, () {
              switch (_step) {
                case _FamilyStep.introduction:
                  if (widget.familyState == ZyraGuardianFamilyState.freePlace) {
                    _sendInvite();
                  } else {
                    _changeStep(_FamilyStep.price);
                  }
                  return;
                case _FamilyStep.price:
                  _previewSourceNotice(
                    const ZyraSourceCopy(ZyraPlannedCopy.k93193c4de133),
                  );
                  return;
                case _FamilyStep.invited:
                  _close();
                  return;
              }
            }),
      style: ZyraButtonStyle.main(
        FilledButton.styleFrom(
          minimumSize: const Size(double.infinity, 46),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          backgroundColor: ZyraColors.ivoryTop,
          foregroundColor: ZyraColors.espresso,
          shape: const StadiumBorder(),
        ),
      ),
      child: ZyraAppText(
        switch (_step) {
          _FamilyStep.introduction => switch (widget.familyState) {
            ZyraGuardianFamilyState.noFamily => 'See the price',
            ZyraGuardianFamilyState.freePlace => 'Give {0} the place',
            ZyraGuardianFamilyState.full => 'Add a place',
          },
          _FamilyStep.price => 'Continue with Apple',
          _FamilyStep.invited => 'Done',
        },
        arguments: {
          if (_step == _FamilyStep.introduction &&
              widget.familyState == ZyraGuardianFamilyState.freePlace)
            '0': zyraAppArgument(context, widget.guardianName),
        },
        style: ZyraText.button(size: 14, color: ZyraColors.espresso),
        textAlign: TextAlign.center,
      ),
    ),
  );

  ZyraFamilyQuote get _nextQuote =>
      widget.familyState == ZyraGuardianFamilyState.noFamily
      ? ZyraMembershipCatalog.familyQuote(1, 1)
      : ZyraMembershipCatalog.familyQuote(widget.seekers, widget.guardians + 1);

  void _previewSourceNotice(ZyraSourceCopy copy) {
    if (widget.onSourceNotice case final callback?) {
      callback(copy);
    } else if (widget.onPurchaseNotice case final callback?) {
      callback(copy.original);
    } else {
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text(copy.display(context))));
    }
  }

  void _previewNotice(String message) {
    if (widget.onPurchaseNotice case final callback?) {
      callback(message);
    } else {
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text(message)));
    }
  }
}
