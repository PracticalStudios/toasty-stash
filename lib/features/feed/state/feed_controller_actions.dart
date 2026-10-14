// The Feed controller's controls (sort, mode, search, filters, settings),
// reactions, card tracking, saving and prune; split out of
// feed_controller.dart by job (B2-10). Same library: the extensions use
// the controller's private state.
part of 'feed_controller.dart';

extension FeedControllerControls on FeedController {
  // ---------------------------------------------------------- controls

  /// Retry after a failure (first page, or the next page).
  Future<void> retry() async {
    if (_inputs == null && _now.phase == FeedPhase.error) {
      final int run = ++_run;
      if (_pipeline == null) _ref.invalidate(feedIndexStoreProvider);
      _emit(_now.copyWith(phase: FeedPhase.starting, clearFailure: true));
      await _start(run);
      return;
    }
    if (_now.items.isEmpty) {
      _emit(_now.copyWith(clearFailure: true));
    }
    await _loadPage();
  }

  /// A scene or gallery deleted elsewhere (its page's ⋯): its cards leave
  /// the list and the item leaves this server's Feed index.
  void _onItemsDeleted(EditEvent e) {
    final bool scene = e.kind == EditEntity.scene;
    if (!scene && e.kind != EditEntity.gallery) return;
    final Set<String> ids = e.ids.isEmpty ? <String>{e.id} : e.ids;
    for (final FeedItem i in List<FeedItem>.of(_now.items)) {
      if (i.isScene == scene && ids.contains(i.id)) hide(i);
    }
    final FeedIndexStore? index = _store;
    final List<int> nums = <int>[
      for (final String id in ids)
        if (int.tryParse(id) case final int n) n,
    ];
    if (index == null || nums.isEmpty) return;
    unawaited(
      index.deleteItems(
        sceneIds: scene ? nums : const <int>[],
        galleryIds: scene ? const <int>[] : nums,
      ),
    );
  }

  /// Every control change (spec §13 reset): pending work dropped, the
  /// pool dropped when its key changed, the shown history cleared, the
  /// list emptied and reloaded after 200 ms. The fold placeholders go too
  /// (D85.5: a refreshed list is clean next time).
  void _reset() {
    // Keep startup failures reloadable; settings above already changed.
    if (_now.phase == FeedPhase.error &&
        (_pipeline == null || _inputs == null)) {
      return;
    }
    _gen++;
    _ref.read(forYouFoldsProvider.notifier).clearCurrentSurface();
    _pipeline?.reset(_constraints());
    _prefetch = null;
    _harvest.clear();
    _instant?.clear();
    _algo = _algo.copyWith(recentlyShown: const <String>[]);
    for (final FeedItem i in _now.items) {
      _exit(tracker.removed(i.key, _clock.nowMs()));
    }
    _page = 0;
    _loading = false;
    _emit(
      _now.copyWith(
        items: const <FeedItem>[],
        exhausted: false,
        phase: FeedPhase.loading,
        clearFailure: true,
        clearMoreFailure: true,
        fromCache: false,
        generation: _gen,
        clearRestore: true,
      ),
    );
    _markChanged();
    _loadTimer?.cancel();
    _loadTimer = Timer(const Duration(milliseconds: 200), () {
      if (_ref.mounted) unawaited(_loadPage());
    });
  }

  void setSort(FeedSort sort) =>
      applySettings(<String, Object?>{'sortValue': sort.value});

  void setMode(FeedFilterMode mode) =>
      applySettings(<String, Object?>{'filterMode': mode.name});

  /// Shuffle: a reset with the same controls (a new random order for the
  /// Random sort; a fresh ranked page for For You).
  void shuffle() {
    // Pull to refresh (D58.3): the index is refreshed too, coalesced into
    // a running build instead of starting another.
    final FeedIndexBackground? bg = _ref.read(feedIndexBackgroundProvider);
    if (bg != null) unawaited(bg.request(FeedBuildTrigger.refresh));
    if (_inputs != null) {
      final SessionPrecomputed p = _inputs!.precomputed;
      _inputs = FeedRankInputs(
        profile: _inputs!.profile,
        precomputed: SessionPrecomputed(
          tagLifts: p.tagLifts,
          maxTagLift: p.maxTagLift,
          basePlayRate: p.basePlayRate,
          sessionSeed: generateSessionSeed(_random),
        ),
        dbState: _inputs!.dbState,
      );
      _algo = _algo.copyWith(
        cachedProfile: CachedProfile(
          baseProfile: _base,
          precomputed: _inputs!.precomputed,
          lastPlayTimestamp: _algo.cachedProfile?.lastPlayTimestamp,
        ),
      );
      _pipeline?.pool.invalidate();
    }
    _reset();
  }

  void setSearch(String search) {
    if (search == _now.filters.search) return;
    _emit(_now.copyWith(filters: _now.filters.copyWith(search: search)));
    _reset();
  }

  void setFilters(FeedFilters filters) {
    if (filters == _now.filters) return;
    _emit(_now.copyWith(filters: filters));
    _reset();
  }

  /// Merge [partial] into the settings (both copies, spec §12). A change
  /// that affects the ranking or the list reloads; every settings change
  /// clears the instant cache (`SettingsPanel.tsx:29-41`).
  void applySettings(Map<String, Object?> partial) {
    final ForYouStateEdit edit = feedSettingsEdit(partial);
    // Before the saved state is read, a change is kept and replayed on top
    // of it (like [settingsFromElsewhere]); applied now, the load's
    // `_algo = decodeState(saved)` would overwrite it. Above the no-op
    // check: a choice equal to the default still differs from the stored
    // value. A failed load keeps its own replay path below. With no server
    // the load never runs, so this stays queued (nothing is saved anyway).
    if (!_stateLoaded && _now.phase != FeedPhase.error) {
      _pendingSettings.add((() => applySettings(partial), feedOwnEdit(edit)));
      return;
    }
    final SettingsUpdate? u = persistSettings(_algo, partial);
    // A change that changes nothing is not an action: nothing recorded.
    if (u == null || _sameSettings(_algo.settings, u.state.settings)) return;
    _recordUnverified(() => applySettings(partial), edit: edit, own: true);
    if (!_stateLoaded && _now.phase == FeedPhase.error) {
      _pendingSettings.add((() => applySettings(partial), feedOwnEdit(edit)));
    }
    final FeedSettings before = _algo.settings;
    _algo = u.state;
    _emit(_now.copyWith(settings: u.liveSettings));
    _instant?.clear();
    final bool reload = _reloads(before, _algo.settings);
    _reblend();
    _saveSoon();
    if (reload) _reset();
  }

  /// Whether [a] and [b] hold the same values (a no-op settings change).
  bool _sameSettings(FeedSettings a, FeedSettings b) =>
      '${a.toJson()}' == '${b.toJson()}';

  /// Whether [before] -> [after] reloads the list: the learning speed
  /// re-ranks nothing (D77); resuming counts the actions saved while paused
  /// into the learned profile.
  bool _reloads(FeedSettings before, FeedSettings after) {
    final Map<String, Object?> b = before.toJson(), a = after.toJson();
    b['forYou'] = forYouRankingKnobsOf(b['forYou']);
    a['forYou'] = forYouRankingKnobsOf(a['forYou']);
    return _reloadingSettings.any((String k) => '${b[k]}' != '${a[k]}');
  }

  /// The ranking profile follows the learned overlay (after an edit that
  /// moved it outside an interaction: resume, More / Less, their undo).
  void _reblend() {
    final FeedRankInputs? inputs = _inputs;
    if (inputs == null) return;
    _inputs = FeedRankInputs(
      profile: blendProfiles(_base, _algo.overlay, _algo.feedInteractions),
      precomputed: inputs.precomputed,
      dbState: inputs.dbState,
    );
  }

  /// An edit of the saved state from elsewhere (More / Less like this,
  /// their undo, Never show): applied, the profile re-blended, cards
  /// newly hidden or blocked leave the list, saved at once.
  void applyStateEdit(ForYouStateEdit edit) {
    _recordUnverified(() => applyStateEdit(edit), edit: edit);
    final FeedAlgorithmState before = _algo;
    _algo = edit(before);
    final NeverShowList never = NeverShowList.savedIn(_algo);
    final bool neverChanged =
        '${before.extras[neverShowKey]}' != '${_algo.extras[neverShowKey]}';
    final Set<String> hidden = hiddenItemsOf(_algo).toSet();
    // A card folded in place (Less like this, Never show… from its menu)
    // stays in the list as its fold (D77).
    final Map<String, ForYouFold> folded = _ref.read(forYouFoldsProvider);
    // A settings edit (the For you page's knob transforms, W2) reblends and
    // reloads like [applySettings].
    final bool settingsChanged = !identical(before.settings, _algo.settings);
    if (settingsChanged ||
        !identical(before.overlay, _algo.overlay) ||
        before.feedInteractions != _algo.feedInteractions) {
      _reblend();
    }
    _emit(
      _now.copyWith(
        settings: _algo.settings,
        hidden: hidden,
        liked: _algo.likedItems.toSet(),
        meh: _algo.mehItems.toSet(),
        items: <FeedItem>[
          for (final FeedItem i in _now.items)
            if (folded.containsKey(i.key) ||
                (!hidden.contains(i.key) &&
                    !(neverChanged && never.blocks(i.post))))
              i,
        ],
      ),
    );
    if (!identical(before.likedItems, _algo.likedItems)) _likesChanged();
    _instant?.clear();
    _saveSoon();
    if (settingsChanged && _reloads(before.settings, _algo.settings)) _reset();
  }

  /// A hidden or Never shown card whose fold placeholder was dropped (the
  /// surface was left and entered again, or refreshed, D85.5) leaves the
  /// list — it must not show as a normal card again. The saved choice is
  /// untouched.
  void _pruneUnfolded() {
    if (!_stateLoaded || _now.items.isEmpty) return;
    final Map<String, ForYouFold> folded = _ref.read(forYouFoldsProvider);
    final NeverShowList never = NeverShowList.savedIn(_algo);
    final List<FeedItem> items = <FeedItem>[
      for (final FeedItem i in _now.items)
        if (folded.containsKey(i.key) ||
            (!_now.hidden.contains(i.key) && !never.blocks(i.post)))
          i,
    ];
    if (items.length == _now.items.length) return;
    _emit(_now.copyWith(items: items));
  }

  /// Playback choices (speed): saved, no reload. The volume is not one:
  /// outside the player the phone's buttons are the only level control.
  void setPlayback({double? speed}) {
    final Map<String, Object?> partial = <String, Object?>{
      'playbackSpeed': ?speed,
    };
    final SettingsUpdate? u = persistSettings(_algo, partial);
    if (u == null || _sameSettings(_algo.settings, u.state.settings)) return;
    _recordUnverified(
      () => setPlayback(speed: speed),
      edit: feedSettingsEdit(partial),
      own: true,
    );
    _algo = u.state;
    _emit(_now.copyWith(settings: u.liveSettings));
    _markChanged();
  }

  /// Reset All Preferences (spec §12): overlay, interactions, history and
  /// settings reset; likes, mehs and hidden cards kept. It is also kept as a
  /// state edit, so a server switch hands it to the server's queue (G1), in
  /// order with the Feed's own changes; [fromElsewhere] (the For you page)
  /// counts it with the For you edits.
  void resetAllPreferences({bool fromElsewhere = false}) {
    _recordUnverified(
      () => resetAllPreferences(fromElsewhere: fromElsewhere),
      edit: tagEdit((FeedAlgorithmState s) => resetAll(s), feedResetTag),
      own: !fromElsewhere,
    );
    _algo = resetAll(_algo);
    _syncLikes();
    _recorder = FeedInteractionRecorder();
    if (_inputs != null) {
      _inputs = FeedRankInputs(
        profile: blendProfiles(_base, AffinityProfile.empty, 0),
        precomputed: _inputs!.precomputed,
        dbState: _inputs!.dbState,
      );
    }
    _emit(_now.copyWith(settings: _algo.settings));
    _instant?.clear();
    _saveSoon();
    _reset();
  }
}

/// What of the saved `forYou` settings JSON ranks: the active style (its
/// identity and the sliders — a switch refreshes even when the values
/// match, D85.8), not the learning speed, the style names or the other
/// styles (D83.6).
Object? forYouRankingKnobsOf(Object? json) => json is Map
    ? <Object?, Object?>{
        'style': json['style'],
        'ownId': json['ownId'],
        'sliders': json['sliders'],
      }
    : json;

/// [FeedController.unhideAll] as an edit of a saved state.
FeedAlgorithmState feedUnhideAllEdit(FeedAlgorithmState s) => s.copyWith(
  extras: <String, Object?>{...s.extras, feedHiddenKey: const <String>[]},
);

/// [FeedController.applySettings] / [FeedController.setPlayback] as an edit
/// of a saved state: a server switch while the state is unread hands it to
/// that server's queue (A10: applied only to its own server).
/// Tagged ([feedSettingsTag]): a newer edit of the same values supersedes it
/// in a queue or log past its cap.
ForYouStateEdit feedSettingsEdit(Map<String, Object?> partial) => tagEdit(
  (FeedAlgorithmState s) => persistSettings(s, partial)?.state ?? s,
  feedSettingsTag(partial),
);

/// [FeedController.hide] ([hidden]) / [FeedController.unhide] of [key] as an
/// edit of a saved state (as [feedSettingsEdit]). Idempotent: applied twice
/// it leaves the same state. Tagged per card: the newer of a hide and its
/// Undo supersedes the older.
ForYouStateEdit feedHideEdit(String key, {required bool hidden}) =>
    tagEdit((FeedAlgorithmState s) {
      final Set<String> keys = hiddenItemsOf(s).toSet();
      if (!(hidden ? keys.add(key) : keys.remove(key))) return s;
      return s.copyWith(
        extras: <String, Object?>{...s.extras, feedHiddenKey: keys.toList()},
      );
    }, 'hide:$key');

/// The Feed's Meh ([add]) / un-Meh of [item] as an edit of a saved state
/// (as [feedSettingsEdit]): the same reaction, its learning included.
/// Idempotent: a state that already has the choice is left as it is.
/// Only the card's key and post are kept (not the whole card).
ForYouStateEdit feedMehEdit(FeedItem item, {required bool add}) {
  final String key = item.key;
  final FeedPost post = item.post;
  return (FeedAlgorithmState s) => s.mehItems.contains(key) == add
      ? s
      : FeedInteractionRecorder()
            .applyDeliberateReaction(
              s,
              itemKey: key,
              item: post,
              strength: add ? InteractionSignals.mehStrength : 0,
              list: ReactionList.meh,
              add: add,
            )
            .state;
}

extension FeedControllerReactions on FeedController {
  // --------------------------------------------------------- reactions

  /// Like / unlike (`AO:src/features/feed/LikeButton.tsx`): a like weighs
  /// the card's watched fraction; unlike carries no signal. Saved at once.
  void toggleLike(FeedItem item) {
    final bool add = !_now.liked.contains(item.key);
    _react(
      item,
      list: ReactionList.liked,
      add: add,
      strength: add
          ? InteractionSignals.likeStrength(
              item.isScene ? tracker.watched(item.key) : null,
            )
          : 0,
    );
  }

  /// A like from another screen (D36.6): the same reaction as the Feed's
  /// own like, applied once the saved _now is loaded.

  /// Hands the like list to the shared likes (every screen shows it).
  void _syncLikes() =>
      _ref.read(feedLikesProvider.notifier).adopt(_algo.likedItems);

  /// Meh / un-meh (`MehButton.tsx`).
  void toggleMeh(FeedItem item) {
    final bool add = !_now.meh.contains(item.key);
    _react(
      item,
      list: ReactionList.meh,
      add: add,
      strength: add ? InteractionSignals.mehStrength : 0,
    );
  }

  void _react(
    FeedItem item, {
    required ReactionList list,
    required bool add,
    required double strength,
  }) {
    _recordUnverified(
      () {
        final Set<String> shown = list == ReactionList.liked
            ? _now.liked
            : _now.meh;
        if (shown.contains(item.key) != add) {
          _react(item, list: list, add: add, strength: strength);
        }
      },
      collapseKey: '${list.name}:${item.key}',
      edit: list == ReactionList.meh ? feedMehEdit(item, add: add) : null,
      likeEdit: list == ReactionList.liked
          ? feedLikeEdit(item.post, add: add, strength: strength)
          : null,
      own: true,
    );
    final InteractionOutcome o = _recorder.applyDeliberateReaction(
      _algo,
      itemKey: item.key,
      item: item.post,
      strength: strength,
      list: list,
      add: add,
      baseProfile: _base,
    );
    _applyOutcome(o);
    _emit(
      _now.copyWith(
        liked: _algo.likedItems.toSet(),
        meh: _algo.mehItems.toSet(),
      ),
    );
    if (list == ReactionList.liked) _likesChanged();
    _savePolicy?.markDeliberate();
    unawaited(_save());
  }

  /// Hides [item] for good on this server; returns its place so [unhide]
  /// can put it back.
  int hide(FeedItem item) {
    _recordUnverified(
      () => hide(item),
      edit: feedHideEdit(item.key, hidden: true),
      own: true,
    );
    final int index = _now.items.indexWhere((FeedItem i) => i.key == item.key);
    final Set<String> hidden = <String>{..._now.hidden, item.key};
    _algo = _algo.copyWith(
      extras: <String, Object?>{
        ..._algo.extras,
        feedHiddenKey: hidden.toList(),
      },
    );
    _exit(tracker.removed(item.key, _clock.nowMs()));
    _emit(
      _now.copyWith(
        hidden: hidden,
        items: <FeedItem>[
          for (final FeedItem i in _now.items)
            if (i.key != item.key) i,
        ],
      ),
    );
    unawaited(_save());
    return index;
  }

  /// Undo of [hide]: the card returns at [index].
  void unhide(FeedItem item, int index) {
    _recordUnverified(
      () => unhide(item, index),
      edit: feedHideEdit(item.key, hidden: false),
      own: true,
    );
    final Set<String> hidden = <String>{..._now.hidden}..remove(item.key);
    _algo = _algo.copyWith(
      extras: <String, Object?>{
        ..._algo.extras,
        feedHiddenKey: hidden.toList(),
      },
    );
    final List<FeedItem> items = <FeedItem>[..._now.items];
    if (!items.any((FeedItem i) => i.key == item.key)) {
      items.insert(index.clamp(0, items.length), item);
    }
    _emit(_now.copyWith(hidden: hidden, items: items));
    unawaited(_save());
  }

  /// Every hidden card shown again (settings sheet); the feed reloads.
  /// [fromElsewhere]: as [resetAllPreferences].
  void unhideAll({bool fromElsewhere = false}) {
    if (_now.hidden.isEmpty) return;
    _recordUnverified(
      () => unhideAll(fromElsewhere: fromElsewhere),
      edit: tagEdit(
        (FeedAlgorithmState s) => feedUnhideAllEdit(s),
        feedUnhideAllTag,
      ),
      own: !fromElsewhere,
    );
    _algo = _algo.copyWith(
      extras: <String, Object?>{
        ..._algo.extras,
        feedHiddenKey: const <String>[],
      },
    );
    _emit(_now.copyWith(hidden: const <String>{}));
    unawaited(_save());
    _reset();
  }

  // ---------------------------------------------------------- tracking

  /// Visible fraction of each card on screen (0..1) at this frame.
  void visibility(Map<String, double> ratios) {
    final int now = _clock.nowMs();
    for (final MapEntry<String, double> e in ratios.entries) {
      _exit(tracker.visibility(e.key, e.value, now));
    }
  }

  /// A card left the tree (scrolled far away or removed).
  void cardRemoved(String key) => _exit(tracker.removed(key, _clock.nowMs()));

  /// First unmute of a card's preview.
  void cardPlayed(String key) => tracker.played(key);

  /// Watch progress of a playing preview.
  void watchProgress(String key, double fraction) =>
      tracker.progress(key, fraction);

  /// A gallery image opened from the Feed (+0.05, passive).
  void galleryOpened(FeedItem item) =>
      _signal(item.post, InteractionSignals.lightboxOpened);

  /// The viewer closed after [browsed] images (deliberate when > 0).
  void galleryBrowsed(FeedItem item, int browsed) {
    final InteractionSignal? s = InteractionSignals.lightboxClosed(
      browsed: browsed,
      imageCount: item.post.imageCount ?? item.gallery?.imageCount ?? 0,
    );
    if (s != null) _signal(item.post, s);
  }

  /// D194: what the full-screen pager never offers: the Feed's cards and
  /// its "already shown" history. O(cards + history).
  Set<String> pagerAvoid() => <String>{
    ..._algo.recentlyShown,
    for (final FeedItem i in _now.items) i.key,
  };

  /// D194: the full-screen pager moved to the video [key]: it counts as
  /// shown in the Feed (its history, and out of the candidate pool), so a
  /// later Feed page never brings it back. The cards on screen stay.
  void pagerShown(String key) {
    if (_algo.recentlyShown.contains(key)) return;
    _algo = seedRecentlyShown(_algo, <String>[key]);
    _pipeline?.pool.drain(<String>[key]);
    _markChanged();
  }

  /// Top card index (restored after a restart).
  void saveScrollIndex(int index) {
    if (jsonInt(_algo.extras[feedScrollKey]) == index) return;
    _algo = _algo.copyWith(
      extras: <String, Object?>{..._algo.extras, feedScrollKey: index},
    );
    _markChanged();
  }

  /// The saved position was applied.
  void restored() => _emit(_now.copyWith(clearRestore: true));

  void _exit(FeedCardExit? exit) {
    if (exit == null) return;
    final InteractionSignal? s = exit.signal;
    if (s == null) return;
    final FeedPost? post = _postOf(exit.key);
    if (post != null) _signal(post, s);
  }

  FeedPost? _postOf(String key) {
    // Not [state]: this also runs during disposal (the leave flush).
    final List<FeedItem> items = _shownItems;
    if (!identical(items, _postsFor) || _posts == null) {
      _postsFor = items;
      _posts = <String, FeedPost>{
        for (final FeedItem i in items) i.key: i.post,
      };
    }
    return _posts![key];
  }

  void _signal(FeedPost post, InteractionSignal s) {
    final InteractionOutcome o = _recorder.record(
      _algo,
      post,
      s.strength,
      deliberate: s.deliberate,
      baseProfile: _base,
    );
    _applyOutcome(o);
    _markChanged();
  }

  void _applyOutcome(InteractionOutcome o) {
    _algo = o.state;
    final AffinityProfile? blended = o.blendedProfile;
    final FeedRankInputs? inputs = _inputs;
    if (blended != null && inputs != null) {
      _inputs = FeedRankInputs(
        profile: blended,
        precomputed: inputs.precomputed,
        dbState: inputs.dbState,
      );
    }
  }

  // --------------------------------------------------------- lifecycle

  /// The Feed was shown or hidden (tab switch, app background, covered by
  /// the player). Hiding saves at once (spec §10.3).
  void setVisible(bool visible) {
    if (_visible == visible) return;
    _visible = visible;
    if (visible) unawaited(_retryStateLoad());
    if (!visible) {
      _savePolicy?.onHidden();
      if (_dirty) unawaited(_save());
      _flushPrune();
    }
  }

  void _flushOnLeave() {
    final int now = _clock.nowMs();
    for (final FeedCardExit e in tracker.flushAll(now)) {
      _exit(e);
    }
    for (final FeedCardExit e in tracker.flushWatch()) {
      _exit(e);
    }
    // A save still in flight may yet be refused: its actions go out again.
    if ((_dirty || _sinceSave.isNotEmpty) &&
        _store != null &&
        _stateLoaded &&
        !_stateUnverified) {
      _dirty = false;
      _saveOnLeave(_store!, encodeState(_algo));
    }
  }

  // ------------------------------------------------------------- saving

  void _markChanged() {
    _dirty = true;
    _savePolicy?.markChanged();
    _armSave();
  }

  void _saveSoon() {
    _dirty = true;
    unawaited(_save());
  }

  void _armSave() {
    final FeedSavePolicy? p = _savePolicy;
    if (p == null) return;
    _saveTimer?.cancel();
    final int wait = math.max(0, p.nextDeadlineMs - _clock.nowMs());
    _saveTimer = Timer(Duration(milliseconds: wait), () {
      if (!_ref.mounted) return;
      final List<FeedSaveReason> due = p.poll(visible: _visible);
      if (due.isNotEmpty && _dirty) unawaited(_save());
      _armSave();
    });
  }

  Future<void> _save() async {
    final FeedIndexStore? store = _store;
    // Never before the stored state was read: defaults are not the user's.
    if (store == null || !_stateLoaded) return;
    if (_stateUnverified) {
      _retryFromSave();
      return;
    }
    _dirty = false;
    final int run = _run;
    final int upTo = _OpLog.lastSeq;
    try {
      await _sinceSave.tracked(upTo, store.saveState(encodeState(_algo)));
    } on FeedStateUnreadError {
      // Another reader's read failed (L4): re-read, then save or replay.
      if (!_live(run)) return;
      _dirty = true;
      unawaited(_recheckAfterRefusal(store, run));
      return;
    } catch (_) {
      if (_live(run)) _dirty = true;
      return;
    }
    if (!_live(run) || !identical(_store, store)) return;
    _sinceSave.dropUpTo(upTo);
    _unverifiedOps.dropUpTo(upTo); // moved there by a refusal meanwhile
    // D231: a saved like ranks the next For you pages ([_LikeBump]).
    _likeBump.saved(upTo, _ref);
    // Queued for this server while the Feed runs: applied and saved now.
    _applyQueuedFromElsewhere();
  }

  // -------------------------------------------------------------- prune

  /// Ids the server no longer has, queued for the index prune: ids ≤ 0
  /// ignored, 200 per session, flushed at 50 or 4 s after the first
  /// (`AO:src/core/sync.ts:187-230`).
  void _queuePrune(FeedMissing m) {
    for (final (List<String> ids, Set<String> into)
        in <(List<String>, Set<String>)>[
          (m.scenes, _pruneScenes),
          (m.galleries, _pruneGalleries),
        ]) {
      for (final String id in ids) {
        if ((int.tryParse(id) ?? 0) <= 0 || _pruneQueued >= 200) continue;
        if (into.add(id)) _pruneQueued++;
      }
    }
    if (_pruneScenes.length + _pruneGalleries.length >= 50) {
      _flushPrune();
    } else {
      _pruneTimer ??= Timer(const Duration(seconds: 4), _flushPrune);
    }
  }

  void _flushPrune() {
    _pruneTimer?.cancel();
    _pruneTimer = null;
    final FeedIndexSync? sync = _sync;
    if (sync == null || (_pruneScenes.isEmpty && _pruneGalleries.isEmpty)) {
      return;
    }
    final List<String> scenes = _pruneScenes.toList();
    final List<String> galleries = _pruneGalleries.toList();
    _pruneScenes.clear();
    _pruneGalleries.clear();
    unawaited(
      sync
          .prune(sceneIds: scenes, galleryIds: galleries)
          .catchError((Object _) => (0, 0)),
    );
  }

  /// State JSON as saved now (tests, diagnostics).
  FeedAlgorithmState get algorithmState => _algo;
}

/// The cold-cache harvest (moved out of feed_controller.dart for its line cap).
extension FeedControllerHarvest on FeedController {
  /// Saves the first two produced pages as the next session's first paint
  /// when the saved ones are due for a refresh (spec §11.2-§11.3).
  void _maybeHarvest() {
    if (!_rankedUnconstrained || _harvest.isEmpty) return;
    final String sig = _signature();
    if (!coldCacheNeedsBackgroundRefresh(
      _algo.coldCache,
      sig,
      indexVersion: _algo.dbState?.lastDetected,
      feedInteractions: _algo.feedInteractions,
      nowMs: _clock.nowMs(),
    )) {
      return;
    }
    final List<List<FeedPost>> pages = <List<FeedPost>>[
      for (final List<FeedItem> pg in _harvest.take(2))
        <FeedPost>[for (final FeedItem i in pg) i.post],
    ];
    final ColdCacheRecord? record = buildColdCacheRecord(
      state: _algo,
      pages: pages,
      shownIds: <String>[
        for (final List<FeedPost> pg in pages)
          for (final FeedPost p in pg) p.key,
      ],
      signature: sig,
      nowMs: _clock.nowMs(),
    );
    if (record == null) return;
    _algo = _algo.copyWith(coldCache: record);
    _instant?.write(pages, sig);
    _markChanged();
  }
}
