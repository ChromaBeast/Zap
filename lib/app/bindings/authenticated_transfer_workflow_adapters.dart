import 'package:get/get.dart';
import 'package:zap/features/friends/bindings/friends_binding.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/transfers/friend_share/bindings/friend_share_binding.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_controller.dart';
import 'package:zap/features/transfers/remote_share/bindings/remote_share_binding.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/incoming_transfer_workflow_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/remote_send_workflow_service.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';

IncomingTransferWorkflowService
    buildAuthenticatedIncomingTransferWorkflowService({
  required TransferRequestService requestService,
}) {
  return IncomingTransferWorkflowService(
    requestStore: AuthenticatedIncomingTransferRequestStoreAdapter(
      requestService,
    ),
    runtime: AuthenticatedIncomingTransferRuntimeAdapter(
      ensureReady: () {
        FriendsBinding().dependencies();
        FriendShareBinding().dependencies();
        RemoteShareBinding().dependencies();
      },
      friendController: () => Get.isRegistered<FriendShareController>()
          ? Get.find<FriendShareController>()
          : null,
      remoteController: () => Get.isRegistered<RemoteShareController>()
          ? Get.find<RemoteShareController>()
          : null,
    ),
  );
}

RemoteSendWorkflowService buildAuthenticatedRemoteSendWorkflowService() {
  return RemoteSendWorkflowService(
    runtime: AuthenticatedRemoteSendRuntimeAdapter(
      ensureReady: () {
        FriendsBinding().dependencies();
        RemoteShareBinding().dependencies();
      },
      sendFilesToDeviceBatch: (files, device) {
        return Get.find<RemoteShareController>().sendFilesToDeviceBatch(
          files,
          device,
        );
      },
      sendFilesToFriendBatch: (files, friend) {
        return Get.find<RemoteShareController>().sendFilesToFriendBatch(
          files,
          friend,
        );
      },
    ),
  );
}

class AuthenticatedIncomingTransferRequestStoreAdapter
    implements IncomingTransferRequestStore {
  const AuthenticatedIncomingTransferRequestStoreAdapter(this._requestService);

  final TransferRequestService _requestService;

  @override
  List<TransferRequest> get incomingRequests =>
      _requestService.incomingRequests;

  @override
  Future<void> refreshPendingRequests() {
    return _requestService.refreshPendingRequests();
  }
}

class AuthenticatedIncomingTransferRuntimeAdapter
    implements IncomingTransferRuntime {
  const AuthenticatedIncomingTransferRuntimeAdapter({
    required void Function() ensureReady,
    required FriendShareController? Function() friendController,
    required RemoteShareController? Function() remoteController,
  })  : _ensureReady = ensureReady,
        _friendController = friendController,
        _remoteController = remoteController;

  final void Function() _ensureReady;
  final FriendShareController? Function() _friendController;
  final RemoteShareController? Function() _remoteController;

  @override
  void ensureReady() => _ensureReady();

  @override
  bool promptFriendIncomingRequestDialog() {
    return _friendController()?.promptIncomingRequestDialog() ?? false;
  }

  @override
  bool promptRemoteIncomingRequestDialog() {
    return _remoteController()?.promptIncomingRequestDialog() ?? false;
  }

  @override
  Future<void> handleIncomingRequestAction(
    TransferRequest request, {
    required bool accept,
    required bool allowUiFeedback,
  }) {
    final controller = _friendController();
    if (controller == null) {
      throw StateError('FriendShareController is not available.');
    }
    return controller.handleIncomingRequestAction(
      request,
      accept: accept,
      allowUiFeedback: allowUiFeedback,
    );
  }
}

class AuthenticatedRemoteSendRuntimeAdapter implements RemoteSendRuntime {
  const AuthenticatedRemoteSendRuntimeAdapter({
    required void Function() ensureReady,
    required Future<void> Function(List<ShareableFile>, DeviceModel)
        sendFilesToDeviceBatch,
    required Future<void> Function(List<ShareableFile>, Friend)
        sendFilesToFriendBatch,
  })  : _ensureReady = ensureReady,
        _sendFilesToDeviceBatch = sendFilesToDeviceBatch,
        _sendFilesToFriendBatch = sendFilesToFriendBatch;

  final void Function() _ensureReady;
  final Future<void> Function(List<ShareableFile>, DeviceModel)
      _sendFilesToDeviceBatch;
  final Future<void> Function(List<ShareableFile>, Friend)
      _sendFilesToFriendBatch;

  @override
  void ensureReady() => _ensureReady();

  @override
  Future<void> sendFilesToDeviceBatch(
    List<ShareableFile> files,
    DeviceModel device,
  ) {
    return _sendFilesToDeviceBatch(files, device);
  }

  @override
  Future<void> sendFilesToFriendBatch(
    List<ShareableFile> files,
    Friend friend,
  ) {
    return _sendFilesToFriendBatch(files, friend);
  }
}
