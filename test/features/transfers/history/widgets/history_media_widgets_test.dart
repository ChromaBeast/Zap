import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/models/history_filter_models.dart';
import 'package:zap/features/transfers/history/widgets/file_preview_context_menu.dart';
import 'package:zap/features/transfers/history/widgets/history_file_icon.dart';
import 'package:zap/features/transfers/shared/widgets/sections/past_activity_section.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/state/zap.dart';

void main() {
  late _History history;
  late MainShellState shell;
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
    history = Zap.put<HistoryFeatureState>(_History()) as _History;
    shell = Zap.put(MainShellState());
  });
  tearDown(Zap.reset);

  testWidgets('history thumbnails show the file type for absent files',
      (tester) async {
    const types = {
      'png': LucideIcons.image,
      'heic': LucideIcons.image,
      'bmp': LucideIcons.image,
      'mp4': LucideIcons.video,
      'mp3': LucideIcons.eighth_notes,
      'pdf': LucideIcons.file_text,
      'docx': LucideIcons.file_text,
      'zip': LucideIcons.archive,
      'apk': LucideIcons.smartphone,
      'bin': LucideIcons.file,
    };
    for (final entry in types.entries) {
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: HistoryFileIcon(
        item: _item('file.${entry.key}', sender: entry.key != 'png'),
      ))));
      expect(find.byIcon(entry.value), findsOneWidget);
      // Direction lives in the row subtitle, not on the thumbnail.
      expect(find.byIcon(Icons.arrow_upward_rounded), findsNothing);
      expect(find.byIcon(Icons.arrow_downward_rounded), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('thumbnail updates when its local image path changes',
      (tester) async {
    final temp = Directory.systemTemp.createTempSync('zap_thumbnail');
    addTearDown(() => temp.deleteSync(recursive: true));
    // A real PNG fixture shipped by the app keeps image decoding in this test.
    const path = 'assets/icons/zap_logo_mark_transparent.png';
    Future<void> pump(String? filePath) => tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: HistoryFileIcon(item: _item('photo.png', path: filePath))),
        ));
    await pump(null);
    expect(find.byType(Image), findsNothing);
    await pump(path);
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);
    await pump('${temp.path}/missing.png');
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('context preview selects an entry for bulk action',
      (tester) async {
    final item = _item('report.pdf', sender: false);
    await _pumpMenu(tester, item, history);
    expect(find.text('Open file'), findsNothing);
    expect(find.text('1 KB • Received from Pixel'), findsOneWidget);
    await tester.tap(find.text('Select / Bulk Action'));
    await tester.pumpAndSettle();
    expect(history.bulkState.value.enabled, isTrue);
    expect(history.bulkState.value.ids, {item.id});
    expect(find.text('report.pdf'), findsNothing);
  });

  testWidgets('context preview removes history and navigates to file details',
      (tester) async {
    final item = _item('clip.mp4');
    await _pumpMenu(tester, item, history, dark: true);
    expect(find.byIcon(Icons.play_circle_fill_rounded), findsOneWidget);
    await tester.tap(find.text('Remove from history'));
    await tester.pumpAndSettle();
    expect(history.removed, [item.id]);
    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View details'));
    await tester.pumpAndSettle();
    expect(find.text('details:${item.id}'), findsOneWidget);
  });

  testWidgets('context preview offers opening only existing files',
      (tester) async {
    final file = File('${Directory.systemTemp.path}/zap_history_audio.txt')
      ..writeAsStringSync('audio');
    addTearDown(file.deleteSync);
    await _pumpMenu(tester, _item('sound.mp3', path: file.path), history);
    for (var i = 0; i < 40 && find.text('Open file').evaluate().isEmpty; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    expect(find.text('Open file'), findsOneWidget);
    expect(find.byIcon(Icons.audiotrack_rounded), findsOneWidget);
  });

  testWidgets('recent activity caps at six files and See all selects History',
      (tester) async {
    history.recentTerminalHistory.assignAll([
      for (final name in [
        'photo.png',
        'movie.mp4',
        'report.pdf',
        'note.txt',
        'archive.zip',
        'track.mp3',
        'hidden.bin'
      ])
        _item(name),
    ]);
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
      body: SingleChildScrollView(child: PastActivitySection()),
    )));
    await tester.pumpAndSettle();
    expect(find.text('Recent activity'), findsOneWidget);
    expect(find.text('report.pdf'), findsOneWidget);
    expect(find.text('hidden.bin'), findsNothing);
    await tester.tap(find.text('See all'));
    expect(shell.selectedIndex, MainShellState.historyIndex);
    history.recentTerminalHistory.clear();
    await tester.pumpAndSettle();
    expect(find.text('Recent activity'), findsNothing);
  });
}

TransferHistoryTableData _item(String name,
        {String? path, bool sender = true}) =>
    TransferHistoryTableData(
        id: name,
        fileName: name,
        fileSize: 1024,
        userOrDeviceName: 'Pixel',
        isSender: sender,
        timestamp: DateTime(2026),
        status: 'completed',
        filePath: path);

Future<void> _pumpMenu(WidgetTester tester, TransferHistoryTableData item,
    HistoryFeatureState history,
    {bool dark = false}) async {
  final router = GoRouter(navigatorKey: appRootNavigatorKey, routes: [
    GoRoute(
        path: '/',
        builder: (context, _) => Scaffold(
                body: TextButton(
              onPressed: () =>
                  FilePreviewContextMenu.show(context, item, history),
              child: const Text('Preview'),
            ))),
    GoRoute(
        path: AppRoutes.fileDetails,
        builder: (_, state) => Scaffold(
              body: Text(
                  'details:${(Zap.arguments as TransferHistoryTableData).id}'),
            )),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(MaterialApp.router(
      routerConfig: router,
      theme: dark ? ThemeData.dark() : ThemeData.light()));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Preview'));
  await tester.pumpAndSettle();
}

class _History extends Fake implements HistoryFeatureState {
  @override
  final recentTerminalHistory = <TransferHistoryTableData>[].signal;
  final removed = <String>[];
  @override
  final bulkState = const HistoryBulkSelectionState().signal;
  @override
  void onInit() {}
  @override
  void onClose() {}
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
  @override
  Future<bool> removeEntry(TransferHistoryTableData entry,
      {bool deleteFile = false, bool showToast = true}) async {
    removed.add(entry.id);
    return true;
  }
}
