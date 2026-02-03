import 'package:get/get.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Controllers
    Get.put(RemoteShareController());
  }
}
