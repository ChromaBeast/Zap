import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';

class AddFilesZone extends StatelessWidget {
  final RemoteShareController controller;

  const AddFilesZone({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: InkWell(
        onTap: () => controller.pickFiles(type: FileType.any),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 146,
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border.all(
              color: AppTheme.primaryColor.withValues(alpha: 0.3),
              width: 2,
              style: BorderStyle.none,
            ),
            color: AppTheme.primaryColor.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add_circle, size: 40, color: AppTheme.primaryColor),
              const SizedBox(height: 8),
              const Text(
                'Tap to add files',
                style: TextStyle(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: controller.pickFolder,
                icon: const Icon(Icons.folder_open_rounded),
                label: const Text('Add a folder'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
