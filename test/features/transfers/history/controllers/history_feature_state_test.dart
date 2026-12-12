import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/models/history_filter_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../../shared/get_storage_test_support.dart';
import '../../../../shared/fake_encrypted_local_storage.dart';

part 'history_feature_state_test_fakes.dart';

void main() {
  late GetStorage storage;
  late _FakeHistoryService historyService;

  setUp(() async {
    Zap.reset();
    Zap.testMode = true;
    storage = await initTestStorage('history_feature_state_test');
    final metadataService = TransferHistoryMetadataService(
      storage: storage,
      encryptedStorage: FakeEncryptedLocalStorage(),
    );
    historyService = _FakeHistoryService();
    Zap.put<TransferHistoryMetadataService>(metadataService);
    Zap.put<HistoryService>(historyService);
  });

  tearDown(() {
    Zap.reset();
  });

  HistoryFeatureState buildState() => HistoryFeatureState();

  TransferHistoryTableData entry(
    String id, {
    String fileName = 'file.txt',
    int fileSize = 10,
    String user = 'Device A',
    bool isSender = true,
    DateTime? timestamp,
    String status = 'completed',
  }) {
    return TransferHistoryTableData(
      id: id,
      fileName: fileName,
      fileSize: fileSize,
      userOrDeviceName: user,
      isSender: isSender,
      timestamp: timestamp ?? DateTime.fromMillisecondsSinceEpoch(1000),
      status: status,
    );
  }

  void seed(HistoryFeatureState state, List<TransferHistoryTableData> rows) {
    state.history.assignAll(rows);
  }

  test('search matches file name and peer case-insensitively', () {
    final state = buildState();
    seed(state, [
      entry('1', fileName: 'Report.PDF'),
      entry('2', fileName: 'photo.jpg', user: 'Pixel Seven'),
      entry('3', fileName: 'notes.txt'),
    ]);

    state.searchQuery.value = 'report';
    expect(state.filteredHistory.map((e) => e.id), ['1']);

    state.searchQuery.value = 'pixel';
    expect(state.filteredHistory.map((e) => e.id), ['2']);

    state.searchQuery.value = '';
    expect(state.filteredHistory, hasLength(3));
  });

  test('direction filters split sent and received rows', () {
    final state = buildState();
    seed(state, [
      entry('sent-1'),
      entry('got-1', isSender: false),
    ]);

    state.updateFilters(
      const HistoryFilterState(direction: HistoryDirectionFilter.sent),
    );
    expect(state.filteredHistory.map((e) => e.id), ['sent-1']);

    state.updateFilters(
      const HistoryFilterState(direction: HistoryDirectionFilter.received),
    );
    expect(state.filteredHistory.map((e) => e.id), ['got-1']);
  });

  test('status filters accept every terminal spelling', () {
    final state = buildState();
    seed(state, [
      entry('ok', status: 'completed'),
      entry('accepted', status: 'Accepted'),
      entry('legacy-ok', status: 'Completed'),
      entry('skip', status: 'skipped'),
      entry('boom', status: 'failed'),
      entry('no', status: 'Rejected'),
      entry('bye', status: 'cancelled'),
      entry('t-out', status: 'timedout'),
      entry('timeout', status: 'timeout'),
      entry('wip', status: 'inprogress'),
      entry('moving', status: 'transferring'),
      entry('waiting', status: 'pending'),
      entry('other', status: 'weird'),
    ]);

    state.updateFilters(
      const HistoryFilterState(status: HistoryStatusFilter.success),
    );
    expect(state.filteredHistory.map((e) => e.id).toSet(),
        {'ok', 'accepted', 'legacy-ok', 'skip'});

    state.updateFilters(
      const HistoryFilterState(status: HistoryStatusFilter.failed),
    );
    expect(state.filteredHistory.map((e) => e.id).toSet(),
        {'boom', 'no', 'bye', 't-out', 'timeout'});
    state.updateFilters(
      const HistoryFilterState(status: HistoryStatusFilter.pending),
    );
    expect(state.filteredHistory.map((e) => e.id).toSet(),
        {'wip', 'moving', 'waiting'});
  });

  test('date range bounds are inclusive', () {
    final state = buildState();
    final from = DateTime.fromMillisecondsSinceEpoch(1000);
    final to = DateTime.fromMillisecondsSinceEpoch(3000);
    seed(state, [
      entry('early', timestamp: DateTime.fromMillisecondsSinceEpoch(500)),
      entry('from-edge', timestamp: from),
      entry('middle', timestamp: DateTime.fromMillisecondsSinceEpoch(2000)),
      entry('to-edge', timestamp: to),
      entry('late', timestamp: DateTime.fromMillisecondsSinceEpoch(9000)),
    ]);

    state.updateFilters(HistoryFilterState(from: from, to: to));

    expect(
      state.filteredHistory.map((e) => e.id).toSet(),
      {'from-edge', 'middle', 'to-edge'},
    );
  });

  test('route filter matches attached transfer metadata labels', () {
    final state = buildState();
    seed(state, [entry('direct-1'), entry('relay-1')]);
    Zap.find<TransferHistoryMetadataService>().attachToHistory(
      'relay-1',
      fallback: const TransferHistoryMetadata(
        historyId: 'relay-1',
        routeType: TransferRouteType.relay,
      ),
    );

    state.updateFilters(const HistoryFilterState(route: 'rela'));
    expect(state.filteredHistory.map((e) => e.id), ['relay-1']);
  });

  test('category filters group files by extension', () {
    final state = buildState();
    seed(state, [
      entry('img', fileName: 'cat.PNG'),
      entry('vid', fileName: 'clip.mkv'),
      entry('aud', fileName: 'song.flac'),
      entry('doc', fileName: 'cv.pdf'),
      entry('arc', fileName: 'bundle.7z'),
      entry('noext', fileName: 'LICENSE'),
    ]);

    final expectations = {
      HistoryCategory.images: {'img'},
      HistoryCategory.videos: {'vid'},
      HistoryCategory.audio: {'aud'},
      HistoryCategory.documents: {'doc'},
      HistoryCategory.archives: {'arc'},
    };
    expectations.forEach((category, expectedIds) {
      state.updateFilters(HistoryFilterState(category: category));
      expect(
        state.filteredHistory.map((e) => e.id).toSet(),
        expectedIds,
        reason: '$category should keep only $expectedIds',
      );
    });
  });

  test('clearFilters restores the default view', () {
    final state = buildState();
    seed(state, [entry('sent-1'), entry('got-1', isSender: false)]);
    state.updateFilters(
      const HistoryFilterState(direction: HistoryDirectionFilter.received),
    );
    expect(state.filteredHistory, hasLength(1));

    state.clearFilters();

    expect(state.filteredHistory, hasLength(2));
  });

  test('analytics aggregates direction, bytes, outcomes, and trend windows',
      () {
    final state = buildState();
    final now = DateTime.now();
    seed(state, [
      entry('recent-sent',
          fileSize: 100, timestamp: now.subtract(const Duration(hours: 1))),
      entry('recent-failed',
          fileSize: 50,
          status: 'failed',
          timestamp: now.subtract(const Duration(hours: 2))),
      entry('old-received',
          fileSize: 25,
          isSender: false,
          status: 'inprogress',
          timestamp: now.subtract(const Duration(days: 10))),
    ]);

    final snapshot = state.analytics;

    expect(snapshot.total, 3);
    expect(snapshot.sentCount, 2);
    expect(snapshot.receivedCount, 1);
    expect(snapshot.totalBytes, 175);
    expect(snapshot.successCount, 1);
    expect(snapshot.failureCount, 1);
    expect(snapshot.trendDeltaCount, 1);
    expect(snapshot.trendPercent, 100.0);
  });

  test('loadHistory and loadRecentTerminalHistory use their limits', () async {
    final state = buildState();
    historyService.nextHistory = [entry('from-db'), entry('from-db-2')];

    await state.loadHistory();

    expect(state.history, hasLength(2));

    await state.loadRecentTerminalHistory();

    expect(historyService.historyLimits, [50, 100]);
  });

  test('clearHistory wipes local views and stored metadata', () async {
    final state = buildState();
    seed(state, [entry('1')]);
    state.recentTerminalHistory.add(entry('2'));
    Zap.find<TransferHistoryMetadataService>().attachToHistory('1',
        fallback: const TransferHistoryMetadata(
          historyId: '1',
        ));

    await state.clearHistory();

    expect(historyService.clearCalls, 1);
    expect(state.history, isEmpty);
    expect(state.recentTerminalHistory, isEmpty);
    expect(Zap.find<TransferHistoryMetadataService>().metadataForHistory('1'),
        isNull);
  });

  test('clearHistory survives a failing backend without throwing', () async {
    final state = buildState();
    seed(state, [entry('kept')]);
    historyService.failClear = true;

    await state.clearHistory();

    expect(historyService.clearCalls, 1);
    expect(state.history, hasLength(1));
  });

  test('removeEntry reports success and failure without toasting in bulk',
      () async {
    final state = buildState();
    historyService.failDeleteIds.add('bad');

    expect(await state.removeEntry(entry('ok'), showToast: false), isTrue);
    expect(await state.removeEntry(entry('bad'), showToast: false), isFalse);
    expect(historyService.deletedIds, ['ok']);
  });

  test('removeSelectedEntries removes loaded rows and ends selection',
      () async {
    final state = buildState();
    seed(state, [entry('a'), entry('b'), entry('c')]);
    historyService.failDeleteIds.add('b');
    state.toggleBulkSelectionMode(true);
    for (final id in ['a', 'b', 'c', 'gone']) {
      state.toggleBulkEntry(id);
    }

    await state.removeSelectedEntries();

    expect(historyService.deletedIds, ['a', 'c']);
    expect(state.bulkState.value.enabled, isFalse);
    expect(state.bulkState.value.ids, isEmpty);
  });

  test('removeSelectedEntries resolves ids outside the loaded window',
      () async {
    final state = buildState();
    seed(state, [entry('a')]);
    historyService.storedOnly['old'] = entry('old');
    state.toggleBulkSelectionMode(true);
    for (final id in ['a', 'old', 'gone']) {
      state.toggleBulkEntry(id);
    }

    await state.removeSelectedEntries();

    expect(historyService.deletedIds, ['a', 'old']);
  });
}
