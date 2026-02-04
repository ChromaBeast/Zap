import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:unishare_app/features/history/controllers/history_controller.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/widgets/empty_state_widget.dart';

class HistoryScreen extends GetView<HistoryController> {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure controller is loaded
    Get.put(HistoryController()); 

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transfer History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmClearHistory(context),
            tooltip: 'Clear History',
          ),
        ],
      ),
      body: Obx(() {
        if (controller.history.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.history,
            title: 'No History Yet',
            message:
                'Your file transfer history will appear here once you start sharing.',
          );
        }
        return ListView.separated(
          itemCount: controller.history.length,
          separatorBuilder: (c, i) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final item = controller.history[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: item.isSender 
                    ? Colors.blue.withOpacity(0.1) 
                    : Colors.green.withOpacity(0.1),
                child: Icon(
                  item.isSender ? Icons.upload_rounded : Icons.download_rounded,
                  color: item.isSender ? Colors.blue : Colors.green,
                ),
              ),
              title: Text(item.fileName),
              subtitle: Text(
                '${item.isSender ? 'To' : 'From'}: ${item.userOrDeviceName}\n${DateFormat.yMMMd().add_jm().format(item.timestamp)}',
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                   Text(
                    _formatBytes(item.fileSize),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    item.status.capitalizeFirst ?? item.status,
                    style: TextStyle(
                      fontSize: 12,
                      color: item.status == 'completed' 
                          ? Colors.green 
                          : item.status == 'failed' ? Colors.red : Colors.grey,
                    ),
                  )
                ],
              ),
            );
          },
        );
      }),
    );
  }
  
  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  void _confirmClearHistory(BuildContext context) {
    Get.defaultDialog(
      title: 'Clear History',
      middleText: 'Are you sure you want to delete all history logs?',
      textConfirm: 'Delete',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      onConfirm: () {
        controller.clearHistory();
        Get.back();
      },
    );
  }
}
