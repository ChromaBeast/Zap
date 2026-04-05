import 'dart:async';

import 'package:get/get.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/features/transfers/shared/services/smart_transfer_gateways.dart';
import 'package:unishare_app/shared/models/device_model.dart';
import 'package:unishare_app/shared/models/shareable_file.dart';

enum SmartTransferLane {
  local,
  remote,
}

class SmartTransferCoordinator extends GetxService {
  final SmartTransferAuthGateway _authService;
  final SmartTransferDeviceGateway _deviceService;
  final SmartTransferLocalGateway _localNearbyService;
  final SmartTransferRemoteGateway _remoteSendWorkflow;

  SmartTransferCoordinator({
    required SmartTransferAuthGateway authService,
    required SmartTransferDeviceGateway deviceService,
    required SmartTransferLocalGateway localNearbyService,
    required SmartTransferRemoteGateway remoteSendWorkflow,
  })  : _authService = authService,
        _deviceService = deviceService,
        _localNearbyService = localNearbyService,
        _remoteSendWorkflow = remoteSendWorkflow;

  @override
  void onInit() {
    super.onInit();
    _localNearbyService.startWatchingNearby();
    unawaited(_localNearbyService.startOwnDevicePresence());
  }

  Future<SmartTransferLane> sendToDevice(
    DeviceModel device,
    List<ShareableFile> files,
  ) async {
    unawaited(_deviceService.refreshNetworkContext(syncToDatabase: false));
    final myUid = _authService.currentUserId;
    if (myUid != null) {
      final localPeer = await _localNearbyService.waitForDevicePeer(
        uid: myUid,
        deviceId: device.id,
      );
      if (localPeer != null) {
        final sent = await _localNearbyService.sendFilesToPeer(
          localPeer,
          files,
          silentFailure: true,
        );
        if (sent) {
          return SmartTransferLane.local;
        }
      }
    }
    await _remoteSendWorkflow.sendFilesToDeviceBatch(files, device);
    return SmartTransferLane.remote;
  }

  Future<SmartTransferLane> sendToFriend(
    Friend friend,
    List<ShareableFile> files,
  ) async {
    unawaited(_deviceService.refreshNetworkContext(syncToDatabase: false));
    final localPeer =
        await _localNearbyService.waitForUserPeer(friend.friendUserId);
    if (localPeer != null) {
      final sent = await _localNearbyService.sendFilesToPeer(
        localPeer,
        files,
        silentFailure: true,
      );
      if (sent) {
        return SmartTransferLane.local;
      }
    }
    await _remoteSendWorkflow.sendFilesToFriendBatch(files, friend);
    return SmartTransferLane.remote;
  }

  Future<SmartTransferLane> sendToNearbyPeer(
    LocalNearbyPeer peer,
    List<ShareableFile> files,
  ) async {
    await _localNearbyService.sendFilesToPeer(peer, files);
    return SmartTransferLane.local;
  }
}
