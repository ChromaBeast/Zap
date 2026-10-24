import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/friends/bindings/friends_binding.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/transfers/friend_share/bindings/friend_share_binding.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/features/transfers/remote_share/bindings/remote_share_binding.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/incoming_transfer_workflow_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/remote_send_workflow_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_gateways.dart';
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
      friendController: () => Zap.isRegistered<FriendShareWorkflow>()
          ? Zap.find<FriendShareWorkflow>()
          : null,
      remoteController: () => Zap.isRegistered<RemoteShareWorkflow>()
          ? Zap.find<RemoteShareWorkflow>()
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
        return Zap.find<RemoteShareWorkflow>().sendFilesToDeviceBatch(
          files,
          device,
        );
      },
      prepareDeviceConnection: (device) =>
          Zap.find<RemoteShareWorkflow>().prepareDeviceConnection(device),
      sendPreparedFilesToDeviceBatch: (files, device, connection) =>
          Zap.find<RemoteShareWorkflow>().sendPreparedFilesToDeviceBatch(
        files,
        device,
        connection,
      ),
      disposePreparedConnection: (connection) =>
          Zap.find<RemoteShareWorkflow>().disposePreparedConnection(connection),
      sendFilesToFriendBatch: (files, friend) {
        return Zap.find<RemoteShareWorkflow>().sendFilesToFriendBatch(
          files,
          friend,
        );
      },
      sendFilesToFriendDeviceBatch: (files, friend,
              {required recipientDeviceId, forceRelay = false}) =>
          Zap.find<RemoteShareWorkflow>().sendFilesToFriendDeviceBatch(
        files,
        friend,
        recipientDeviceId: recipientDeviceId,
        forceRelay: forceRelay,
      ),
      cancelTransfer: (transferId) {
        return Zap.find<RemoteShareWorkflow>().cancelTransfer(transferId);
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
    required FriendShareWorkflow? Function() friendController,
    required RemoteShareWorkflow? Function() remoteController,
  })  : _ensureReady = ensureReady,
        _friendController = friendController,
        _remoteController = remoteController;

  final void Function() _ensureReady;
  final FriendShareWorkflow? Function() _friendController;
  final RemoteShareWorkflow? Function() _remoteController;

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
  Future<bool> handleIncomingRequestAction(
    TransferRequest request, {
    required bool accept,
    required bool allowUiFeedback,
  }) {
    final controller = _friendController();
    if (controller == null) {
      throw StateError('FriendShareWorkflow is not available.');
    }
    return controller.handleIncomingRequestAction(
      request,
      accept: accept,
      allowUiFeedback: allowUiFeedback,
    );
  }
}

class AuthenticatedRemoteSendRuntimeAdapter
    implements
        RemoteSendRuntime,
        PreparedRemoteSendRuntime,
        SmartTransferTargetedRemoteGateway {
  const AuthenticatedRemoteSendRuntimeAdapter({
    required void Function() ensureReady,
    required Future<void> Function(List<ShareableFile>, DeviceModel)
        sendFilesToDeviceBatch,
    required Future<void> Function(List<ShareableFile>, Friend)
        sendFilesToFriendBatch,
    required Future<void> Function(String) cancelTransfer,
    required Future<DirectTransferConnection?> Function(DeviceModel)
        prepareDeviceConnection,
    required Future<void> Function(
            List<ShareableFile>, DeviceModel, DirectTransferConnection)
        sendPreparedFilesToDeviceBatch,
    required Future<void> Function(DirectTransferConnection)
        disposePreparedConnection,
    Future<void> Function(List<ShareableFile>, Friend,
            {required String recipientDeviceId, bool forceRelay})?
        sendFilesToFriendDeviceBatch,
  })  : _ensureReady = ensureReady,
        _sendFilesToDeviceBatch = sendFilesToDeviceBatch,
        _sendFilesToFriendBatch = sendFilesToFriendBatch,
        _sendFilesToFriendDeviceBatch = sendFilesToFriendDeviceBatch,
        _cancelTransfer = cancelTransfer,
        _prepareDeviceConnection = prepareDeviceConnection,
        _sendPreparedFilesToDeviceBatch = sendPreparedFilesToDeviceBatch,
        _disposePreparedConnection = disposePreparedConnection;

  final void Function() _ensureReady;
  final Future<void> Function(List<ShareableFile>, DeviceModel)
      _sendFilesToDeviceBatch;
  final Future<void> Function(List<ShareableFile>, Friend)
      _sendFilesToFriendBatch;
  final Future<void> Function(List<ShareableFile>, Friend,
      {required String recipientDeviceId,
      bool forceRelay})? _sendFilesToFriendDeviceBatch;
  final Future<void> Function(String) _cancelTransfer;
  final Future<DirectTransferConnection?> Function(DeviceModel)
      _prepareDeviceConnection;
  final Future<void> Function(
          List<ShareableFile>, DeviceModel, DirectTransferConnection)
      _sendPreparedFilesToDeviceBatch;
  final Future<void> Function(DirectTransferConnection)
      _disposePreparedConnection;

  @override
  Future<DirectTransferConnection?> prepareDeviceConnection(
          DeviceModel device) =>
      _prepareDeviceConnection(device);

  @override
  Future<void> sendPreparedFilesToDeviceBatch(List<ShareableFile> files,
          DeviceModel device, DirectTransferConnection connection) =>
      _sendPreparedFilesToDeviceBatch(files, device, connection);

  @override
  Future<void> disposePreparedConnection(DirectTransferConnection connection) =>
      _disposePreparedConnection(connection);

  @override
  void ensureReady() => _ensureReady();

  @override
  bool get supportsTargetedFriendSend => _sendFilesToFriendDeviceBatch != null;

  @override
  Future<void> sendFilesToFriendDeviceBatch(
    List<ShareableFile> files,
    Friend friend, {
    required String recipientDeviceId,
    bool forceRelay = false,
  }) {
    final send = _sendFilesToFriendDeviceBatch;
    if (send == null) {
      throw StateError('Targeted friend send is unavailable.');
    }
    return send(files, friend,
        recipientDeviceId: recipientDeviceId, forceRelay: forceRelay);
  }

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

  @override
  Future<void> cancelTransfer(String transferId) {
    return _cancelTransfer(transferId);
  }
}
