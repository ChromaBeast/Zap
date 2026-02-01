import 'package:get/get.dart';
import '../../features/local_share/controllers/local_share_controller.dart';
import '../../features/remote_share/controllers/remote_share_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Controllers are still lazy loaded when needed
    
    // Controllers
    Get.lazyPut(() => LocalShareController());
    Get.lazyPut(() => RemoteShareController());
  }
}
