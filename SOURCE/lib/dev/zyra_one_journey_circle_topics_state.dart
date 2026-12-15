part of 'zyra_planned_family_messaging_screens.dart';

/// LOCK 20 uses the retained Circle transcript, sending path, caller authority
/// and exact Journey/discussion references. No live capability is added here.
extension _CircleTopicsState on _ZyraGuardianCircleScreenState {
  bool get _validTopicsMetadata {
    final data = _previewData, topics = _topics;
    if (data == null || topics == null || !widget.preview) return false;
    final ids = data.participants.map((p) => p.userId).toSet();
    final guardianIds = {
      for (final participant in data.participants)
        if (participant.memberRole == 'guardian') participant.userId,
    };
    return topics.oneParticipantIds.every(guardianIds.contains) &&
        topics.oneParticipantIds
            .intersection(topics.readOnlyParticipantIds)
            .isEmpty &&
        topics.readOnlyParticipantIds.every(ids.contains) &&
        !topics.readOnlyParticipantIds.contains(data.seekerId) &&
        topics.guardianBasic ==
            (!widget.viewerIsSeeker &&
                topics.readOnlyParticipantIds.contains(data.senderId)) &&
        topics.tiles.map((t) => t.id).toSet().length == topics.tiles.length &&
        topics.tiles.every(
          (tile) => [
            ...data.contexts.map(
              (c) => (data.currentChatId(c.referenceId), c.firstName),
            ),
            ..._pastTopics.map((t) => (t.id, t.firstName)),
          ].contains((tile.id, tile.name)),
        );
  }

  VoidCallback _bindTopics(BuildContext context, VoidCallback action) {
    final epoch = _topicsEpoch, thread = _threadId, send = _sendRequest;
    var revoked = false;
    bool current() {
      if (revoked) return false;
      final fresh =
          _topicsEnabled &&
          _canActOnCircleRoute &&
          epoch == _topicsEpoch &&
          thread == _threadId &&
          send == _sendRequest &&
          _topicsSheet == null;
      if (!fresh) revoked = true;
      return fresh;
    }

    final feedback = ZyraTapFeedback.onTap(context, action, canAct: current);
    return () {
      if (current()) feedback?.call();
    };
  }

  ZyraCircleDiscussionArchive? _topicsArchiveFor(
    ZyraCircleDiscussionTopic topic,
  ) {
    if (!_topicsEnabled ||
        !_authority.isCurrent ||
        !_callerCurrent ||
        !topic.isPast ||
        !_includesDiscussionTopic(topic)) {
      return null;
    }
    try {
      final archive = _discussionArchiveResolver?.call(topic);
      if (archive == null ||
          archive.topicId != topic.id ||
          archive.firstName != topic.firstName ||
          archive.sharedSummaryLabel != topic.sharedSummaryLabel ||
          archive.endedOn != topic.endedOn ||
          archive.startedOn.isAfter(archive.endedOn)) {
        return null;
      }
      return archive;
    } catch (_) {
      return null;
    }
  }

  String _topicFor(ZyraFamilyMessage message) =>
      _discussionMessageTags[message.id]?.id ?? _previewData!.chatFor(message);

  bool _topicUnread(ZyraFamilyMessage message) =>
      _previewData!.isUnread(message) &&
      !_topicReadIds.contains((message.id, message.senderId));

  bool _topicMuted(String? id) =>
      _topics!.mutedChats.contains(_previewData!.muteKey(id)) ||
      (id == _previewData.mainChatId &&
          _topics.mutedChats.contains(
            _previewData.muteKey(ZyraCircleDiscussionTopic.general.id),
          ));

  void _readTopics({bool preserveDivider = false}) {
    if (_topicsPast && _topicsSelection == null || _selectedPastUnavailable) {
      _topicUnreadDivider = null;
      return;
    }
    final id = _topicsSelection?.id ?? _previewData!.mainChatId;
    final read =
        _messages.where((m) => _topicFor(m) == id && _topicUnread(m)).toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    if (!preserveDivider || _topicUnreadDivider == null) {
      final first = read.firstOrNull;
      _topicUnreadDivider = first == null
          ? null
          : (messageId: first.id, senderId: first.senderId);
    }
    if (read.isEmpty) return;
    _topicReadIds.addAll(read.map((message) => (message.id, message.senderId)));
    _topics!.onRead?.call(id, read);
  }

  void _setTopicsMessageTags(ZyraGuardianCirclePreviewData data) {
    final tags = {..._topics!.messageTopics, ...data.messageTopics};
    for (final message in data.messages) {
      final tag = tags[message.id];
      // Existing About labels remain display metadata and grant no tab.
      if (tag != null &&
          tag.id.isNotEmpty &&
          tag.id.length <= 200 &&
          tag.firstName.trim().isNotEmpty &&
          tag.firstName.length <= 80 &&
          !tag.isGeneral &&
          (!tag.isPast || tag.endedOn != null)) {
        _discussionMessageTags[message.id] = tag;
      }
    }
  }

  void _refreshTopicsMessages() {
    if (!_topicsEnabled || !_canInteract) return;
    final data = _topics!.arrivals?.value;
    final original = _previewData!;
    if (data == null ||
        data.senderId != original.senderId ||
        !data.validFor(
          original.seekerId,
          viewerIsSeeker: widget.viewerIsSeeker,
        ) ||
        data.contexts.length != original.contexts.length ||
        !data.contexts.every(original.includesContext)) {
      return;
    }
    final routeVisible = _canActOnCircleRoute && _topicsSheet == null;
    _topicsChange(() {
      final local = _messages
          .where((m) => !_topicsSourceIds.contains(m.id))
          .toList();
      _discussionMessageTags.removeWhere(
        (id, _) => _topicsSourceIds.contains(id),
      );
      _topicsSourceIds = data.messages.map((m) => m.id).toSet();
      _setTopicsMessageTags(data);
      _messages = [
        ...data.messages,
        ...local.where((m) => !_topicsSourceIds.contains(m.id)),
      ];
      final divider = _topicUnreadDivider;
      final chat = _topicsSelection?.id ?? original.mainChatId;
      if (divider != null &&
          !_messages.any(
            (message) =>
                message.id == divider.messageId &&
                message.senderId == divider.senderId &&
                !message.lifecycle &&
                _topicFor(message) == chat,
          )) {
        _topicUnreadDivider = null;
      }
      if (routeVisible) {
        _readTopics(preserveDivider: true);
        _topicsLaidOut = false;
      }
    });
  }

  ZyraCircleTopicTile _topicsTile(
    ZyraCircleDiscussionTopic topic,
    ZyraCircleChatListEntry entry, {
    ZyraCircleDiscussionArchive? archive,
  }) {
    final detail = _topics!.tiles.where((t) => t.id == topic.id).firstOrNull;
    return ZyraCircleTopicTile(
      id: topic.id,
      name: topic.firstName,
      journeyReferenceId: detail?.journeyReferenceId,
      stage: detail?.stage,
      stageCopy: detail?.stageCopy,
      photo: widget.viewerIsSeeker || !topic.isPast ? detail?.photo : null,
      startedOn: archive?.startedOn,
      endedOn: archive?.endedOn,
      sharedLabel: archive?.sharedSummaryLabel?.split(' · ').first,
      unread: entry.unreadCount,
      muted: entry.muted,
    );
  }

  void _selectTopics(String? id, {bool past = false}) {
    if (!_canActOnCircleRoute || _topicsSheet != null) return;
    final options = past ? _pastTopics : _currentTopics;
    final selected = id == null
        ? null
        : options.where((t) => t.id == id).firstOrNull;
    if (id != null && selected == null) return;
    if (selected?.isPast == true && _topicsArchiveFor(selected!) == null) {
      return;
    }
    _topicsChange(() {
      _topicsSelection = selected;
      _topicsPast = past;
      _readTopics();
      _topicPickRequest++;
      _messageReferenceEpoch++;
      _topicsEpoch++;
      _topicsLaidOut = false;
    });
  }

  void _topicsNewest() {
    if (_topicsLaidOut || _loading) return;
    _topicsLaidOut = true;
    final epoch = _topicsEpoch, thread = _threadId;
    final pastList = _topicsPast && _topicsSelection == null;
    void reveal(int remaining) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_canActOnCircleRoute ||
            epoch != _topicsEpoch ||
            thread != _threadId ||
            !_topicMessageScroll.hasClients) {
          return;
        }
        final position = _topicMessageScroll.position;
        position.jumpTo(
          pastList ? position.minScrollExtent : position.maxScrollExtent,
        );
        if (!pastList && remaining > 0) reveal(remaining - 1);
      });
    }

    reveal(3);
  }

  Widget _buildTopics(BuildContext context) {
    final data = _previewData!, topics = _topics!;
    final routeCurrent = ModalRoute.of(context)?.isCurrent ?? false;
    if (_topicsRouteCurrent != null &&
        _topicsRouteCurrent != routeCurrent &&
        _topicsSheet == null) {
      _topicsEpoch++;
    }
    if (routeCurrent &&
        _topicsRouteCurrent == false &&
        _topicsSheet == null &&
        _canInteract) {
      final epoch = _topicsEpoch;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            epoch == _topicsEpoch &&
            _canActOnCircleRoute &&
            _topicsSheet == null) {
          _topicsChange(() => _readTopics(preserveDivider: true));
        }
      });
    }
    _topicsRouteCurrent = routeCurrent;
    _topicsNewest();
    final selected = _topicsSelection;
    final currentTopics = _currentTopics;
    final pastArchives = {
      for (final topic in _pastTopics) topic.id: ?_topicsArchiveFor(topic),
    };
    final pastTopics = _pastTopics.where(
      (topic) => pastArchives.containsKey(topic.id),
    );
    final entries = data.listChats(
      admittedTopics: [...currentTopics, ...pastTopics],
      messages: _messages,
      chatFor: _topicFor,
      isUnread: _topicUnread,
      isMuted: _topicMuted,
    );
    final main = entries[data.mainChatId]!;
    final messages = <ZyraCircleTopicMessage>[];
    for (final message in _messages) {
      final chat = _topicFor(message);
      if (selected == null || chat == selected.id) {
        messages.add(
          ZyraCircleTopicMessage(
            message: message,
            senderRoleCopyKey: topics.senderRoleCopyKey?.call(message),
            introduction: topics.introductionAttachment?.call(
              context,
              message.id,
            ),
            about:
                _discussionMessageTags[message.id]?.firstName ??
                message.context?.firstName,
          ),
        );
      }
    }
    final past =
        [
          for (final topic in pastTopics)
            _topicsTile(
              topic,
              entries[topic.id]!,
              archive: pastArchives[topic.id],
            ),
        ]..sort((a, b) {
          final aUnread = !a.muted && a.unread > 0;
          final bUnread = !b.muted && b.unread > 0;
          if (aUnread != bUnread) return aUnread ? -1 : 1;
          if (aUnread) {
            final time = entries[b.id]!.lastMessageAt!.compareTo(
              entries[a.id]!.lastMessageAt!,
            );
            if (time != 0) return time;
          }
          final end = b.endedOn!.compareTo(a.endedOn!);
          return end == 0 ? a.id.compareTo(b.id) : end;
        });
    return _withBackReturn(
      context,
      ZyraGuardianPreviewRouteBoundary(
        authority: _authority,
        child: Scaffold(
          resizeToAvoidBottomInset: true,
          body: Container(
            decoration: ZyraAppGoldDecoration(
              gradient: ZyraColors.genderGradient(AppState.instance.gender),
            ),
            child: SafeArea(
              bottom: false,
              child: ZyraCircleTopicsPresentation(
                sourceCopy: widget.preview,
                viewerIsSeeker: widget.viewerIsSeeker,
                guardianBasic: topics.guardianBasic,
                senderId: data.senderId,
                seekerName: widget.seekerFirstName,
                participantIds: data.participants.map((p) => p.userId).toSet(),
                loading: _loading,
                available: _available,
                pastSelected: _topicsPast,
                showPast: topics.hasPastJourneys || past.isNotEmpty,
                pastShared: topics.pastShared,
                mainUnread: main.unreadCount,
                mainMuted: main.muted,
                unreadDividerId: _topicUnreadDivider?.messageId,
                canSendNow: () =>
                    _canSend &&
                    !_sending &&
                    !(_topicsPast && _topicsSelection == null),
                canCompose:
                    _canPresentComposer && !(_topicsPast && selected == null),
                current: currentTopics
                    .map((topic) => _topicsTile(topic, entries[topic.id]!))
                    .toList(),
                past: past,
                selected: selected == null || !entries.containsKey(selected.id)
                    ? null
                    : _topicsTile(
                        selected,
                        entries[selected.id]!,
                        archive: selected.isPast
                            ? _topicsArchiveFor(selected)
                            : null,
                      ),
                messages: messages,
                memberTextBuilder: !widget.preview
                    ? null
                    : (message) {
                        final epoch = _topicsEpoch,
                            thread = _threadId,
                            send = _sendRequest;
                        final selection = _topicsSelection, past = _topicsPast;
                        bool current() =>
                            mounted &&
                            _topicsEnabled &&
                            _canActOnCircleRoute &&
                            epoch == _topicsEpoch &&
                            thread == _threadId &&
                            send == _sendRequest &&
                            selection == _topicsSelection &&
                            past == _topicsPast &&
                            _topicsSheet == null &&
                            _messages.any(
                              (original) => identical(original, message),
                            );
                        return ZyraMemberText(
                          original: message.body,
                          style: ZyraText.mainText(),
                          identity: (
                            epoch,
                            thread,
                            send,
                            selection,
                            past,
                            message.id,
                          ),
                          scope: ZyraLanguageScope.previewOf(context),
                          canTranslate: current,
                        );
                      },
                now: _topicsNow,
                scrollController: _topicMessageScroll,
                composer: _composer,
                sending: _sending,
                bind: _bindTopics,
                onMenu: _showTopicsMenu,
                onSend: () {
                  _topicsLaidOut = false;
                  _send();
                },
                onAll: () => _selectTopics(null),
                onPast: () => _selectTopics(null, past: true),
                onAllPast: () => _selectTopics(null, past: true),
                onTopic: (id) =>
                    _selectTopics(id, past: _pastTopics.any((t) => t.id == id)),
                onViewJourney: () {
                  final selected = _topicsSelection;
                  final exact = data.contexts
                      .where(
                        (c) =>
                            data.currentChatId(c.referenceId) == selected?.id &&
                            c.firstName == selected?.firstName,
                      )
                      .firstOrNull;
                  if (exact != null && _canActOnCircleRoute) {
                    widget.onOpenContext?.call(exact);
                  }
                },
                onMembership: () {
                  if (!widget.viewerIsSeeker && _canActOnCircleRoute) {
                    topics.onMembership();
                  }
                },
                onRetry: _load,
                onReport: (message) {
                  if (message.senderId != null &&
                      message.senderId != _currentSenderId &&
                      _messages.any((m) => identical(m, message))) {
                    _report(message);
                  }
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _toggleTopicsMute(
    String? id,
    String chat,
    VoidCallback clearToast, {
    ZyraSourceCopy? chatCopy,
  }) {
    final key = _previewData!.muteKey(id);
    final muted = !_topicMuted(id);
    if (muted) {
      _topics!.mutedChats.add(key);
    } else {
      _topics!.mutedChats.remove(key);
      if (id == _previewData.mainChatId) {
        _topics.mutedChats.remove(
          _previewData.muteKey(ZyraCircleDiscussionTopic.general.id),
        );
      }
    }
    _topics.onMuteChanged?.call();
    _topicsToastTimer?.cancel();
    _topicsToast = muted
        ? '$chat muted — no alerts, messages still arrive.'
        : '$chat unmuted.';
    _topicsToastCopy = ZyraSourceCopy.capture(
      muted ? '{0} muted — no alerts, messages still arrive.' : '{0} unmuted.',
      arguments: {'0': chatCopy ?? chat},
    );
    _topicsToastTimer = Timer(const Duration(milliseconds: 1700), clearToast);
  }

  Future<void> _showTopicsMenu() async {
    if (!_canActOnCircleRoute || _topicsSheet != null) return;
    final lease = Object(), epoch = _topicsEpoch;
    final selection = _topicsSelection;
    if (_selectedPastUnavailable) return;
    final chatId =
        selection?.id ?? (_topicsPast ? null : _previewData!.mainChatId);
    final chatName = selection == null
        ? 'Main chat'
        : '${selection.firstName}’s chat';
    _topicsSheet = lease;
    BuildContext? owned;
    var revision = 0;
    bool current() =>
        mounted &&
        _canInteract &&
        _topicsEpoch == epoch &&
        !_selectedPastUnavailable &&
        identical(_topicsSheet, lease) &&
        owned?.mounted == true &&
        ModalRoute.of(owned!)?.isCurrent == true;
    String? result;
    try {
      result = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: const Color(0xFFF7F2EA),
        barrierColor: const Color(0xFF1E1610).withValues(alpha: .38),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        builder: zyraLanguageRouteBuilder(context, (sheetContext) {
          owned = sheetContext;
          return _guardRoute(
            sheetContext,
            StatefulBuilder(
              builder: (context, update) {
                VoidCallback bind(BuildContext context, VoidCallback action) {
                  final render = revision;
                  bool fresh() => current() && render == revision;
                  final feedback = ZyraTapFeedback.onTap(
                    context,
                    action,
                    canAct: fresh,
                  );
                  return () {
                    if (fresh()) feedback?.call();
                  };
                }

                void toggle(
                  String? id,
                  String name, {
                  ZyraSourceCopy? nameCopy,
                }) {
                  if (!current()) return;
                  _topicsChange(
                    () => _toggleTopicsMute(id, name, () {
                      if (current()) update(() => _topicsToast = null);
                    }, chatCopy: nameCopy),
                  );
                  update(() => revision++);
                }

                return _CircleTopicsMenu(
                  participants: _previewData!.participants,
                  seekerAvatar: _seekerAvatar,
                  readOnly: _topics!.readOnlyParticipantIds,
                  oneParticipantIds: _topics.oneParticipantIds,
                  viewerIsSeeker: widget.viewerIsSeeker,
                  muted: _topicMuted(null),
                  chatMuted: chatId != null && _topicMuted(chatId),
                  chatLabel: chatId == null
                      ? null
                      : selection == null
                      ? 'the Main chat'
                      : chatName,
                  chatLabelCopy: selection == null
                      ? const ZyraSourceCopy('the Main chat')
                      : ZyraSourceCopy.capture(
                          '{0}’s chat',
                          arguments: {'0': selection.firstName},
                        ),
                  toast: _topicsToast,
                  toastCopy: _topicsToastCopy,
                  bind: bind,
                  onDone: () => Navigator.of(sheetContext).pop(),
                  onMute: () => toggle(
                    null,
                    'Circle',
                    nameCopy: const ZyraSourceCopy('Circle'),
                  ),
                  onMuteChat: () => toggle(
                    chatId,
                    chatName,
                    nameCopy: selection == null
                        ? const ZyraSourceCopy('Main chat')
                        : ZyraSourceCopy.capture(
                            '{0}’s chat',
                            arguments: {'0': selection.firstName},
                          ),
                  ),
                  onReport: () => Navigator.of(sheetContext).pop('report'),
                  onManage: () => Navigator.of(sheetContext).pop('manage'),
                  onBasic: (id) => Navigator.of(sheetContext).pop('basic:$id'),
                );
              },
            ),
          );
        }),
      );
    } finally {
      _topicsToastTimer?.cancel();
      _topicsToast = null;
      if (identical(_topicsSheet, lease)) _topicsSheet = null;
      _topicsEpoch++;
    }
    if (!_canActOnCircleRoute) return;
    _topicsChange(() => _readTopics(preserveDivider: true));
    if (result == 'report') {
      _notice('Press and hold a message, then choose Report.');
    }
    if (result == 'manage' && widget.viewerIsSeeker) {
      _topics!.onManageGuardians();
    }
    if (result?.startsWith('basic:') == true && widget.viewerIsSeeker) {
      final id = result!.substring(6);
      final person = _previewData!.participants
          .where(
            (p) =>
                p.userId == id &&
                p.memberRole == 'guardian' &&
                _topics!.readOnlyParticipantIds.contains(id),
          )
          .firstOrNull;
      if (person != null) await _showTopicsFamily(person);
    }
  }

  Future<void> _showTopicsFamily(ZyraFamilyCircleParticipant person) async {
    if (!_canActOnCircleRoute || _topicsSheet != null) return;
    final lease = Object(), epoch = _topicsEpoch;
    _topicsSheet = lease;
    BuildContext? owned;
    bool retainLegal() =>
        mounted &&
        _canInteract &&
        epoch == _topicsEpoch &&
        identical(_topicsSheet, lease) &&
        owned?.mounted == true;
    bool current() => retainLegal() && ModalRoute.of(owned!)?.isCurrent == true;
    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        barrierColor: const Color(0xFF1E1610).withValues(alpha: .38),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        builder: zyraLanguageRouteBuilder(context, (context) {
          owned = context;
          return _guardRoute(
            context,
            ZyraGuardianFamilySheet(
              guardianName: person.firstName,
              canAct: current,
              canRetainLegal: retainLegal,
              invited: _familyInvites.contains(person.userId),
              onInvite: () {
                if (current()) _familyInvites.add(person.userId);
              },
              onCancelInvite: () {
                if (current()) _familyInvites.remove(person.userId);
              },
              onClose: () {
                if (current()) Navigator.of(context).pop();
              },
            ),
          );
        }),
      );
    } finally {
      if (identical(_topicsSheet, lease)) _topicsSheet = null;
      _topicsEpoch++;
    }
    if (_canActOnCircleRoute) {
      _topicsChange(() => _readTopics(preserveDivider: true));
    }
  }
}

class _CircleTopicsMenu extends StatelessWidget {
  const _CircleTopicsMenu({
    required this.participants,
    required this.seekerAvatar,
    required this.readOnly,
    required this.oneParticipantIds,
    required this.viewerIsSeeker,
    required this.muted,
    required this.chatMuted,
    required this.chatLabel,
    required this.toast,
    this.toastCopy,
    this.chatLabelCopy,
    required this.onMuteChat,
    required this.bind,
    required this.onDone,
    required this.onMute,
    required this.onReport,
    required this.onManage,
    required this.onBasic,
  });
  final List<ZyraFamilyCircleParticipant> participants;
  final Widget Function(double size) seekerAvatar;
  final Set<String> readOnly, oneParticipantIds;
  final bool viewerIsSeeker, muted, chatMuted;
  final String? chatLabel, toast;
  final ZyraSourceCopy? chatLabelCopy, toastCopy;
  final VoidCallback Function(BuildContext, VoidCallback) bind;
  final VoidCallback onDone, onMute, onMuteChat, onReport, onManage;
  final ValueChanged<String> onBasic;
  @override
  Widget build(BuildContext context) {
    Widget avatar(ZyraFamilyCircleParticipant person, double size) {
      if (person.memberRole != 'guardian') {
        return DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFE8C98A).withValues(alpha: .75),
                spreadRadius: size < 60 ? 1 : 2,
              ),
            ],
          ),
          child: seekerAvatar(size),
        );
      }
      return DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            if (person.isMainGuardian)
              BoxShadow(
                color: const Color(0xFFA9792E).withValues(alpha: .75),
                spreadRadius: 2,
              ),
          ],
        ),
        child: ZyraGoldRingMonogram(
          name: person.firstName,
          guardianOne: oneParticipantIds.contains(person.userId),
          showRing: false,
          ringColor: const Color(0xFFA9792E).withValues(alpha: .75),
          size: size,
          fontSize: (size * .38).roundToDouble(),
          weight: FontWeight.w300,
          initialColor: Colors.white,
          gradient: LinearGradient(
            begin: Alignment(-.3420201433, -.9396926208),
            end: Alignment(.3420201433, .9396926208),
            colors: [
              person.firstName == 'Ibrahim'
                  ? const Color(0xFF6B7A6A)
                  : const Color(0xFF8A7660),
              const Color(0xFF3E3328),
            ],
          ),
        ),
      );
    }

    Widget action(
      String label,
      String semantics,
      IconData icon,
      VoidCallback callback,
      String key, {
      bool selected = false,
      ZyraSourceCopy? semanticsCopy,
    }) {
      final activate = bind(context, callback);
      return Semantics(
        label: (semanticsCopy ?? ZyraSourceCopy(semantics)).display(context),
        button: true,
        selected: selected,
        excludeSemantics: true,
        onTap: activate,
        child: InkWell(
          key: ValueKey(key),
          onTap: activate,
          borderRadius: BorderRadius.circular(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? const Color(0xFFA9792E).withValues(alpha: .14)
                      : const Color(0xFFFBF7F0),
                  border: Border.all(
                    color: const Color(
                      0xFFA9792E,
                    ).withValues(alpha: selected ? .7 : .35),
                  ),
                ),
                child: Icon(icon, size: 22, color: const Color(0xFFA9792E)),
              ),
              const SizedBox(height: 6),
              ZyraAppText(
                label,
                textAlign: TextAlign.center,
                style: ZyraText.detail(
                  color: ZyraColors.espresso,
                ).copyWith(height: 1.2),
              ),
            ],
          ),
        ),
      );
    }

    final actions = [
      if (chatLabel case final label?)
        action(
          chatMuted ? 'Unmute chat' : 'Mute chat',
          chatMuted ? 'Unmute $label' : 'Mute $label',
          Icons.notifications_off,
          onMuteChat,
          'circle_topics_mute_chat',
          selected: chatMuted,
          semanticsCopy: ZyraSourceCopy.capture(
            chatMuted ? 'Unmute {0}' : 'Mute {0}',
            arguments: {'0': chatLabelCopy ?? label},
          ),
        ),
      action(
        muted ? 'Unmute Circle' : 'Mute Circle',
        muted ? 'Unmute the whole Circle' : 'Mute the whole Circle',
        Icons.notifications_off,
        onMute,
        'circle_topics_mute',
        selected: muted,
      ),
      action(
        'Report',
        'Report a message',
        Icons.flag_outlined,
        onReport,
        'circle_topics_report',
      ),
      if (viewerIsSeeker)
        action(
          'Guardians',
          'Manage your Guardians',
          Icons.groups_outlined,
          onManage,
          'circle_topics_manage',
        ),
    ];
    Widget member(ZyraFamilyCircleParticipant person, int index) {
      final readsOnly = readOnly.contains(person.userId);
      final manageable =
          viewerIsSeeker && person.memberRole == 'guardian' && readsOnly;
      return InkWell(
        key: ValueKey('circle_topics_member_${person.userId}'),
        onTap: manageable ? bind(context, () => onBasic(person.userId)) : null,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            border: index == 0
                ? null
                : Border(
                    top: BorderSide(
                      color: const Color(0xFF3E2E1E).withValues(alpha: .08),
                    ),
                  ),
          ),
          child: Row(
            children: [
              avatar(person, 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (person.isCurrentUser)
                      ZyraAppText('You', style: ZyraText.mainText())
                    else
                      Text(
                        person.firstName,
                        textDirection: zyraOriginalTextDirection(
                          context,
                          person.firstName,
                        ),
                        style: ZyraText.mainText(),
                      ),
                    const SizedBox(height: 2),
                    ZyraAppText(
                      person.memberRole == 'seeker'
                          ? 'SEEKER'
                          : person.isMainGuardian
                          ? 'MAIN GUARDIAN'
                          : 'ADDITIONAL GUARDIAN',
                      style: ZyraText.label(
                        color: person.isMainGuardian
                            ? const Color(0xFF845F24)
                            : const Color(0xFF6E6257),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: readsOnly
                        ? const Color(0xFF3E2E1E).withValues(alpha: .18)
                        : const Color(0xFFA9792E).withValues(alpha: .5),
                  ),
                ),
                child: ZyraAppText(
                  readsOnly ? 'Reads only' : 'Writes',
                  style: ZyraText.helper(
                    color: readsOnly
                        ? const Color(0xFF6E6257)
                        : const Color(0xFF845F24),
                  ),
                ),
              ),
              if (manageable) ...[
                const SizedBox(width: 12),
                Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: const Color(0xFF3E2E1E).withValues(alpha: .3),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final menu = SingleChildScrollView(
      key: const ValueKey('circle_topics_options_scroll'),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFF3E2E1E).withValues(alpha: .18),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = participants.isEmpty
                  ? 0.0
                  : 58.0 + (participants.length - 1) * 44;
              return Center(
                child: SizedBox(
                  width: width.clamp(0.0, constraints.maxWidth),
                  height: 64,
                  child: SingleChildScrollView(
                    key: const ValueKey('circle_topics_avatar_viewport'),
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: SizedBox(
                      key: const ValueKey('circle_topics_avatar_stack'),
                      width: participants.isEmpty
                          ? 0
                          : 58 + (participants.length - 1) * 44,
                      height: 58,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          for (var i = 0; i < participants.length; i++)
                            PositionedDirectional(
                              start: i * 44,
                              child: DecoratedBox(
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0xFFF7F2EA),
                                      spreadRadius: 3,
                                    ),
                                  ],
                                ),
                                child: avatar(participants[i], 58),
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
          const SizedBox(height: 10),
          ZyraAppText(
            ZyraPlannedCopy.keaa684fa0ebf,
            style: ZyraText.smallTitle(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          ZyraAppText(
            ZyraPlannedCopy.kdfcd41ae4cf8,
            arguments: {"0": zyraAppArgument(context, participants.length)},
            style: ZyraText.helper(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final minWidth = MediaQuery.textScalerOf(context).scale(66);
              final columns = (constraints.maxWidth / (minWidth + 6))
                  .floor()
                  .clamp(1, actions.length);
              final width =
                  (constraints.maxWidth - (columns - 1) * 6) / columns;
              return Wrap(
                spacing: 6,
                runSpacing: 12,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  for (final child in actions)
                    SizedBox(width: width, child: child),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          Container(
            key: const ValueKey('circle_topics_members_card'),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF5EC).withValues(alpha: .85),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3E2E1E).withValues(alpha: .06),
                  offset: const Offset(0, 4),
                  blurRadius: 14,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < participants.length; i++)
                  member(participants[i], i),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const ValueKey('circle_topics_done'),
              onPressed: bind(context, onDone),
              style: ZyraButtonStyle.main(
                FilledButton.styleFrom(
                  backgroundColor: ZyraColors.ivoryTop,
                  foregroundColor: ZyraColors.foreground,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
              child: ZyraAppText(
                ZyraPlannedCopy.k11a6767d5674,
                style: ZyraText.button(size: 14),
              ),
            ),
          ),
        ],
      ),
    );
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        menu,
        if (toast case final text?)
          Positioned(
            left: 20,
            right: 20,
            top: -62,
            child: IgnorePointer(
              child: Semantics(
                liveRegion: true,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFF2B2420).withValues(alpha: .94),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: ZyraColors.surfaceBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Text(
                      toastCopy?.display(context) ?? text,
                      textAlign: TextAlign.center,
                      style: zyraAppReadingStyle(
                        context,
                        ZyraText.mainText(color: const Color(0xFFFFFFFE)),
                        text: toastCopy?.display(context) ?? text,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
