import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/utils/transfer_time_estimate.dart';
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
    final empty = summarizeSelectedFiles(const []);
    expect(fileSelectionStageLabel(empty), 'Build your send queue');
    expect(
      fileSelectionMessage(empty),
      'Pick files first, then choose a target.',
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
    final ready = summarizeSelectedFiles(controller.selectedFiles);
    expect(fileSelectionStageLabel(ready), 'Ready for target selection');
    expect(ready.countLabel, '2 files');
    expect(fileSelectionMessage(ready), 'Selected 2 files - total 3 KB');
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3 KB'), findsOneWidget);
    expect(find.text('1s'), findsOneWidget);
  });

  testWidgets('single file uses the singular count label', (tester) async {
    final controller = await pumpSummary(tester);
    controller.selectedFiles
        .assignAll([ShareableFile(name: 'solo.txt', size: 512)]);
    await tester.pumpAndSettle();

    final solo = summarizeSelectedFiles(controller.selectedFiles);
    expect(solo.countLabel, '1 file');
    expect(fileSelectionMessage(solo), 'Selected 1 file - total 512 B');
  });

  testWidgets('a selection over the friend limit says so before sending',
      (tester) async {
    final controller = await pumpSummary(tester);
    controller.selectedFiles.assignAll(
        [ShareableFile(name: 'small.bin', size: 1024, path: '/x/s.bin')]);
    await tester.pumpAndSettle();
    expect(find.textContaining('Friends can receive up to'), findsNothing);

    controller.selectedFiles.add(ShareableFile(
        name: 'movie.mkv', size: 3 * 1024 * 1024 * 1024, path: '/x/m.mkv'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Friends can receive up to 2 GB'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('invalid files raise a warning card and removal clears it',
      (tester) async {
    final controller = await pumpSummary(tester);
    controller.selectedFiles.assignAll([
      ShareableFile(name: 'good.bin', size: 1024, path: '/x/good.bin'),
      ShareableFile(name: 'broken.bin', size: 0, path: ''),
    ]);
    await tester.pumpAndSettle();

    expect(
        summarizeSelectedFiles(controller.selectedFiles).countLabel, '2 files');
    expect(find.text('1'), findsOneWidget);
    expect(
      find.textContaining('missing a path'),
      findsOneWidget,
    );
    expect(find.text('Remove invalid files'), findsOneWidget);

    await tester.tap(find.text('Remove invalid files'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      fileSelectionMessage(summarizeSelectedFiles(controller.selectedFiles)),
      'Selected 1 file - total 1 KB',
    );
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
    expect(find.text('Estimated'), findsOneWidget);
  });

  test('estimated time spans the local-network and internet cases', () {
    FileSelectionSummary summary(int totalBytes) => FileSelectionSummary(
          fileCount: 1,
          totalBytes: totalBytes,
          invalidCount: 0,
        );
    const mb = 1024 * 1024;

    // 12 MB: 1s on Wi-Fi, 6s over the internet.
    expect(summary(12 * mb).estimatedTimeLabel, '1s–6s');
    // 1.4 GB: about a minute locally, about 12 minutes over the internet.
    expect(summary(1434 * mb).estimatedTimeLabel, '1m–12m');
    // 10 GB crosses into hours on the slow end.
    expect(summary(10240 * mb).estimatedTimeLabel, '8m–1h 26m');
    // Tiny and empty files collapse to a single value, with no range note.
    expect(summary(0).estimatedTimeLabel, '1s');
    expect(summary(0).showsTimeRange, isFalse);
    expect(summary(12 * mb).showsTimeRange, isTrue);
    expect(
      const FileSelectionSummary(fileCount: 0, totalBytes: 0, invalidCount: 0)
          .estimatedTimeLabel,
      '--',
    );
  });

  test('duration format stays compact', () {
    expect(TransferTimeEstimate.formatSeconds(59), '59s');
    expect(TransferTimeEstimate.formatSeconds(61), '2m');
    expect(TransferTimeEstimate.formatSeconds(3600), '1h');
    expect(TransferTimeEstimate.formatSeconds(3601), '1h 1m');
  });
}

class _FakeRemoteShareWorkflow extends Fake implements RemoteShareWorkflow {
  @override
  final selectedFiles = <ShareableFile>[].signal;
}
