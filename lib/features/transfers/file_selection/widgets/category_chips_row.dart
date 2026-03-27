import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:unishare_app/app/theme/app_theme.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';

class CategoryChipsRow extends StatelessWidget {
  final RemoteShareController controller;

  const CategoryChipsRow({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          _buildCategoryChip(context, 'Images', Icons.image, FileType.image),
          _buildCategoryChip(context, 'Videos', Icons.videocam, FileType.video),
          _buildCategoryChip(
              context, 'Audio', Icons.audiotrack, FileType.audio),
          _buildCategoryChip(
            context,
            'Docs',
            Icons.description,
            FileType.custom,
            allowedExtensions: [
              'pdf',
              'doc',
              'docx',
              'xls',
              'xlsx',
              'ppt',
              'pptx',
              'txt',
              'csv'
            ],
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
        backgroundColor: Theme.of(context).cardColor.withValues(alpha: 0.92),
        side: BorderSide(color: Theme.of(context).dividerColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        labelStyle: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        onPressed: () => controller.pickFiles(
            type: type, allowedExtensions: allowedExtensions),
      ),
    );
  }

  Widget _buildFolderChip(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: ActionChip(
        avatar: Icon(Icons.folder_zip, size: 18, color: AppTheme.primaryColor),
        label: const Text('Folders'),
        backgroundColor: Theme.of(context).cardColor.withValues(alpha: 0.92),
        side: BorderSide(color: Theme.of(context).dividerColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        labelStyle: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        onPressed: controller.pickFolder,
      ),
    );
  }
}
