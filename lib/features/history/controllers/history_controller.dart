import 'package:get/get.dart';
import 'package:unishare_app/core/services/history_service.dart';
import 'package:unishare_app/core/database/database.dart';

class HistoryController extends GetxController {
  final HistoryService _historyService = Get.find<HistoryService>();

  // Use the generated class from Drift
  final history = <TransferHistoryTableData>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  Future<void> loadHistory() async {
    history.value = await _historyService.getHistory();
  }

  Future<void> clearHistory() async {
    await _historyService.clearHistory();
    loadHistory();
  }

  void refreshHistory() {
    loadHistory();
  }
}
