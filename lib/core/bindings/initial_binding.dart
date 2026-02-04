import 'package:get/get.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/core/services/share_service.dart';
import 'package:unishare_app/core/services/transfer_request_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Services
    Get.put(ShareService());
    Get.put(TransferRequestService());
    
    // Controllers
    Get.put(RemoteShareController());
  }
}
