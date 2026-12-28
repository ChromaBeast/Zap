part of 'nearby_native_transport_service.dart';

extension NearbyNativeTransportCancel on NearbyNativeTransportService {
  /// Cancels [transferId] if one of this transport's payloads carries it;
  /// returns whether it did. Used by [TransferCancelRouter].
  Future<bool> cancelOwnedTransfer(String transferId) async {
    final owned =
        _outgoingTransfers.values.any((t) => t.transferId == transferId) ||
            _incomingMetas.values.any((m) => m.transferId == transferId);
    if (owned) await cancelTransfer(transferId);
    return owned;
  }

  Future<void> cancelTransfer(String transferId) async {
    // 1. Check outgoing transfers
    for (final entry in _outgoingTransfers.entries) {
      if (entry.value.transferId == transferId) {
        final payloadId = entry.key;
        Zap.log(
            'NearbyNativeTransport: cancelling outgoing payloadId=$payloadId');
        try {
          await _nearby.cancelPayload(payloadId);
        } catch (e) {
          Zap.log('NearbyNativeTransport: cancelPayload failed: $e');
        }
        _outgoingTransfers.remove(payloadId);
        TransportTransferSupport.releaseTransfers(
            activeTransfers.where((item) => item.id == transferId));
        return;
      }
    }

    // 2. Check incoming transfers
    for (final entry in _incomingMetas.entries) {
      if (entry.value.transferId == transferId) {
        final payloadId = entry.key;
        Zap.log(
            'NearbyNativeTransport: cancelling incoming payloadId=$payloadId');
        final endpointId = entry.value.endpointId;
        _forgetMeta(payloadId);
        // A save in progress notices the cancel and cleans up itself.
        if (!_finalizingPayloads.contains(payloadId)) {
          await _dropPayload(payloadId, endpointId);
        }
        TransportTransferSupport.releaseTransfers(
            activeTransfers.where((item) => item.id == transferId));
        return;
      }
    }
  }
}
