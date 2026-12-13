import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/screens/history_screen.dart';
import 'package:zap/features/transfers/history/widgets/history_style.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/state/zap.dart';

/// History rows show a status pill only when a transfer did not succeed, and
/// the header carries no transfer totals (those live on Profile).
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

  TransferHistoryTableData row(String id, String status) =>
      TransferHistoryTableData(
        id: id,
        fileName: '$id.txt',
        fileSize: 2048,
        userOrDeviceName: 'Peer',
        isSender: true,
        timestamp: DateTime.now(),
        status: status,
      );

  Future<void> pump(WidgetTester tester, ThemeData theme) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [historyStateProvider.overrideWith((ref) => state)],
        child: MaterialApp(theme: theme, home: const HistoryScreen()),
      ),
    );
    await tester.pump();
  }

  for (final (name, theme) in [
    ('light', AppTheme.lightTheme),
    ('dark', AppTheme.darkTheme),
  ]) {
    testWidgets('$name: only failed and cancelled rows carry a pill',
        (tester) async {
      state.history.assignAll([
        row('done', 'completed'),
        row('broken', 'failed'),
        row('stopped', 'cancelled'),
      ]);
      await pump(tester, theme);

      expect(tester.takeException(), isNull);
      expect(find.text('done.txt'), findsOneWidget);
      expect(find.text('Completed'), findsNothing);
      expect(find.text('Failed'), findsOneWidget);
      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.byType(HistoryStatusPill), findsNWidgets(2));
    });

    testWidgets('$name: header shows the title without transfer totals',
        (tester) async {
      state.history.assignAll([row('done', 'completed')]);
      await pump(tester, theme);

      expect(tester.takeException(), isNull);
      expect(find.text('History'), findsWidgets);
      expect(find.textContaining('transfers'), findsNothing);
      expect(find.textContaining('volume'), findsNothing);
      expect(find.textContaining('sent'), findsNothing);
    });
  }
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
