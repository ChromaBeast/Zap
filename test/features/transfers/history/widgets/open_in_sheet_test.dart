import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/transfers/history/widgets/open_in_sheet.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/state/zap.dart';

void main() {
  setUp(() {
    Zap.reset();
    Zap.testMode = true;
  });

  tearDown(Zap.reset);

  Future<void> pumpHost(WidgetTester tester, {ThemeData? theme}) async {
    await tester.pumpWidget(
      MaterialApp.router(routerConfig: _testRouter(), theme: theme),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders the file title, size line, and all actions',
      (tester) async {
    await pumpHost(tester);
    OpenInSheet.show(_item());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('report.pdf'), findsOneWidget);
    expect(find.textContaining('PDF File'), findsOneWidget);
    expect(find.textContaining('2 KB'), findsOneWidget);
    expect(find.text('Open with…'), findsOneWidget);
    expect(find.textContaining('Share file'), findsOneWidget);
    expect(find.textContaining('View details'), findsOneWidget);
    expect(find.text('Reveal'), findsOneWidget);
  });

  testWidgets('open action closes the sheet when the path is unavailable',
      (tester) async {
    await pumpHost(tester);
    OpenInSheet.show(_item());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open with…'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('report.pdf'), findsNothing);
  });

  testWidgets('open action tolerates a null file path', (tester) async {
    await pumpHost(tester);
    OpenInSheet.show(_item(filePath: null));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open with…'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('report.pdf'), findsNothing);
  });

  testWidgets('share action closes the sheet without crashing',
      (tester) async {
    await pumpHost(tester);
    OpenInSheet.show(_item());
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Share file'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('report.pdf'), findsNothing);
  });

  testWidgets('view details opens the file details route', (tester) async {
    await pumpHost(tester);
    OpenInSheet.show(_item());
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('View details'));
    await tester.pumpAndSettle();

    expect(find.text('file-details-route'), findsOneWidget);
  });

  testWidgets('long titles render under dark tokens', (tester) async {
    final longName = '${'long-file-name-' * 8}.pdf';
    await pumpHost(tester, theme: ThemeData.dark());
    OpenInSheet.show(_item(fileName: longName));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(longName), findsOneWidget);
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
    ],
  );
}

TransferHistoryTableData _item({
  String fileName = 'report.pdf',
  int fileSize = 2048,
  String? filePath = '/nonexistent/zap/report.pdf',
}) {
  return TransferHistoryTableData(
    id: 'h-1',
    fileName: fileName,
    fileSize: fileSize,
    userOrDeviceName: 'Alice',
    isSender: true,
    timestamp: DateTime(2026, 4, 11, 12),
    status: 'completed',
    filePath: filePath,
  );
}
