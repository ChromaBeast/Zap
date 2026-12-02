part of 'history_feature_state.dart';

/// History paging. File names are encrypted at rest, so search and filters
/// run in Dart over the loaded window; while either is active the window
/// grows in [HistoryFeatureState._searchChunkSize] steps until every row has
/// been loaded and decrypted.
extension HistoryFeatureStatePaging on HistoryFeatureState {
  /// False once the watched window holds every stored row.
  bool get hasMoreHistory => !_historyExhausted;

  void _bindHistoryWindow() {
    _historySubscription?.cancel();
    // A superseded page wait resolves now; the new window covers it.
    final previous = _pageLoaded;
    if (previous != null && !previous.isCompleted) previous.complete(true);
    final limit = _historyLimit;
    final loaded = Completer<bool>();
    _pageLoaded = loaded;
    _historySubscription = _historyService.watchHistory(limit: limit).listen(
      (entries) {
        _historyExhausted = entries.length < limit;
        history.assignAll(entries);
        if (!loaded.isCompleted) loaded.complete(true);
      },
      onError: (Object error, StackTrace stackTrace) {
        Zap.log('HistoryFeatureState: history stream failed: $error');
        if (!loaded.isCompleted) loaded.complete(false);
      },
    );
  }

  /// Grows the watched window; resolves false when the page failed to load.
  Future<bool> _growHistoryWindow(int by) {
    _historyLimit += by;
    _bindHistoryWindow();
    return _pageLoaded!.future;
  }

  /// Loads the next page, e.g. when the list scrolls near its end.
  Future<void> loadMoreHistory() async {
    if (_closed ||
        _historyExhausted ||
        isLoadingMore.value ||
        isSearchingOlder.value) {
      return;
    }
    isLoadingMore.value = true;
    try {
      await _growHistoryWindow(HistoryFeatureState._pageSize);
    } finally {
      if (!_closed) isLoadingMore.value = false;
    }
  }

  void _listenForNarrowing() {
    _searchSub = searchQuery.stream.listen((_) => _onNarrowingChanged());
    _filterSub = filterState.stream.listen((_) => _onNarrowingChanged());
  }

  void _onNarrowingChanged() {
    if (_closed) return;
    if (isNarrowed) {
      unawaited(searchOlderHistory());
    } else if (!bulkState.value.enabled) {
      // While bulk-selecting, selected older rows must stay in [history];
      // leaving selection mode shrinks the window instead.
      _resetHistoryWindow();
    }
  }

  /// Search and filters are cleared: shrink the watched window back to one
  /// page so later DB changes don't re-query and re-map every loaded row.
  void _resetHistoryWindow() {
    if (_historyLimit <= HistoryFeatureState._pageSize) return;
    _historyLimit = HistoryFeatureState._pageSize;
    _bindHistoryWindow();
  }

  /// While search/filters are active, loads the rest of history in chunks so
  /// matches older than the first page are found.
  Future<void> searchOlderHistory() async {
    if (_closed || isSearchingOlder.value) return;
    if (!isNarrowed || _historyExhausted) return;
    isSearchingOlder.value = true;
    try {
      while (!_closed && isNarrowed && !_historyExhausted) {
        final ok =
            await _growHistoryWindow(HistoryFeatureState._searchChunkSize);
        if (!ok) break;
      }
    } finally {
      if (!_closed) isSearchingOlder.value = false;
    }
  }
}
