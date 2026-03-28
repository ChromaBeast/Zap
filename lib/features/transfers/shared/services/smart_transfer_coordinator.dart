import 'dart:async';

import 'package:get/get.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/features/transfers/shared/services/smart_transfer_gateways.dart';
import 'package:unishare_app/shared/models/device_model.dart';
import 'package:unishare_app/shared/models/shareable_file.dart';
import 'package:unishare_app/shared/services/device/device_service.dart';

enum SmartTransferLane {
  local,
  remote,
}

class SmartTransferCoordinator extends GetxService {
  final SmartTransferAuthGateway _authService;
  final SmartTransferDeviceGateway _deviceService;
  final SmartTransferLocalGateway _localNearbyService;
  final SmartTransferRemoteGateway _remoteShareController;

  SmartTransferCoordinator({
    SmartTransferAuthGateway? authService,
    SmartTransferDeviceGateway? deviceService,
    SmartTransferLocalGateway? localNearbyService,
    SmartTransferRemoteGateway? remoteShareController,
  })  : _authService = authService ?? Get.find<AuthService>(),
        _deviceService = deviceService ?? Get.find<DeviceService>(),
        _localNearbyService =
            localNearbyService ?? Get.find<LocalNearbyService>(),
        _remoteShareController =
            remoteShareController ?? Get.find<RemoteShareController>();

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
    await _deviceService.refreshNetworkContext();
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
    await _remoteShareController.sendFilesToDeviceBatch(files, device);
    return SmartTransferLane.remote;
  }

  Future<SmartTransferLane> sendToFriend(
    Friend friend,
    List<ShareableFile> files,
  ) async {
    await _deviceService.refreshNetworkContext();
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
    await _remoteShareController.sendFilesToFriendBatch(files, friend);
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
