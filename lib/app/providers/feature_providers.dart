import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/features/app_shell/services/global_search_service.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/profile/controllers/profile_feature_state.dart';
import 'package:zap/features/profile/services/account_deletion_service.dart';
import 'package:zap/features/profile/services/user_data_export_service.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/features/transfers/friend_share/services/friend_share_runtime_service.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/local_share/controllers/local_share_workflow.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_coordinator.dart';
import 'package:zap/features/transfers/shared/services/transfer_workflow_warmup_service.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/services/system/history/history_service.dart';

part 'feature_providers.g.dart';

@Riverpod(keepAlive: true)
FriendsService friendsService(Ref ref) {
  ref.watch(authenticatedSessionServicesProvider);
  final service = registeredAppResource<FriendsService>(FriendsService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
FriendsFeatureState friendsState(Ref ref) {
  ref.watch(friendsServiceProvider);
  final state =
      registeredAppResource<FriendsFeatureState>(FriendsFeatureState.new);
  ref.onDispose(state.onClose);
  return state;
}

@Riverpod(keepAlive: true)
HistoryService historyService(Ref ref) {
  ref.watch(authenticatedSessionServicesProvider);
  final service = registeredAppResource<HistoryService>(HistoryService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
HistoryFeatureState historyState(Ref ref) {
  ref.watch(historyServiceProvider);
  final state =
      registeredAppResource<HistoryFeatureState>(HistoryFeatureState.new);
  ref.onDispose(state.onClose);
  return state;
}

@Riverpod(keepAlive: true)
FriendShareRuntimeService friendShareRuntimeService(Ref ref) {
  final service = registeredAppResource<FriendShareRuntimeService>(
      FriendShareRuntimeService.new);
  return service;
}

@Riverpod(keepAlive: true)
FriendShareWorkflow friendShareWorkflow(Ref ref) {
  ref
    ..watch(authenticatedSessionServicesProvider)
    ..watch(friendShareRuntimeServiceProvider);
  final workflow =
      registeredAppResource<FriendShareWorkflow>(FriendShareWorkflow.new);
  ref.onDispose(workflow.onClose);
  return workflow;
}

@Riverpod(keepAlive: true)
RemoteShareWorkflow remoteShareWorkflow(Ref ref) {
  ref.watch(authenticatedSessionServicesProvider);
  final workflow =
      registeredAppResource<RemoteShareWorkflow>(RemoteShareWorkflow.new);
  ref.onDispose(workflow.onClose);
  return workflow;
}

@Riverpod(keepAlive: true)
LocalShareWorkflow localShareWorkflow(Ref ref) {
  ref.watch(authenticatedSessionServicesProvider);
  final workflow =
      registeredAppResource<LocalShareWorkflow>(LocalShareWorkflow.new);
  ref.onDispose(workflow.onClose);
  return workflow;
}

@Riverpod(keepAlive: true)
MainShellState mainShellState(Ref ref) {
  ref
    ..watch(authenticatedSessionServicesProvider)
    ..watch(friendsStateProvider)
    ..watch(historyStateProvider)
    ..watch(friendShareWorkflowProvider)
    ..watch(remoteShareWorkflowProvider);
  final state = registeredAppResource<MainShellState>(MainShellState.new);
  ref.onDispose(state.onClose);
  return state;
}

@Riverpod(keepAlive: true)
GlobalSearchService globalSearchService(Ref ref) {
  final service =
      registeredAppResource<GlobalSearchService>(GlobalSearchService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
SmartTransferCoordinator smartTransferCoordinator(Ref ref) {
  final service = registeredAppResource<SmartTransferCoordinator>(
    () => SmartTransferCoordinator(
      authService: ref.watch(authServiceProvider),
      deviceService: ref.watch(deviceServiceProvider),
      localNearbyService: ref.watch(localNearbyServiceProvider),
      remoteSendWorkflow: ref.watch(remoteSendWorkflowServiceProvider),
      storage: ref.watch(appStorageProvider),
    ),
  );
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
TransferWorkflowWarmupService transferWorkflowWarmupService(Ref ref) {
  final service = registeredAppResource<TransferWorkflowWarmupService>(
    TransferWorkflowWarmupService.new,
  );
  return service;
}

@Riverpod(keepAlive: true)
ProfileFeatureState profileState(Ref ref) {
  ref.watch(authenticatedSessionServicesProvider);
  final state =
      registeredAppResource<ProfileFeatureState>(ProfileFeatureState.new);
  ref.onDispose(state.onClose);
  return state;
}

@Riverpod(keepAlive: true)
AccountDeletionService accountDeletionService(Ref ref) {
  ref.watch(authenticatedSessionServicesProvider);
  final service =
      registeredAppResource<AccountDeletionService>(AccountDeletionService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
UserDataExportService userDataExportService(Ref ref) {
  ref.watch(authenticatedSessionServicesProvider);
  final service =
      registeredAppResource<UserDataExportService>(UserDataExportService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
void appShellServices(Ref ref) {
  Zap.log('Auth lifecycle: app-shell services bootstrap');
  ref
    ..watch(authenticatedSessionServicesProvider)
    ..watch(friendsServiceProvider)
    ..watch(friendsStateProvider)
    ..watch(historyServiceProvider)
    ..watch(historyStateProvider)
    ..watch(friendShareRuntimeServiceProvider)
    ..watch(friendShareWorkflowProvider)
    ..watch(remoteShareWorkflowProvider)
    ..watch(mainShellStateProvider)
    ..watch(globalSearchServiceProvider)
    ..watch(smartTransferCoordinatorProvider)
    ..watch(transferWorkflowWarmupServiceProvider);

  unawaited(ref.watch(transferWorkflowWarmupServiceProvider).warmControllers());
}

@Riverpod(keepAlive: true)
void profileServices(Ref ref) {
  ref
    ..watch(authenticatedSessionServicesProvider)
    ..watch(profileStateProvider)
    ..watch(accountDeletionServiceProvider)
    ..watch(userDataExportServiceProvider);
}
