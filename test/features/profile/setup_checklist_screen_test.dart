import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/profile/models/setup_item.dart';
import 'package:zap/features/profile/screens/setup_checklist_screen.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_completed_tile.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_discovery_item.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_first_setup_card.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_more_things_card.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_pending_tile.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_progress_banner.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/state/zap.dart';

class FakePermissionService extends AppResource implements PermissionService {
  bool throwOnProbe = false;

  @override
  Future<NotificationPermissionState> getNotificationPermissionState() async {
    if (throwOnProbe) throw StateError('probe failed');
    return NotificationPermissionState.granted;
  }

  @override
  Future<bool> isStoragePermissionGranted() async => true;

  @override
  Future<bool> isCameraPermissionGranted() async => true;

  @override
  Future<bool> isLocationPermissionGranted() async => true;

  @override
  Future<bool> isNotificationPermissionGranted() async => true;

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

void main() {
  setUp(() {
    Zap.reset();
    Zap.testMode = true;
    Zap.put<PermissionService>(FakePermissionService());
  });

  tearDown(() {
    Zap.reset();
  });

  group('ChecklistProgressBanner', () {
    testWidgets('renders progress text and percentage correctly',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ChecklistProgressBanner(
              completion: 0.6,
              completeCount: 3,
              totalCount: 5,
            ),
          ),
        ),
      );

      expect(find.text('More than halfway there!'), findsOneWidget);
      expect(find.text('60%'), findsOneWidget);
    });

    testWidgets('renders 100% complete state', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ChecklistProgressBanner(
              completion: 1.0,
              completeCount: 4,
              totalCount: 4,
            ),
          ),
        ),
      );

      expect(find.text('All systems active!'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
    });
  });

  group('ChecklistPendingTile', () {
    testWidgets('renders title and estimated time', (tester) async {
      bool actionCalled = false;
      final item = SetupItem(
        title: 'Photos & Files access',
        subtitle: 'To pick files',
        estimatedTime: '~ 1 min',
        complete: false,
        icon: Icons.folder,
        color: AppTokens.signalBlue,
        action: () async {
          actionCalled = true;
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChecklistPendingTile(item: item),
          ),
        ),
      );

      expect(find.text('Photos & Files access'), findsOneWidget);
      expect(find.text('~ 1 min'), findsOneWidget);

      await tester.tap(find.byType(ChecklistPendingTile));
      await tester.pumpAndSettle();
      expect(actionCalled, isTrue);
    });
  });

  group('ChecklistCompletedTile', () {
    testWidgets('renders completed title, microcopy, and Done badge',
        (tester) async {
      final item = SetupItem(
        title: 'Set your working hours',
        subtitle: 'Default subtitle',
        completedSubtitle: 'Congrats! No more 3 AM bookings.',
        complete: true,
        icon: Icons.access_time,
        color: AppTokens.signalGreen,
        action: () async {},
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChecklistCompletedTile(item: item),
          ),
        ),
      );

      expect(find.text('Set your working hours'), findsOneWidget);
      expect(find.text('Congrats! No more 3 AM bookings.'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    });
  });

  group('ChecklistMoreThingsCard', () {
    testWidgets('renders custom discovery items and responds to taps',
        (tester) async {
      bool tapped = false;
      final customItems = [
        ChecklistDiscoveryItem(
          icon: Icons.qr_code,
          title: 'Connect QR-cashier',
          onTap: () {
            tapped = true;
          },
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChecklistMoreThingsCard(customItems: customItems),
          ),
        ),
      );

      expect(find.text('More things to try'), findsOneWidget);
      expect(find.text('Connect QR-cashier'), findsOneWidget);

      await tester.tap(find.text('Connect QR-cashier'));
      expect(tapped, isTrue);
    });
  });

  group('ChecklistFirstSetupCard', () {
    testWidgets('separates pending and completed items with footer',
        (tester) async {
      bool closed = false;
      final items = [
        SetupItem(
          title: 'Add company info',
          subtitle: '',
          estimatedTime: '~ 1 min',
          complete: false,
          icon: Icons.business,
          color: AppTokens.signalBlue,
          action: () async {},
        ),
        SetupItem(
          title: 'Create profile',
          subtitle: '',
          completedSubtitle: 'Welcome aboard!',
          complete: true,
          icon: Icons.person,
          color: AppTokens.signalGreen,
          action: () async {},
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ChecklistFirstSetupCard(
                items: items,
                onRefresh: () {},
                onClose: () => closed = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('First setup'), findsOneWidget);
      expect(find.text('1 step to finish'), findsOneWidget);
      expect(find.text('Add company info'), findsOneWidget);
      expect(find.text('Already done'), findsOneWidget);
      expect(find.text('Create profile'), findsOneWidget);
      expect(find.text("I'll finish later"), findsOneWidget);

      await tester.tap(find.text("I'll finish later"));
      expect(closed, isTrue);
    });
  });

  group('SetupChecklistScreen Rendering', () {
    testWidgets('renders full setup checklist screen with cards',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SetupChecklistScreen(),
        ),
      );

      // Pump to process initState and start _refresh
      await tester.pump();
      // Pump to process state update after _refresh and AnimatedSwitcher duration
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('First setup'), findsOneWidget);
      expect(find.text('More things to try'), findsOneWidget);
      expect(find.text("I'll finish later"), findsOneWidget);
    });

    testWidgets('leaves the skeleton when a permission probe throws',
        (tester) async {
      await Zap.delete<PermissionService>(force: true);
      Zap.put<PermissionService>(FakePermissionService()..throwOnProbe = true);
      await tester.pumpWidget(
        const MaterialApp(home: SetupChecklistScreen()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('First setup'), findsOneWidget);
    });
  });
}
