part of 'device_picker_section.dart';

class _RecentDeviceFile {
  const _RecentDeviceFile({
    required this.fileName,
    required this.fileSize,
    required this.sentAt,
    this.filePath,
  });

  final String fileName;
  final int fileSize;
  final DateTime sentAt;
  final String? filePath;

  bool get canResend => filePath != null && filePath!.trim().isNotEmpty;
}

List<DeviceModel> _orderedDevices(
  List<DeviceModel> devices, {
  required String? ownerUid,
  required SendTargetPreferencesService targetPrefs,
}) {
  if (devices.isEmpty) return const [];
  final recentDevices = targetPrefs
      .resolveRecents(
        devices: devices,
        friends: const <Friend>[],
      )
      .where((item) => item.device != null)
      .map((item) => item.device!)
      .toList(growable: false);
  final recentIds = recentDevices.map((device) => device.id).toSet();
  final remaining = targetPrefs.sortDevices(
    devices.where((device) => !recentIds.contains(device.id)).toList(),
    ownerUid: ownerUid,
  );
  return [...recentDevices, ...remaining];
}

Map<String, _RecentDeviceFile> _lastSentFilesByDevice(
  List<TransferHistoryTableData> history,
  List<DeviceModel> devices,
  TransferHistoryMetadataService metadataService,
) {
  if (history.isEmpty || devices.isEmpty) return const {};
  final deviceNameToId = <String, String>{
    for (final device in devices) device.name.toLowerCase(): device.id,
  };
  final results = <String, _RecentDeviceFile>{};

  for (final entry in history) {
    if (!entry.isSender) continue;
    final metadata = metadataService.metadataForHistory(entry.id);
    final resolvedDeviceId = metadata?.targetDeviceId?.trim().isNotEmpty == true
        ? metadata!.targetDeviceId!.trim()
        : deviceNameToId[entry.userOrDeviceName.trim().toLowerCase()];
    if (resolvedDeviceId == null ||
        resolvedDeviceId.isEmpty ||
        results.containsKey(resolvedDeviceId)) {
      continue;
    }

    results[resolvedDeviceId] = _RecentDeviceFile(
      fileName: entry.fileName,
      fileSize: entry.fileSize,
      filePath: entry.filePath,
      sentAt: entry.timestamp,
    );
  }

  return results;
}
