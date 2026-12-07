import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/state/zap.dart';

void main() {
  test(
      'scalar signals suppress equal writes and stop subscription callbacks after disposal',
      () async {
    final signal = AppSignal(1);
    final changes = <int>[];
    final subscription = listenSignal<int>(signal, changes.add);
    final stream = signal.stream.listen(changes.add);
    signal.value = 1;
    signal.value = 2;
    await Future<void>.delayed(Duration.zero);
    expect(changes, [2, 2]);
    subscription.dispose();
    signal.value = 3;
    await Future<void>.delayed(Duration.zero);
    expect(changes, [2, 2, 3]);
    await stream.cancel();
    signal.dispose();
  });

  test('bound streams update the signal and detach when it is disposed',
      () async {
    final source = StreamController<String>.broadcast();
    final signal = NullableAppSignal<String>();
    signal.bindStream(source.stream);
    source.add('ready');
    await Future<void>.delayed(Duration.zero);
    expect(signal.value, 'ready');
    signal.dispose();
    expect(source.hasListener, isFalse);
    await source.close();
  });

  test('list revision bumps on every mutation and is tracked by builders',
      () async {
    final list = AppSignalList<int>([1]);
    final start = list.revision;
    list.add(2);
    list[0] = 5;
    list.assignAll([3]);
    list.refresh();
    expect(list.revision, start + 4);
    // Reads alone never bump it. Reads between mutations share one immutable
    // snapshot; a mutation yields a new one and leaves the old one intact.
    expect(list.value, [3]);
    expect(list.revision, start + 4);
    final before = list.value;
    expect(identical(before, list.value), isTrue);
    list.add(4);
    expect(identical(before, list.value), isFalse);
    expect(before, [3]);
    expect(() => before.add(9), throwsUnsupportedError);
    var notified = 0;
    list.addListener(() => notified++);
    list.clear();
    expect(notified, 1);
    list.dispose();
  });

  test('list mutations publish immutable snapshots that do not change later',
      () async {
    final list = AppSignalList<int>([1]);
    final events = <List<int>>[];
    final subscription = list.listen(events.add);
    list.addAll([2, 3]);
    list[0] = 10;
    list.length = 2;
    list.assignAll([7, 8]);
    list.refresh();
    list.clear();
    await Future<void>.delayed(Duration.zero);
    expect(events.first, [1, 2, 3]);
    expect(events[1], [10, 2, 3]);
    expect(events[2], [10, 2]);
    expect(events[3], [7, 8]);
    expect(events.last, isEmpty);
    expect(() => events.first.add(4), throwsUnsupportedError);
    await subscription.cancel();
    list.dispose();
  });

  test(
      'map replacement/removal and set uniqueness preserve collection behavior',
      () {
    final map = AppSignalMap<String, int>({'first': 1});
    var mapChanges = 0;
    map.addListener(() => mapChanges++);
    map['second'] = 2;
    expect(map.keys, ['first', 'second']);
    map.assignAll({'new': 3});
    expect(map['first'], isNull);
    expect(map.remove('new'), 3);
    map.clear();
    expect(mapChanges, 4);
    map.dispose();
    final set = AppSignalSet<String>(['first']);
    var setChanges = 0;
    set.addListener(() => setChanges++);
    expect(set.add('first'), isFalse);
    expect(set.add('second'), isTrue);
    expect(set.contains('second'), isTrue);
    expect(set.lookup('second'), 'second');
    expect(set.iterator.moveNext(), isTrue);
    expect(set.length, 2);
    final snapshot = set.toSet();
    expect(set.remove('missing'), isFalse);
    expect(set.remove('first'), isTrue);
    expect(setChanges, 2);
    expect(snapshot, {'first', 'second'});
    set.dispose();
  });

  testWidgets('signal builder switches dependencies and detaches when removed',
      (tester) async {
    final chooseFirst = true.signal;
    final first = 'one'.signal;
    final second = 'two'.signal;
    var builds = 0;
    await tester.pumpWidget(MaterialApp(home: AppSignalBuilder(() {
      builds++;
      return Text(chooseFirst.value ? first.value : second.value);
    })));
    expect(find.text('one'), findsOneWidget);
    chooseFirst.value = false;
    await tester.pump();
    expect(find.text('two'), findsOneWidget);
    final count = builds;
    first.value = 'unused';
    await tester.pump();
    expect(builds, count);
    second.value = 'active';
    await tester.pump();
    expect(find.text('active'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    // The point of the test is that unmounting drops every subscription.
    // ignore: invalid_use_of_protected_member
    expect(chooseFirst.hasListeners, isFalse);
    // ignore: invalid_use_of_protected_member
    expect(second.hasListeners, isFalse);
    chooseFirst.dispose();
    first.dispose();
    second.dispose();
  });

  testWidgets(
      'render errors are visible and prior dependency can trigger recovery',
      (tester) async {
    final counter = 0.signal;
    await tester.pumpWidget(MaterialApp(home: AppSignalBuilder(() {
      final value = counter.value;
      if (value == 1) throw StateError('Render failed');
      return Text('Value $value');
    })));
    counter.value = 1;
    await tester.pump();
    expect(find.text("This screen couldn't be shown:"), findsOneWidget);
    expect(find.textContaining('Render failed'), findsWidgets);
    counter.value = 2;
    await tester.pump();
    expect(find.text('Value 2'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    counter.dispose();
  });
}
