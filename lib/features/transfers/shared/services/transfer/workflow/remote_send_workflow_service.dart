import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_gateways.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_models.dart';

abstract class RemoteSendRuntime {
  void ensureReady();
  Future<void> sendFilesToDeviceBatch(
      List<ShareableFile> files, DeviceModel device);
  Future<void> sendFilesToFriendBatch(List<ShareableFile> files, Friend friend);
  Future<void> cancelTransfer(String transferId);
}

abstract interface class PreparedRemoteSendRuntime {
  Future<DirectTransferConnection?> prepareDeviceConnection(DeviceModel device);
  Future<void> sendPreparedFilesToDeviceBatch(
    List<ShareableFile> files,
    DeviceModel device,
    DirectTransferConnection connection,
  );
  Future<void> disposePreparedConnection(DirectTransferConnection connection);
}

class RemoteSendWorkflowService extends AppResource
    implements
        SmartTransferRemoteGateway,
        SmartTransferPreparedRemoteGateway,
        SmartTransferTargetedRemoteGateway {
  final RemoteSendRuntime _runtime;

  RemoteSendWorkflowService({required RemoteSendRuntime runtime})
      : _runtime = runtime;

  void ensureRuntimeReady() => _runtime.ensureReady();

  @override
  bool get supportsTargetedFriendSend =>
      _runtime is SmartTransferTargetedRemoteGateway &&
      (_runtime as SmartTransferTargetedRemoteGateway)
          .supportsTargetedFriendSend;

  @override
  Future<void> sendFilesToFriendDeviceBatch(
    List<ShareableFile> files,
    Friend friend, {
    required String recipientDeviceId,
    bool forceRelay = false,
  }) {
    if (!supportsTargetedFriendSend) {
      throw StateError(
          'This remote route cannot preserve the selected friend device.');
    }
    ensureRuntimeReady();
    return (_runtime as SmartTransferTargetedRemoteGateway)
        .sendFilesToFriendDeviceBatch(
      files,
      friend,
      recipientDeviceId: recipientDeviceId,
      forceRelay: forceRelay,
    );
  }

  @override
  bool get supportsPreparedDeviceConnection =>
      _runtime is PreparedRemoteSendRuntime;

  @override
  Future<DirectTransferConnection?> prepareDeviceConnection(
      DeviceModel device) {
    ensureRuntimeReady();
    final runtime = _runtime;
    if (runtime is! PreparedRemoteSendRuntime) return Future.value();
    return (runtime as PreparedRemoteSendRuntime)
        .prepareDeviceConnection(device);
  }

  @override
  Future<void> sendPreparedFilesToDeviceBatch(
    List<ShareableFile> files,
    DeviceModel device,
    DirectTransferConnection connection,
  ) {
    final runtime = _runtime;
    if (runtime is! PreparedRemoteSendRuntime) {
      throw StateError('Prepared remote send is unavailable.');
    }
    return (runtime as PreparedRemoteSendRuntime)
        .sendPreparedFilesToDeviceBatch(files, device, connection);
  }

  @override
  Future<void> disposePreparedConnection(DirectTransferConnection connection) {
    final runtime = _runtime;
    if (runtime is! PreparedRemoteSendRuntime) return Future.value();
    return (runtime as PreparedRemoteSendRuntime)
        .disposePreparedConnection(connection);
  }

  @override
  Future<void> sendFilesToDeviceBatch(
    List<ShareableFile> files,
    DeviceModel device,
  ) {
    ensureRuntimeReady();
    return _runtime.sendFilesToDeviceBatch(files, device);
  }

  @override
  Future<void> sendFilesToFriendBatch(
    List<ShareableFile> files,
    Friend friend,
  ) {
    ensureRuntimeReady();
    return _runtime.sendFilesToFriendBatch(files, friend);
  }

  @override
  Future<void> cancelTransfer(String transferId) {
    ensureRuntimeReady();
    return _runtime.cancelTransfer(transferId);
  }
}
