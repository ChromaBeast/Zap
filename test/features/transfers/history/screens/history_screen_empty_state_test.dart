import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/screens/history_screen.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/state/zap.dart';

void main() {
  late _History state;

  setUp(() {
    Zap.reset();
    Zap.testMode = true;
    Zap.put<HistoryService>(_HistoryService());
    Zap.put<TransferHistoryMetadataService>(_Metadata());
    state =
        Zap.put<HistoryFeatureState>(_History(), permanent: true) as _History;
  });

  tearDown(Zap.reset);

  TransferHistoryTableData row(String id) => TransferHistoryTableData(
        id: id,
        fileName: '$id.txt',
        fileSize: 1,
        userOrDeviceName: 'Peer',
        isSender: true,
        timestamp: DateTime.now(),
        status: 'completed',
      );

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [historyStateProvider.overrideWith((ref) => state)],
        child: const MaterialApp(home: HistoryScreen()),
      ),
    );
    await tester.pump();
  }

  testWidgets('empty history keeps the "No transfers yet" state',
      (tester) async {
    await pump(tester);

    expect(find.text('No transfers yet'), findsOneWidget);
    expect(find.text('No matches'), findsNothing);
  });

  testWidgets('type filter chips are hidden while history is empty',
      (tester) async {
    await pump(tester);
    expect(find.byType(ChoiceChip), findsNothing);
  });

  testWidgets('type filter chips show once there is an entry', (tester) async {
    state.history.assignAll([row('report')]);
    await pump(tester);
    expect(find.byType(ChoiceChip), findsWidgets);
    expect(find.text('All files'), findsOneWidget);
  });

  testWidgets('a search with no hits offers to clear filters', (tester) async {
    state.history.assignAll([row('report')]);
    state.searchQuery.value = 'zzz';
    await pump(tester);

    expect(find.text('No matches'), findsOneWidget);
    expect(find.text('No transfers yet'), findsNothing);

    await tester.tap(find.text('Clear filters'));
    await tester.pump();

    expect(state.searchQuery.value, isEmpty);
    expect(find.text('report.txt'), findsOneWidget);
  });

  testWidgets('shows progress while older history is being searched',
      (tester) async {
    state.history.assignAll([row('report')]);
    state.searchQuery.value = 'zzz';
    state.isSearchingOlder.value = true;
    await pump(tester);

    expect(find.text('Searching older transfers…'), findsOneWidget);
    expect(find.text('No matches'), findsNothing);
  });
}

class _History extends HistoryFeatureState {
  @override
  void onInit() {}
  @override
  void onClose() {}
}

class _HistoryService extends Fake implements HistoryService {
  @override
  void onInit() {}
  @override
  void onClose() {}
}

class _Metadata extends Fake implements TransferHistoryMetadataService {
  @override
  void onInit() {}
  @override
  void onClose() {}
  @override
  TransferHistoryMetadata? metadataForHistory(String id) => null;
  @override
  List<TransferHistoryMetadata> metadataForBatch(String? batch) => const [];
}
