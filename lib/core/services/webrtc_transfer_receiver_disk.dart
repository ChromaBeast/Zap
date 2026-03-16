part of 'webrtc_manager.dart';

extension WebRTCTransferReceiverDisk on WebRTCManager {
  Future<void> _finalizeFile() async {
    String? savedPath;

    if (kIsWeb) {
      final finalData = _isCompressed
          ? CompressionUtils.decompress(_webReceivedChunks)
          : _webReceivedChunks;
      WebFileSaver.saveFile(finalData, _incomingFileName ?? 'file');
      _webReceivedChunks.clear();
      for (final listener in List.of(_fileReceivedListeners)) {
        listener('Browser Downloads');
      }
      savedPath = 'Browser Downloads';
    } else {
      final sink = _fileSink as IOSink?;
      await sink?.flush();
      await sink?.close();
      _fileSink = null;

      Directory? downloadDir;
      try {
        if (Platform.isAndroid) {
          downloadDir = Directory('/storage/emulated/0/Download/UniShare');
        } else if (Platform.isIOS) {
          downloadDir = await getApplicationDocumentsDirectory();
        } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
          downloadDir = await getDownloadsDirectory();
          downloadDir ??= await getApplicationDocumentsDirectory();
          downloadDir = Directory('${downloadDir.path}/UniShare');
        }
      } catch (e) {
        Get.log('Error getting downloads directory: $e');
        downloadDir = await getApplicationDocumentsDirectory();
      }

      if (downloadDir != null) {
        if (!await downloadDir.exists()) {
          await downloadDir.create(recursive: true);
        }
      }

      final dir = await getApplicationDocumentsDirectory();
      final tempPath = '${dir.path}/incoming_$_incomingFileName';

      final finalDir = downloadDir ?? dir;
      final finalPath = '${finalDir.path}/$_incomingFileName';

      try {
        if (_isCompressed) {
          final compressedFile = File(tempPath);
          final compressedBytes = await compressedFile.readAsBytes();
          final decompressedBytes =
              CompressionUtils.decompress(compressedBytes);

          await File(finalPath).writeAsBytes(decompressedBytes);
          await compressedFile.delete();
          for (final listener in List.of(_fileReceivedListeners)) {
            listener(finalPath);
          }
          savedPath = finalPath;
        } else {
          final tempFile = File(tempPath);
          await tempFile.copy(finalPath);
          await tempFile.delete();
          for (final listener in List.of(_fileReceivedListeners)) {
            listener(finalPath);
          }
          savedPath = finalPath;
        }
      } catch (e) {
        Get.log('Error moving file to downloads: $e');
        for (final listener in List.of(_fileReceivedListeners)) {
          listener(tempPath);
        }
        savedPath = tempPath;
      }
    }

    try {
      final historyService = Get.find<HistoryService>();
      await historyService.addEntry(TransferHistoryTableCompanion.insert(
        id: const Uuid().v4(),
        fileName: _incomingFileName ?? 'unknown',
        fileSize: _expectedSize,
        userOrDeviceName: _remoteDisplayName ?? _remoteDeviceId ?? 'Unknown',
        isSender: false,
        timestamp: DateTime.now(),
        status: 'completed',
        filePath: d.Value<String?>(savedPath),
      ));
    } catch (e) {
      Get.log('Error logging history: $e');
    }

    _isCompressed = false;
  }

  String _sanitizeFilename(String name) {
    var sanitized = name.replaceAll('/', '_').replaceAll('\\', '_');
    sanitized = sanitized.replaceAll('..', '');
    sanitized = sanitized.replaceAll(RegExp(r'[^a-zA-Z0-9._\- ]'), '_');
    if (sanitized.trim().isEmpty) {
      sanitized = 'unnamed_file_${DateTime.now().millisecondsSinceEpoch}';
    }
    return sanitized;
  }
}
