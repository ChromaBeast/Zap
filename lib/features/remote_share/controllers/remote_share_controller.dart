import 'dart:async';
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
// import 'package:unishare_app/core/services/background_service.dart';
import 'package:unishare_app/core/services/transfer_request_service.dart';

class RemoteShareController extends GetxController {
  final AuthService _authService;
  final DeviceService _deviceService;
  final TransferRequestService _requestService;
  final WebRTCManager _webRTCManager;

  RemoteShareController({
    AuthService? authService,
    DeviceService? deviceService,
    TransferRequestService? requestService,
    WebRTCManager? webRTCManager,
  })  : _authService = authService ?? Get.find<AuthService>(),
        _deviceService = deviceService ?? Get.find<DeviceService>(),
        _requestService = requestService ?? Get.find<TransferRequestService>(),
        _webRTCManager = webRTCManager ?? WebRTCManager.to;

  final _activeRemoteTransfers = <Map<String, dynamic>>[].obs;
  List<Map<String, dynamic>> get activeRemoteTransfers =>
      _activeRemoteTransfers;

  // New: Selected files for the "Select Files" screen
  final selectedFiles = <PlatformFile>[].obs;


  // Transfer list management
  static const _maxTransfers = 10;
  static const _completedTransferCleanupSeconds = 30;
  final Map<String, Timer> _transferCleanupTimers = {};

  // Social Nudge debounce - max 1 per device per 30 seconds
  static const _nudgeDebounceSeconds = 30;
  final Map<String, DateTime> _lastNudgeTimes = {};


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

    // Listen for incoming transfer requests from other users
    ever(_requestService.incomingRequests,
        (List<Map<String, dynamic>> requests) {
      if (requests.isEmpty) return;
      // Handle the latest pending request that hasn't been handled yet
      final pending =
          requests.firstWhereOrNull((r) => r['status'] == 'pending');
      if (pending != null) {
        _showRequestDialog(pending);
      } else {
        // If all pending requests are gone (accepted/rejected by other device), close dialog if open
        if (Get.isDialogOpen ?? false) {
          // We might need a tag to know if it's OUR dialog, but for now simple check
          // Better: check if we are showing a request dialog
          Get.back();
        }
      }
    });
  }

  void _showRequestDialog(Map<String, dynamic> request) {
    if (Get.isDialogOpen ?? false) return;

    Get.defaultDialog(
      title: 'Receive File?',
      content: Column(
        children: [
          Text('${request['senderName']} wants to send you a file.'),
          const SizedBox(height: 10),
          Text('File: ${request['fileName']}'),
          Text(
              'Size: ${(request['fileSize'] / 1024 / 1024).toStringAsFixed(1)} MB'),
        ],
      ),
      textConfirm: 'Accept',
      textCancel: 'Reject',
      onConfirm: () {
        Get.back(); // Close dialog first
        _acceptRequest(request);
      },
      onCancel: () {
        _requestService.rejectRequest(request['id']);
      },
      barrierDismissible: false,
    );
  }

  Future<void> _acceptRequest(Map<String, dynamic> request) async {
    final deviceId = _deviceService.currentDeviceId;
    if (deviceId == null) return;

    await _requestService.acceptRequest(request['id'], deviceId);
    Get.snackbar('Accepted', 'Waiting for connection...');
    // WebRTC connection will be initiated by Sender connecting to us.
    // We just wait.
  }

  Future<void> initiateTransferByEmail(PlatformFile file, String email) async {
    try {
      Get.dialog(const Center(child: CircularProgressIndicator()),
          barrierDismissible: false);

      final user = await _requestService.searchUserByEmail(email);
      Get.back(); // Close loading

      if (user == null) {
        Get.snackbar('Error', 'User with email $email not found');
        return;
      }

      await initiateUserTransfer(file, user['uid']!);
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      Get.snackbar('Error', 'Failed to resolve user: $e');
    }
  }

  Future<void> initiateUserTransfer(PlatformFile file, String targetUid) async {
    try {
      final requestId = await _requestService.sendRequest(
        recipientUid: targetUid,
        fileName: file.name,
        fileSize: file.size,
      );

      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      // Listen for response
      final streamSub =
          _requestService.watchRequest(targetUid, requestId).listen((event) {
        final data = event.snapshot.value as Map?;
        if (data == null) return;

        final status = data['status'];
        if (status == 'accepted') {
          final targetDeviceId = data['acceptedDeviceId'];
          Get.back(); // Close loading
          // Start Transfer
          _startTransferToUserDevice(file, targetUid, targetDeviceId);
        } else if (status == 'rejected') {
          Get.back();
          Get.snackbar('Rejected', 'User rejected the transfer');
        }
      });

      // Cleanup listener after 60s or managed elsewhere
      Future.delayed(const Duration(seconds: 60), () {
        streamSub.cancel();
      });
    } catch (e) {
      Get.back();
      Get.snackbar('Error', 'Failed to send request: $e');
    }
  }

  Future<void> _startTransferToUserDevice(
      PlatformFile file, String targetUid, String targetDeviceId) async {
    // 1. Connection
    await _webRTCManager.startConnection(targetDeviceId,
        targetUserId: targetUid);

    // 2. Track Transfer
    final transferId = DateTime.now().millisecondsSinceEpoch.toString();
    final transfer = {
      'id': transferId,
      'fileName': file.name,
      'status': 'Connecting...',
      'progress': 0.0,
      'isDownload': false,
    };
    _addTransfer(transfer);

    // 3. Wait for WebRTC
    try {
      await _webRTCManager.waitUntilConnected();

      _activeRemoteTransfers.last['status'] = 'Sending...';
      _activeRemoteTransfers.refresh();

      // 4. Send Data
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
    } catch (e) {
      _activeRemoteTransfers.last['status'] = 'Failed: $e';
      _activeRemoteTransfers.refresh();
      Get.log('User transfer failed: $e');
    }
  }

  void _initWebRTC() {
    _webRTCManager.onProgress = (progress) {
      if (_activeRemoteTransfers.isNotEmpty) {
        final transfer = _activeRemoteTransfers.last;
        transfer['progress'] = progress;
        transfer['status'] = progress >= 1.0 ? 'Completed' : 'Transferring...';
        _activeRemoteTransfers.refresh();

        // Schedule cleanup if completed
        if (progress >= 1.0) {
          final id = transfer['id'] as String?;
          if (id != null) {
            _scheduleTransferCleanup(id);
          }
        }
      }
    };

    _webRTCManager.onFileReceived = (path) {
      Get.dialog(
        AlertDialog(
          title: const Text('File Received'),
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

    _webRTCManager.onIncomingFileRequest = (fileName, deviceId, size) {
      _showAcceptDialog(fileName, deviceId, size);
    };
  }

  void _showAcceptDialog(String fileName, String senderId, int size) {
    Get.dialog(
      AlertDialog(
        title: const Text('Incoming File Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Device: $senderId'),
            const SizedBox(height: 8),
            Text('File: $fileName'),
            Text('Size: ${(size / 1024 / 1024).toStringAsFixed(2)} MB'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              _webRTCManager.rejectIncomingTransfer();
              Get.back();
            },
            child: const Text('Reject', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () {
              _webRTCManager.acceptIncomingTransfer();
              Get.back();
              Get.snackbar('Transfer Started', 'Downloading $fileName...');

              // Add to active transfers so progress is shown
              final transferId =
                  DateTime.now().millisecondsSinceEpoch.toString();
              final transfer = {
                'id': transferId,
                'fileName': fileName,
                // We assume 'Connecting...' or 'Downloading...' until onProgress updates it
                'status': 'Downloading...',
                'progress': 0.0,
                'isDownload': true,
              };
              _addTransfer(transfer);
            },
            child: const Text('Accept'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  Future<void> sendFileToDevice(DeviceModel device) async {
    try {
      final myDeviceId = _deviceService.currentDeviceId;
      if (myDeviceId == null) {
        Get.snackbar('Error', 'Device not registered with Firebase yet');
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
      Get.snackbar('Error', 'Remote transfer failed: $e',
          snackPosition: SnackPosition.BOTTOM);
      if (_activeRemoteTransfers.isNotEmpty) {
        _activeRemoteTransfers.last['status'] = 'Failed';
        _activeRemoteTransfers.refresh();
      }
    }
  }

  Future<void> pickFiles({FileType type = FileType.any}) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: type,
        withReadStream: kIsWeb,
        allowMultiple: true,
      );
      if (result != null) {
        selectedFiles.addAll(result.files);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick files: $e');
    }
  }

  void removeSelectedFile(PlatformFile file) {
    selectedFiles.remove(file);
  }

  void showDeviceSelectionDialog() {
    if (selectedFiles.isEmpty) {
      Get.snackbar('No files', 'Please select files to share first');
      return;
    }

    Get.dialog(
      AlertDialog(
        title: const Text('Select Device'),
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
    for (final file in selectedFiles) {
      await _initiateTransfer(file, device);
    }
    // Optional: clear selection after sending?
    // selectedFiles.clear();
    // Maybe ask user or just clear. Let's clear for now or navigate back.
    Get.snackbar(
        'Success', 'Sending ${selectedFiles.length} files to ${device.name}');
    selectedFiles.clear();
    Get.back(); // Go back to Home if we were on File Selection screen?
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
      AlertDialog(
        title: const Text('Share File'),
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
      
      // 2. Add to active transfers (with limit enforcement)
      final transferId = DateTime.now().millisecondsSinceEpoch.toString();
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
      _activeRemoteTransfers.last['status'] = 'Connecting...';
      _activeRemoteTransfers.refresh();

      await _webRTCManager.startConnection(device.id);

      // Wait for connection to be ESTABLISHED
      await _webRTCManager.waitUntilConnected();

      _activeRemoteTransfers.last['status'] = 'Waiting for acceptance...';
      _activeRemoteTransfers.refresh();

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

  /// Sends Social Nudge with debounce (max 1 per device per 30 seconds).
  Future<void> _sendSocialNudge(String recipientId, String filename) async {
    // Check debounce
    final lastNudge = _lastNudgeTimes[recipientId];
    if (lastNudge != null) {
      final elapsed = DateTime.now().difference(lastNudge).inSeconds;
      if (elapsed < _nudgeDebounceSeconds) {
        Get.log(
            'Social nudge debounced for $recipientId (${_nudgeDebounceSeconds - elapsed}s remaining)');
        return;
      }
    }

    try {
      final callable = FirebaseFunctions.instance.httpsCallable('SocialNudge');
      await callable.call({
        'senderId': _authService.currentUser?.uid,
        'recipientId': recipientId,
        'filename': filename,
      });
      _lastNudgeTimes[recipientId] = DateTime.now();
      Get.log('Social nudge sent to $recipientId');
    } catch (e) {
      Get.log('Social nudge failed: $e');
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
