part of 'nearby_native_transport_service.dart';

extension NearbyNativeTransportCancel on NearbyNativeTransportService {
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
        try {
          await _nearby.cancelPayload(payloadId);
        } catch (e) {
          Zap.log('NearbyNativeTransport: cancelPayload failed: $e');
        }
        _incomingMetas.remove(payloadId);
        TransportTransferSupport.releaseTransfers(
            activeTransfers.where((item) => item.id == transferId));
        return;
      }
    }
  }
}
