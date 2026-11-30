import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/file_selection/widgets/add_files_zone.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/widgets/sections/action_buttons_section.dart';
import 'package:zap/shared/state/zap.dart';

void main() {
  tearDown(() async => Zap.reset());

  testWidgets('browse offers honest picker and keyboard activation',
      (tester) async {
    final workflow = _Workflow();
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
      body: AddFilesZone(controller: workflow),
    )));
    expect(find.text('Browse files'), findsOneWidget);
    expect(find.byType(DragTarget<Object>), findsNothing);
    expect(find.textContaining('drop'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(workflow.picks, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(workflow.picks, 2);
  });

  testWidgets('send action supports keyboard activation', (tester) async {
    final workflow = _Workflow();
    Zap.put<RemoteShareWorkflow>(workflow);
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
      body: ActionButtonsSection(),
    )));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(workflow.sends, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(workflow.sends, 2);
    expect(tester.takeException(), isNull);
  });
}

class _Workflow extends Fake implements RemoteShareWorkflow {
  int picks = 0;
  int sends = 0;

  @override
  void onInit() {}

  @override
  void onClose() {}

  @override
  Future<void> pickFiles(
      {FileType type = FileType.any,
      List<String>? allowedExtensions,
      bool replaceSelection = false}) async {
    picks++;
  }

  @override
  Future<void> beginUnifiedSendFlow() async {
    sends++;
  }
}
