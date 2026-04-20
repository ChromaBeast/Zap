import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:drift/drift.dart' as d;
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/history/history_file_actions_service.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';
import 'package:zap/shared/utils/transfer_checksum.dart';
import 'package:zap/shared/utils/transfer_string_utils.dart';

class LanDirectTransportService extends GetxService {
  LanDirectTransportService({
    DeviceService? deviceService,
    AuthService? authService,
  })  : _deviceService = deviceService ?? Get.find<DeviceService>(),
        _authService = authService ?? Get.find<AuthService>();

  static const _protocolVersion = 1;
  static const _chunkSize = 256 * 1024;
  static const _frameTimeout = Duration(seconds: 8);

  final DeviceService _deviceService;
  final AuthService _authService;
  final activeTransfers = <ActiveTransfer>[].obs;

  StreamSubscription<User?>? _authSub;
  ServerSocket? _server;

  int? get hostingPort => _server?.port;
  int get protocolVersion => _protocolVersion;

  @override
  void onInit() {
    super.onInit();
    _authSub = _authService.userChanges.listen((user) {
      if (user == null) {
        unawaited(stopHosting());
      } else {
        unawaited(startHosting());
      }
    });
    if (_authService.currentUser != null) {
      unawaited(startHosting());
    }
  }

  @override
  void onClose() {
    _authSub?.cancel();
    unawaited(stopHosting());
    super.onClose();
  }

  bool canAttemptDevice(DeviceModel device, {required bool sameAccount}) {
    if (!sameAccount) return false;
    if (!_deviceService.isLikelySameLocalNetwork(device)) return false;
    return device.lanDirectEnabled &&
        (device.lanDirectPort ?? 0) > 0 &&
        (device.ipAddress?.isNotEmpty ?? false);
  }

  Future<void> startHosting() async {
    if (GetPlatform.isWeb || _server != null || _authService.currentUser == null) {
      return;
    }
    try {
      await _deviceService.refreshNetworkContext();
      final server = await ServerSocket.bind(InternetAddress.anyIPv4, 0);
      _server = server;
      server.listen(_handleIncomingSocket, onError: (Object error) {
        Get.log('LanDirectTransport: server error: $error');
      });
      await _deviceService.updateLanDirectStatus(
        enabled: true,
        port: server.port,
        version: _protocolVersion,
      );
      if (Get.isRegistered<LanDiscoveryService>()) {
        await Get.find<LanDiscoveryService>().syncAdvertising(
          port: server.port,
          version: _protocolVersion,
        );
      }
    } catch (error) {
      Get.log('LanDirectTransport: startHosting failed: $error');
      await _deviceService.clearLanDirectStatus();
    }
  }

  Future<void> stopHosting() async {
    try {
      await _server?.close();
    } catch (_) {}
    _server = null;
    if (Get.isRegistered<LanDiscoveryService>()) {
      await Get.find<LanDiscoveryService>().stopAdvertising();
    }
    await _deviceService.clearLanDirectStatus();
  }

  Future<bool> sendFilesToDevice(
    DeviceModel device,
    List<ShareableFile> files, {
    LanDiscoveredEndpoint? endpoint,
    bool silentFailure = false,
  }) async {
    if (!canAttemptDevice(device, sameAccount: true)) return false;
    final host = endpoint?.host ?? device.ipAddress;
    final port = endpoint?.port ?? device.lanDirectPort;
    if (host == null || host.isEmpty || port == null || port <= 0) {
      return false;
    }
    final socket = await Socket.connect(
      host,
      port,
      timeout: const Duration(seconds: 4),
    );
    final reader = _SocketReader(socket);
    var started = false;
    try {
      await _writeFrame(socket, {
        'type': 'hello',
        'version': _protocolVersion,
        'senderUid': _authService.currentUser?.uid,
        'senderDeviceId': _deviceService.currentDeviceId,
        'targetDeviceId': device.id,
      });
      final hello = await reader.readFrame(timeout: _frameTimeout);
      if (hello['accepted'] != true) return false;

      for (var index = 0; index < files.length; index += 1) {
        final file = files[index];
        if (file.path == null || file.path!.isEmpty) continue;
        final transferId = 'lan_${DateTime.now().microsecondsSinceEpoch}_$index';
        final checksum = await TransferChecksum.sha256ForShareableFile(file);
        _putTransfer(ActiveTransfer(
          id: transferId,
          fileName: file.name,
          status: 'Preparing LAN transfer...',
          progress: 0,
          isDownload: false,
          phase: TransferUiPhase.preparing,
          targetLabel: device.name,
          batchIndex: index + 1,
          batchCount: files.length,
          detail: 'Route: LAN socket',
        ));
        started = true;
        await _notifyStart(transferId, file.name, false, 'Route: LAN socket');
        await _writeFrame(socket, {
          'type': 'file_offer',
          'transferId': transferId,
          'fileName': file.name,
          'relativePath': file.normalizedRelativePath,
          'size': file.size,
          'sha256': checksum,
        });
        final decision = await reader.readFrame(timeout: _frameTimeout);
        final action = decision['action'] as String?;
        if (action == 'skip') {
          await _completeSend(
            transferId: transferId,
            file: file,
            targetLabel: device.name,
            status: 'skipped',
            detail: decision['detail'] as String? ??
                'Skipped because the file already exists.',
          );
          continue;
        }
        if (action != 'receive') {
          await _failSend(
            transferId: transferId,
            file: file,
            targetLabel: device.name,
            detail: decision['detail'] as String? ??
                decision['reason'] as String? ??
                'Recipient rejected the direct LAN route.',
          );
          continue;
        }
        final offset = (decision['offset'] as num?)?.toInt() ?? 0;
        final startedAt = DateTime.now();
        var sent = offset;
        await for (final chunk in File(file.path!).openRead(offset)) {
          socket.add(chunk);
          sent += chunk.length;
          await socket.flush();
          await _updateProgress(
            transferId: transferId,
            fileName: file.name,
            isDownload: false,
            bytesDone: sent,
            bytesTotal: file.size,
            startedAt: startedAt,
          );
        }
        final result = await reader.readFrame(timeout: const Duration(minutes: 5));
        final status = result['status'] as String? ?? 'failed';
        final detail = result['detail'] as String?;
        if (status == 'completed' || status == 'skipped') {
          await _completeSend(
            transferId: transferId,
            file: file,
            targetLabel: device.name,
            status: status,
            detail: detail ??
                (status == 'completed'
                    ? 'Saved on recipient device over LAN.'
                    : 'Skipped because the file already exists.'),
          );
        } else {
          await _failSend(
            transferId: transferId,
            file: file,
            targetLabel: device.name,
            detail: detail ?? 'Recipient could not save the file.',
          );
        }
      }
      await _writeFrame(socket, const {'type': 'batch_complete'});
      return started;
    } catch (error) {
      Get.log('LanDirectTransport: sendFilesToDevice failed: $error');
      if (!silentFailure && started) {
        for (final item in activeTransfers.where((t) => !t.isDownload).toList()) {
          _putTransfer(item.copyWith(
            status: 'Failed',
            phase: TransferUiPhase.failed,
            detail: 'LAN transfer failed: $error',
          ));
        }
      }
      return started;
    } finally {
      await socket.flush();
      await socket.close();
    }
  }

  Future<void> _handleIncomingSocket(Socket socket) async {
    final reader = _SocketReader(socket);
    try {
      final hello = await reader.readFrame(timeout: _frameTimeout);
      final sameAccount =
          hello['senderUid'] == _authService.currentUser?.uid &&
              hello['targetDeviceId'] == _deviceService.currentDeviceId;
      final prefs = Get.find<ReceivePreferencesService>();
      if (!sameAccount) {
        await _writeFrame(socket, {
          'accepted': false,
          'reason': 'unauthorized_sender',
        });
        return;
      }
      if (!prefs.autoAcceptSameAccount) {
        await _writeFrame(socket, {
          'accepted': false,
          'reason': 'manual_accept_required',
        });
        return;
      }
      await _writeFrame(socket, {'accepted': true});

      while (true) {
        final frame = await reader.readFrame(timeout: const Duration(minutes: 10));
        if (frame['type'] == 'batch_complete') break;
        if (frame['type'] != 'file_offer') break;
        await _receiveFile(socket, reader, frame);
      }
    } catch (error) {
      Get.log('LanDirectTransport: incoming socket failed: $error');
    } finally {
      await socket.flush();
      await socket.close();
    }
  }

  Future<void> _receiveFile(
    Socket socket,
    _SocketReader reader,
    Map<String, dynamic> frame,
  ) async {
    final transferId = frame['transferId'] as String? ?? const Uuid().v4();
    final fileName = frame['fileName'] as String? ?? 'Incoming file';
    final relativePath = frame['relativePath'] as String?;
    final size = (frame['size'] as num?)?.toInt() ?? 0;
    final expectedSha256 = frame['sha256'] as String?;
    final prefs = Get.find<ReceivePreferencesService>();
    final destination = await prefs.initialDirectory();
    final storage = await Get.find<StorageHealthService>().checkIncomingCapacity(
      directoryPath: destination,
      bytesNeeded: size,
    );
    if (!storage.writable || !storage.enoughSpace) {
      await _writeFrame(socket, {
        'action': 'reject',
        'detail': storage.errorMessage ?? 'Not enough storage.',
      });
      return;
    }
    final resolved = await _resolveIncomingPaths(
      destinationDirectory: destination,
      transferId: transferId,
      fileName: fileName,
      relativePath: relativePath,
      duplicatePolicy: prefs.duplicatePolicy,
    );
    if (resolved.skip) {
      await _writeFrame(socket, {
        'action': 'skip',
        'detail': 'Skipped because the file already exists.',
      });
      await _completeReceive(
        transferId: transferId,
        fileName: fileName,
        fileSize: size,
        savedPath: resolved.finalPath,
        status: 'skipped',
      );
      return;
    }
    final tempFile = File(resolved.tempPath);
    await tempFile.parent.create(recursive: true);
    final existing = await tempFile.exists() ? await tempFile.length() : 0;
    final offset = existing > size ? 0 : existing;
    if (existing > size && await tempFile.exists()) await tempFile.delete();
    _putTransfer(ActiveTransfer(
      id: transferId,
      fileName: fileName,
      status: 'Receiving over local network...',
      progress: size == 0 ? 0 : offset / size,
      isDownload: true,
      phase: TransferUiPhase.transferring,
      detail: 'Route: LAN socket',
    ));
    await _notifyStart(transferId, fileName, true, 'Route: LAN socket');
    await _writeFrame(socket, {'action': 'receive', 'offset': offset});
    final startedAt = DateTime.now();
    final sink = tempFile.openWrite(
      mode: offset > 0 ? FileMode.append : FileMode.write,
    );
    try {
      var written = offset;
      while (written < size) {
        final chunk = await reader.readBytes(
          (size - written) < _chunkSize ? (size - written) : _chunkSize,
          timeout: const Duration(minutes: 3),
        );
        sink.add(chunk);
        written += chunk.length;
        await sink.flush();
        await _updateProgress(
          transferId: transferId,
          fileName: fileName,
          isDownload: true,
          bytesDone: written,
          bytesTotal: size,
          startedAt: startedAt,
        );
      }
    } finally {
      await sink.close();
    }
    try {
      final savedPath = await _finalizeIncoming(
        resolved: resolved,
        expectedSha256: expectedSha256,
      );
      await _completeReceive(
        transferId: transferId,
        fileName: fileName,
        fileSize: size,
        savedPath: savedPath,
        status: 'completed',
      );
      await _writeFrame(socket, {
        'status': 'completed',
        'detail': 'Saved on this device over LAN.',
      });
    } catch (error) {
      await _failReceive(
        transferId: transferId,
        fileName: fileName,
        fileSize: size,
        detail: error.toString(),
      );
      await _writeFrame(socket, {
        'status': 'failed',
        'detail': error.toString(),
      });
    }
  }

  Future<_ResolvedIncoming> _resolveIncomingPaths({
    required String destinationDirectory,
    required String transferId,
    required String fileName,
    required String? relativePath,
    required DuplicateNamePolicy duplicatePolicy,
  }) async {
    final segments = p.posix
        .split(relativePath ?? '')
        .map(TransferStringUtils.sanitizeFilename)
        .where((part) => part.isNotEmpty && part != '.' && part != '..')
        .toList();
    final safeRelative = segments.isEmpty
        ? TransferStringUtils.sanitizeFilename(fileName)
        : p.joinAll(segments);
    final basePath =
        p.join(destinationDirectory, p.joinAll(p.posix.split(safeRelative)));
    final tempPath = p.join(
      destinationDirectory,
      '.zap-temp',
      '${TransferStringUtils.sanitizeFilename(transferId)}.part',
    );
    if (!await File(basePath).exists()) {
      return _ResolvedIncoming(finalPath: basePath, tempPath: tempPath);
    }
    if (duplicatePolicy == DuplicateNamePolicy.skip) {
      return _ResolvedIncoming(finalPath: basePath, tempPath: tempPath, skip: true);
    }
    if (duplicatePolicy == DuplicateNamePolicy.replace) {
      return _ResolvedIncoming(finalPath: basePath, tempPath: tempPath);
    }
    final ext = p.extension(basePath);
    final dir = p.dirname(basePath);
    final name = p.basenameWithoutExtension(basePath);
    var index = 1;
    var candidate = basePath;
    while (await File(candidate).exists()) {
      candidate = p.join(dir, '$name ($index)$ext');
      index += 1;
    }
    return _ResolvedIncoming(finalPath: candidate, tempPath: tempPath);
  }

  Future<String> _finalizeIncoming({
    required _ResolvedIncoming resolved,
    required String? expectedSha256,
  }) async {
    final tempFile = File(resolved.tempPath);
    final finalFile = File(resolved.finalPath);
    await finalFile.parent.create(recursive: true);
    if (await finalFile.exists()) await finalFile.delete();
    try {
      await tempFile.rename(finalFile.path);
    } on FileSystemException {
      await tempFile.copy(finalFile.path);
      if (await tempFile.exists()) await tempFile.delete();
    }
    if (expectedSha256 != null && expectedSha256.isNotEmpty) {
      final actual = await TransferChecksum.sha256ForFilePath(finalFile.path);
      if (actual != expectedSha256) {
        if (await finalFile.exists()) await finalFile.delete();
        throw StateError('Checksum verification failed after saving.');
      }
    }
    return finalFile.path;
  }

  Future<void> _updateProgress({
    required String transferId,
    required String fileName,
    required bool isDownload,
    required int bytesDone,
    required int bytesTotal,
    required DateTime startedAt,
  }) async {
    final progress = bytesTotal == 0 ? 0.0 : bytesDone / bytesTotal;
    final seconds =
        DateTime.now().difference(startedAt).inMilliseconds.clamp(1, 1 << 30) /
            1000.0;
    final kbps = (bytesDone / 1024) / seconds;
    _putTransfer(
      (_find(transferId) ??
              ActiveTransfer(
                id: transferId,
                fileName: fileName,
                status: isDownload
                    ? 'Receiving over local network...'
                    : 'Sending over local network...',
                progress: progress,
                isDownload: isDownload,
                phase: TransferUiPhase.transferring,
              ))
          .copyWith(
        status: isDownload
            ? 'Receiving over local network...'
            : 'Sending over local network...',
        progress: progress.clamp(0.0, 1.0),
        phase: TransferUiPhase.transferring,
        detail: 'Route: LAN socket | ${kbps.toStringAsFixed(0)} KB/s',
      ),
    );
    if (Get.isRegistered<NotificationService>()) {
      await Get.find<NotificationService>().updateTransferProgressNotification(
        transferId: transferId,
        fileName: fileName,
        isDownload: isDownload,
        progress: progress.clamp(0.0, 0.99),
        detail: 'Route: LAN socket | ${kbps.toStringAsFixed(0)} KB/s',
      );
    }
  }

  Future<void> _notifyStart(
    String transferId,
    String fileName,
    bool isDownload,
    String detail,
  ) async {
    if (!Get.isRegistered<NotificationService>()) return;
    await Get.find<NotificationService>().showTransferStartedNotification(
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      status: isDownload ? 'Receiving on this device...' : 'Starting transfer...',
      detail: detail,
    );
  }

  Future<void> _completeSend({
    required String transferId,
    required ShareableFile file,
    required String targetLabel,
    required String status,
    required String detail,
  }) async {
    _putTransfer(_find(transferId)!.copyWith(
      status: status == 'completed' ? 'Completed' : 'Skipped',
      progress: 1,
      phase: TransferUiPhase.completed,
      detail: detail,
    ));
    await _writeHistory(
      transferId: transferId,
      fileName: file.name,
      fileSize: file.size,
      userOrDeviceName: targetLabel,
      isSender: true,
      status: status,
      filePath: file.path,
    );
    if (Get.isRegistered<NotificationService>()) {
      if (status == 'completed') {
        await Get.find<NotificationService>().completeTransferNotification(
          transferId: transferId,
          fileName: file.name,
          isDownload: false,
          detail: detail,
        );
      } else {
        await Get.find<NotificationService>().skipTransferNotification(
          transferId: transferId,
          fileName: file.name,
          isDownload: false,
          detail: detail,
        );
      }
    }
  }

  Future<void> _failSend({
    required String transferId,
    required ShareableFile file,
    required String targetLabel,
    required String detail,
  }) async {
    _putTransfer(_find(transferId)!.copyWith(
      status: 'Failed',
      phase: TransferUiPhase.failed,
      detail: detail,
    ));
    await _writeHistory(
      transferId: transferId,
      fileName: file.name,
      fileSize: file.size,
      userOrDeviceName: targetLabel,
      isSender: true,
      status: 'failed',
      filePath: file.path,
    );
    if (Get.isRegistered<NotificationService>()) {
      await Get.find<NotificationService>().failTransferNotification(
        transferId: transferId,
        fileName: file.name,
        isDownload: false,
        status: 'LAN transfer failed',
        detail: detail,
      );
    }
  }

  Future<void> _completeReceive({
    required String transferId,
    required String fileName,
    required int fileSize,
    required String savedPath,
    required String status,
  }) async {
    _putTransfer(_find(transferId)!.copyWith(
      status: status == 'completed' ? 'Completed' : 'Skipped',
      progress: 1,
      phase: TransferUiPhase.completed,
      detail: status == 'completed'
          ? 'Saved on this device over LAN.'
          : 'Skipped because the file already exists.',
    ));
    await _writeHistory(
      transferId: transferId,
      fileName: fileName,
      fileSize: fileSize,
      userOrDeviceName: 'My Device',
      isSender: false,
      status: status,
      filePath: savedPath,
    );
    if (Get.isRegistered<NotificationService>()) {
      if (status == 'completed') {
        await Get.find<NotificationService>().completeTransferNotification(
          transferId: transferId,
          fileName: fileName,
          isDownload: true,
          detail: savedPath,
        );
      } else {
        await Get.find<NotificationService>().skipTransferNotification(
          transferId: transferId,
          fileName: fileName,
          isDownload: true,
          detail: savedPath,
        );
      }
    }
    if (status == 'completed' &&
        Get.find<ReceivePreferencesService>().autoOpenOnReceive) {
      await HistoryFileActionsService().openPath(savedPath);
    }
  }

  Future<void> _failReceive({
    required String transferId,
    required String fileName,
    required int fileSize,
    required String detail,
  }) async {
    _putTransfer(_find(transferId)!.copyWith(
      status: 'Failed',
      phase: TransferUiPhase.failed,
      detail: detail,
    ));
    await _writeHistory(
      transferId: transferId,
      fileName: fileName,
      fileSize: fileSize,
      userOrDeviceName: 'My Device',
      isSender: false,
      status: 'failed',
    );
    if (Get.isRegistered<NotificationService>()) {
      await Get.find<NotificationService>().failTransferNotification(
        transferId: transferId,
        fileName: fileName,
        isDownload: true,
        status: 'Could not save on this device',
        detail: detail,
      );
    }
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
    if (!Get.isRegistered<HistoryService>()) return;
    await Get.find<HistoryService>().addEntry(
      TransferHistoryTableCompanion.insert(
        id: transferId,
        fileName: fileName,
        fileSize: fileSize,
        userOrDeviceName: userOrDeviceName,
        isSender: isSender,
        timestamp: DateTime.now(),
        status: status,
        filePath: d.Value<String?>(filePath),
      ),
    );
  }

  ActiveTransfer? _find(String id) =>
      activeTransfers.firstWhereOrNull((item) => item.id == id);

  void _putTransfer(ActiveTransfer transfer) {
    final index = activeTransfers.indexWhere((item) => item.id == transfer.id);
    if (index >= 0) {
      activeTransfers[index] = transfer;
    } else {
      activeTransfers.add(transfer);
    }
  }
}

class _ResolvedIncoming {
  const _ResolvedIncoming({
    required this.finalPath,
    required this.tempPath,
    this.skip = false,
  });

  final String finalPath;
  final String tempPath;
  final bool skip;
}

class _SocketReader {
  _SocketReader(Socket socket) {
    socket.listen((List<int> data) {
      _buffer.add(data);
      _waiter?.complete();
      _waiter = null;
    }, onDone: () {
      _closed = true;
      _waiter?.complete();
      _waiter = null;
    }, onError: (Object error, StackTrace _) {
      _error = error;
      _waiter?.complete();
      _waiter = null;
    });
  }

  final BytesBuilder _buffer = BytesBuilder(copy: false);
  Completer<void>? _waiter;
  bool _closed = false;
  Object? _error;

  Future<Map<String, dynamic>> readFrame({
    Duration timeout = const Duration(seconds: 8),
  }) async {
    final header = await readBytes(4, timeout: timeout);
    final length = ByteData.sublistView(Uint8List.fromList(header)).getUint32(0);
    final payload = await readBytes(length, timeout: timeout);
    final decoded = jsonDecode(utf8.decode(payload));
    return decoded is Map<String, dynamic>
        ? decoded
        : Map<String, dynamic>.from(decoded as Map);
  }

  Future<List<int>> readBytes(
    int length, {
    Duration timeout = const Duration(seconds: 8),
  }) async {
    while (_buffer.length < length) {
      if (_error != null) throw _error!;
      if (_closed) throw StateError('Socket closed.');
      _waiter ??= Completer<void>();
      await _waiter!.future.timeout(timeout);
    }
    final bytes = _buffer.takeBytes();
    final wanted = bytes.sublist(0, length);
    final rest = bytes.sublist(length);
    if (rest.isNotEmpty) _buffer.add(rest);
    return wanted;
  }
}

Future<void> _writeFrame(Socket socket, Map<String, dynamic> value) async {
  final payload = utf8.encode(jsonEncode(value));
  final header = ByteData(4)..setUint32(0, payload.length);
  socket.add(header.buffer.asUint8List());
  socket.add(payload);
  await socket.flush();
}
