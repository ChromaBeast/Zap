import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'dart:io' show File, Platform;
import 'package:unishare_app/core/services/auth_service.dart';
import 'package:unishare_app/core/services/webrtc_manager.dart';
import 'package:unishare_app/core/services/device_service.dart';
import 'package:unishare_app/core/models/device_model.dart';
import 'package:unishare_app/core/services/transfer_request_service.dart';
import 'package:unishare_app/core/services/friends_service.dart';
import 'package:unishare_app/core/services/transfer_session_service.dart';
import 'package:unishare_app/core/services/transfer_telemetry_service.dart';
import 'package:unishare_app/features/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/features/friend_share/controllers/friend_share_controller.dart';
import 'package:unishare_app/core/widgets/app_dialog.dart';
import 'package:unishare_app/core/widgets/app_toast.dart';
import 'package:unishare_app/core/widgets/transfer_accept_dialog.dart';

class RemoteShareController extends GetxController {
  final AuthService _authService;
  final DeviceService _deviceService;
  final TransferRequestService _requestService;
  final WebRTCManager _webRTCManager;
  final TransferSessionService _sessionService;
  final FriendsService _friendsService;
  final TransferTelemetryService _telemetry;

  RemoteShareController({
    AuthService? authService,
    DeviceService? deviceService,
    TransferRequestService? requestService,
    WebRTCManager? webRTCManager,
    TransferSessionService? sessionService,
    FriendsService? friendsService,
    TransferTelemetryService? telemetry,
  })  : _authService = authService ?? Get.find<AuthService>(),
        _deviceService = deviceService ?? Get.find<DeviceService>(),
        _requestService = requestService ?? Get.find<TransferRequestService>(),
        _webRTCManager = webRTCManager ?? WebRTCManager.to,
        _sessionService = sessionService ?? Get.find<TransferSessionService>(),
        _friendsService = friendsService ?? Get.find<FriendsService>(),
        _telemetry = telemetry ?? Get.find<TransferTelemetryService>();

  final _activeRemoteTransfers = <Map<String, dynamic>>[].obs;
  List<Map<String, dynamic>> get activeRemoteTransfers =>
      _activeRemoteTransfers;

  // New: Selected files for the "Select Files" screen
  final selectedFiles = <PlatformFile>[].obs;

  // Transfer list management
  static const _maxTransfers = 10;
  static const _completedTransferCleanupSeconds = 30;
  final Map<String, Timer> _transferCleanupTimers = {};

  // Fix #4: track which transfer is currently active in WebRTC
  String? _currentTransferId;

  // Fix #7: track which incoming request IDs we already showed a dialog for
  final Set<String> _shownRequestIds = {};

  // Track the request ID currently shown in a dialog so we can dismiss it
  // if another device accepts/rejects it first.
  String? _activeDialogRequestId;

  // Social Nudge debounce - max 1 per device per 30 seconds
  static const _nudgeDebounceSeconds = 30;
  final Map<String, DateTime> _lastNudgeTimes = {};

  static const int _maxFileSizeBytes = 2 * 1024 * 1024 * 1024;

  @override
  void onInit() {
    super.onInit();
    _initWebRTC();

    // Manage background service based on active transfers
    // Temporarily disabled
    /*
    ever(_activeRemoteTransfers, (transfers) {
      if (!kIsWeb) {
        if (transfers.isNotEmpty) {
          BackgroundServiceHelper.start();
        } else {
          BackgroundServiceHelper.stop();
        }
      }
    });
    */

    // FriendShareController owns incoming friend-transfer requests.
    if (!Get.isRegistered<FriendShareController>()) {
      ever(_requestService.incomingRequests,
          (List<Map<String, dynamic>> requests) {
        // Auto-dismiss if the currently active dialog's request is no longer
        // pending — meaning another device accepted or rejected it.
        final activeId = _activeDialogRequestId;
        if (activeId != null) {
          final stillPending = requests
              .any((r) => r['id'] == activeId && r['status'] == 'pending');
          if (!stillPending) {
            _activeDialogRequestId = null;
            // Close snackbars first so they don't intercept the dialog dismiss
            Get.closeAllSnackbars();
            if (Get.isDialogOpen ?? false) {
              Get.back(); // Now this reliably closes the dialog
            }
          }
        }

        if (requests.isEmpty) return;
        // Fix #7: show a dialog for each pending request we haven't seen yet
        for (final req in requests) {
          final id = req['id'] as String?;
          if (id == null) continue;
          if (req['status'] != 'pending') continue;
          if (_shownRequestIds.contains(id)) continue;
          _shownRequestIds.add(id);
          _showRequestDialog(req);
          break; // Only one dialog at a time; next will show when this closes
        }
      });
    }
  }

  void _showRequestDialog(Map<String, dynamic> request) {
    if (Get.isDialogOpen ?? false) return;

    _activeDialogRequestId = request['id'] as String?;

    final files = _parseRequestFiles(request['files']);
    final fileCount = files.isNotEmpty ? files.length : 1;
    final totalSize =
        (request['totalSize'] as int?) ?? (request['fileSize'] as int? ?? 0);
    final sizeMb = (totalSize / (1024 * 1024)).toStringAsFixed(1);
    final summaryName = fileCount > 1
        ? '$fileCount files'
        : (files.isNotEmpty ? files.first.fileName : (request['fileName'] ?? ''));
    final previewNames = files.take(3).map((f) => f.fileName).toList();
    final senderName = (request['senderName'] as String?) ?? 'Someone';

    Get.dialog(
      TransferAcceptDialog(
        titleText: 'Receive File?',
        senderLabel: '$senderName wants to send you:',
        summaryName: summaryName,
        sizeLabel: '$sizeMb MB',
        previewNames: previewNames,
        remainingCount: fileCount > previewNames.length
            ? fileCount - previewNames.length
            : null,
        onReject: () {
          _activeDialogRequestId = null;
          _requestService.rejectRequest(request['id']);
        },
        onAccept: () {
          _activeDialogRequestId = null;
          _acceptRequest(request);
        },
      ),
      barrierDismissible: false,
    );
  }

  Future<void> _acceptRequest(Map<String, dynamic> request) async {
    final deviceId = _deviceService.currentDeviceId;
    if (deviceId == null) {
      AppToast.error('Device not ready', detail: 'Please try again in a moment.');
      return;
    }

    final files = _parseRequestFiles(request['files']);
    // Pre-authorize WebRTC to skip the second accept dialog -- user already agreed here.
    if (files.isNotEmpty) {
      _webRTCManager.setAutoAcceptForCount(files.length);
    } else {
      _webRTCManager.setAutoAcceptNext();
    }
    try {
      await _requestService.acceptRequest(request['id'], deviceId);
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'failed-precondition' ||
          e.code == 'not-found' ||
          e.code == 'permission-denied') {
        AppToast.info('Request already handled',
            detail: 'Another device accepted or rejected it.');
        return;
      }
      AppToast.error('Accept failed', detail: e.message ?? e.code);
      Get.log('RemoteShare: acceptRequest failed: ${e.code} ${e.message}');
      return;
    } catch (e) {
      AppToast.error('Accept failed', detail: e.toString());
      Get.log('RemoteShare: acceptRequest failed: $e');
      return;
    }

    // Add to active transfers list so progress UI shows immediately.
    if (files.isNotEmpty) {
      for (var i = 0; i < files.length; i += 1) {
        final file = files[i];
        final transferId = file.senderTransferId ??
            '${DateTime.now().millisecondsSinceEpoch}_recv_$i';
        _currentTransferId ??= transferId;
        _addTransfer({
          'id': transferId,
          'fileName': file.fileName,
          'status': 'Waiting for sender...',
          'progress': 0.0,
          'isDownload': true,
          'detail': null,
        });
      }
    } else {
      final senderTransferId = request['senderTransferId'] as String?;
      final transferId =
          senderTransferId ?? DateTime.now().millisecondsSinceEpoch.toString();
      _currentTransferId = transferId;
      _addTransfer({
        'id': transferId,
        'fileName': request['fileName'],
        'status': 'Waiting for sender...',
        'progress': 0.0,
        'isDownload': true,
        'detail': null,
      });
    }

    AppToast.info('Waiting for connection...', detail: 'Transfer accepted');
  }

  Future<void> initiateTransferByEmail(PlatformFile file, String email) async {
    try {
      Get.dialog(const Center(child: CircularProgressIndicator()),
          barrierDismissible: false);

      final user = await _requestService.searchUserByEmail(email);
      Get.back(); // Close loading

      if (user == null) {
        AppToast.error('User with email $email not found');
        return;
      }

      await initiateUserTransfer(file, user['uid']!);
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      AppToast.error('Failed to resolve user', detail: e.toString());
    }
  }

  List<_IncomingFileDescriptor> _parseRequestFiles(dynamic raw) {
    if (raw == null) return [];
    final items = <_IncomingFileDescriptor>[];

    List<dynamic> rawList;
    if (raw is List) {
      rawList = raw;
    } else if (raw is Map) {
      rawList = raw.values.toList();
    } else {
      return items;
    }

    for (final item in rawList) {
      if (item is Map) {
        final map = item.map((key, value) => MapEntry(key.toString(), value));
        final name = map['fileName'] as String?;
        final size = (map['fileSize'] as num?)?.toInt();
        final senderTransferId = map['senderTransferId'] as String?;
        if (name != null && size != null) {
          items.add(_IncomingFileDescriptor(
            fileName: name,
            fileSize: size,
            senderTransferId: senderTransferId,
          ));
        }
      }
    }

    return items;
  }

  Future<bool> _preflightFriendTransfer(
      PlatformFile file, String targetUid) async {
    if (file.size <= 0) {
      AppToast.error('Invalid file', detail: 'File size is not valid.');
      return false;
    }
    if (file.size > _maxFileSizeBytes) {
      AppToast.error('File too large',
          detail: 'Max size is ${( _maxFileSizeBytes / 1024 / 1024 / 1024).toStringAsFixed(0)} GB.');
      return false;
    }

    final supported = await _webRTCManager.verifyPeerConnectionSupport();
    if (!supported) {
      AppToast.error('WebRTC not supported',
          detail: 'This device cannot establish peer connections.');
      return false;
    }

    final friend = _friendsService.friends
        .firstWhereOrNull((f) => f.friendUserId == targetUid);
    if (friend == null) {
      AppToast.error('Friend required',
          detail: 'You can only send files to friends.');
      return false;
    }

    if (!friend.isOnline.value) {
      final proceed = await _confirmOfflineSend(
        friend.friendDisplayName.isNotEmpty
            ? friend.friendDisplayName
            : friend.friendEmail,
      );
      return proceed;
    }

    return true;
  }

  Future<bool> _confirmOfflineSend(String friendLabel) async {
    final result = await Get.dialog<bool>(
      AppDialog(
        titleText: 'Friend appears offline',
        contentText:
            '$friendLabel appears offline. Send the request anyway?',
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Send Anyway'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> initiateUserTransfer(PlatformFile file, String targetUid) async {
    final preflightOk =
        await _preflightFriendTransfer(file, targetUid);
    if (!preflightOk) return;

    final transferId = DateTime.now().millisecondsSinceEpoch.toString();
    _currentTransferId = transferId;
    _addTransfer({
      'id': transferId,
      'fileName': file.name,
      'status': 'Preparing...',
      'progress': 0.0,
      'isDownload': false,
    });
    _telemetry.start(transferId, type: 'remote_friend_send', context: {
      'targetUid': targetUid,
      'fileName': file.name,
      'fileSize': file.size,
    });

    final rateWait = _requestService.rateLimitRemaining(targetUid);
    if (rateWait != null) {
      _applyRateLimitToTransfer(transferId, targetUid,
          retryAfter: rateWait, serverTriggered: false);
      return;
    }

    try {
      // Send push notification to all of the friend's devices immediately
      _updateTransfer(transferId, status: 'Notifying friend...');
      await _sendFriendNudge(targetUid, file.name);

      _updateTransfer(transferId, status: 'Creating request...');
      final requestId = await _requestService.sendRequest(
        recipientUid: targetUid,
        fileName: file.name,
        fileSize: file.size,
      );
      _requestService.recordRequestSent(targetUid);
      _telemetry.event(transferId, 'request_sent', data: {'requestId': requestId});

      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      // Fix #2: cancel the subscription immediately on accept/reject
      StreamSubscription<DatabaseEvent>? streamSub;
      Timer? fallbackTimer;

      void cancelListeners() {
        streamSub?.cancel();
        fallbackTimer?.cancel();
      }

      streamSub =
          _requestService.watchRequest(targetUid, requestId).listen((event) {
        final data = event.snapshot.value as Map?;
        if (data == null) return;

        final status = data['status'];
        if (status == 'accepted') {
          final targetDeviceId = data['acceptedDeviceId'];
          cancelListeners();
          Get.back(); // Close loading
          // Clean up the request node (Fix #6)
          _requestService.deleteRequest(requestId, recipientUid: targetUid);
          _startTransferToUserDevice(file, targetUid, targetDeviceId,
              transferId: transferId);
        } else if (status == 'rejected') {
          cancelListeners();
          // Clean up the request node (Fix #6)
          _requestService.deleteRequest(requestId, recipientUid: targetUid);
          Get.back();
          _updateTransfer(transferId, status: 'Rejected');
          _scheduleTransferCleanup(transferId);
          AppToast.info('Transfer rejected by recipient');
          _telemetry.end(transferId, 'rejected');
        }
      });

      // Fallback timeout of 60 s
      fallbackTimer = Timer(const Duration(seconds: 60), () {
        streamSub?.cancel();
        if (Get.isDialogOpen ?? false) Get.back();
        _updateTransfer(transferId, status: 'No response');
        _scheduleTransferCleanup(transferId);
        AppToast.info('No response from recipient');
        _telemetry.end(transferId, 'timeout');
      });
    } on FirebaseFunctionsException catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      if (e.code == 'resource-exhausted') {
        _applyRateLimitToTransfer(transferId, targetUid, serverTriggered: true);
        return;
      }
      _updateTransfer(transferId,
          status: 'Failed (request)', detail: e.message ?? e.code);
      _scheduleTransferCleanup(transferId);
      AppToast.error('Failed to send request', detail: e.message ?? e.toString());
      _telemetry.end(transferId, 'failed',
          data: {'code': e.code, 'message': e.message});
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      _updateTransfer(transferId,
          status: 'Failed (request)', detail: e.toString());
      _scheduleTransferCleanup(transferId);
      AppToast.error('Failed to send request', detail: e.toString());
      _telemetry.end(transferId, 'failed', data: {'error': e.toString()});
    }
  }

  Future<void> _startTransferToUserDevice(
      PlatformFile file, String targetUid, String targetDeviceId,
      {String? transferId}) async {
    final myDeviceId = _deviceService.currentDeviceId;
    if (myDeviceId == null) {
      final effectiveId = transferId ?? _currentTransferId;
      if (effectiveId != null) {
        _updateTransfer(effectiveId,
            status: 'Failed (prepare)', detail: 'Device not ready');
        _scheduleTransferCleanup(effectiveId);
      }
      if (transferId != null) {
        _telemetry.end(transferId, 'no-device-id');
      }
      return;
    }

    final sessionId = await _sessionService.createSession(
      recipientUid: targetUid,
      recipientDeviceId: targetDeviceId,
      senderDeviceId: myDeviceId,
    );

    // 1. Connection
    await _webRTCManager.startConnection(targetDeviceId,
        targetUserId: targetUid, transferSessionId: sessionId);

    // 2. Track Transfer (Fix #4: store transferId explicitly)
    final effectiveTransferId =
        transferId ?? DateTime.now().millisecondsSinceEpoch.toString();
    _currentTransferId = effectiveTransferId;
    final existingIdx = _activeRemoteTransfers
        .indexWhere((t) => t['id'] == effectiveTransferId);
    if (existingIdx == -1) {
      final transfer = {
        'id': effectiveTransferId,
        'fileName': file.name,
        'status': 'Connecting...',
        'progress': 0.0,
        'isDownload': false,
      };
      _addTransfer(transfer);
    } else {
      _updateTransfer(effectiveTransferId, status: 'Connecting...');
    }

    // 3. Wait for WebRTC
    try {
      await _webRTCManager.waitUntilConnected();

      _updateTransfer(effectiveTransferId, status: 'Sending...');
      _telemetry.event(effectiveTransferId, 'webrtc_connected');

      // 4. Send Data
      await _webRTCManager.sendData(
        transferId: effectiveTransferId,
        name: file.name,
        size: file.size,
        createStream: (offset) {
          if (kIsWeb) {
            return file.readStream ?? Stream.value(file.bytes!.toList());
          } else {
            return File(file.path!).openRead(offset);
          }
        },
      );
      _telemetry.end(effectiveTransferId, 'completed');
    } catch (e) {
      _updateTransfer(effectiveTransferId,
          status: 'Failed (send)', detail: e.toString());
      _scheduleTransferCleanup(effectiveTransferId);
      Get.log('User transfer failed: $e');
      _telemetry.end(effectiveTransferId, 'failed', data: {'error': e.toString()});
    }
  }

  void _initWebRTC() {
    _webRTCManager.onProgress = (transferId, progress) {
      final id = _activeRemoteTransfers.any((t) => t['id'] == transferId)
          ? transferId
          : _currentTransferId;
      if (id == null) return;
      final idx = _activeRemoteTransfers.indexWhere((t) => t['id'] == id);
      if (idx == -1) return;
      final transfer = _activeRemoteTransfers[idx];
      transfer['progress'] = progress;
      transfer['status'] = progress >= 1.0 ? 'Completed' : 'Transferring...';
      _activeRemoteTransfers.refresh();

      if (progress >= 1.0) {
        _scheduleTransferCleanup(id);
        if (_currentTransferId == id) {
          _currentTransferId = null;
        }
      }
    };

    _webRTCManager.onResume = (transferId, receivedBytes, totalBytes) {
      final id = _activeRemoteTransfers.any((t) => t['id'] == transferId)
          ? transferId
          : _currentTransferId;
      if (id == null || totalBytes <= 0) return;
      final pct = ((receivedBytes / totalBytes) * 100).clamp(0, 100);
      _updateTransfer(id, status: 'Resuming... ${pct.toStringAsFixed(0)}%');
      _telemetry.event(id, 'resume', data: {
        'receivedBytes': receivedBytes,
        'totalBytes': totalBytes,
      });
    };

    _webRTCManager.onSenderResume = (transferId, offset, totalBytes) {
      final id = _activeRemoteTransfers.any((t) => t['id'] == transferId)
          ? transferId
          : _currentTransferId;
      if (id == null || totalBytes <= 0) return;
      final pct = ((offset / totalBytes) * 100).clamp(0, 100);
      _updateTransfer(id, status: 'Resuming... ${pct.toStringAsFixed(0)}%');
      _telemetry.event(id, 'resume_sender', data: {
        'offsetBytes': offset,
        'totalBytes': totalBytes,
      });
    };

    _webRTCManager.onFileReceived = (path) {
      // Mark receiver transfer as completed before showing dialog.
      final id = _currentTransferId ?? _firstActiveDownloadId();
      if (id != null) {
        _updateTransfer(id, status: 'Completed', progress: 1.0);
        _scheduleTransferCleanup(id);
        if (_currentTransferId == id) {
          _currentTransferId = null;
        }
      }

      Get.dialog(
        AppDialog(
          titleText: 'File Received',
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('File saved successfully to:'),
              const SizedBox(height: 8),
              SelectableText(path,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              const Text('Check your Downloads/UniShare folder.'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    };

    _webRTCManager.onIncomingFileRequest =
        (fileName, deviceId, size, transferId) {
      _showAcceptDialog(fileName, deviceId, size, transferId);
    };
  }

  void _showAcceptDialog(
      String fileName, String senderId, int size, String transferId) {
    Get.dialog(
      TransferAcceptDialog(
        titleText: 'Incoming File Request',
        senderLabel: 'Device: $senderId',
        summaryName: fileName,
        sizeLabel: '${(size / 1024 / 1024).toStringAsFixed(2)} MB',
        onReject: () {
          _webRTCManager.rejectIncomingTransfer();
        },
        onAccept: () {
          _webRTCManager.acceptIncomingTransfer();
          AppToast.loading('Downloading $fileName...');

          // Track this download so onProgress and onFileReceived can update it.
          final effectiveId =
              transferId.isNotEmpty ? transferId : DateTime.now().millisecondsSinceEpoch.toString();
          _currentTransferId = effectiveId;
          _addTransfer({
            'id': effectiveId,
            'fileName': fileName,
            'status': 'Downloading...',
            'progress': 0.0,
            'isDownload': true,
            'detail': null,
          });
        },
      ),
      barrierDismissible: false,
    );
  }

  Future<void> sendFileToDevice(DeviceModel device) async {
    try {
      final myDeviceId = _deviceService.currentDeviceId;
      if (myDeviceId == null) {
        AppToast.error('Device not registered yet, try again');
        return;
      }

      // 1. Pick File
      final result = await FilePicker.platform.pickFiles(
        withReadStream: kIsWeb,
        allowMultiple: true,
      );
      if (result == null) return;

      for (final file in result.files) {
        await _initiateTransfer(file, device);
      }
    } catch (e) {
      AppToast.error('Remote transfer failed', detail: e.toString());
      // Fix #4: look up by ID rather than .last
      final id = _currentTransferId;
      if (id != null) {
        _updateTransfer(id, status: 'Failed (send)', detail: e.toString());
        _scheduleTransferCleanup(id);
      }
    }
  }

  Future<void> pickFiles(
      {FileType type = FileType.any, List<String>? allowedExtensions}) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: type,
        allowedExtensions: type == FileType.custom ? allowedExtensions : null,
        withReadStream: kIsWeb,
        allowMultiple: true,
      );
      if (result != null) {
        selectedFiles.addAll(result.files);
      }
    } catch (e) {
      AppToast.error('Failed to pick files', detail: e.toString());
    }
  }

  void removeSelectedFile(PlatformFile file) {
    selectedFiles.remove(file);
  }

  void showDeviceSelectionDialog() {
    if (selectedFiles.isEmpty) {
      AppToast.info('Please select files to share first');
      return;
    }

    Get.dialog(
      AppDialog(
        titleText: 'Select Device',
        content: SizedBox(
          height: 300,
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: Obx(() {
                  final devices = _deviceService.myDevices;
                  if (devices.isEmpty) {
                    return const Center(child: Text('No devices found'));
                  }
                  return ListView.builder(
                    itemCount: devices.length,
                    itemBuilder: (context, index) {
                      final device = devices[index];
                      return ListTile(
                        leading: const Icon(Icons.devices, color: Colors.blue),
                        title: Text(device.name),
                        subtitle: Text(device.isOnline ? 'Online' : 'Offline'),
                        onTap: () {
                          Get.back();
                          sendSelectedFilesToDevice(device);
                        },
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> sendSelectedFilesToDevice(DeviceModel device) async {
    final localCtrl = Get.find<LocalShareController>();
    for (final file in selectedFiles) {
      await localCtrl.sendToDevice(file, device);
    }
    AppToast.loading(
        'Sending ${selectedFiles.length} file(s) → ${device.name}');
    // Fix #12: don't pop unconditionally — caller navigates
    selectedFiles.clear();
  }

  void showFriendSelectionDialog() {
    if (selectedFiles.isEmpty) {
      AppToast.info('Please select files to share first');
      return;
    }

    final friendsService = FriendsService.to;

    Get.dialog(
      AppDialog(
        titleText: 'Select Friend',
        content: SizedBox(
          height: 300,
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: Obx(() {
                  final friends = friendsService.friends;
                  if (friends.isEmpty) {
                    return const Center(child: Text('No friends found'));
                  }
                  return ListView.builder(
                    itemCount: friends.length,
                    itemBuilder: (context, index) {
                      final friend = friends[index];
                      final name = friend.friendDisplayName.isNotEmpty
                          ? friend.friendDisplayName
                          : friend.friendEmail;
                      final rateWait = _requestService
                          .rateLimitRemaining(friend.friendUserId);
                      final isRateLimited = rateWait != null;
                      final statusLabel = isRateLimited
                          ? 'Rate limited (retry in ${_formatRateLimitWait(rateWait!)})'
                          : (friend.isOnline.value ? 'Online' : 'Offline');
                      final subtitleStyle = isRateLimited
                          ? const TextStyle(color: Colors.redAccent)
                          : null;
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: (isRateLimited
                                  ? Colors.redAccent
                                  : Colors.blue)
                              .withValues(alpha: 0.1),
                          child: const Icon(Icons.person, color: Colors.blue),
                        ),
                        title: Text(name),
                        subtitle: Text(statusLabel, style: subtitleStyle),
                        onTap: isRateLimited
                            ? null
                            : () {
                                Get.back();
                                sendSelectedFilesToFriend(
                                    friend.friendUserId, name);
                              },
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> sendSelectedFilesToFriend(
      String targetUid, String friendName) async {
    final friendCtrl = Get.find<FriendShareController>();
    final files = List<PlatformFile>.from(selectedFiles);
    if (files.isEmpty) return;
    // Queue to keep the flow predictable and avoid overlapping dialogs.
    unawaited(friendCtrl.queueSendBatch(
      files,
      targetUid,
      friendName: friendName,
    ));
    selectedFiles.clear();
  }

  /// Handles incoming files from Share Intent (ShareService).
  void onFilesShared(List<dynamic> files) {
    if (files.isEmpty) return;

    // Show Device Selection Dialog for ALL files
    // Ideally we batch them, but for now we'll send sequentially after selection

    // Just show dialog once, then iterate
    final count = files.length;
    final firstName = files.first.path.split(Platform.pathSeparator).last;
    final title = count > 1 ? '$count files' : firstName;

    Get.dialog(
      AppDialog(
        titleText: 'Share File',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sharing: $title'),
            const SizedBox(height: 16),
            const Text('Select a device to send to:'),
            const SizedBox(height: 8),
            SizedBox(
              height: 200,
              width: double.maxFinite,
              child: Obx(() {
                final devices = _deviceService.myDevices;
                if (devices.isEmpty) {
                  return const Center(child: Text('No devices found'));
                }
                return ListView.builder(
                  itemCount: devices.length,
                  itemBuilder: (context, index) {
                    final device = devices[index];
                    return ListTile(
                      leading: Icon(Icons.devices, color: Colors.blue),
                      title: Text(device.name),
                      subtitle: Text(device.isOnline ? 'Online' : 'Offline'),
                      onTap: () async {
                        Get.back(); // Close dialog

                        for (final file in files) {
                          final path = file.path;
                          final name = path.split(Platform.pathSeparator).last;
                          final fileFile = File(path);
                          final size = await fileFile.length();
                          final platformFile = PlatformFile(
                            name: name,
                            size: size,
                            path: path,
                          );
                          await _initiateTransfer(platformFile, device);
                        }
                      },
                    );
                  },
                );
              }),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> _initiateTransfer(PlatformFile file, DeviceModel device) async {
    // 2. Add to active transfers (Fix #4: track current ID)
    final transferId = DateTime.now().millisecondsSinceEpoch.toString();
    _currentTransferId = transferId;
    final transfer = {
      'id': transferId,
      'fileName': file.name,
      'status': 'Connecting...',
      'progress': 0.0,
      'isDownload': false,
    };
    _addTransfer(transfer);

    // 3. Social Nudge (with debounce)
    await _sendSocialNudge(device.id, file.name);

    // 4. Start WebRTC Connection
    _updateTransfer(transferId, status: 'Connecting...');

    final myDeviceId = _deviceService.currentDeviceId;
    final myUid = _authService.currentUser?.uid;
    if (myDeviceId == null || myUid == null) {
      _updateTransfer(transferId,
          status: 'Failed (prepare)', detail: 'Device not ready');
      _scheduleTransferCleanup(transferId);
      return;
    }

    final sessionId = await _sessionService.createSession(
      recipientUid: myUid,
      recipientDeviceId: device.id,
      senderDeviceId: myDeviceId,
    );

    await _webRTCManager.startConnection(device.id,
        targetUserId: myUid, transferSessionId: sessionId);

    // Wait for connection to be ESTABLISHED
    await _webRTCManager.waitUntilConnected();

    _updateTransfer(transferId, status: 'Waiting for acceptance...');

    // 5. Send Data
    await _webRTCManager.sendData(
      transferId: transferId,
      name: file.name,
      size: file.size,
      createStream: (offset) {
        if (kIsWeb) {
          return file.readStream ?? Stream.value(file.bytes!.toList());
        } else {
          return File(file.path!).openRead(offset);
        }
      },
    );
  }

  void _applyRateLimitToTransfer(String transferId, String targetUid,
      {Duration? retryAfter, required bool serverTriggered}) {
    if (serverTriggered) {
      _requestService.markRateLimited(targetUid);
    }

    final wait =
        retryAfter ?? _requestService.rateLimitRemaining(targetUid);
    final waitLabel = wait != null ? _formatRateLimitWait(wait) : 'a moment';
    final status =
        wait != null ? 'Rate limited (retry in $waitLabel)' : 'Rate limited';
    final detail = wait != null
        ? 'Retry in $waitLabel'
        : (serverTriggered ? 'Server rate limit' : 'Client rate limit');

    _updateTransfer(transferId, status: status, detail: detail);
    _scheduleTransferCleanup(transferId);
    _telemetry.end(transferId, 'rate-limited', data: {
      'retryAfterSeconds': wait?.inSeconds,
      'source': serverTriggered ? 'server' : 'client',
    });

    final windowMinutes = _requestService.clientRateLimitWindow.inMinutes;
    final windowLabel = windowMinutes <= 1 ? 'minute' : '$windowMinutes minutes';
    AppToast.info(
      'Rate limit reached',
      detail:
          'You can send up to ${_requestService.clientRateLimitMax} request(s) '
          'per $windowLabel to the same recipient. Try again in $waitLabel.',
    );
  }

  String _formatRateLimitWait(Duration wait) {
    final seconds = wait.inSeconds;
    if (seconds <= 0) return 'a moment';
    if (seconds < 60) return '${seconds}s';
    final minutes = (seconds / 60).ceil();
    return '${minutes}m';
  }

  /// Look up a transfer by ID and update its fields.
  void _updateTransfer(String transferId,
      {String? status, double? progress, String? detail}) {
    final idx = _activeRemoteTransfers.indexWhere((t) => t['id'] == transferId);
    if (idx == -1) return;
    if (status != null) _activeRemoteTransfers[idx]['status'] = status;
    if (progress != null) _activeRemoteTransfers[idx]['progress'] = progress;
    if (detail != null) _activeRemoteTransfers[idx]['detail'] = detail;
    _activeRemoteTransfers.refresh();
  }

  String? _firstActiveDownloadId() {
    for (final transfer in _activeRemoteTransfers) {
      if (transfer['isDownload'] != true) continue;
      final status = (transfer['status'] as String?) ?? '';
      if (!_isTerminalStatus(status)) {
        return transfer['id'] as String?;
      }
    }
    return null;
  }

  bool _isTerminalStatus(String status) {
    final lower = status.toLowerCase();
    return lower.startsWith('completed') ||
        lower.startsWith('cancelled') ||
        lower.startsWith('failed') ||
        lower.startsWith('rejected') ||
        lower.startsWith('no response') ||
        lower.startsWith('rate limited') ||
        lower.contains('timed out');
  }

  /// Sends Social Nudge to one of YOUR OWN devices with debounce.
  Future<void> _sendSocialNudge(
      String recipientDeviceId, String filename) async {
    final lastNudge = _lastNudgeTimes[recipientDeviceId];
    if (lastNudge != null) {
      final elapsed = DateTime.now().difference(lastNudge).inSeconds;
      if (elapsed < _nudgeDebounceSeconds) {
        Get.log(
            'Social nudge debounced for $recipientDeviceId (${_nudgeDebounceSeconds - elapsed}s remaining)');
        return;
      }
    }

    try {
      final callable = FirebaseFunctions.instance.httpsCallable('SocialNudge');
      await callable.call({
        'senderId': _authService.currentUser?.uid,
        'recipientUid': _authService.currentUser?.uid, // own device → self UID
        'filename': filename,
      });
      _lastNudgeTimes[recipientDeviceId] = DateTime.now();
      Get.log('Social nudge sent to own device $recipientDeviceId');
    } catch (e) {
      Get.log('Social nudge failed: $e');
    }
  }

  /// Sends a push notification to ALL devices of a friend.
  /// Uses the same SocialNudge Cloud Function which now multicasts by UID.
  Future<void> _sendFriendNudge(String friendUid, String filename) async {
    final lastNudge = _lastNudgeTimes[friendUid];
    if (lastNudge != null) {
      final elapsed = DateTime.now().difference(lastNudge).inSeconds;
      if (elapsed < _nudgeDebounceSeconds) {
        Get.log(
            'Friend nudge debounced for $friendUid (${_nudgeDebounceSeconds - elapsed}s remaining)');
        return;
      }
    }

    try {
      final callable = FirebaseFunctions.instance.httpsCallable('SocialNudge');
      await callable.call({
        'senderId': _authService.currentUser?.uid,
        'recipientUid': friendUid,
        'filename': filename,
      });
      _lastNudgeTimes[friendUid] = DateTime.now();
      Get.log('Friend nudge sent to $friendUid');
    } catch (e) {
      // Non-fatal: the RTDB listener will still show the in-app dialog
      Get.log('Friend nudge failed (non-fatal): $e');
    }
  }

  /// Adds a transfer to the list, enforcing max limit.
  void _addTransfer(Map<String, dynamic> transfer) {
    while (_activeRemoteTransfers.length >= _maxTransfers) {
      final oldest = _activeRemoteTransfers.first;
      final id = oldest['id'] as String?;
      if (id != null) {
        _transferCleanupTimers[id]?.cancel();
        _transferCleanupTimers.remove(id);
      }
      _activeRemoteTransfers.removeAt(0);
    }
    _activeRemoteTransfers.add(transfer);
  }

  /// Schedules auto-removal of a completed transfer.
  void _scheduleTransferCleanup(String transferId) {
    _transferCleanupTimers[transferId]?.cancel();
    _transferCleanupTimers[transferId] = Timer(
      const Duration(seconds: _completedTransferCleanupSeconds),
      () {
        _activeRemoteTransfers.removeWhere((t) => t['id'] == transferId);
        _transferCleanupTimers.remove(transferId);
        Get.log('Auto-removed completed remote transfer: $transferId');
      },
    );
  }

  @override
  void onClose() {
    // Cancel all cleanup timers
    for (final timer in _transferCleanupTimers.values) {
      timer.cancel();
    }
    _transferCleanupTimers.clear();
    super.onClose();
  }
}

class _IncomingFileDescriptor {
  final String fileName;
  final int fileSize;
  final String? senderTransferId;

  _IncomingFileDescriptor({
    required this.fileName,
    required this.fileSize,
    this.senderTransferId,
  });
}
