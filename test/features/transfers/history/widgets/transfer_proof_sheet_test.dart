import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/widgets/transfer_proof_sheet.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/core/widgets/widgets.dart';

import '../../../../shared/fake_encrypted_local_storage.dart';
import '../../../../shared/get_storage_test_support.dart';

void main() {
  late HistoryFeatureState controller;

  setUp(() async {
    Zap.reset();
    Zap.testMode = true;
    final storage = await initTestStorage('transfer_proof_sheet_test');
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

  Future<void> pumpHost(WidgetTester tester, {ThemeData? theme}) async {
    await tester.pumpWidget(
      MaterialApp.router(routerConfig: _testRouter(), theme: theme),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('showForEntry renders the success summary for a sent file',
      (tester) async {
    await pumpHost(tester);
    TransferProofSheet.showForEntry(_entry(), controller);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Transfer summary'), findsOneWidget);
    expect(find.text('Transfer successful'), findsOneWidget);
    expect(find.text('1 KB'), findsOneWidget);
    expect(find.text('Sent to:'), findsOneWidget);
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('View details'), findsOneWidget);
    expect(find.text('Resend'), findsOneWidget);
    expect(find.text('Batch summary'), findsNothing);
    expect(find.byType(AppToggle), findsNothing);
  });

  testWidgets('failed received entry offers a working auto-resume toggle',
      (tester) async {
    ignoreSheetTileDebugNoise();
    await pumpHost(tester);
    TransferProofSheet.showForEntry(
      _entry(status: 'failed', isSender: false, user: 'Bob'),
      controller,
    );
    await tester.pumpAndSettle();

    expect(find.text('Transfer failed'), findsOneWidget);
    expect(find.text('Received from:'), findsOneWidget);
    expect(find.text('Auto-resume on reconnect'), findsOneWidget);
    expect(
      find.text('Starts transfer automatically when peer is online'),
      findsOneWidget,
    );
    expect(
      tester.widget<AppToggle>(find.byType(AppToggle)).value,
      isFalse,
    );

    await tester.tap(find.byType(AppToggle));
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      tester.widget<AppToggle>(find.byType(AppToggle)).value,
      isTrue,
    );
  });

  testWidgets('batch mode lists every file with its size and total',
      (tester) async {
    await pumpHost(tester);
    TransferProofSheet.showForBatch(
        'Holiday photos',
        [
          _entry(id: 'h-1', fileName: 'alpha.pdf', fileSize: 1024),
          _entry(id: 'h-2', fileName: 'beta.jpg', fileSize: 2048),
        ],
        null);
    await tester.pumpAndSettle();

    expect(find.text('Batch summary'), findsOneWidget);
    expect(find.text('3 KB'), findsOneWidget);
    expect(find.text('alpha.pdf'), findsOneWidget);
    expect(find.text('beta.jpg'), findsOneWidget);
    expect(find.text('1 KB'), findsOneWidget);
    expect(find.text('2 KB'), findsOneWidget);
    expect(find.text('Resend batch'), findsOneWidget);
    expect(find.byType(AppToggle), findsNothing);
  });

  testWidgets('resend degrades gracefully when the file is gone',
      (tester) async {
    await pumpHost(tester);
    TransferProofSheet.showForEntry(_entry(), controller);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Resend'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Transfer summary'), findsNothing);
  });

  testWidgets('view details opens the file details route', (tester) async {
    await pumpHost(tester);
    TransferProofSheet.showForEntry(_entry(), controller);
    await tester.pumpAndSettle();

    await tester.tap(find.text('View details'));
    await tester.pumpAndSettle();

    expect(find.text('file-details-route'), findsOneWidget);
  });

  testWidgets('long batch file names ellipsize on one line', (tester) async {
    final longName = '${'l' * 70}.pdf';
    await pumpHost(tester);
    TransferProofSheet.showForBatch(
        'Docs',
        [
          _entry(id: 'h-1', fileName: longName),
          _entry(id: 'h-2', fileName: 'beta.jpg'),
        ],
        null);
    await tester.pumpAndSettle();

    final rowText = tester.widget<Text>(find.text(longName));
    expect(rowText.maxLines, 1);
    expect(rowText.overflow, TextOverflow.ellipsis);
  });

  testWidgets('renders the timed-out failure branch under dark tokens',
      (tester) async {
    ignoreSheetTileDebugNoise();
    await pumpHost(tester, theme: ThemeData.dark());
    TransferProofSheet.showForEntry(_entry(status: 'timeout'), controller);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Transfer failed'), findsOneWidget);
    expect(find.byType(AppToggle), findsOneWidget);
  });
}

GoRouter _testRouter() {
  return GoRouter(
    navigatorKey: appRootNavigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => const Scaffold(body: SizedBox.shrink()),
      ),
      GoRoute(
        path: AppRoutes.fileDetails,
        builder: (_, __) => const Scaffold(body: Text('file-details-route')),
      ),
      GoRoute(
        path: AppRoutes.fileSelection,
        builder: (_, __) => const Scaffold(body: Text('file-selection-route')),
      ),
    ],
  );
}

TransferHistoryTableData _entry({
  String id = 'h-1',
  String fileName = 'report.pdf',
  int fileSize = 1024,
  String user = 'Alice',
  bool isSender = true,
  String status = 'completed',
  String? filePath,
}) {
  return TransferHistoryTableData(
    id: id,
    fileName: fileName,
    fileSize: fileSize,
    userOrDeviceName: user,
    isSender: isSender,
    timestamp: DateTime(2026, 4, 11, 12),
    status: status,
    filePath: filePath,
  );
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
