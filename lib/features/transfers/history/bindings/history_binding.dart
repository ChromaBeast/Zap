import 'package:get/get.dart';
import 'package:unishare_app/shared/services/system/history/history_service.dart';
import 'package:unishare_app/features/transfers/history/controllers/history_controller.dart';

class HistoryBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<HistoryService>()) {
      Get.lazyPut<HistoryService>(() => HistoryService());
    }
    if (!Get.isRegistered<HistoryController>()) {
      Get.lazyPut<HistoryController>(() => HistoryController());
    }
  }
}
