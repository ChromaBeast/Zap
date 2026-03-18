import 'package:get/get.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/features/friend_share/controllers/friend_share_controller.dart';
import 'package:unishare_app/core/services/transfer/requests/transfer_request_service.dart';
import 'package:unishare_app/core/services/transfer/progress/transfer_progress_service.dart';
import 'package:unishare_app/core/services/discovery/discovery_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Core services
    if (!Get.isRegistered<TransferRequestService>()) {
      Get.put(TransferRequestService(), permanent: true);
    }
    if (!Get.isRegistered<TransferProgressService>()) {
      Get.put(TransferProgressService(), permanent: true);
    }

    if (!Get.isRegistered<DiscoveryService>()) {
      final discovery = Get.put(DiscoveryService(), permanent: true);
      discovery.startWatchingNearby();
    }

    // Controllers
    if (!Get.isRegistered<LocalShareController>()) {
      Get.put(LocalShareController(), permanent: true);
    }
    if (!Get.isRegistered<FriendShareController>()) {
      Get.put(FriendShareController(), permanent: true);
    }
    if (!Get.isRegistered<RemoteShareController>()) {
      Get.put(RemoteShareController(), permanent: true);
    }
  }
}
