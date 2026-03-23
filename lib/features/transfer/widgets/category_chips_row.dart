import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';

class CategoryChipsRow extends StatelessWidget {
  final RemoteShareController controller;

  const CategoryChipsRow({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          _buildCategoryChip(context, 'Images', Icons.image, FileType.image),
          _buildCategoryChip(context, 'Videos', Icons.videocam, FileType.video),
          _buildCategoryChip(context, 'Audio', Icons.audiotrack, FileType.audio),
          _buildCategoryChip(
            context,
            'Docs',
            Icons.description,
            FileType.custom,
            allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt', 'csv'],
          ),
          _buildCategoryChip(context, 'Files', Icons.attach_file, FileType.any),
          _buildFolderChip(context),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(
    BuildContext context,
    String label,
    IconData icon,
    FileType type, {
    List<String>? allowedExtensions,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: ActionChip(
        avatar: Icon(icon, size: 18, color: AppTheme.primaryColor),
        label: Text(label),
        backgroundColor: Theme.of(context).cardColor,
        side: BorderSide(color: AppTheme.primaryColor.withValues(alpha: 0.1)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        onPressed: () => controller.pickFiles(type: type, allowedExtensions: allowedExtensions),
      ),
    );
  }

  Widget _buildFolderChip(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: ActionChip(
        avatar: Icon(Icons.folder_zip, size: 18, color: AppTheme.primaryColor),
        label: const Text('Folders'),
        backgroundColor: Theme.of(context).cardColor,
        side: BorderSide(color: AppTheme.primaryColor.withValues(alpha: 0.1)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        onPressed: controller.pickFolder,
      ),
    );
  }
}
