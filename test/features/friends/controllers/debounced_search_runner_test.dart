import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/friends/controllers/debounced_search_runner.dart';

void main() {
  testWidgets('debounces typing and searches after 300 ms', (tester) async {
    final queries = <String>[];
    final results = <List<String>>[];
    final runner = DebouncedSearchRunner<String>(
      search: (query) async {
        queries.add(query);
        return [query];
      },
      onClear: () {},
      onLoadingChanged: (_) {},
      onMessage: (_) {},
      onResults: results.add,
      onError: (error) => throw error,
    );

    runner.queryChanged('al');
    await tester.pump(const Duration(milliseconds: 200));
    runner.queryChanged('alice');
    await tester.pump(const Duration(milliseconds: 299));
    expect(queries, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();

    expect(queries, ['alice']);
    expect(results, [
      <String>['alice']
    ]);
    runner.dispose();
  });

  testWidgets('ignores stale responses and requires two characters',
      (tester) async {
    final pending = <String, Completer<List<String>>>{};
    final results = <List<String>>[];
    final messages = <String>[];
    final runner = DebouncedSearchRunner<String>(
      search: (query) {
        final completer = Completer<List<String>>();
        pending[query] = completer;
        return completer.future;
      },
      onClear: () {},
      onLoadingChanged: (_) {},
      onMessage: messages.add,
      onResults: results.add,
      onError: (error) => throw error,
    );

    runner.queryChanged('a');
    expect(messages.last, 'Type at least 2 characters');
    final first = runner.searchNow('alice');
    final second = runner.searchNow('alicia');
    pending['alicia']!.complete(['new']);
    await tester.pump();
    pending['alice']!.complete(['stale']);
    await Future.wait([first, second]);
    await tester.pump();

    expect(results, [
      <String>['new']
    ]);
    runner.dispose();
  });

  testWidgets('shows loading as soon as a valid query is typed',
      (tester) async {
    final loading = <bool>[];
    final runner = DebouncedSearchRunner<String>(
      search: (query) async => [query],
      onClear: () {},
      onLoadingChanged: loading.add,
      onMessage: (_) {},
      onResults: (_) {},
      onError: (error) => throw error,
    );

    runner.queryChanged('a');
    expect(loading.last, isFalse);
    runner.queryChanged('al');
    expect(loading.last, isTrue, reason: 'before the debounce elapses');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(loading.last, isFalse);
    runner.dispose();
  });
}
