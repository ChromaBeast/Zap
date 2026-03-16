import 'package:get/get.dart';
import 'package:unishare_app/core/services/history/history_service.dart';
import 'package:unishare_app/features/history/controllers/history_controller.dart';

class HistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<HistoryService>(HistoryService());
    Get.put<HistoryController>(HistoryController());
  }
}

