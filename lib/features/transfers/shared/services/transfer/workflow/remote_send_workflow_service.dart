import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_gateways.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';

abstract class RemoteSendRuntime {
  void ensureReady();
  Future<void> sendFilesToDeviceBatch(List<ShareableFile> files, DeviceModel device);
  Future<void> sendFilesToFriendBatch(List<ShareableFile> files, Friend friend);
  Future<void> cancelTransfer(String transferId);
}

class RemoteSendWorkflowService extends AppResource
    implements SmartTransferRemoteGateway {
  final RemoteSendRuntime _runtime;

  RemoteSendWorkflowService({required RemoteSendRuntime runtime})
      : _runtime = runtime;

  void ensureRuntimeReady() => _runtime.ensureReady();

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
