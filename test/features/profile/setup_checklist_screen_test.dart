import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/profile/models/setup_item.dart';
import 'package:zap/features/profile/screens/setup_checklist_screen.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_completed_tile.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_pending_tile.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_steps.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/state/zap.dart';

class FakePermissionService extends AppResource implements PermissionService {
  bool throwOnProbe = false;
  bool granted = true;

  @override
  Future<NotificationPermissionState> getNotificationPermissionState() async {
    if (throwOnProbe) throw StateError('probe failed');
    return granted
        ? NotificationPermissionState.granted
        : NotificationPermissionState.denied;
  }

  @override
  Future<bool> isStoragePermissionGranted() async => granted;

  @override
  Future<bool> isCameraPermissionGranted() async => granted;

  @override
  Future<bool> isLocationPermissionGranted() async => granted;

  @override
  Future<bool> isNotificationPermissionGranted() async => granted;

  @override
  Future<bool> openSystemSettings() async => true;

  @override
  Future<bool> requestStoragePermissions() async => true;

  @override
  Future<bool> requestCameraPermission() async => true;

  @override
  Future<bool> requestLocationPermission() async => true;

  @override
  Future<bool> requestNotificationPermission() async => true;
}

SetupItem _item(String title, {required bool complete, VoidCallback? onTap}) =>
    SetupItem(
      title: title,
      subtitle: '$title reason',
      complete: complete,
      icon: Icons.check_box_outline_blank,
      action: () async => onTap?.call(),
    );

Future<void> _pumpSteps(
  WidgetTester tester,
  List<SetupItem> items, {
  ThemeData? theme,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Scaffold(
        body: SingleChildScrollView(
          child: ChecklistSteps(items: items, onRefresh: () {}),
        ),
      ),
    ),
  );
}

void main() {
  setUp(() {
    Zap.reset();
    Zap.testMode = true;
    Zap.put<PermissionService>(FakePermissionService());
  });

  tearDown(() {
    Zap.reset();
  });

  group('ChecklistSteps', () {
    testWidgets('nothing done: every step pending, no Done section',
        (tester) async {
      await _pumpSteps(tester, [
        _item('Files', complete: false),
        _item('Camera', complete: false),
      ]);

      expect(find.text('0 of 2 configured'), findsOneWidget);
      expect(find.byType(ChecklistPendingTile), findsNWidgets(2));
      expect(find.text('Files reason'), findsOneWidget);
      expect(find.textContaining('Done ('), findsNothing);
    });

    testWidgets('some done: pending listed, done folded under Done (N)',
        (tester) async {
      await _pumpSteps(tester, [
        _item('Files', complete: false),
        _item('Camera', complete: true),
        _item('Alerts', complete: true),
      ]);

      expect(find.text('2 of 3 configured'), findsOneWidget);
      expect(find.byType(ChecklistPendingTile), findsOneWidget);
      expect(find.text('Done (2)'), findsOneWidget);
      // Folded by default: finished steps stay out of the way.
      expect(find.byType(ChecklistCompletedTile), findsNothing);
      expect(find.text('Camera'), findsNothing);
    });

    testWidgets('Done section expands and collapses on tap', (tester) async {
      await _pumpSteps(tester, [
        _item('Files', complete: false),
        _item('Camera', complete: true),
      ]);

      await tester.tap(find.text('Done (1)'));
      await tester.pumpAndSettle();
      expect(find.byType(ChecklistCompletedTile), findsOneWidget);
      expect(find.text('Camera'), findsOneWidget);
      // A finished step shows no reason line and no action.
      expect(find.text('Camera reason'), findsNothing);

      await tester.tap(find.text('Done (1)'));
      await tester.pumpAndSettle();
      expect(find.byType(ChecklistCompletedTile), findsNothing);
    });

    testWidgets('all done: one success line and nothing pending',
        (tester) async {
      await _pumpSteps(tester, [
        _item('Files', complete: true),
        _item('Camera', complete: true),
      ]);

      expect(find.text('All systems active!'), findsOneWidget);
      expect(find.textContaining('configured'), findsNothing);
      expect(find.byType(ChecklistPendingTile), findsNothing);
      expect(find.text('Done (2)'), findsOneWidget);
    });

    testWidgets('tapping a pending step runs its action', (tester) async {
      var tapped = false;
      await _pumpSteps(tester, [
        _item('Files', complete: false, onTap: () => tapped = true),
      ]);

      await tester.tap(find.text('Files'));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });

    for (final brightness in Brightness.values) {
      testWidgets('renders in ${brightness.name} theme', (tester) async {
        await _pumpSteps(
          tester,
          [
            _item('Files', complete: false),
            _item('Camera', complete: true),
          ],
          theme: brightness == Brightness.dark
              ? AppTheme.darkTheme
              : AppTheme.lightTheme,
        );
        await tester.tap(find.text('Done (1)'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Files'), findsOneWidget);
        expect(find.text('Camera'), findsOneWidget);
      });
    }
  });

  group('SetupChecklistScreen', () {
    Future<void> pumpScreen(WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: SetupChecklistScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
    }

    testWidgets('shows one titled list and no extra cards', (tester) async {
      await pumpScreen(tester);

      expect(find.text('Setup checklist'), findsOneWidget);
      expect(find.byType(ChecklistSteps), findsOneWidget);
      expect(find.text('More things to try'), findsNothing);
      expect(find.text("I'll finish later"), findsNothing);
    });

    testWidgets('lists ungranted permissions as steps to do', (tester) async {
      await Zap.delete<PermissionService>(force: true);
      Zap.put<PermissionService>(FakePermissionService()..granted = false);
      await pumpScreen(tester);

      expect(find.text('Photos & Files access'), findsOneWidget);
      expect(find.byType(ChecklistPendingTile), findsWidgets);
      expect(find.textContaining('Done ('), findsNothing);
    });

    testWidgets('leaves the skeleton when a permission probe throws',
        (tester) async {
      await Zap.delete<PermissionService>(force: true);
      Zap.put<PermissionService>(FakePermissionService()..throwOnProbe = true);
      await pumpScreen(tester);

      expect(find.byType(ChecklistSteps), findsOneWidget);
    });
  });
}
