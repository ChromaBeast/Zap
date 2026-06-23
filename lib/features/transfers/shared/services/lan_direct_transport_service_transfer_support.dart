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
    await TransportTransferSupport.writeHistory(
      transferId: transferId,
      fileName: fileName,
      fileSize: fileSize,
      userOrDeviceName: userOrDeviceName,
      isSender: isSender,
      status: status,
      filePath: filePath,
    );
  }

  ActiveTransfer? _find(String id) =>
      TransportTransferSupport.findTransfer(activeTransfers, id);

  void _putTransfer(ActiveTransfer transfer) {
    TransportTransferSupport.upsertTransfer(activeTransfers, transfer);
  }
}
