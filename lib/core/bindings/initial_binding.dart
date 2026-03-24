import 'package:get/get.dart';
import 'package:unishare_app/core/services/device/device_service.dart';
import 'package:unishare_app/core/services/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/core/services/transfer/direct/direct_transfer_service.dart';
import 'package:unishare_app/core/services/transfer/direct/transfer_transport_override_service.dart';
import 'package:unishare_app/core/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/features/friend_share/controllers/friend_share_controller.dart';
import 'package:unishare_app/core/services/transfer/requests/transfer_request_service.dart';
import 'package:unishare_app/core/services/transfer/progress/transfer_progress_service.dart';
import 'package:unishare_app/core/services/discovery/discovery_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Keep the first authenticated frame light. These factories are warmed
    // immediately after the first home frame instead of before it.
    if (!Get.isRegistered<TransferRequestService>()) {
      Get.lazyPut<TransferRequestService>(
        () => TransferRequestService(),
        fenix: true,
      );
    }
    if (!Get.isRegistered<TransferProgressService>()) {
      Get.lazyPut<TransferProgressService>(
        () => TransferProgressService(),
        fenix: true,
      );
    }
    if (!Get.isRegistered<TransferTransportOverrideService>()) {
      Get.put(TransferTransportOverrideService(), permanent: true);
    }
    if (!Get.isRegistered<DeviceService>()) {
      Get.put(DeviceService(), permanent: true);
    }
    if (!Get.isRegistered<DirectTransferService>()) {
      Get.lazyPut<DirectTransferService>(
        () => DirectTransferService(),
        fenix: true,
      );
    }
    if (!Get.isRegistered<TransferRecoveryService>()) {
      Get.put(TransferRecoveryService(), permanent: true);
    }

    if (!Get.isRegistered<DiscoveryService>()) {
      Get.put(DiscoveryService(), permanent: true);
    }
    if (!Get.isRegistered<OfflineNearbyService>()) {
      Get.put(OfflineNearbyService(), permanent: true);
    }

    // Controllers
    if (!Get.isRegistered<LocalShareController>()) {
      Get.lazyPut<LocalShareController>(
        () => LocalShareController(),
        fenix: true,
      );
    }
    if (!Get.isRegistered<FriendShareController>()) {
      Get.lazyPut<FriendShareController>(
        () => FriendShareController(),
        fenix: true,
      );
    }
    if (!Get.isRegistered<RemoteShareController>()) {
      Get.lazyPut<RemoteShareController>(
        () => RemoteShareController(),
        fenix: true,
      );
    }
  }
}
