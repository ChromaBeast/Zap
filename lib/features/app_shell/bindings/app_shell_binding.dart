import 'dart:async';

import 'package:zap/shared/state/app_runtime.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/app/bindings/authenticated_session_binding.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/features/app_shell/services/global_search_service.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/bindings/friends_binding.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/friend_share/bindings/friend_share_binding.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/features/transfers/friend_share/services/friend_share_runtime_service.dart';
import 'package:zap/features/transfers/history/bindings/history_binding.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/remote_share/bindings/remote_share_binding.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_coordinator.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/remote_send_workflow_service.dart';
import 'package:zap/features/transfers/shared/services/transfer_workflow_warmup_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/history/history_service.dart';

class AppShellBinding extends AppModule {
  static bool _deferredTasksScheduled = false;

  @override
  void dependencies() {
    AuthenticatedSessionBinding().dependencies();

    FriendsBinding().dependencies();
    HistoryBinding().dependencies();
    FriendShareBinding().dependencies();
    RemoteShareBinding().dependencies();

    if (!AppResources.isRegistered<MainShellState>()) {
      AppResources.put(MainShellState(), permanent: true);
    }
    if (!AppResources.isRegistered<GlobalSearchService>()) {
      AppResources.put(GlobalSearchService(), permanent: true);
    }

    if (!AppResources.isRegistered<SmartTransferCoordinator>()) {
      AppResources.lazyPut<SmartTransferCoordinator>(
        () => SmartTransferCoordinator(
          authService: AppResources.find<AuthService>(),
          deviceService: AppResources.find<DeviceService>(),
          localNearbyService: AppResources.find<LocalNearbyService>(),
          remoteSendWorkflow: AppResources.find<RemoteSendWorkflowService>(),
          storage: GetStorage(),
        ),
      );
    }

    if (!AppResources.isRegistered<TransferWorkflowWarmupService>()) {
      AppResources.put(TransferWorkflowWarmupService(), permanent: true);
    }
    unawaited(AppResources.find<TransferWorkflowWarmupService>().warmControllers());

    _scheduleDeferredTasks();
  }

  static Future<void> disposeDependencies() async {
    _deferredTasksScheduled = false;

    await _deleteIfRegistered<TransferWorkflowWarmupService>();
    await _deleteIfRegistered<SmartTransferCoordinator>();
    await _deleteIfRegistered<RemoteShareWorkflow>();
    await _deleteIfRegistered<FriendShareWorkflow>();
    await _deleteIfRegistered<FriendShareRuntimeService>();
    await _deleteIfRegistered<HistoryFeatureState>();
    await _deleteIfRegistered<HistoryService>();
    await _deleteIfRegistered<FriendsFeatureState>();
    await _deleteIfRegistered<FriendsService>();
    await _deleteIfRegistered<MainShellState>();
    await _deleteIfRegistered<GlobalSearchService>();
  }

  void _scheduleDeferredTasks() {
    if (_deferredTasksScheduled) return;
    _deferredTasksScheduled = true;
  }

  static Future<void> _deleteIfRegistered<T>() async {
    if (AppResources.isRegistered<T>()) {
      await AppResources.delete<T>(force: true);
    }
  }
}
