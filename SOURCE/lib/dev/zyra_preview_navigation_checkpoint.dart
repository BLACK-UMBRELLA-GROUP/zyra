// Memory-only presentation data. Never an authorization, persistence or
// member-data adapter; every resumed UI still needs fresh owner admission.
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'zyra_browse_filter.dart';
import 'zyra_limits_preview.dart' show ZyraPreviewBrowseSnapshot;
import 'zyra_subscription_wallet_draft.dart' show ZyraWalletReadiness;
import 'zyra_one_journey_guardian_tabs.dart' show ZyraGuardianTabsSnapshot;
import 'zyra_view_request_draft_model.dart';
import 'zyra_one_journey_inside_state.dart';
import 'zyra_guardian_family_preview.dart';
import 'zyra_guardian_circle_preview.dart';
import '../services/zyra_family_messaging_service.dart' show ZyraFamilyMessage;

class ZyraInsideConversationSnapshot {
  ZyraInsideConversationSnapshot({
    required this.entered,
    required this.seen,
    required Iterable<({String text, bool mine, String time})> messages,
    Iterable<String?> authors = const [],
  }) : messages = List.unmodifiable(messages),
       authors = List.unmodifiable(authors);
  final bool entered, seen;
  final List<String?> authors;
  final List<({String text, bool mine, String time})> messages;
}

/// Measures the first real background departure, not the authorization wait.
/// Inactive-only system sheets do not start the reset interval.
class ZyraPreviewAwayWindow {
  ZyraPreviewAwayWindow({Duration Function()? elapsed}) {
    _elapsed =
        elapsed ??
        (() => Duration(
          microseconds: DateTime.now().toUtc().microsecondsSinceEpoch,
        ));
  }
  static const resetAfter = Duration(minutes: 15);
  late final Duration Function() _elapsed;
  Duration? _backgroundAt;
  bool _finished = true;
  bool _restore = true;

  void inactive() {
    _finished = false;
  }

  void background() {
    _backgroundAt ??= _elapsed();
    _finished = false;
  }

  bool resume() {
    if (_finished) return _restore;
    final start = _backgroundAt;
    final away = start == null ? Duration.zero : _elapsed() - start;
    _restore = !away.isNegative && away < resetAfter;
    _backgroundAt = null;
    _finished = true;
    return _restore;
  }
}

/// A detached fixed-fixture checkpoint. Fictional Journey progress can include
/// answer drafts and messages. No photos/URLs, widgets, controllers, callbacks,
/// pending operations, live member data or real disclosure grants.
class ZyraPreviewNavigationCheckpoint {
  ZyraPreviewNavigationCheckpoint({
    required this.guardian,
    required this.model,
    required this.tab,
    required Iterable<String> pages,
    this.personId,
    this.requestsTab = 0,
    this.myZyraQuickAccessPage,
    int journeyPlaceIndex = 0,
    this.guardianTabs = const ZyraGuardianTabsSnapshot.quiet(),
    this.myZyraLastOpenedRevision = 0,
    this.seekerReadiness = ZyraWalletReadiness.ready,
    Iterable<String> myZyraConsumedFocusTokens = const [],
    Iterable<String> circleReadMessageKeys = const [],
    Iterable<ZyraCirclePreviewMuteKey> circleMuteKeys = const [],
    Iterable<String> circleTabSeenKeys = const [],
    Iterable<String> circleSuppressedAttentionKeys = const [],
    Iterable<String> circleObservedArrivalKeys = const [],
    Map<String, String> circleArrivalChatIds = const {},
    this.circleSentSequence = 0,
    Map<ZyraCirclePreviewMuteKey, List<ZyraFamilyMessage>> circleSentMessages =
        const {},
    int myZyraFocusIndex = 0,
    this.guardianPage = 0,
    this.guardianInvitationCancelled = false,
    this.guardianInvitationClockStart,
    this.networkTab = 0,
    this.guardianJourneyId,
    this.guardianJourneyAttemptRevision,
    this.browseId,
    this.profilesWindow,
    ZyraBrowseFilter browseFilter = const ZyraBrowseFilter(),
    Iterable<String> browseHistory = const [],
    Iterable<String> seenBrowseProfiles = const [],
    this.browseCursor = -1,
    Map<String, int> photoIndices = const {},
    Map<String, int> galleryIndices = const {},
    Map<String, double> positions = const {},
    this.scrollOffset = 0,
    this.mainGuardianId = 'draft-guardian-hassan',
    this.pendingMainGuardianNoticeId,
    Iterable<String> removedGuardians = const [],
    Map<String, bool> guardianHistory = const {},
    Iterable<String> networkSent = const [],
    this.seekerMembership = 'Seeker One',
    this.guardianMembership = 'Guardian One',
    this.guardianFamily,
    this.compatibilityBalance,
    this.compatibilityRevealed = false,
    this.accountDestination,
    this.settingsDetail,
    Map<String, ZyraJourneyInsideSnapshot> insideJourneys = const {},
    Map<String, ZyraInsideConversationSnapshot> insideConversations = const {},
    Iterable<String> guardianJourneyTitleReceipts = const [],
  }) : journeyPlaceIndex = journeyPlaceIndex.clamp(0, 2),
       insideJourneys = Map.unmodifiable(insideJourneys),
       insideConversations = Map.unmodifiable(insideConversations),
       guardianJourneyTitleReceipts = Set.unmodifiable(
         guardianJourneyTitleReceipts,
       ),
       myZyraConsumedFocusTokens = Set.unmodifiable(
         myZyraConsumedFocusTokens.take(64),
       ),
       circleReadMessageKeys = Set.unmodifiable(circleReadMessageKeys),
       circleMuteKeys = Set.unmodifiable(circleMuteKeys),
       circleTabSeenKeys = Set.unmodifiable(circleTabSeenKeys),
       circleSuppressedAttentionKeys = Set.unmodifiable(
         circleSuppressedAttentionKeys,
       ),
       circleObservedArrivalKeys = Set.unmodifiable(circleObservedArrivalKeys),
       circleArrivalChatIds = Map.unmodifiable(circleArrivalChatIds),
       circleSentMessages = Map.unmodifiable(
         circleSentMessages.map(
           (key, messages) =>
               MapEntry(key, List<ZyraFamilyMessage>.unmodifiable(messages)),
         ),
       ),
       myZyraFocusIndex = myZyraFocusIndex < 0 ? 0 : myZyraFocusIndex,
       browseFilter = browseFilter.detached(),
       pages = List.unmodifiable(pages.take(8)),
       browseHistory = List.unmodifiable(browseHistory.take(11)),
       seenBrowseProfiles = Set.unmodifiable(seenBrowseProfiles.take(64)),
       photoIndices = Map.unmodifiable(
         Map.fromEntries(photoIndices.entries.take(64)),
       ),
       galleryIndices = Map.unmodifiable(
         Map.fromEntries(galleryIndices.entries.take(64)),
       ),
       positions = Map.unmodifiable(
         Map.fromEntries(positions.entries.take(64)),
       ),
       removedGuardians = Set.unmodifiable(removedGuardians.take(64)),
       guardianHistory = Map.unmodifiable(
         Map.fromEntries(guardianHistory.entries.take(64)),
       ),
       networkSent = Set.unmodifiable(networkSent.take(64));

  final bool guardian;
  // Detached sample progress only. The host checks role and attempt anew.
  final Map<String, ZyraJourneyInsideSnapshot> insideJourneys;
  final Map<String, ZyraInsideConversationSnapshot> insideConversations;
  // Presentation receipts only. They never admit a Guardian or a Journey.
  final Set<String> guardianJourneyTitleReceipts;
  final ZyraWalletReadiness seekerReadiness;
  final ZyraGuardianTabsSnapshot guardianTabs;
  final ViewRequestDraftSnapshot model;
  final int tab, requestsTab, guardianPage, networkTab;
  // The Founder sample's lifecycle, detached from member invitations.
  final bool guardianInvitationCancelled;
  final DateTime? guardianInvitationClockStart;
  // Detached place position only; never a Journey or route permission.
  final int journeyPlaceIndex;
  // Tab attention is independent of individual received-request reads.
  final int myZyraLastOpenedRevision;
  // Presentation origin only. Never permission to restore a page.
  final String? myZyraQuickAccessPage;
  // Focus consumption is independent of unread requests and tab attention.
  final Set<String> myZyraConsumedFocusTokens;
  // Fixed-fixture read facts only, isolated by Circle and viewer. This is
  // neither Focus consumption nor authority to read a conversation.
  final Set<String> circleReadMessageKeys, circleTabSeenKeys;
  final Set<String> circleSuppressedAttentionKeys;
  final Set<String> circleObservedArrivalKeys;
  final Map<String, String> circleArrivalChatIds;
  final int circleSentSequence;
  final Map<ZyraCirclePreviewMuteKey, List<ZyraFamilyMessage>>
  circleSentMessages;
  final Set<ZyraCirclePreviewMuteKey> circleMuteKeys;
  final int myZyraFocusIndex;
  final List<String> pages, browseHistory;
  // Viewed synthetic IDs only; never an entitlement or source of profiles.
  final Set<String> seenBrowseProfiles;
  final String? personId, guardianJourneyId, browseId;
  final ZyraPreviewBrowseSnapshot? profilesWindow;
  final int? guardianJourneyAttemptRevision;
  final ZyraBrowseFilter browseFilter;
  final int browseCursor;
  // Actual photo ordinals for the standalone full-profile viewer.
  final Map<String, int> photoIndices;
  // Bounded card pages: details at zero, then actual photo ordinals plus one.
  final Map<String, int> galleryIndices;
  final Map<String, double> positions;
  final double scrollOffset;
  final String mainGuardianId, seekerMembership, guardianMembership;
  final ZyraGuardianFamilyPreviewSnapshot? guardianFamily;
  final String? pendingMainGuardianNoticeId;
  final Set<String> removedGuardians, networkSent;
  final Map<String, bool> guardianHistory;
  final int? compatibilityBalance;
  final bool compatibilityRevealed;

  // Detached informational subject IDs only. The fresh shell validates the
  // role and parent chain; these never carry an action, editor or permission.
  final String? accountDestination, settingsDetail;
}

/// Scroll-position storage accepts only finite scalar offsets and primitive
/// PageStorage keys. It never keeps an Element/controller or arbitrary data.
/// Each fresh shell owns a NEW bucket and a NEW guard; only its immutable
/// numeric snapshot may leave the shell.
class ZyraPreviewPositionBucket extends PageStorageBucket {
  ZyraPreviewPositionBucket({
    required this.canWrite,
    required this.onChanged,
    Map<String, double> initial = const {},
  }) {
    for (final entry in initial.entries.take(64)) {
      if (_validKey(entry.key) && _validOffset(entry.value)) {
        _positions[entry.key] = entry.value;
      }
    }
  }
  final bool Function() canWrite;
  final VoidCallback onChanged;
  final _positions = <String, double>{};
  Map<String, double> get snapshot => Map.unmodifiable(_positions);
  static bool _validKey(String key) => key.isNotEmpty && key.length <= 512;
  static bool _validOffset(double value) =>
      value.isFinite && value >= 0 && value <= 1000000;

  String? _key(BuildContext context, Object? identifier) {
    if (identifier != null) {
      return identifier is String && _validKey(identifier)
          ? 'id:$identifier'
          : null;
    }
    final keys = <String>[];
    bool visit(Element element) {
      final key = element.widget.key;
      if (key is PageStorageKey) {
        final value = key.value;
        if (value is! String && value is! int) return false;
        keys.add('${value.runtimeType}:$value');
      }
      return keys.length < 8 && element.widget is! PageStorage;
    }

    visit(context as Element);
    context.visitAncestorElements(visit);
    final key = keys.reversed.join('/');
    return _validKey(key) ? key : null;
  }

  @override
  dynamic readState(BuildContext context, {Object? identifier}) {
    final key = _key(context, identifier);
    return key == null ? null : _positions[key];
  }

  @override
  void writeState(BuildContext context, dynamic data, {Object? identifier}) {
    if (!canWrite() || data is! double || !_validOffset(data)) return;
    final key = _key(context, identifier);
    if (key == null ||
        (_positions.length >= 64 && !_positions.containsKey(key))) {
      return;
    }
    if (_positions[key] == data) return;
    _positions[key] = data;
    onChanged();
  }
}

/// Presentation route epochs cancel stale member actions when a route is covered
/// or returns. They grant no admission, disclosure, or navigation capability.
class ZyraPreviewRouteObserver extends NavigatorObserver with ChangeNotifier {
  int _revision = 0;
  static int _navigationRevision = 0;
  static final _navigationChanges = ValueNotifier(0);
  static bool _notificationScheduled = false;
  bool _disposed = false;

  int get revision => _revision;
  static int get navigationRevision => _navigationRevision;
  static Listenable get navigationChanges => _navigationChanges;

  void _changed() {
    if (_disposed) return;
    _revision++;
    _navigationRevision++;
    // Epochs change synchronously for dispatch denial, but a nested Navigator
    // may attach during build. Never rebuild an ancestor during that layout.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) notifyListeners();
      });
      if (!_notificationScheduled) {
        _notificationScheduled = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _notificationScheduled = false;
          _navigationChanges.value = _navigationRevision;
        });
      }
    } else {
      notifyListeners();
      _navigationChanges.value = _navigationRevision;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _changed();

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _changed();

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _changed();

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _changed();
}
