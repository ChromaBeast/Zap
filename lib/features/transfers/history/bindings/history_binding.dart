import 'package:get/get.dart';
import 'package:unishare_app/shared/services/system/history/history_service.dart';
import 'package:unishare_app/features/transfers/history/controllers/history_controller.dart';

class HistoryBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<HistoryService>()) {
      Get.put<HistoryService>(HistoryService(), permanent: true);
    }
    if (!Get.isRegistered<HistoryController>()) {
      Get.put<HistoryController>(HistoryController(), permanent: true);
    }
  }
}
