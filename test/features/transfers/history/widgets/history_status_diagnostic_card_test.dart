import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/history/widgets/history_status_diagnostic_card.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';

void main() {
  TransferHistoryTableData makeEntry({
    required String status,
    String fileName = 'test.pdf',
  }) {
    return TransferHistoryTableData(
      id: 'h-1',
      fileName: fileName,
      fileSize: 1024,
      userOrDeviceName: 'Device B',
      isSender: true,
      timestamp: DateTime.now(),
      status: status,
    );
  }

  testWidgets('renders completed badge and route label', (tester) async {
    final entry = makeEntry(status: 'completed');
    const metadata = TransferHistoryMetadata(
      historyId: 'h-1',
      routeType: TransferRouteType.direct,
      status: 'completed',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HistoryStatusDiagnosticCard(item: entry, metadata: metadata),
        ),
      ),
    );

    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Direct'), findsOneWidget);
  });

  testWidgets('renders cancelled badge and diagnostic detail', (tester) async {
    final entry = makeEntry(status: 'cancelled');
    const metadata = TransferHistoryMetadata(
      historyId: 'h-1',
      routeType: TransferRouteType.relay,
      status: 'cancelled',
      detail: 'Cancelled by receiver.',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HistoryStatusDiagnosticCard(item: entry, metadata: metadata),
        ),
      ),
    );

    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Relay'), findsOneWidget);
    expect(find.text('Cancelled by receiver.'), findsOneWidget);
  });

  testWidgets('renders failed badge and network failure explanation',
      (tester) async {
    final entry = makeEntry(status: 'failed');
    const metadata = TransferHistoryMetadata(
      historyId: 'h-1',
      status: 'failed',
      detail: 'WebRTC connection failed (direct and relay paths failed).',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HistoryStatusDiagnosticCard(item: entry, metadata: metadata),
        ),
      ),
    );

    expect(find.text('Failed'), findsOneWidget);
    expect(
      find.text('WebRTC connection failed (direct and relay paths failed).'),
      findsOneWidget,
    );
  });
}
