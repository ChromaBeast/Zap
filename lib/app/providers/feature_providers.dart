import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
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
import 'package:zap/features/transfers/shared/services/transfer/feedback/transfer_feedback_coordinator.dart';
import 'package:zap/features/transfers/shared/services/transfer_workflow_warmup_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/services/system/notification/notification_service.dart';
import 'package:zap/shared/utils/capability_detector.dart';

part 'feature_providers.g.dart';

@Riverpod(keepAlive: true)
FriendsService friendsService(Ref ref) {
  ref.watch(authenticatedSessionServicesProvider);
  final service =
      registeredAppResource<FriendsService>(ref, FriendsService.new);
  return service;
}

@Riverpod(keepAlive: true)
FriendsFeatureState friendsState(Ref ref) {
  ref.watch(friendsServiceProvider);
  final state =
      registeredAppResource<FriendsFeatureState>(ref, FriendsFeatureState.new);
  return state;
}

@Riverpod(keepAlive: true)
HistoryService historyService(Ref ref) {
  ref.watch(authenticatedSessionServicesProvider);
  final service =
      registeredAppResource<HistoryService>(ref, HistoryService.new);
  return service;
}

@Riverpod(keepAlive: true)
HistoryFeatureState historyState(Ref ref) {
  ref.watch(historyServiceProvider);
  final state =
      registeredAppResource<HistoryFeatureState>(ref, HistoryFeatureState.new);
  return state;
}

@Riverpod(keepAlive: true)
SystemNoticeService systemNoticeService(Ref ref) {
  ref.watch(authenticatedSessionServicesProvider);
  final service =
      registeredAppResource<SystemNoticeService>(ref, SystemNoticeService.new);
  return service;
}

@Riverpod(keepAlive: true)
FriendShareRuntimeService friendShareRuntimeService(Ref ref) {
  final service = registeredAppResource<FriendShareRuntimeService>(
      ref, FriendShareRuntimeService.new);
  return service;
}

@Riverpod(keepAlive: true)
FriendShareWorkflow friendShareWorkflow(Ref ref) {
  ref
    ..watch(authenticatedSessionServicesProvider)
    ..watch(friendShareRuntimeServiceProvider);
  final workflow =
      registeredAppResource<FriendShareWorkflow>(ref, FriendShareWorkflow.new);
  TransferFeedbackCoordinator.bindRegisteredSources();
  return workflow;
}

@Riverpod(keepAlive: true)
RemoteShareWorkflow remoteShareWorkflow(Ref ref) {
  ref.watch(authenticatedSessionServicesProvider);
  final workflow =
      registeredAppResource<RemoteShareWorkflow>(ref, RemoteShareWorkflow.new);
  TransferFeedbackCoordinator.bindRegisteredSources();
  return workflow;
}

@Riverpod(keepAlive: true)
LocalShareWorkflow localShareWorkflow(Ref ref) {
  ref.watch(authenticatedSessionServicesProvider);
  final workflow =
      registeredAppResource<LocalShareWorkflow>(ref, LocalShareWorkflow.new);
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
  final state = registeredAppResource<MainShellState>(ref, MainShellState.new);
  return state;
}

@Riverpod(keepAlive: true)
SmartTransferCoordinator smartTransferCoordinator(Ref ref) {
  final service = registeredAppResource<SmartTransferCoordinator>(
    ref,
    () => SmartTransferCoordinator(
      authService: ref.watch(authServiceProvider),
      deviceService: ref.watch(deviceServiceProvider),
      localNearbyService: ref.watch(localNearbyServiceProvider),
      remoteSendWorkflow: ref.watch(remoteSendWorkflowServiceProvider),
      storage: ref.watch(appStorageProvider),
    ),
  );
  return service;
}

@Riverpod(keepAlive: true)
TransferWorkflowWarmupService transferWorkflowWarmupService(Ref ref) {
  final service = registeredAppResource<TransferWorkflowWarmupService>(
    ref,
    TransferWorkflowWarmupService.new,
  );
  return service;
}

@Riverpod(keepAlive: true)
ProfileFeatureState profileState(Ref ref) {
  ref.watch(authenticatedSessionServicesProvider);
  final state =
      registeredAppResource<ProfileFeatureState>(ref, ProfileFeatureState.new);
  return state;
}

@Riverpod(keepAlive: true)
AccountDeletionService accountDeletionService(Ref ref) {
  ref.watch(authenticatedSessionServicesProvider);
  final service = registeredAppResource<AccountDeletionService>(
      ref, AccountDeletionService.new);
  return service;
}

@Riverpod(keepAlive: true)
UserDataExportService userDataExportService(Ref ref) {
  ref.watch(authenticatedSessionServicesProvider);
  final service = registeredAppResource<UserDataExportService>(
      ref, UserDataExportService.new);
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
    ..watch(systemNoticeServiceProvider)
    ..watch(friendShareRuntimeServiceProvider)
    ..watch(friendShareWorkflowProvider)
    ..watch(remoteShareWorkflowProvider)
    ..watch(mainShellStateProvider);

  if (CapabilityDetector.hasNearbyDiscoverySupport()) {
    ref.watch(smartTransferCoordinatorProvider);
  }

  ref.watch(transferWorkflowWarmupServiceProvider);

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

@riverpod
Stream<int> unreadNotificationsCount(Ref ref) {
  final service = ref.watch(systemNoticeServiceProvider);
  return service.watchUnreadCount();
}
