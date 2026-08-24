import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/file_selection/widgets/file_selection_composer_summary.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/state/zap.dart';

void main() {
  Future<_FakeRemoteShareWorkflow> pumpSummary(
    WidgetTester tester, {
    ThemeData? theme,
  }) async {
    final controller = _FakeRemoteShareWorkflow();
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: FileSelectionComposerSummary(controller: controller),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return controller;
  }

  testWidgets('empty queue shows guidance and zero metrics', (tester) async {
    await pumpSummary(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Build your send queue'), findsOneWidget);
    expect(
      find.text('Pick files first, then choose a target.'),
      findsOneWidget,
    );
    expect(find.text('Files'), findsOneWidget);
    expect(find.text('Size'), findsOneWidget);
    expect(find.text('Estimated'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('0 KB'), findsOneWidget);
    expect(find.text('--'), findsOneWidget);
  });

  testWidgets('ready state summarizes a valid selection', (tester) async {
    final controller = await pumpSummary(tester);
    controller.selectedFiles.assignAll([
      ShareableFile(name: 'a.bin', size: 1024, path: '/x/a.bin'),
      ShareableFile(name: 'b.bin', size: 2048, path: '/x/b.bin'),
    ]);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Ready for target selection'), findsOneWidget);
    expect(find.text('2 files'), findsOneWidget);
    expect(
      find.text('Selected 2 files - total 3 KB'),
      findsOneWidget,
    );
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3 KB'), findsOneWidget);
    expect(find.text('1s'), findsOneWidget);
  });

  testWidgets('single file uses the singular count label', (tester) async {
    final controller = await pumpSummary(tester);
    controller.selectedFiles
        .assignAll([ShareableFile(name: 'solo.txt', size: 512)]);
    await tester.pumpAndSettle();

    expect(find.text('1 file'), findsOneWidget);
    expect(find.text('Selected 1 file - total 512 B'), findsOneWidget);
  });

  testWidgets('invalid files raise a warning card and removal clears it',
      (tester) async {
    final controller = await pumpSummary(tester);
    controller.selectedFiles.assignAll([
      ShareableFile(name: 'good.bin', size: 1024, path: '/x/good.bin'),
      ShareableFile(name: 'broken.bin', size: 0, path: ''),
    ]);
    await tester.pumpAndSettle();

    expect(find.text('2 files'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(
      find.textContaining('file(s) are missing a path or are zero bytes'),
      findsOneWidget,
    );
    expect(find.text('Remove invalid files'), findsOneWidget);

    await tester.tap(find.text('Remove invalid files'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('1 file'), findsOneWidget);
    expect(find.text('Selected 1 file - total 1 KB'), findsOneWidget);
    expect(find.textContaining('missing a path'), findsNothing);
  });

  testWidgets('renders under light and dark tokens', (tester) async {
    final controller = await pumpSummary(tester);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: FileSelectionComposerSummary(controller: controller),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Build your send queue'), findsOneWidget);
  });

  test('estimated time label covers seconds, minutes, and empty queues', () {
    const bytesPerSecond = 24 * 1024 * 1024;
    FileSelectionSummary summary(int totalBytes) => FileSelectionSummary(
          fileCount: 1,
          totalBytes: totalBytes,
          invalidCount: 0,
        );

    expect(summary(bytesPerSecond ~/ 2).estimatedTimeLabel, '1s');
    expect(summary(120 * bytesPerSecond).estimatedTimeLabel, '2m');
    expect(summary(125 * bytesPerSecond).estimatedTimeLabel, '2m 5s');
    expect(
      const FileSelectionSummary(fileCount: 0, totalBytes: 0, invalidCount: 0)
          .estimatedTimeLabel,
      '--',
    );
  });
}

class _FakeRemoteShareWorkflow extends Fake implements RemoteShareWorkflow {
  @override
  final selectedFiles = <ShareableFile>[].signal;
}
