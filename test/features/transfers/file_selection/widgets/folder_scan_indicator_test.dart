import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/file_selection/models/selection_models.dart';
import 'package:zap/features/transfers/file_selection/widgets/folder_scan_indicator.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/state/zap.dart';

void main() {
  testWidgets('shows live file count while scanning and cancels on tap',
      (tester) async {
    final controller = _FakeRemoteShareWorkflow();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: FolderScanIndicator(controller: controller)),
    ));
    expect(find.byType(CircularProgressIndicator), findsNothing);

    controller.folderScanState.value =
        const FolderScanState(isScanning: true, filesFound: 128);
    await tester.pump();
    expect(find.text('Scanning folder… 128 files'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pump();
    expect(controller.cancelCalls, 1);

    controller.folderScanState.value = const FolderScanState();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

class _FakeRemoteShareWorkflow extends Fake implements RemoteShareWorkflow {
  @override
  final folderScanState = const FolderScanState().signal;
  int cancelCalls = 0;

  @override
  void cancelFolderScan() => cancelCalls++;
}
