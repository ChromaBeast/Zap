import 'package:get/get.dart';
import '../core/services/auth_service.dart';
import '../core/services/device_service.dart';
import '../features/local_share/controllers/local_share_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Global services that should stay alive
    Get.put(AuthService(), permanent: true);
    Get.put(DeviceService(), permanent: true);
    
    // Lazy load the share controller only when needed
    Get.lazyPut(() => LocalShareController());
  }
}
