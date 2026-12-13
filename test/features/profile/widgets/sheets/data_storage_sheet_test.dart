import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/profile/controllers/profile_feature_state.dart';
import 'package:zap/features/profile/widgets/sheets/data_storage_sheet.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/history/history_service.dart';

void main() {
  tearDown(() async => Zap.reset());

  testWidgets(
    'DataStorageSheet renders in a constrained viewport without GetX or overflow exceptions',
    (tester) async {
      tester.view.physicalSize = const Size(360, 480);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final history = _FakeHistoryService(
        entries: [
          _historyEntry(),
        ],
      );

      Zap.put<AuthService>(
        AuthService(
          auth: _MockFirebaseAuth(),
          firestore: _MockFirebaseFirestore(),
        ),
        permanent: true,
      );
      Zap.put<HistoryService>(history, permanent: true);
      Zap.put(ProfileFeatureState(), permanent: true);

      await tester.pumpWidget(
        const AppTestMaterialApp(
          home: Scaffold(
            body: DataStorageSheet(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Data & Storage'), findsOneWidget);
      expect(find.text('Clear transfer history'), findsOneWidget);
      // Stable locator: survives copy changes and translations.
      expect(
        find.byKey(const ValueKey('clearTransferHistoryButton')),
        findsOneWidget,
      );
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    },
  );

  for (final (name, theme) in [
    ('light', AppTheme.lightTheme),
    ('dark', AppTheme.darkTheme),
  ]) {
    testWidgets('$name: sheet keeps cleanup but shows no transfer totals',
        (tester) async {
      Zap.put<AuthService>(
        AuthService(
          auth: _MockFirebaseAuth(),
          firestore: _MockFirebaseFirestore(),
        ),
        permanent: true,
      );
      Zap.put<HistoryService>(
        _FakeHistoryService(entries: [_historyEntry()]),
        permanent: true,
      );
      Zap.put(ProfileFeatureState(), permanent: true);

      await tester.pumpWidget(
        AppTestMaterialApp(
          theme: theme,
          home: const Scaffold(body: DataStorageSheet()),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.byKey(const ValueKey('clearTransferHistoryButton')),
        findsOneWidget,
      );
      for (final label in [
        'Total transfers',
        'Data sent',
        'Data received',
        'Total data moved',
        '1 files',
        '1 KB',
      ]) {
        expect(find.text(label), findsNothing, reason: label);
      }
    });
  }
}

TransferHistoryTableData _historyEntry() {
  return TransferHistoryTableData(
    id: '1',
    fileName: 'report.pdf',
    fileSize: 1024,
    userOrDeviceName: 'Alice',
    isSender: true,
    timestamp: DateTime(2026, 4, 11, 12),
    status: 'completed',
    filePath: null,
  );
}

class _FakeHistoryService extends HistoryService {
  _FakeHistoryService({required List<TransferHistoryTableData> entries})
      : _entries = entries,
        super();

  List<TransferHistoryTableData> _entries;

  @override
  Future<List<TransferHistoryTableData>> getHistory({int limit = 50}) async {
    return _entries.take(limit).toList(growable: false);
  }

  @override
  Future<void> clearHistory() async {
    _entries = const [];
  }
}

class _MockFirebaseAuth extends Fake implements FirebaseAuth {
  @override
  User? get currentUser => null;

  @override
  Stream<User?> authStateChanges() => Stream<User?>.value(null);

  @override
  Stream<User?> idTokenChanges() => Stream<User?>.value(null);
}

class _MockFirebaseFirestore extends Fake implements FirebaseFirestore {}
