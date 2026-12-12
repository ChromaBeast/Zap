part of 'lan_direct_transport_service.dart';

extension LanDirectTransportServiceSendBytes on LanDirectTransportService {
  /// Streams the file from [offset]. With [computeHash] it returns the SHA-256
  /// of the whole file: hashed on the way out when sending from zero, or read
  /// in the background alongside the send when resuming.
  Future<String?> _sendFileBytesPipelined({
    required PreparedLanConnection connection,
    required String filePath,
    required int fileSize,
    required int offset,
    required String transferId,
    required String fileName,
    required DateTime startedAt,
    bool computeHash = false,
  }) async {
    final socket = connection.socket;
    final file = File(filePath);
    final reader = await file.open();
    final digest = computeHash && offset == 0 ? StreamingFileDigest() : null;
    final fullFileHash = computeHash && offset > 0
        ? TransferChecksum.sha256ForFilePath(filePath, fileSize: fileSize)
        : null;
    fullFileHash?.ignore();
    const chunkSize = LanDirectTransportService._chunkSize;
    var sent = offset;
    // Throttle: track when we last updated progress to avoid per-chunk async stalls.
    var lastProgressMs = DateTime.now().millisecondsSinceEpoch;
    var unflushed = 0;

    try {
      await reader.setPosition(offset);
      while (sent < fileSize) {
        final remaining = fileSize - sent;
        final readSize = remaining < chunkSize ? remaining : chunkSize;
        final chunk = await reader.read(readSize);
        if (chunk.isEmpty) {
          throw StateError('File ended before all bytes were sent.');
        }

        // socket.add only queues in Dart memory; disk reads outrun Wi-Fi, so
        // without a periodic flush the whole file piles up in RAM and progress
        // races ahead of the wire. Flushing every few MB bounds that backlog.
        _socketAdd(socket, chunk);
        // Paced by the hash worker: it bounds its own backlog.
        await digest?.add(chunk);
        sent += chunk.length;
        unflushed += chunk.length;
        if (unflushed >= LanDirectTransportService._maxUnflushedBytes) {
          await connection.guard(_socketFlush(socket));
          unflushed = 0;
        }

        // Only update progress at most every 100 ms (or on final byte) to avoid
        // serialising every chunk write through the notification system.
        final nowMs = DateTime.now().millisecondsSinceEpoch;
        if (sent >= fileSize || nowMs - lastProgressMs >= 100) {
          lastProgressMs = nowMs;
          await _updateProgress(
            transferId: transferId,
            fileName: fileName,
            isDownload: false,
            bytesDone: sent,
            bytesTotal: fileSize,
            startedAt: startedAt,
          );
        }
      }

      await connection.guard(_socketFlush(socket));
      if (!computeHash) return null;
      final sha256 =
          digest != null ? await digest.finish() : await fullFileHash;
      if (sha256 == null) throw StateError('Could not checksum the file.');
      return sha256;
    } finally {
      digest?.dispose();
      await reader.close();
    }
  }
}
