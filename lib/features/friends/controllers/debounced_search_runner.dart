import 'dart:async';

class DebouncedSearchRunner<T> {
  DebouncedSearchRunner({
    required this.search,
    required this.onClear,
    required this.onLoadingChanged,
    required this.onMessage,
    required this.onResults,
    required this.onError,
    this.minimumLength = 2,
    this.debounce = const Duration(milliseconds: 300),
  });

  final Future<List<T>> Function(String query) search;
  final void Function() onClear;
  final void Function(bool isLoading) onLoadingChanged;
  final void Function(String message) onMessage;
  final void Function(List<T> results) onResults;
  final void Function(Object error) onError;
  final int minimumLength;
  final Duration debounce;

  Timer? _timer;
  int _generation = 0;

  void queryChanged(String value) {
    _timer?.cancel();
    final generation = ++_generation;
    final query = value.trim();
    onClear();
    if (query.length < minimumLength) {
      onLoadingChanged(false);
      onMessage(query.isEmpty
          ? 'Search by handle or email'
          : 'Type at least $minimumLength characters');
      return;
    }
    onMessage('');
    // Doherty threshold: show the search working right away, not after the
    // debounce, so typing gets a visible answer well inside 400ms.
    onLoadingChanged(true);
    _timer = Timer(debounce, () => unawaited(_run(query, generation)));
  }

  Future<void> searchNow(String value) async {
    _timer?.cancel();
    final generation = ++_generation;
    final query = value.trim();
    if (query.length < minimumLength) {
      onClear();
      onLoadingChanged(false);
      onMessage(query.isEmpty
          ? 'Search by handle or email'
          : 'Type at least $minimumLength characters');
      return;
    }
    await _run(query, generation);
  }

  void dispose() {
    _timer?.cancel();
    _generation++;
  }

  Future<void> _run(String query, int generation) async {
    onLoadingChanged(true);
    try {
      final results = await search(query);
      if (generation != _generation) return;
      onResults(results);
      onMessage(results.isEmpty ? 'No people found for this query' : '');
    } catch (error) {
      if (generation == _generation) onError(error);
    } finally {
      if (generation == _generation) onLoadingChanged(false);
    }
  }
}
