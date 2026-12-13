import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/widgets/history_batch_item_widget.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../../shared/fake_encrypted_local_storage.dart';
import '../../../../shared/get_storage_test_support.dart';

void main() {
  late HistoryFeatureState controller;

  setUp(() async {
    Zap.reset();
    Zap.testMode = true;
    final storage = await initTestStorage('history_batch_item_test');
    Zap.put<TransferHistoryMetadataService>(
      TransferHistoryMetadataService(
        storage: storage,
        encryptedStorage: FakeEncryptedLocalStorage(),
      ),
    );
    Zap.put<HistoryService>(_FakeHistoryService());
    controller = Zap.put(HistoryFeatureState(), permanent: true);
  });

  tearDown(Zap.reset);

  void ignoreSheetTileDebugNoise() {
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      if ('${details.exception}'.contains('ink splashes may be invisible')) {
        return;
      }
      previous?.call(details);
    };
  }

  Future<void> pumpHost(
    WidgetTester tester, {
    ThemeData? theme,
    required Widget child,
  }) async {
    await tester.pumpWidget(
      MaterialApp.router(routerConfig: _testRouter(child), theme: theme),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders metadata labels, badges, size, and status',
      (tester) async {
    const metadata = TransferHistoryMetadata(
      historyId: 'i-1',
      batchId: 'batch-1',
      receiverLabel: 'Pixel 9',
      routeType: TransferRouteType.direct,
      encrypted: true,
      status: 'completed',
    );
    await pumpHost(
      tester,
      child: HistoryBatchItemWidget(
        items: _items(),
        metadata: metadata,
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('2 files'), findsOneWidget);
    expect(find.text('Pixel 9'), findsOneWidget);
    expect(find.text('Direct'), findsOneWidget);
    expect(find.text('Encrypted'), findsOneWidget);
    // Successful batches show no status pill.
    expect(find.text('Completed'), findsNothing);
    expect(find.text('3 KB'), findsOneWidget);
    expect(find.text('Resend batch'), findsOneWidget);
  });

  testWidgets('falls back to device name and unknown route without metadata',
      (tester) async {
    await pumpHost(tester, child: HistoryBatchItemWidget(items: _items()));

    expect(tester.takeException(), isNull);
    expect(find.text('Nexus 7'), findsOneWidget);
    expect(find.text('Unknown'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
    expect(find.text('Failed'), findsOneWidget);
  });

  testWidgets('tapping the row opens the transfer proof sheet', (tester) async {
    ignoreSheetTileDebugNoise();
    await pumpHost(tester, child: HistoryBatchItemWidget(items: _items()));

    await tester.tap(find.text('2 files'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Batch summary'), findsOneWidget);
    expect(find.text('photo-1.jpg'), findsWidgets);
    expect(find.text('photo-2.jpg'), findsWidgets);
  });

  testWidgets('resend batch degrades gracefully when files are missing',
      (tester) async {
    final items = _items();
    controller.history.assignAll(items);
    Zap.find<TransferHistoryMetadataService>()
      ..attachToHistory(
        'i-1',
        fallback: const TransferHistoryMetadata(
          historyId: 'i-1',
          batchId: 'batch-1',
        ),
      )
      ..attachToHistory(
        'i-2',
        fallback: const TransferHistoryMetadata(
          historyId: 'i-2',
          batchId: 'batch-1',
        ),
      );

    await pumpHost(
      tester,
      child: HistoryBatchItemWidget(
        items: items,
        metadata: const TransferHistoryMetadata(
          historyId: 'i-1',
          batchId: 'batch-1',
        ),
      ),
    );

    await tester.tap(find.text('Resend batch'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('2 files'), findsOneWidget);
  });

  testWidgets('renders under dark tokens', (tester) async {
    await pumpHost(
      tester,
      theme: ThemeData.dark(),
      child: HistoryBatchItemWidget(items: _items()),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('2 files'), findsOneWidget);
  });
}

GoRouter _testRouter(Widget root) {
  return GoRouter(
    navigatorKey: appRootNavigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => Scaffold(body: root),
      ),
      GoRoute(
        path: AppRoutes.fileDetails,
        builder: (_, __) => const Scaffold(body: Text('file-details-route')),
      ),
    ],
  );
}

List<TransferHistoryTableData> _items() {
  return [
    TransferHistoryTableData(
      id: 'i-1',
      fileName: 'photo-1.jpg',
      fileSize: 1024,
      userOrDeviceName: 'Nexus 7',
      isSender: true,
      timestamp: DateTime(2026, 4, 11, 12),
      status: 'failed',
      filePath: null,
    ),
    TransferHistoryTableData(
      id: 'i-2',
      fileName: 'photo-2.jpg',
      fileSize: 2048,
      userOrDeviceName: 'Nexus 7',
      isSender: true,
      timestamp: DateTime(2026, 4, 11, 12, 0, 1),
      status: 'failed',
      filePath: null,
    ),
  ];
}

class _FakeHistoryService extends Fake implements HistoryService {
  @override
  void onInit() {}

  @override
  void onClose() {}

  @override
  Future<List<TransferHistoryTableData>> getHistory({int limit = 50}) async =>
      const [];

  @override
  Stream<List<TransferHistoryTableData>> watchHistory({int limit = 50}) =>
      const Stream.empty();

  @override
  Stream<List<TransferHistoryTableData>> watchTerminalHistory(
          {int limit = 100}) =>
      const Stream.empty();
}
