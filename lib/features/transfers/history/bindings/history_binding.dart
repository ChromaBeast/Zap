import 'package:get/get.dart';
import 'package:zap/app/bindings/authenticated_session_binding.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/features/transfers/history/controllers/history_controller.dart';

class HistoryBinding extends Bindings {
  @override
  void dependencies() {
    AuthenticatedSessionBinding().dependencies();
    if (!Get.isRegistered<HistoryService>()) {
      Get.lazyPut<HistoryService>(() => HistoryService());
    }
    if (!Get.isRegistered<HistoryController>()) {
      Get.lazyPut<HistoryController>(() => HistoryController());
    }
  }
}
