import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';

class FileSelectionScreen extends GetView<RemoteShareController> {
  const FileSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back,
              color: Theme.of(context).colorScheme.onSurface),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Select Files',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Category Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  children: [
                    _buildCategoryChip(
                        context, 'Images', Icons.image, FileType.image),
                    _buildCategoryChip(
                        context, 'Videos', Icons.videocam, FileType.video),
                    _buildCategoryChip(
                        context, 'Audio', Icons.audiotrack, FileType.audio),
                    // Fix #12: use FileType.custom for docs so the picker
                    // actually filters to document extensions
                    _buildCategoryChip(
                        context, 'Docs', Icons.description, FileType.custom,
                        allowedExtensions: [
                          'pdf',
                          'doc',
                          'docx',
                          'xls',
                          'xlsx',
                          'ppt',
                          'pptx',
                          'txt',
                          'csv',
                        ]),
                    _buildCategoryChip(
                        context, 'All', Icons.folder, FileType.any),
                  ],
                ),
              ),

              // Add Files Zone
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                        style: BorderStyle
                            .none, // Dashed requires custom painter probably, sticking to solid/light for now or standard
                      ),
                      color: AppTheme.primaryColor.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    // Use a Dashed border plugin if available or just clean solid line
                    // For simplicity, using a subtle solid border for now as standard Flutter doesn't have dashed out-of-box easy
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_circle,
                            size: 40, color: AppTheme.primaryColor),
                        const SizedBox(height: 8),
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
              ),

              // Selected Files List
              Expanded(
                child: Obx(() {
                  final files = controller.selectedFiles;
                  if (files.isEmpty) {
                    return Center(
                      child: Text(
                        'No files selected',
                        style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.55),
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: files.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final file = files[index];
                      return Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color:
                                  AppTheme.primaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.insert_drive_file,
                                color: AppTheme.primaryColor),
                          ),
                          title: Text(
                            file.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(_formatSize(file.size)),
                          trailing: IconButton(
                            icon: const Icon(Icons.close, color: Colors.grey),
                            onPressed: () =>
                                controller.removeSelectedFile(file),
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
              const SizedBox(height: 100), // Spacing for floating button
            ],
          ),

          // Floating "Find Nearby" and "Send to friend" Buttons
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: () => controller.showDeviceSelectionDialog(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            AppTheme.primaryColor.withValues(alpha: 0.1),
                        foregroundColor: AppTheme.primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.radar),
                      label: const Text(
                        'Nearby',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: () => controller.showFriendSelectionDialog(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 5,
                        shadowColor:
                            AppTheme.primaryColor.withValues(alpha: 0.4),
                      ),
                      icon: const Icon(Icons.people, color: Colors.white),
                      label: const Text(
                        'Friend',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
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
        onPressed: () => controller.pickFiles(
            type: type, allowedExtensions: allowedExtensions),
      ),
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
  }
}
