import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/transfers/file_selection/models/file_selection_summary.dart';
import 'package:zap/features/transfers/file_selection/models/selection_models.dart';
import 'package:zap/features/transfers/file_selection/screens/file_selection_screen.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/state/zap.dart';

const _gb = 1024 * 1024 * 1024;

void main() {
  late _Workflow workflow;

  setUp(() {
    Zap.reset();
    Zap.testMode = true;
    workflow = _Workflow();
  });

  tearDown(Zap.reset);

  Future<void> pump(WidgetTester tester, {ThemeData? theme}) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ProviderScope(
      overrides: [remoteShareWorkflowProvider.overrideWith((ref) => workflow)],
      child: MaterialApp(
        theme: theme ?? AppTheme.lightTheme,
        home: const FileSelectionScreen(),
      ),
    ));
    await tester.pumpAndSettle();
  }

  ShareableFile file(String name, int size) =>
      ShareableFile(name: name, size: size, path: '/x/$name');

  testWidgets('empty: Add files and the empty list, no footer or old chrome',
      (tester) async {
    await pump(tester);

    expect(find.text('Add files'), findsOneWidget);
    expect(find.text('No files selected'), findsOneWidget);
    expect(find.text('Choose recipient'), findsNothing);
    // The add zone, stats card and type chips are gone.
    expect(find.text('Browse files'), findsNothing);
    expect(find.text('Estimated'), findsNothing);
    expect(find.text('Images'), findsNothing);
    expect(find.textContaining('Wi-Fi'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('with files: list plus "N files · size" next to Choose recipient',
      (tester) async {
    workflow.selectedFiles
        .assignAll([file('a.bin', 1024), file('b.bin', 2048)]);
    await pump(tester);

    expect(find.text('a.bin'), findsOneWidget);
    expect(find.text('b.bin'), findsOneWidget);
    expect(find.text('2 files · 3 KB'), findsOneWidget);
    expect(find.text('Choose recipient'), findsOneWidget);
    expect(find.text('Add files'), findsOneWidget);
    expect(find.textContaining('Over 2 GB'), findsNothing);

    await tester.tap(find.text('Choose recipient'));
    expect(workflow.targetPickerOpens, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Add files opens a menu of file types', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Add files'));
    await tester.pumpAndSettle();
    for (final label in ['All files', 'Images', 'Videos', 'Audio', 'Docs']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }

    await tester.tap(find.text('Videos'));
    await tester.pumpAndSettle();
    expect(workflow.pickedTypes, [FileType.video]);

    await tester.tap(find.text('Add files'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Docs'));
    await tester.pumpAndSettle();
    expect(workflow.pickedTypes.last, FileType.custom);
    expect(workflow.pickedExtensions, contains('pdf'));
  });

  testWidgets('over-2 GB warning shows only when it applies', (tester) async {
    workflow.selectedFiles.assignAll([file('small.bin', 1024)]);
    await pump(tester);
    expect(find.textContaining('Over 2 GB'), findsNothing);

    workflow.selectedFiles.add(file('movie.mkv', 3 * _gb));
    await tester.pumpAndSettle();
    expect(find.textContaining('Over 2 GB: send over Wi-Fi or nearby'),
        findsOneWidget);

    workflow.selectedFiles.removeWhere((f) => f.name == 'movie.mkv');
    await tester.pumpAndSettle();
    expect(find.textContaining('Over 2 GB'), findsNothing);
  });

  testWidgets('files without a path raise a removable warning', (tester) async {
    workflow.selectedFiles.assignAll([
      file('good.bin', 1024),
      ShareableFile(name: 'broken.bin', size: 0, path: ''),
    ]);
    await pump(tester);

    expect(find.textContaining('missing a path'), findsOneWidget);
    await tester.tap(find.text('Remove invalid files'));
    await tester.pumpAndSettle();
    expect(find.textContaining('missing a path'), findsNothing);
    expect(find.text('1 file · 1 KB'), findsOneWidget);
  });

  for (final (name, theme) in [
    ('light', AppTheme.lightTheme),
    ('dark', AppTheme.darkTheme),
  ]) {
    testWidgets('renders in $name theme, empty and with files', (tester) async {
      await pump(tester, theme: theme);
      expect(tester.takeException(), isNull);

      workflow.selectedFiles
          .assignAll([file('a.bin', 1024), file('movie.mkv', 3 * _gb)]);
      await tester.pumpAndSettle();
      expect(find.text('Choose recipient'), findsOneWidget);
      expect(find.textContaining('Over 2 GB'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test('summary labels', () {
    final summary = summarizeSelectedFiles([file('solo.txt', 512)]);
    expect(summary.countLabel, '1 file');
    expect(summary.totalLabel, '1 file · 512 B');
    expect(fileSelectionStageLabel(summarizeSelectedFiles(const [])),
        'Build your send queue');
    expect(fileSelectionStageLabel(summary), 'Ready for target selection');
  });
}

class _Workflow extends Fake implements RemoteShareWorkflow {
  @override
  final selectedFiles = <ShareableFile>[].signal;
  @override
  final folderScanState = const FolderScanState().signal;
  @override
  final selectionSortMode = SelectionSortMode.manual.signal;

  final pickedTypes = <FileType>[];
  List<String>? pickedExtensions;
  int targetPickerOpens = 0;

  @override
  Future<void> pickFiles({
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    bool replaceSelection = false,
  }) async {
    pickedTypes.add(type);
    pickedExtensions = allowedExtensions;
  }

  @override
  Future<void> pickFolder({bool replaceSelection = false}) async {}

  @override
  Future<void> showSendTargetPicker({
    bool pickIfEmpty = false,
    bool allowChangeFiles = true,
  }) async {
    targetPickerOpens++;
  }
}
