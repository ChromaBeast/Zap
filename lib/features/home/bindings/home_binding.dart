import 'package:get/get.dart';
import '../../local_share/controllers/local_share_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => LocalShareController());
  }
}
