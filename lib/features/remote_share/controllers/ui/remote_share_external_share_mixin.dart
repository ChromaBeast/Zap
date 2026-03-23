part of '../remote_share_controller.dart';

mixin _RemoteShareExternalShareMixin on _RemoteShareStateMixin {
  void onFilesShared(List<dynamic> files) {
    if (files.isEmpty) return;
    final uniqueFiles = <dynamic>[];
    final seenPaths = <String>{};
    for (final file in files) {
      final path = (file.path as String?)?.trim();
      if (path == null || path.isEmpty || !seenPaths.add(path)) {
        continue;
      }
      uniqueFiles.add(file);
    }
    if (uniqueFiles.isEmpty) return;

    final count = uniqueFiles.length;
    final firstName =
        (uniqueFiles.first.path as String).split(Platform.pathSeparator).last;
    final title = count > 1 ? '$count files' : firstName;
    Get.dialog(
      AppConfirmDialog(
        titleText: 'Share File',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sharing: $title'),
            const SizedBox(height: 16),
            const Text('Select a device to send to:'),
            const SizedBox(height: 8),
            SizedBox(
              height: 200,
              width: double.maxFinite,
              child: Obx(() {
                final devices = _deviceService.myDevices;
                if (devices.isEmpty) {
                  return const Center(child: Text('No devices found'));
                }
                return ListView.builder(
                  itemCount: devices.length,
                  itemBuilder: (context, index) {
                    final device = devices[index];
                    final isOnline = device.isOnline;
                    return ListTile(
                      leading: Stack(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Color(0x1A135BEC),
                            child: Icon(Icons.devices, color: Colors.blue),
                          ),
                          Positioned(
                            right: 2,
                            bottom: 2,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: isOnline
                                    ? Colors.green
                                    : Theme.of(context).dividerColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Theme.of(context).cardColor,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      title: Text(device.name),
                      onTap: () async {
                        Get.back();
                        for (final file in uniqueFiles) {
                          final path = file.path as String;
                          final name = path.split(Platform.pathSeparator).last;
                          final size = await File(path).length();
                          await _initiateTransfer(
                            ShareableFile(
                              file: PlatformFile(
                                name: name,
                                size: size,
                                path: path,
                              ),
                            ),
                            device,
                          );
                        }
                      },
                    );
                  },
                );
              }),
            ),
          ],
        ),
        secondaryLabel: 'Cancel',
        onSecondary: () => Get.back(),
      ),
    );
  }
}
