import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/widgets/app_dialog.dart';

class TransferAcceptDialog extends StatelessWidget {
  final String titleText;
  final String senderLabel;
  final String summaryName;
  final String sizeLabel;
  final List<String> previewNames;
  final int? remainingCount;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const TransferAcceptDialog({
    super.key,
    required this.titleText,
    required this.senderLabel,
    required this.summaryName,
    required this.sizeLabel,
    required this.onAccept,
    required this.onReject,
    this.previewNames = const [],
    this.remainingCount,
  });

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      titleText: titleText,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(senderLabel),
          const SizedBox(height: 8),
          Text(summaryName),
          Text(sizeLabel),
          if (previewNames.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final name in previewNames)
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            if (remainingCount != null && remainingCount! > 0)
              Text('+$remainingCount more'),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Get.back();
            onReject();
          },
          child: const Text('Reject', style: TextStyle(color: Colors.red)),
        ),
        ElevatedButton(
          onPressed: () {
            Get.back();
            onAccept();
          },
          child: const Text('Accept'),
        ),
      ],
    );
  }
}
