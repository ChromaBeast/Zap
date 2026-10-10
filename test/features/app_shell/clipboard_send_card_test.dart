import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/app_shell/widgets/clipboard_send_card.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/state/zap.dart';

void main() {
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
  });
  tearDown(Zap.reset);
  for (final content in ['https://example.com/document', 'A copied note']) {
    testWidgets('clipboard sends $content as a text file and dismisses',
        (tester) async {
      final workflow = Zap.put<RemoteShareWorkflow>(_Workflow()) as _Workflow;
      var dismissals = 0;
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: ClipboardSendCard(
        text: content,
        onDismiss: () => dismissals++,
      ))));
      expect(
          find.text(content.startsWith('https')
              ? 'Share copied link'
              : 'Share copied text'),
          findsOneWidget);
      await tester.runAsync(() async {
        await tester.tap(find.text('Send to device'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      expect(workflow.selectedFiles, hasLength(1));
      final file = workflow.selectedFiles.single;
      expect(
          file.name,
          content.startsWith('https')
              ? 'clipboard_link.txt'
              : 'clipboard_note.txt');
      expect(File(file.path!).readAsStringSync(), content);
      expect(file.size, content.length);
      expect(workflow.pickerCalls, 1);
      expect(dismissals, 1);
      File(file.path!).deleteSync();
    });
  }

  testWidgets('dismiss removes suggestion without preparing a transfer',
      (tester) async {
    final workflow = Zap.put<RemoteShareWorkflow>(_Workflow()) as _Workflow;
    var dismissed = false;
    await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
            body: ClipboardSendCard(
                text: '  note  ', onDismiss: () => dismissed = true))));
    expect(find.text('note'), findsOneWidget);
    await tester.tap(find.byTooltip('Dismiss'));
    expect(dismissed, isTrue);
    expect(workflow.selectedFiles, isEmpty);
    expect(workflow.pickerCalls, 0);
  });
}

class _Workflow extends Fake implements RemoteShareWorkflow {
  @override
  final selectedFiles = <ShareableFile>[].signal;
  int pickerCalls = 0;
  @override
  void onInit() {}
  @override
  void onClose() {}
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
  @override
  Future<void> showSendTargetPicker(
      {bool pickIfEmpty = true, bool allowChangeFiles = true}) async {
    expect(pickIfEmpty, isFalse);
    expect(allowChangeFiles, isFalse);
    pickerCalls++;
  }
}
