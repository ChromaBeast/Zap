import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/features/app_shell/screens/home_screen.dart';
import 'package:zap/features/friends/screens/friends_screen.dart';
import 'package:zap/features/transfers/history/screens/history_screen.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/services/system/notification/notification_service.dart'
    as sys;
import 'package:zap/features/transfers/shared/services/smart_transfer_coordinator.dart';
import 'package:zap/features/transfers/shared/services/transfer_workflow_warmup_service.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_log_file_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/orchestration/transfer_orchestration_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_service.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/incoming_transfer_workflow_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/remote_send_workflow_service.dart';
import 'package:zap/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:zap/features/transfers/shared/services/share/share_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_reservation_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/transfer_transport_override_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/automation/transfer_automation_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transfer_feature_flags_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/services/system/locale/locale_service.dart';
import 'package:zap/shared/services/system/onboarding/onboarding_service.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/services/system/shorebird/shorebird_service.dart';
import 'package:zap/shared/services/system/app_update/app_update_service.dart';
import 'package:zap/shared/services/system/storage/secure_storage_service.dart';
import 'package:zap/shared/services/system/storage/sensitive_data_cipher_service.dart';
import 'package:zap/shared/services/system/storage/encrypted_local_storage_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:get_storage/get_storage.dart';

import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/models/friend_request_model.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/features/transfers/history/models/history_filter_models.dart';
import 'package:zap/features/app_shell/models/nav_badge_state.dart';

import '../../../shared/get_storage_test_support.dart';
import '../../../shared/responsive_screen_test_support.dart';
import 'package:zap/features/app_shell/screens/main_screen.dart';
import 'package:zap/features/app_shell/screens/notifications_screen.dart';
import 'package:zap/features/friends/screens/add_friend_screen.dart';
import 'package:zap/features/friends/models/friend_discovery_models.dart';
import 'package:zap/features/transfers/file_selection/screens/file_selection_screen.dart';
import 'package:zap/features/transfers/file_selection/models/selection_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/features/transfers/qr_share/screens/show_qr_screen.dart';
import 'package:zap/features/transfers/qr_share/screens/scan_screen.dart';
import 'package:zap/features/profile/screens/account_data_screen.dart';
import 'package:zap/features/profile/screens/privacy_policy_screen.dart';
import 'package:zap/features/profile/screens/setup_checklist_screen.dart';
import 'package:zap/features/profile/services/user_data_export_service.dart';
import 'package:zap/features/profile/services/privacy_policy_repository.dart';
import 'package:zap/features/profile/services/privacy_policy_fallback.dart';
import 'package:zap/features/onboarding/screens/onboarding_screen.dart';
import 'package:zap/features/auth/screens/auth_update_gate_screen.dart';
import 'package:zap/features/auth/controllers/auth_update_gate_state.dart';
import 'package:zap/features/transfers/history/screens/file_details_screen.dart';
import 'package:zap/features/transfers/history/screens/file_preview_screen.dart';
import 'package:go_router/go_router.dart';

part 'main_screen_rendering_test_fakes.dart';
part 'main_screen_rendering_test_transfer_fakes.dart';
part 'main_screen_rendering_test_system_fakes.dart';
part 'main_screen_rendering_test_setup.dart';
part 'desktop_secondary_pages_test_cases.dart';
part 'desktop_populated_pages_test_cases.dart';

void main() {
  desktopSecondaryPageTests();
  desktopPopulatedPageTests();
  // Each test rebuilds all fakes from scratch so singletons never leak
  // between screens. Always keep this tearDown.
  tearDown(() async => Zap.reset());

  for (final page in <Widget>[
    const MainScreen(),
    const HomeScreen(),
    const FriendsScreen(),
    const HistoryScreen(),
    const NotificationsScreen(),
    const AddFriendScreen(),
    const FileSelectionScreen(),
    const ShowQrScreen(),
    const ScanScreen(),
  ]) {
    testWidgets('${page.runtimeType} adapts to desktop windows and text',
        (tester) async {
      await tester.runAsync(() => setupFakes());
      Zap.put<QRModuleManager>(FakeQRModuleManager());
      await checkResponsiveScreen(tester, page: page, wrap: wrapWithRiverpod);
    });
  }

  // Fixed viewport so layout tests don't depend on the host machine.
  Future<void> setTestWindow(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('HomeScreen Rendering Test', (WidgetTester tester) async {
    await setTestWindow(tester);
    await tester.runAsync(() => setupFakes());
    await tester.pumpWidget(wrapWithRiverpod(const HomeScreen()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  // Past transfers live in the History tab only; Home has no recent list.
  for (final dark in [false, true]) {
    testWidgets('Home has no Recent activity (${dark ? 'dark' : 'light'})',
        (tester) async {
      await setTestWindow(tester);
      await tester.runAsync(() => setupFakes());
      Zap.find<HistoryFeatureState>().recentTerminalHistory.assignAll([
        TransferHistoryTableData(
          id: 'recent-1',
          fileName: 'report.pdf',
          fileSize: 1024,
          userOrDeviceName: 'Pixel',
          isSender: true,
          timestamp: DateTime(2026),
          status: 'completed',
        ),
      ]);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          appShellServicesProvider.overrideWith((ref) {}),
          authenticatedSessionServicesProvider.overrideWith((ref) {}),
          transferWorkflowWarmupServiceProvider
              .overrideWith((ref) => FakeTransferWorkflowWarmupService()),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          home: const HomeScreen(),
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Recent activity'), findsNothing);
      expect(find.text('report.pdf'), findsNothing);
    });
  }

  testWidgets('FriendsScreen Rendering Test', (WidgetTester tester) async {
    await setTestWindow(tester);
    await tester.runAsync(() => setupFakes());
    await tester.pumpWidget(wrapWithRiverpod(const FriendsScreen()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(FriendsScreen), findsOneWidget);
  });

  testWidgets('HistoryScreen Rendering Test', (WidgetTester tester) async {
    await setTestWindow(tester);
    await tester.runAsync(() => setupFakes());
    await tester.pumpWidget(wrapWithRiverpod(const HistoryScreen()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(HistoryScreen), findsOneWidget);
  });
}
