import 'package:zap/features/transfers/shared/services/nearby_send_result.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_models.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';

abstract interface class SmartTransferAuthGateway {
  String? get currentUserId;
}

abstract interface class SmartTransferDeviceGateway {
  Future<void> refreshNetworkContext({bool syncToDatabase = true});
  bool isLikelySameLocalNetwork(DeviceModel? device);
  Future<DeviceModel?> fetchDeviceForUser(String uid, String deviceId);
  List<DeviceModel> get myDevices;
  String? get currentDeviceId;
  String? get currentLocalNetworkPrefix;
}

abstract interface class SmartTransferLocalGateway {
  void startWatchingNearby();
  Future<void> startOwnDevicePresence();

  Future<LocalNearbyPeer?> waitForDevicePeer({
    required String uid,
    required String deviceId,
    Duration timeout = const Duration(milliseconds: 1500),
  });

  Future<LocalNearbyPeer?> waitForUserPeer(
    String uid, {
    Duration timeout = const Duration(milliseconds: 1500),
  });

  Future<bool> sendFilesToPeer(
    LocalNearbyPeer peer,
    List<ShareableFile> files, {
    List<String>? transferIds,
    Duration handshakeTimeout = const Duration(seconds: 4),
    bool silentFailure = false,
  });

  Future<void> cancelTransfer(String transferId);
}

/// Optional detailed API; legacy gateways retain their bool contract.
abstract interface class SmartTransferLocalResultGateway {
  Future<NearbySendResult> sendFilesToPeerWithResult(
    LocalNearbyPeer peer,
    List<ShareableFile> files, {
    bool silentFailure = false,
  });
}

abstract interface class SmartTransferRemoteGateway {
  Future<void> sendFilesToDeviceBatch(
    List<ShareableFile> files,
    DeviceModel device,
  );

  Future<void> sendFilesToFriendBatch(
    List<ShareableFile> files,
    Friend friend,
  );

  Future<void> cancelTransfer(String transferId);
}

abstract interface class SmartTransferPreparedRemoteGateway {
  bool get supportsPreparedDeviceConnection;
  Future<DirectTransferConnection?> prepareDeviceConnection(DeviceModel device);
  Future<void> sendPreparedFilesToDeviceBatch(
    List<ShareableFile> files,
    DeviceModel device,
    DirectTransferConnection connection,
  );
  Future<void> disposePreparedConnection(DirectTransferConnection connection);
}

/// A friend-wide request cannot preserve a selected recipient device.
abstract interface class SmartTransferTargetedRemoteGateway {
  bool get supportsTargetedFriendSend;
  Future<void> sendFilesToFriendDeviceBatch(
    List<ShareableFile> files,
    Friend friend, {
    required String recipientDeviceId,
    bool forceRelay = false,
  });
}
