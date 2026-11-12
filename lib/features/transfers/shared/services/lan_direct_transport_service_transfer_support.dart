part of 'lan_direct_transport_service.dart';

extension LanDirectTransportServiceTransferSupport
    on LanDirectTransportService {
  Future<void> _writeHistory({
    required String transferId,
    required String fileName,
    required int fileSize,
    required String userOrDeviceName,
    required bool isSender,
    required String status,
    String? filePath,
  }) async {
    var resolvedName = userOrDeviceName;
    final device = _deviceService.myDevices
        .firstWhereOrNull((d) => d.id == userOrDeviceName);
    if (device != null) {
      resolvedName = device.name;
    } else if (userOrDeviceName == 'My Device' ||
        userOrDeviceName == 'my_device') {
      resolvedName = 'My Device';
    } else {
      final isDeviceId =
          RegExp(r'^[a-zA-Z0-9_-]{8,}$').hasMatch(userOrDeviceName);
      if (isDeviceId) {
        resolvedName = 'My Device';
      }
    }

    await TransportTransferSupport.writeHistory(
      transferId: transferId,
      fileName: fileName,
      fileSize: fileSize,
      userOrDeviceName: resolvedName,
      isSender: isSender,
      status: status,
      filePath: filePath,
    );
  }

  ActiveTransfer? _find(String id) =>
      TransportTransferSupport.findTransfer(activeTransfers, id);

  void _putTransfer(ActiveTransfer transfer) {
    // Progress still in flight when a cancel lands must not revive the card.
    if (_cancelledTransferIds.contains(transfer.id) &&
        transfer.phase != TransferUiPhase.cancelled) {
      return;
    }
    TransportTransferSupport.upsertTransfer(activeTransfers, transfer,
        onInterrupted: (_) => unawaited(cancelTransfer(transfer.id)));
  }
}
