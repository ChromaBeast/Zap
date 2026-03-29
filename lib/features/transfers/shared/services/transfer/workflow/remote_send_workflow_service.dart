import 'package:get/get.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/transfers/shared/services/smart_transfer_gateways.dart';
import 'package:unishare_app/shared/models/device_model.dart';
import 'package:unishare_app/shared/models/shareable_file.dart';

abstract class RemoteSendRuntime {
  void ensureReady();
  Future<void> sendFilesToDeviceBatch(List<ShareableFile> files, DeviceModel device);
  Future<void> sendFilesToFriendBatch(List<ShareableFile> files, Friend friend);
}

class RemoteSendWorkflowService extends GetxService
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
}
