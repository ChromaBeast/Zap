part of 'lan_direct_transport_service.dart';

extension LanDirectTransportServiceSendBytes on LanDirectTransportService {
  Future<void> _sendFileBytesPipelined({
    required PreparedLanConnection connection,
    required String filePath,
    required int fileSize,
    required int offset,
    required String transferId,
    required String fileName,
    required DateTime startedAt,
    bool trailerHash = false,
  }) async {
    final socket = connection.socket;
    final file = File(filePath);
    final reader = await file.open();
    // The digest must cover the whole file. Receivers never ask for an offset
    // today; if one ever does, hash the full file in the background instead.
    final digest = trailerHash && offset == 0 ? StreamingFileDigest() : null;
    final fullFileHash = trailerHash && offset > 0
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
        socket.add(chunk);
        // Paced by the hash worker: it bounds its own backlog.
        await digest?.add(chunk);
        sent += chunk.length;
        unflushed += chunk.length;
        if (unflushed >= LanDirectTransportService._maxUnflushedBytes) {
          await connection.guard(socket.flush());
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

      if (trailerHash) {
        final sha256 = digest != null
            ? await digest.finish()
            : await fullFileHash;
        if (sha256 == null) throw StateError('Could not checksum the file.');
        await connection.guard(_writeFrame(socket, {
          'type': 'file_trailer',
          'sha256': sha256,
        }));
      }
      await connection.guard(socket.flush());
    } finally {
      digest?.dispose();
      await reader.close();
    }
  }
}
