import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/models/history_filter_models.dart';
import 'package:zap/features/transfers/history/screens/file_details_screen.dart';
import 'package:zap/features/transfers/history/widgets/history_item_widget.dart';
import 'package:zap/features/transfers/history/widgets/history_timeline_list.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/state/zap.dart';

void main() {
  late _History history;
  late _Metadata metadata;
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
    Zap.put<HistoryService>(_HistoryService());
    metadata =
        Zap.put<TransferHistoryMetadataService>(_Metadata()) as _Metadata;
    history = Zap.put<HistoryFeatureState>(_History()) as _History;
  });
  tearDown(Zap.reset);

  testWidgets(
      'row actions delegate open, reveal, remove, and confirmed deletion',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final item = _item('report.pdf', path: '/saved/report.pdf');
    await _pump(tester, HistoryItemWidget(item: item));
    expect(find.textContaining('Sent to Pixel · '), findsOneWidget);
    expect(find.text('1 KB'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    for (final action in ['Open', 'Reveal', 'Remove from history']) {
      await tester.tap(find.byTooltip('More actions'));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text(action));
        await Future<void>.delayed(const Duration(milliseconds: 20));
      });
      await tester.pumpAndSettle();
    }
    expect(history.actions, ['remove:report.pdf:false']);
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete file and history'));
    await tester.pumpAndSettle();
    expect(find.text('Delete file'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(history.actions, hasLength(1));
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete file and history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(history.actions.last, 'remove:report.pdf:true');
  });

  testWidgets('details navigate and missing paths omit file actions',
      (tester) async {
    await _pump(
        tester, HistoryItemWidget(item: _item('failed.txt', status: 'failed')));
    expect(find.text('Failed'), findsOneWidget);
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    expect(find.text('Open'), findsNothing);
    expect(find.text('Delete file and history'), findsNothing);
    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    expect(find.text('details:failed.txt'), findsOneWidget);
  });

  testWidgets('bulk mode toggles checkbox through tapping and long pressing',
      (tester) async {
    final item = _item('pending.txt', status: 'pending', peer: '');
    history.bulkState.value = const HistoryBulkSelectionState(enabled: true);
    Future<void> pump() => _pump(tester, HistoryItemWidget(item: item));
    await pump();
    expect(find.textContaining('Sent · '), findsOneWidget);
    expect(find.byTooltip('More actions'), findsNothing);
    await tester.tap(find.text('pending.txt'));
    expect(history.bulkState.value.ids, {'pending.txt'});
    await pump();
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    await tester.tap(find.byType(Checkbox));
    expect(history.bulkState.value.ids, isEmpty);
    await tester.longPress(find.text('pending.txt'));
    expect(history.bulkState.value.ids, {'pending.txt'});
  });

  testWidgets('overflow menu Select enters bulk mode with the row selected',
      (tester) async {
    await _pump(tester, HistoryItemWidget(item: _item('pick.txt')));
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(history.bulkState.value.enabled, isTrue);
    expect(history.bulkState.value.ids, {'pick.txt'});
  });

  testWidgets('long pressing opens a preview outside bulk mode',
      (tester) async {
    await _pump(tester, HistoryItemWidget(item: _item('document.txt')));
    await tester.longPress(find.text('document.txt'));
    await tester.pumpAndSettle();
    expect(find.text('View details'), findsOneWidget);
  });

  testWidgets('timeline orders day sections and merges each batch once',
      (tester) async {
    final now = DateTime.now();
    final today = _item('today.txt', at: now);
    final yesterday =
        _item('yesterday.txt', at: now.subtract(const Duration(days: 1)));
    final earlier =
        _item('earlier.txt', at: now.subtract(const Duration(days: 10)));
    final batchOne = _item('one.txt', at: now);
    final batchTwo = _item('two.txt', at: now);
    history.history.assignAll([earlier, batchOne, yesterday, today, batchTwo]);
    metadata.entries = {
      for (final item in [batchOne, batchTwo])
        item.id: TransferHistoryMetadata(historyId: item.id, batchId: 'batch'),
    };
    await _pump(tester, HistoryTimelineList(history: history.history));
    expect(find.text('TODAY'), findsOneWidget);
    expect(find.text('YESTERDAY'), findsOneWidget);
    // Older entries are grouped under their month, e.g. "NOVEMBER 2026".
    final monthLabel = DateFormat.yMMMM()
        .format(now.subtract(const Duration(days: 10)))
        .toUpperCase();
    expect(find.text(monthLabel), findsOneWidget);
    expect(find.text('2 files'), findsOneWidget);
    expect(find.text('one.txt'), findsNothing);
    expect(find.text('two.txt'), findsNothing);
    expect(tester.getTopLeft(find.text('TODAY')).dy,
        lessThan(tester.getTopLeft(find.text('YESTERDAY')).dy));
    expect(tester.getTopLeft(find.text('YESTERDAY')).dy,
        lessThan(tester.getTopLeft(find.text(monthLabel)).dy));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'file details explain local availability and allow retry preferences',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final item =
        _item('failed.pdf', status: 'failed', path: '/missing/report.pdf');
    metadata.entries[item.id] = TransferHistoryMetadata(
        historyId: item.id,
        routeType: TransferRouteType.direct,
        encrypted: true,
        status: 'failed');
    await _pump(tester, HistoryItemWidget(item: item), realDetails: true);
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    for (var i = 0;
        i < 40 && find.text('Not on device').evaluate().isEmpty;
        i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    expect(find.text('File & Transfer Details'), findsOneWidget);
    expect(find.text('Not on device'), findsOneWidget);
    expect(find.text('End-to-end encrypted'), findsOneWidget);
    expect(find.text('Sent file'), findsOneWidget);
    expect(find.text('Auto-resume on reconnect'), findsOneWidget);
    await tester.tap(find.text('Auto-resume on reconnect'));
    await tester.pump();
    expect(history.isAutoResumeEnabled(item.id), isTrue);
    expect(find.text('Share receipt'), findsOneWidget);
    expect(find.text('Resend file'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

TransferHistoryTableData _item(String name,
        {String? path,
        String status = 'completed',
        String peer = 'Pixel',
        DateTime? at}) =>
    TransferHistoryTableData(
        id: name,
        fileName: name,
        fileSize: 1024,
        userOrDeviceName: peer,
        isSender: true,
        timestamp: at ?? DateTime.now(),
        status: status,
        filePath: path);

Future<void> _pump(WidgetTester tester, Widget child,
    {bool realDetails = false}) async {
  final router = GoRouter(navigatorKey: appRootNavigatorKey, routes: [
    GoRoute(path: '/', builder: (_, __) => Scaffold(body: child)),
    GoRoute(
        path: AppRoutes.fileDetails,
        builder: (_, __) => realDetails
            ? const FileDetailsScreen()
            : Scaffold(
                body: Text(
                    'details:${(Zap.arguments as TransferHistoryTableData).id}'),
              )),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(MaterialApp.router(routerConfig: router));
  await tester.pumpAndSettle();
}

class _History extends HistoryFeatureState {
  final actions = <String>[];
  @override
  void onInit() {}
  @override
  void onClose() {}
  @override
  Future<bool> removeEntry(TransferHistoryTableData item,
      {bool deleteFile = false, bool showToast = true}) async {
    actions.add('remove:${item.id}:$deleteFile');
    return true;
  }
}

class _HistoryService extends Fake implements HistoryService {
  @override
  void onInit() {}
  @override
  void onClose() {}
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
