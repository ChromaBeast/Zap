import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/models/history_filter_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/state/zap.dart';

void main() {
  late _PagedHistoryService service;
  late _Metadata metadata;

  setUp(() {
    Zap.reset();
    Zap.testMode = true;
    service = _PagedHistoryService();
    metadata = _Metadata();
    Zap.put<HistoryService>(service);
    Zap.put<TransferHistoryMetadataService>(metadata);
  });

  tearDown(Zap.reset);

  TransferHistoryTableData row(
    String id, {
    String fileName = 'file.txt',
    String user = 'Peer',
    String status = 'completed',
    int minutesAgo = 0,
  }) {
    return TransferHistoryTableData(
      id: id,
      fileName: fileName,
      fileSize: 1,
      userOrDeviceName: user,
      isSender: true,
      timestamp: DateTime(2026, 11, 25).subtract(Duration(minutes: minutesAgo)),
      status: status,
    );
  }

  List<TransferHistoryTableData> rows(int count) =>
      [for (var i = 0; i < count; i++) row('r$i', minutesAgo: i)];

  Future<void> settle() async {
    for (var i = 0; i < 20; i++) {
      await pumpEventQueue();
    }
  }

  Future<HistoryFeatureState> started() async {
    final state = HistoryFeatureState()..onInit();
    addTearDown(state.onClose);
    await settle();
    return state;
  }

  test('loadMoreHistory grows the watched window until exhausted', () async {
    service.store = rows(120);
    final state = await started();

    expect(state.history, hasLength(50));
    expect(state.hasMoreHistory, isTrue);

    await state.loadMoreHistory();
    expect(state.history, hasLength(100));
    await state.loadMoreHistory();
    expect(state.history, hasLength(120));
    expect(state.hasMoreHistory, isFalse);

    await state.loadMoreHistory();
    expect(service.limits, [50, 100, 150]);
    expect(state.isLoadingMore.value, isFalse);
  });

  test('search scans older history in chunks until a match is loaded',
      () async {
    service.store = [
      ...rows(450),
      row('needle', fileName: 'needle.pdf', minutesAgo: 451),
      for (var i = 0; i < 49; i++) row('tail$i', minutesAgo: 500 + i),
    ];
    final state = await started();
    final searching = <bool>[];
    final sub = state.isSearchingOlder.stream.listen(searching.add);
    addTearDown(sub.cancel);

    state.searchQuery.value = 'needle';
    expect(state.filteredHistory, isEmpty);
    await settle();

    expect(state.filteredHistory.map((e) => e.id), ['needle']);
    // 50, then +200 chunks until the window outgrows the 500 stored rows.
    expect(service.limits, [50, 250, 450, 650]);
    expect(state.hasMoreHistory, isFalse);
    expect(searching, [true, false]);
  });

  test('filters also trigger the older-history scan', () async {
    service.store = rows(60);
    final state = await started();

    state.updateFilters(
      const HistoryFilterState(status: HistoryStatusFilter.failed),
    );
    await settle();

    expect(service.limits, [50, 250]);
    expect(state.history, hasLength(60));
  });

  test('clearing search shrinks the window back to one page', () async {
    service.store = rows(300);
    final state = await started();

    state.searchQuery.value = 'nomatch';
    await settle();
    expect(state.history.length, greaterThan(50));

    state.searchQuery.value = '';
    await settle();

    expect(service.limits.last, 50);
    expect(state.history, hasLength(50));
    expect(state.hasMoreHistory, isTrue);

    // Scroll paging still grows from the reset window.
    await state.loadMoreHistory();
    expect(service.limits.last, 100);
    expect(state.history, hasLength(100));
  });

  test('clearing filters shrinks the window; no rebind when already small',
      () async {
    service.store = rows(300);
    final state = await started();

    state.updateFilters(
      const HistoryFilterState(status: HistoryStatusFilter.failed),
    );
    await settle();
    state.updateFilters(const HistoryFilterState());
    await settle();
    expect(service.limits.last, 50);
    expect(state.history, hasLength(50));
  });

  test('clearing search with a one-page window does not rebind', () async {
    service.store = rows(30);
    final state = await started();

    state.searchQuery.value = 'x';
    await settle();
    final bound = service.limits.length;
    state.searchQuery.value = '';
    await settle();

    expect(state.isNarrowed, isFalse);
    expect(service.limits.length, bound);
  });

  test('shrink is deferred while bulk-selecting and runs when it ends',
      () async {
    service.store = rows(300);
    final state = await started();

    state.searchQuery.value = 'nomatch';
    await settle();
    state.toggleBulkSelectionMode(true);
    state.toggleBulkEntry('r200');
    state.searchQuery.value = '';
    await settle();

    expect(state.history.any((e) => e.id == 'r200'), isTrue);
    expect(service.limits.last, isNot(50));

    state.toggleBulkSelectionMode(false);
    await settle();
    expect(service.limits.last, 50);
    expect(state.history, hasLength(50));
  });

  test('no scan runs without search or filters', () async {
    service.store = rows(60);
    final state = await started();

    await state.searchOlderHistory();
    expect(service.limits, [50]);
  });

  test('filteredHistory reuses its result until history changes', () {
    final state = HistoryFeatureState();
    state.history.assignAll(rows(3));

    final first = state.filteredHistory;
    expect(identical(first, state.filteredHistory), isTrue);

    state.history.add(row('new'));
    final second = state.filteredHistory;
    expect(identical(first, second), isFalse);
    expect(second, hasLength(4));
  });

  test('auto-resume matches a stored device id before the display name', () {
    final state = HistoryFeatureState();
    state.history.assignAll([
      row('by-id', user: 'Old name', status: 'failed'),
      row('same-name-other-device', user: 'Pixel', status: 'timeout'),
      row('name-only', user: 'pixel', status: 'cancelled'),
      row('done', status: 'completed'),
      row('declined', status: 'Rejected'),
      row('not-enabled', status: 'failed'),
    ]);
    metadata.entries = {
      for (final id in ['by-id', 'done', 'declined', 'not-enabled'])
        id: TransferHistoryMetadata(historyId: id, targetDeviceId: 'dev-1'),
      'same-name-other-device': const TransferHistoryMetadata(
        historyId: 'same-name-other-device',
        targetDeviceId: 'dev-2',
      ),
    };
    for (final id in [
      'by-id',
      'same-name-other-device',
      'name-only',
      'done',
      'declined',
    ]) {
      state.toggleAutoResume(id);
    }
    final device = DeviceModel(
      id: 'dev-1',
      name: 'Pixel',
      os: 'android',
      lastSeen: DateTime.now(),
      isOnline: true,
    );

    expect(
      state.autoResumeMatchesForDevice(device).map((e) => e.id),
      ['by-id', 'name-only'],
    );
  });
}

class _PagedHistoryService extends Fake implements HistoryService {
  List<TransferHistoryTableData> store = [];
  final List<int> limits = [];

  @override
  void onInit() {}
  @override
  void onClose() {}

  @override
  Stream<List<TransferHistoryTableData>> watchHistory({int limit = 50}) {
    limits.add(limit);
    return Stream.value(store.take(limit).toList());
  }

  @override
  Stream<List<TransferHistoryTableData>> watchTerminalHistory(
          {int limit = 50}) =>
      const Stream.empty();
}

class _Metadata extends Fake implements TransferHistoryMetadataService {
  Map<String, TransferHistoryMetadata> entries = {};

  @override
  void onInit() {}
  @override
  void onClose() {}

  @override
  TransferHistoryMetadata? metadataForHistory(String id) => entries[id];

  @override
  List<TransferHistoryMetadata> metadataForBatch(String? batch) =>
      entries.values.where((e) => e.batchId == batch).toList();
}
