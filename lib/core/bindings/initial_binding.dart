import 'package:get/get.dart';
import 'package:unishare_app/core/services/auth_service.dart';
import 'package:unishare_app/core/services/device_service.dart';
import 'package:unishare_app/features/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Global services that should stay alive
    Get.put(AuthService(), permanent: true);
    Get.put(DeviceService(), permanent: true);
    
    // Controllers
    Get.lazyPut(() => LocalShareController());
    Get.lazyPut(() => RemoteShareController());
  }
}
