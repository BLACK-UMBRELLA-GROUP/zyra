import 'zyra_original_text_direction.dart';
import 'zyra_input_reading_metrics.dart';
import 'zyra_preview_context_menu.dart';
import 'zyra_app_copy.dart';
import 'zyra_planned_copy_keys.dart';
import '../widgets/zyra_developer_title.dart';
import '../theme/zyra_card_metrics.dart';
import '../widgets/zyra_reference_label.dart';
import '../widgets/zyra_state_widgets.dart';
import '../widgets/zyra_help_support_page.dart';
// Help & Support — rebuilt 2026-08-01 (Founder: "the help and support
// page we gotta start building it... start building Q/A etc to let users
// navigate for any issues").
//
// WAS: four lines of text and an email address, with rows that rendered
// as "Email Report a technical issue to support@zyraconnect.app" — a label
// sandwiched inside a sentence, which read as broken English.
//
// NOW: a real help centre. Searchable questions grouped by category,
// with the support email kept as the last resort at the BOTTOM rather
// than the first thing offered. Someone who can answer their own
// question in four seconds should never be asked to write an email and
// wait.
//
// Content lives in data/help_content.dart, deliberately separate — see
// that file's header for why, and for the note about moving it to
// Supabase so answers can be corrected without a release.
//
// GRADIENT: extendBodyBehindAppBar + manual top padding, matching
// notifications_screen.dart's fix from 2026-07-27 (Founder: "the purple
// at top doesn't suit so I'd rather the pink/purple takes whole
// screen"). Without it the transparent AppBar shows the Scaffold's flat
// background through, cutting the gender gradient off with a hard purple
// strip — exactly what the Founder screenshotted on this screen.

import '../widgets/zyra_tap_feedback.dart';
import 'package:flutter/material.dart';
import 'zyra_app_gold_preview.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/help_content.dart';
import '../services/zyra_auth.dart';
import '../services/zyra_product_telemetry.dart';
import '../state/app_state.dart';
import '../theme/zyra_colors.dart';
import '../theme/zyra_text.dart';
import '../screens/settings/safety_case_status_screen.dart';

class HelpSupportScreen extends StatefulWidget {
  final ZyraTelemetrySurface telemetrySurface;
  final String initialQuery;
  final String? errorReference;
  final bool sourceCopy;
  final bool _preview;
  final bool Function()? _previewCanAct;
  final List<ZyraHelpCategory>? _previewCategories;
  final bool embedded;
  final VoidCallback? onContact;

  const HelpSupportScreen({
    super.key,
    this.telemetrySurface = ZyraTelemetrySurface.seeker,
    this.initialQuery = '',
    this.errorReference,
    this.sourceCopy = false,
  }) : _preview = false,
       _previewCanAct = null,
       _previewCategories = null,
       onContact = null,
       embedded = false;

  /// Reuses the original Help search and FAQ presentation with caller-owned,
  /// approved content only. Account reports, identity, telemetry and native
  /// contact actions are never mounted in this mode. The caller owns return.
  const HelpSupportScreen.preview({
    super.key,
    required bool Function() canAct,
    required List<ZyraHelpCategory> categories,
    this.initialQuery = '',
    this.embedded = true,
    this.onContact,
  }) : errorReference = null,
       sourceCopy = false,
       _preview = true,
       _previewCanAct = canAct,
       _previewCategories = categories,
       telemetrySurface = ZyraTelemetrySurface.seeker;

  static const String supportEmail = 'support@zyraconnect.app';
  static Uri get supportMailto => Uri(scheme: 'mailto', path: supportEmail);

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final TextEditingController _search = TextEditingController();
  late final bool _previewMode;
  late final bool _embeddedPreview;
  late final bool Function()? _previewOwnerCanAct;
  late final List<ZyraHelpCategory> _categories;
  late final VoidCallback? _onContact;
  bool _previewRevoked = false;
  String _query = '';

  bool get _sourceCopy => !_previewMode && widget.sourceCopy;

  @override
  void initState() {
    super.initState();
    // Mode, owner and content are sticky for this mounted route. Rebuilding a
    // preview as the default constructor must never fall through to live Help.
    _previewMode = widget._preview;
    _embeddedPreview = widget.embedded;
    _previewOwnerCanAct = widget._previewCanAct;
    _onContact = widget.onContact;
    _categories = _previewMode
        ? List<ZyraHelpCategory>.unmodifiable([
            for (final category in widget._previewCategories!)
              ZyraHelpCategory(
                category.title,
                List<ZyraHelpEntry>.unmodifiable(category.entries),
              ),
          ])
        : zyraHelpCategories;
    _query = widget.initialQuery;
    _search.text = widget.initialQuery;
    if (!_previewMode) {
      ZyraProductTelemetry.instance.record(
        feature: ZyraTelemetryFeature.support,
        name: ZyraTelemetryEventName.opened,
        action: ZyraTelemetryAction.pageView,
        surface: widget.telemetrySurface,
      );
    }
  }

  @override
  void dispose() {
    // ES-11 (proposed): every controller created here is disposed here.
    // Two existing leaks in this codebase came from skipping this.
    _search.dispose();
    super.dispose();
  }

  List<ZyraHelpCategory> get _filtered {
    if (_query.trim().isEmpty) return _categories;
    final out = <ZyraHelpCategory>[];
    final query = _query.trim().toLowerCase();
    for (final category in _categories) {
      final shownCategory = _sourceCopy
          ? zyraAppCopy(context, category.title)
          : category.title;
      if (category.title.toLowerCase().contains(query) ||
          (_sourceCopy && shownCategory.toLowerCase().contains(query))) {
        out.add(category);
        continue;
      }
      final hits = category.entries
          .where(
            (entry) =>
                entry.matches(_query) ||
                (_sourceCopy &&
                    (zyraAppCopy(
                          context,
                          entry.question,
                        ).toLowerCase().contains(query) ||
                        zyraAppCopy(
                          context,
                          entry.answer,
                        ).toLowerCase().contains(query))),
          )
          .toList();
      if (hits.isNotEmpty) out.add(ZyraHelpCategory(category.title, hits));
    }
    return out;
  }

  bool get _previewAvailable {
    if (!mounted || !_previewMode || _previewRevoked) return false;
    try {
      if (!widget._preview ||
          _previewOwnerCanAct?.call() != true ||
          widget._previewCanAct?.call() != true) {
        _previewRevoked = true;
        return false;
      }
    } catch (_) {
      // A failed admission check is not permission to use ordinary Help.
      _previewRevoked = true;
      return false;
    }
    return true;
  }

  void _hideRevokedPreview() {
    if (mounted && _previewMode) setState(() {});
  }

  void _changeQuery(String value) {
    if (!mounted) return;
    if (_previewMode && !_previewAvailable) {
      _hideRevokedPreview();
      return;
    }
    if (widget._preview != _previewMode) return;
    setState(() => _query = value);
  }

  List<Widget> _faqContent(List<ZyraHelpCategory> results) => [
    if (results.isEmpty)
      _NoResults(
        query: _query,
        contactAvailable: !_previewMode,
        sourceCopy: _sourceCopy,
      )
    else
      for (final category in results) ...[
        _categoryHeading(category.title),
        SizedBox(height: 8),
        for (final entry in category.entries)
          _HelpTile(
            key: _previewMode
                ? ValueKey(
                    'help-support-faq:${category.title}:${entry.question}',
                  )
                : null,
            entry: entry,
            sourceCopy: _sourceCopy,
            telemetrySurface: widget.telemetrySurface,
            recordTelemetry: !_previewMode,
            canAct: _previewMode ? () => _previewAvailable : null,
            onUnavailable: _previewMode ? _hideRevokedPreview : null,
          ),
        SizedBox(height: 22),
      ],
  ];

  Widget _categoryHeading(String sourceTitle) {
    final shown =
        (_sourceCopy ? zyraAppCopy(context, sourceTitle) : sourceTitle)
            .toUpperCase();
    final style = ZyraText.chapterLabel(color: ZyraColors.ink(0.54));
    return Text(
      shown,
      style: _sourceCopy
          ? zyraAppReadingStyle(context, style, text: shown)
          : style,
    );
  }

  Widget _previewPage(List<ZyraHelpCategory> results) {
    if (_onContact != null) {
      return ZyraHelpSupportPage(
        categories: _categories,
        canAct: () => _previewAvailable,
        onContact: _onContact,
        search: _search,
        query: _query,
        onQuery: _changeQuery,
      );
    }
    final content = Material(
      color: Colors.transparent,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: ZyraDeveloperTitle(
                child: Text(
                  'Help & Support',
                  key: const ValueKey('help-support-preview-title'),
                  style: ZyraText.heading(size: 28),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                physics: const ScrollPhysics(),
                key: const ValueKey('help-support-preview-scroll'),
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 40),
                children: [
                  _SearchField(
                    key: const ValueKey('help-support-preview-search'),
                    controller: _search,
                    onChanged: _changeQuery,
                  ),
                  const SizedBox(height: 22),
                  ..._faqContent(results),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (_embeddedPreview) return content;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: ZyraColors.brandGradient),
        child: content,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_previewMode) {
      if (!_previewAvailable) {
        return const SizedBox.shrink(
          key: ValueKey('help-support-preview-unavailable'),
        );
      }
      return _previewPage(_filtered);
    }
    // A live route cannot be repurposed into an admitted preview by updating
    // the widget in place, either. Its owner must mount a distinct route.
    if (widget._preview) return const SizedBox.shrink();
    final results = _filtered;
    final reference = widget.errorReference;
    // SafeArea's top inset covers the status bar only, not the toolbar —
    // so with the body extended behind the AppBar, content needs both.
    final topInset = MediaQuery.of(context).padding.top + kToolbarHeight;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: ZyraDeveloperTitle(
          enabled: widget.telemetrySurface == ZyraTelemetrySurface.seeker,
          child: _sourceCopy
              ? ZyraAppText(
                  ZyraPlannedCopy.k1f8ecc2426e4,
                  style: ZyraText.pageTitle(),
                )
              : Text('Help & Support', style: ZyraText.pageTitle()),
        ),
        iconTheme: IconThemeData(color: ZyraColors.ink(0.70)),
      ),
      body: Container(
        decoration: ZyraAppGoldDecoration(
          gradient: ZyraColors.genderGradient(AppState.instance.gender),
        ),
        child: ListView(
          physics: const ScrollPhysics(),
          padding: EdgeInsets.fromLTRB(20, topInset + 8, 20, 40),
          children: [
            if (reference != null) ...[
              ZyraReferenceLabel(
                prefix: 'REFERENCE:',
                sourceCopy: _sourceCopy,
                code: reference,
                textAlign: TextAlign.center,
                style: ZyraText.chapterLabel(color: ZyraColors.foregroundMuted),
              ),
              const SizedBox(height: 12),
            ],
            _SearchField(
              controller: _search,
              onChanged: _changeQuery,
              sourceCopy: _sourceCopy,
            ),
            const SizedBox(height: 12),
            if (reference == null)
              OutlinedButton.icon(
                key: const ValueKey('support-safety-case-status'),
                onPressed: ZyraTapFeedback.onTap(
                  context,
                  () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const SafetyCaseStatusScreen(),
                    ),
                  ),
                ),
                icon: const Icon(Icons.verified_user_outlined, size: 18),
                label: Text(
                  'Your safety reports',
                  style: ZyraText.button(size: 14),
                ),
              ),
            SizedBox(height: 22),

            ..._faqContent(results),

            SizedBox(height: 4),
            _ContactCard(
              telemetrySurface: widget.telemetrySurface,
              showAccount: reference == null,
              sourceCopy: _sourceCopy,
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool sourceCopy;
  const _SearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.sourceCopy = false,
  });

  @override
  Widget build(BuildContext context) {
    final hint = sourceCopy
        ? zyraAppCopy(context, ZyraPlannedCopy.ke4bb03b399c0)
        : 'What do you need help with?';
    return TextField(
      contextMenuBuilder: zyraPreviewTextFieldContextMenu(context),
      controller: controller,
      onChanged: onChanged,
      style: zyraAppReadingStyle(
        context,
        ZyraText.subheading(color: ZyraColors.foreground),
        text: controller.text,
      ),
      strutStyle: zyraInputStrut(context, controller.text),
      textDirection: controller.text.isEmpty
          ? null
          : zyraOriginalTextDirection(context, controller.text),
      textAlign:
          zyraOriginalTextAlign(context, TextAlign.start) ?? TextAlign.start,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: sourceCopy
            ? zyraAppReadingStyle(
                context,
                ZyraText.subtext(size: 14),
                text: hint,
              )
            : ZyraText.subtext(size: 14),
        prefixIcon: Icon(Icons.search, color: ZyraColors.ink(0.38), size: 20),
        filled: true,
        fillColor: ZyraColors.iconButtonBg,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ZyraCardMetrics.innerRadius),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

/// One expandable question. Collapsed by default so the whole centre can
/// be scanned in a few seconds — the point is to find your question, not
/// to read everyone else's.
class _HelpTile extends StatefulWidget {
  final ZyraHelpEntry entry;
  final ZyraTelemetrySurface telemetrySurface;
  final bool recordTelemetry;
  final bool sourceCopy;
  final bool Function()? canAct;
  final VoidCallback? onUnavailable;

  const _HelpTile({
    super.key,
    required this.entry,
    required this.telemetrySurface,
    this.recordTelemetry = true,
    this.sourceCopy = false,
    this.canAct,
    this.onUnavailable,
  });

  @override
  State<_HelpTile> createState() => _HelpTileState();
}

class _HelpTileState extends State<_HelpTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final question = widget.sourceCopy
        ? zyraAppCopy(context, widget.entry.question)
        : widget.entry.question;
    final answer = widget.sourceCopy
        ? zyraAppCopy(context, widget.entry.answer)
        : widget.entry.answer;
    final questionStyle = ZyraText.body(size: 14, color: ZyraColors.foreground);
    final answerStyle = ZyraText.mainText();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      // ADDED 2026-08-01 (Fable's review): the collapse state was invisible
      // to VoiceOver — a screen-reader user got the question text with no
      // indication it could expand, or that it had. This screen is exactly
      // where a blind user is most likely to be when they are already stuck.
      child: Semantics(
        button: true,
        expanded: _open,
        label: question,
        child: GestureDetector(
          onTap: ZyraTapFeedback.onTap(context, () {
            if (!mounted) return;
            if (widget.canAct?.call() == false) {
              widget.onUnavailable?.call();
              return;
            }
            final opening = !_open;
            setState(() => _open = opening);
            if (opening && widget.recordTelemetry) {
              ZyraProductTelemetry.instance.record(
                feature: ZyraTelemetryFeature.support,
                name: ZyraTelemetryEventName.completed,
                action: ZyraTelemetryAction.supportAnswer,
                surface: widget.telemetrySurface,
              );
            }
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
            decoration: BoxDecoration(
              color: ZyraColors.cardSurface,
              borderRadius: BorderRadius.circular(ZyraCardMetrics.tileRadius),
              border: Border.all(color: ZyraColors.surfaceBorder),
              boxShadow: ZyraColors.cardShadows,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        question,
                        style: widget.sourceCopy
                            ? zyraAppReadingStyle(
                                context,
                                questionStyle,
                                text: question,
                              )
                            : questionStyle,
                      ),
                    ),
                    SizedBox(width: 10),
                    AnimatedRotation(
                      turns: _open ? 0.5 : 0,
                      duration: const Duration(milliseconds: 180),
                      child: Icon(
                        Icons.expand_more,
                        size: 20,
                        color: ZyraColors.ink(0.38),
                      ),
                    ),
                  ],
                ),
                if (_open) ...[
                  SizedBox(height: 10),
                  Text(
                    answer,
                    style: widget.sourceCopy
                        ? zyraAppReadingStyle(
                            context,
                            answerStyle,
                            text: answer,
                          )
                        : answerStyle,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  final String query;
  final bool contactAvailable;
  final bool sourceCopy;
  const _NoResults({
    required this.query,
    this.contactAvailable = true,
    this.sourceCopy = false,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 28),
    child: ZyraEmptyState(
      icon: Icons.search_off_outlined,
      sourceCopy: sourceCopy,
      title: sourceCopy
          ? ZyraPlannedCopy.k85d8e83432d4
          : 'Nothing matched "$query"',
      titleArguments: sourceCopy ? {'0': query} : const {},
      message: contactAvailable
          ? ZyraPlannedCopy.kc3237446956e
          : 'Try a different word.',
    ),
  );
}

/// Last resort, at the bottom. There is genuinely no ticketing system yet
/// and the screen says so — an honest "email us" beats a Contact Us form
/// that goes nowhere.
class _ContactCard extends StatelessWidget {
  final ZyraTelemetrySurface telemetrySurface;

  final bool showAccount;
  final bool sourceCopy;

  const _ContactCard({
    required this.telemetrySurface,
    required this.showAccount,
    this.sourceCopy = false,
  });

  Future<void> _emailSupport(BuildContext context) async {
    ZyraProductTelemetry.instance.record(
      feature: ZyraTelemetryFeature.support,
      name: ZyraTelemetryEventName.started,
      action: ZyraTelemetryAction.supportEmail,
      surface: telemetrySurface,
    );
    try {
      final opened = await launchUrl(
        HelpSupportScreen.supportMailto,
        mode: LaunchMode.externalApplication,
      );
      if (opened) {
        ZyraProductTelemetry.instance.record(
          feature: ZyraTelemetryFeature.support,
          name: ZyraTelemetryEventName.completed,
          action: ZyraTelemetryAction.supportEmail,
          surface: telemetrySurface,
        );
        return;
      }
    } catch (_) {}
    ZyraProductTelemetry.instance.record(
      feature: ZyraTelemetryFeature.support,
      name: ZyraTelemetryEventName.failed,
      action: ZyraTelemetryAction.supportEmail,
      surface: telemetrySurface,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: sourceCopy
            ? ZyraAppText(
                ZyraPlannedCopy.kea2278866f9b,
                arguments: {'0': HelpSupportScreen.supportEmail},
              )
            : const Text(
                'No email app opened. Email support@zyraconnect.app directly.',
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = showAccount ? ZyraAuth.currentUser?.email : null;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ZyraColors.cardSurface,
        border: Border.all(color: ZyraColors.surfaceBorder),
        borderRadius: BorderRadius.circular(16),
        boxShadow: ZyraColors.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sourceCopy
              ? ZyraAppText(
                  ZyraPlannedCopy.kf21b7e649936,
                  style: ZyraText.mainText(color: ZyraColors.foreground),
                )
              : Text(
                  'Still need us?',
                  style: ZyraText.mainText(color: ZyraColors.foreground),
                ),
          SizedBox(height: 6),
          sourceCopy
              ? ZyraAppText(
                  ZyraPlannedCopy.k2d1c966cc685,
                  style: ZyraText.subtext(size: 13),
                )
              : Text(
                  'Contact support by email. This opens your email app; no message '
                  'is sent until you send it there. Support is not an emergency service.',
                  style: ZyraText.subtext(size: 13),
                ),
          SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              key: const ValueKey('help-support-email-action'),
              onPressed: ZyraTapFeedback.onTap(
                context,
                () => _emailSupport(context),
              ),
              style: TextButton.styleFrom(
                alignment: AlignmentDirectional.centerStart,
                padding: EdgeInsets.zero,
              ),
              icon: Icon(
                Icons.mail_outline_rounded,
                size: 18,
                color: ZyraColors.ink(0.72),
              ),
              label: Text(
                HelpSupportScreen.supportEmail,
                textDirection: TextDirection.ltr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ZyraText.body(
                  size: 14,
                  color: ZyraColors.foreground,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          if (email != null) ...[
            SizedBox(height: 14),
            Divider(color: ZyraColors.divider, height: 1),
            SizedBox(height: 12),
            Text.rich(
              key: const ValueKey('help-support-signed-in-line'),
              TextSpan(
                children: [
                  TextSpan(text: 'Signed in as  ', style: ZyraText.helper()),
                  TextSpan(
                    text: email,
                    style: ZyraText.body(
                      size: 13,
                      color: ZyraColors.foreground,
                    ),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
