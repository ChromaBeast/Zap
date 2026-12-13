import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/file_selection/widgets/add_files_menu_button.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/widgets/sections/action_buttons_section.dart';
import 'package:zap/shared/state/zap.dart';

void main() {
  tearDown(() async => Zap.reset());

  testWidgets('Add files menu opens and picks from the keyboard',
      (tester) async {
    final workflow = _Workflow();
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
      body: AddFilesMenuButton(controller: workflow),
    )));
    expect(find.text('Add files'), findsOneWidget);
    expect(find.byType(DragTarget<Object>), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('All files'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(workflow.picks, 1);
    expect(tester.takeException(), isNull);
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
