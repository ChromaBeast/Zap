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
          height: 120,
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
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_circle, size: 40, color: AppTheme.primaryColor),
              SizedBox(height: 8),
              Text(
                'Tap to add files',
                style: TextStyle(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
