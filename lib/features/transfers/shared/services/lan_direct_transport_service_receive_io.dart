part of 'lan_direct_transport_service.dart';

extension LanDirectTransportServiceReceiveIo on LanDirectTransportService {
  Future<RandomAccessFile> _openPreallocatedReceiveFile({
    required File tempFile,
    required int size,
    required int offset,
  }) async {
    if (offset > 0) {
      return tempFile.open(mode: FileMode.append);
    }
    final output = await tempFile.open(mode: FileMode.write);
    await output.truncate(size);
    await output.setPosition(offset);
    return output;
  }
}
