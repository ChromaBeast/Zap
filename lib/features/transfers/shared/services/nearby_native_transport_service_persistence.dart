part of 'nearby_native_transport_service.dart';

extension NearbyNativeTransportServicePersistence
    on NearbyNativeTransportService {
  bool canAttemptDevice(DeviceModel device) => isSupportedPlatform && _started;

  /// Reports the outcome if the sender can still be reached; what happened to
  /// the file here never depends on it.
  Future<void> _sendResult(
    String endpointId,
    int payloadId, {
    required String status,
    required String detail,
  }) async {
    try {
      await _sendControl(endpointId, {
        'type': 'file_result',
        'payloadId': payloadId,
        'status': status,
        'detail': detail,
      });
    } catch (error) {
      Zap.log('NearbyNativeTransport: reporting $payloadId failed: $error');
    }
  }

  Future<void> _discardIncomingUri(String uri) async {
    try {
      await _fileCopier.discard(uri);
    } catch (error) {
      Zap.log('NearbyNativeTransport: discarding payload failed: $error');
    }
  }

  Future<_ResolvedIncomingPath> _resolveIncomingPath({
    required String destinationDirectory,
    required DuplicateNamePolicy duplicatePolicy,
    required String fileName,
    required String? relativePath,
  }) async {
    final safeRelative = TransportTransferSupport.buildSafeRelativePath(
      fileName: fileName,
      relativePath: relativePath,
    );
    final basePath =
        p.join(destinationDirectory, p.joinAll(p.posix.split(safeRelative)));
    final baseFile = File(basePath);
    if (!await baseFile.exists()) {
      return _ResolvedIncomingPath(finalPath: basePath);
    }
    if (duplicatePolicy == DuplicateNamePolicy.skip) {
      return _ResolvedIncomingPath(finalPath: basePath, skipped: true);
    }
    if (duplicatePolicy == DuplicateNamePolicy.replace) {
      // The existing file is replaced only after the new copy is verified.
      return _ResolvedIncomingPath(finalPath: basePath, replacesExisting: true);
    }
    final candidate = await TransportTransferSupport.resolveAvailablePath(
      basePath,
    );
    return _ResolvedIncomingPath(finalPath: candidate);
  }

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

  ActiveTransfer? _findTransfer(String id) =>
      TransportTransferSupport.findTransfer(activeTransfers, id);

  void _putTransfer(ActiveTransfer transfer) {
    TransportTransferSupport.upsertTransfer(activeTransfers, transfer,
        onInterrupted: (_) => unawaited(cancelTransfer(transfer.id)));
  }
}
