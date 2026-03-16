import 'package:get/get.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/features/friend_share/controllers/friend_share_controller.dart';
import 'package:unishare_app/core/services/transfer/transfer_request_service.dart';
import 'package:unishare_app/core/services/transfer/transfer_progress_service.dart';
import 'package:unishare_app/core/services/discovery/discovery_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Core services
    Get.put(TransferRequestService());
    Get.put(TransferProgressService());

    final discovery = Get.put(DiscoveryService());
    discovery.startWatchingNearby();

    // Controllers
    Get.put(LocalShareController());
    Get.put(FriendShareController());
    Get.put(RemoteShareController());
  }
}


