import 'package:get/get.dart';
import 'package:unishare_app/core/services/system/history/history_service.dart';
import 'package:unishare_app/features/history/controllers/history_controller.dart';

class HistoryBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<HistoryService>()) {
      Get.put<HistoryService>(HistoryService(), permanent: true);
    }
    if (!Get.isRegistered<HistoryController>()) {
      Get.put<HistoryController>(HistoryController());
    }
  }
}
