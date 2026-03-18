import 'package:get/get.dart';
import 'package:unishare_app/core/services/history/history_service.dart';
import 'package:unishare_app/core/database/database.dart';
import 'package:unishare_app/core/widgets/feedback/app_toast.dart';

class HistoryController extends GetxController {
  final HistoryService _historyService = Get.find<HistoryService>();

  // Use the generated class from Drift
  final history = <TransferHistoryTableData>[].obs;
  // Fix #13: search query reactive string
  final searchQuery = ''.obs;

  List<TransferHistoryTableData> get filteredHistory {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return history;
    return history
        .where((e) =>
            e.fileName.toLowerCase().contains(q) ||
            e.userOrDeviceName.toLowerCase().contains(q))
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  Future<void> loadHistory() async {
    history.value = await _historyService.getHistory();
  }

  // Fix #8: await clearHistory and handle errors
  Future<void> clearHistory() async {
    try {
      await _historyService.clearHistory();
      await loadHistory();
    } catch (e) {
      Get.log('HistoryController: clearHistory failed: $e');
      AppToast.error('Failed to clear history', detail: e.toString());
    }
  }

  void refreshHistory() {
    loadHistory();
  }
}


