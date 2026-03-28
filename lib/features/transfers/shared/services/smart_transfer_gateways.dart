import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/shared/models/device_model.dart';
import 'package:unishare_app/shared/models/shareable_file.dart';

abstract interface class SmartTransferAuthGateway {
  String? get currentUserId;
}

abstract interface class SmartTransferDeviceGateway {
  Future<void> refreshNetworkContext({bool syncToDatabase = true});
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
}
