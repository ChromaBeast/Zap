import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:unishare_app/app/theme/app_theme.dart';
import 'package:unishare_app/shared/widgets/surfaces/app_card.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';

class AddFilesZone extends StatelessWidget {
  final RemoteShareController controller;

  const AddFilesZone({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: AppCard(
        borderRadius: 24,
        onTap: () => controller.pickFiles(type: FileType.any),
        padding: EdgeInsets.zero,
        child: Container(
          height: 160,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryColor.withValues(alpha: 0.08),
                AppTheme.accentTeal.withValues(alpha: 0.04),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.add_circle_outline_rounded,
                  size: 24,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Add files or folders',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 10),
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
