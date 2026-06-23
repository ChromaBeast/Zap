import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/admission/transfer_admission_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_helpers.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transport_transfer_support.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/history/history_file_actions_service.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';
import 'package:zap/shared/utils/transfer_checksum.dart';
import 'package:zap/shared/utils/transfer_string_utils.dart';

part 'lan_direct_transport_service_receive.dart';
part 'lan_direct_transport_service_transfers.dart';
part 'lan_direct_transport_service_transfer_support.dart';
part 'lan_direct_transport_service_receive_io.dart';
part 'lan_direct_transport_service_socket.dart';

class LanDirectTransportService extends AppResource {
  LanDirectTransportService({
    DeviceService? deviceService,
    AuthService? authService,
  })  : _deviceService = deviceService ?? Zap.find<DeviceService>(),
        _authService = authService ?? Zap.find<AuthService>();

  static const _protocolVersion = 1;
  static const _defaultChunkSize = 256 * 1024;
  static const _fastChunkSize = 1024 * 1024;
  static const _throughputUpgradeThresholdBps = 100 * 1024 * 1024;
  static const _slidingWindowChunks = 8;
  static const maxConcurrentIncoming = 3;
  static const _frameTimeout = Duration(seconds: 5);

  final DeviceService _deviceService;
  final AuthService _authService;
  final activeTransfers = <ActiveTransfer>[].signal;
  final Map<String, TransferProgressWindowSampler> _progressSamplers = {};
  final Queue<Completer<void>> _incomingQueue = Queue<Completer<void>>();
  int _activeIncomingSockets = 0;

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
    _progressSamplers.clear();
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
    if (AppPlatform.isWeb ||
        _server != null ||
        _authService.currentUser == null) {
      return;
    }
    try {
      await _deviceService.refreshNetworkContext();
      final server = await ServerSocket.bind(InternetAddress.anyIPv4, 0);
      _server = server;
      server.listen(_handleIncomingSocket, onError: (Object error) {
        Zap.log('LanDirectTransport: server error: $error');
      });
      await _deviceService.updateLanDirectStatus(
        enabled: true,
        port: server.port,
        version: _protocolVersion,
      );
      if (Zap.isRegistered<LanDiscoveryService>()) {
        await Zap.find<LanDiscoveryService>().syncAdvertising(
          port: server.port,
          version: _protocolVersion,
        );
      }
    } catch (error) {
      Zap.log('LanDirectTransport: startHosting failed: $error');
      await _deviceService.clearLanDirectStatus();
    }
  }

  Future<void> stopHosting() async {
    try {
      await _server?.close();
    } catch (_) {}
    _server = null;
    if (Zap.isRegistered<LanDiscoveryService>()) {
      await Zap.find<LanDiscoveryService>().stopAdvertising();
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
        final transferId =
            'lan_${DateTime.now().microsecondsSinceEpoch}_$index';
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
        await _sendFileBytesPipelined(
          socket: socket,
          filePath: file.path!,
          fileSize: file.size,
          offset: offset,
          transferId: transferId,
          fileName: file.name,
          startedAt: startedAt,
        );
        final result =
            await reader.readFrame(timeout: const Duration(minutes: 5));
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
      Zap.log('LanDirectTransport: sendFilesToDevice failed: $error');
      if (!silentFailure && started) {
        for (final item
            in activeTransfers.where((t) => !t.isDownload).toList()) {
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
}
