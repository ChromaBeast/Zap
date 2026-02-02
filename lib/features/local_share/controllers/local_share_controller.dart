import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'dart:io' show File, InternetAddress;
import 'dart:convert';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/local_discovery_service.dart';
import 'package:unishare_app/core/services/local_transfer_server.dart';
import 'package:unishare_app/core/services/file_picker_service.dart';
import 'package:unishare_app/core/services/webrtc_manager.dart';

import 'package:nsd/nsd.dart' as nsd;
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:unishare_app/core/services/device_service.dart';
import 'package:unishare_app/core/utils/web_file_saver.dart'
    if (dart.library.js_interop) 'package:unishare_app/core/utils/web_file_saver_web.dart'
    if (dart.library.io) 'package:unishare_app/core/utils/web_file_saver_io.dart';

class LocalShareController extends GetxController {
  final LocalDiscoveryService _discoveryService;
  final LocalTransferServer _transferServer;
  final FilePickerService _filePickerService;
  final DeviceService _deviceService;

  LocalShareController({
    LocalDiscoveryService? discoveryService,
    LocalTransferServer? transferServer,
    FilePickerService? filePickerService,
    DeviceService? deviceService,
  })  : _discoveryService = discoveryService ?? LocalDiscoveryService(),
        _transferServer = transferServer ?? LocalTransferServer(),
        _filePickerService = filePickerService ?? Get.put(FilePickerService()),
        _deviceService = deviceService ?? Get.find<DeviceService>();

  final _isSharing = false.obs;
  final _isLoading = false.obs;
  final _sharedFileName = Rx<String?>(null);
  final _serverPort = Rx<int?>(null);
  final _discoveredServices = <nsd.Service>[].obs;
  final _activeTransfers = <Map<String, dynamic>>[].obs;

  // Timer management for proper cleanup
  Timer? _loadingTimer;
  Timer? _discoveryTimeoutTimer;
  static const _discoveryTimeoutSeconds = 30;

  // Transfer list management
  static const _maxTransfers = 10;
  static const _completedTransferCleanupSeconds = 30;
  final Map<String, Timer> _transferCleanupTimers = {};

  bool get isSharing => _isSharing.value;
  bool get isLoading => _isLoading.value;
  String? get sharedFileName => _sharedFileName.value;
  List<nsd.Service> get discoveredServices => _discoveredServices;
  List<Map<String, dynamic>> get activeTransfers => _activeTransfers;

  @override
  void onInit() {
    super.onInit();
    _setupDiscoveryListener();
    startDiscovery();
  }

  final _nsdServices = <nsd.Service>[];
  
  void _setupDiscoveryListener() {
    _discoveryService.servicesStream.listen((services) {
      _nsdServices.clear();
      _nsdServices.addAll(services);
      _updateDiscoveredServices();
    });

    ever(_deviceService.myDevices, (_) {
      _updateDiscoveredServices();
    });
  }

  void _updateDiscoveredServices() {
    final allServices = <nsd.Service>[];
    allServices.addAll(_nsdServices);

    for (var device in _deviceService.myDevices) {
      // Use isRecentlyActive for TTL-based filtering (60s stale threshold)
      if (device.isRecentlyActive &&
          (device.ipAddress != null || device.sharingPort == 0) &&
          device.sharingPort != null &&
          device.sharedFileName != null) {
        if (allServices.any((s) => s.name == device.name)) continue;

        try {
          final txMap = {
            'file': Uint8List.fromList(utf8.encode(device.sharedFileName!)),
            if (device.ipAddress != null)
              'ip': Uint8List.fromList(utf8.encode(device.ipAddress!)),
            'id': Uint8List.fromList(utf8.encode(device.id)),
          };

          final service = nsd.Service(
            name: device.name,
            type: '_unishare._tcp',
            port: device.sharingPort,
            txt: txMap,
            addresses: (kIsWeb || device.ipAddress == null)
                ? null
                : [InternetAddress(device.ipAddress!)],
          );
          allServices.add(service);
        } catch (e) {
          Get.log('Error creating service from device: $e');
        }
      }
    }

    _discoveredServices.assignAll(allServices);
  }

  @override
  void onClose() {
    // Cancel all timers to prevent memory leaks
    _loadingTimer?.cancel();
    _discoveryTimeoutTimer?.cancel();
    // Cancel all transfer cleanup timers
    for (final timer in _transferCleanupTimers.values) {
      timer.cancel();
    }
    _transferCleanupTimers.clear();
    stopSharing();
    stopDiscovery();
    super.onClose();
  }

  /// Starts network discovery for nearby file shares.
  /// Discovery auto-stops after [_discoveryTimeoutSeconds] to save battery.
  Future<void> startDiscovery() async {
    // Cancel any existing timers
    _loadingTimer?.cancel();
    _discoveryTimeoutTimer?.cancel();

    try {
      _isLoading.value = true;
      await _discoveryService.startDiscovery();

      // Stop loading spinner after 2 seconds (but discovery continues)
      _loadingTimer = Timer(const Duration(seconds: 2), () {
        _isLoading.value = false;
      });

      // Auto-stop discovery after timeout to save battery
      _discoveryTimeoutTimer = Timer(
        Duration(seconds: _discoveryTimeoutSeconds),
        () {
          Get.log('Discovery timeout - stopping to save battery');
          stopDiscovery();
        },
      );
    } catch (e) {
      _isLoading.value = false;
      Get.log('Error starting discovery: $e');
    }
  }

  /// Stops network discovery and cleans up timers.
  Future<void> stopDiscovery() async {
    _loadingTimer?.cancel();
    _discoveryTimeoutTimer?.cancel();
    _isLoading.value = false;

    try {
      await _discoveryService.stopDiscovery();
    } catch (e) {
      Get.log('Error stopping discovery: $e');
    }
  }

  /// Refreshes discovery - useful for pull-to-refresh.
  Future<void> refreshDiscovery() async {
    _discoveredServices.clear();
    _nsdServices.clear();
    await startDiscovery();
  }

  Future<void> stopSharing() async {
    try {
      await _transferServer.stopServer();
      await _discoveryService.unregisterService();
      await _deviceService.clearSharingStatus();
      _isSharing.value = false;
      _sharedFileName.value = null;
      _serverPort.value = null;
      Get.log('Stopped sharing');
    } catch (e) {
      Get.log('Error stopping sharing: $e');
    }
  }

  Future<void> startSharingFile() async {
    try {
      final result = await _filePickerService.pickFile();
      if (result == null) return;

      final fileName = result.files.single.name;

      if (kIsWeb) {
        // Hosting from Web uses WebRTCManager
        WebRTCManager.to.setHostedFile(result.files.single);
        _isSharing.value = true;
        _sharedFileName.value = fileName;
        _serverPort.value = 0; // Special port for Web/WebRTC

        // Update Firebase status
        await _deviceService.updateSharingStatus(0, fileName);
        
        Get.snackbar(
          'Sharing Started',
          'Sharing $fileName via WebRTC. Others can now see you.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.8),
          colorText: Colors.white,
        );
      } else {
        if (result.files.single.path == null) return;
        final file = File(result.files.single.path!);

        // Also make it available via WebRTC for Web peers
        WebRTCManager.to.setHostedFile(result.files.single);

        _isSharing.value = true;

        final port = await _transferServer.startServer(file.path);
        _serverPort.value = port;
        _sharedFileName.value = fileName;

        await _discoveryService.registerService(
          port,
          txt: {
            'file': Uint8List.fromList(utf8.encode(fileName)),
          },
        );

        await _deviceService.updateSharingStatus(port, fileName);

        Get.snackbar(
          'Sharing Started',
          'Sharing $fileName. Others can now see you.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.8),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      _isSharing.value = false;
      Get.snackbar(
        'Error',
        'Failed to start sharing: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      rethrow;
    }
  }

  Future<void> downloadFile(nsd.Service service) async {
    final fileName = service.txt?['file'] != null
        ? utf8.decode(service.txt!['file']!)
        : 'downloaded_file';

    String? host;
    if (service.addresses != null && service.addresses!.isNotEmpty) {
      host = service.addresses!.first.address;
    } else if (service.txt?['ip'] != null) {
      host = utf8.decode(service.txt!['ip']!);
    }

    final port = service.port;

    // Handle WebRTC/Web Hosted files (port 0)
    if (port == 0) {
      final targetDeviceId =
          service.txt?['id'] != null ? utf8.decode(service.txt!['id']!) : null;
      if (targetDeviceId != null) {
        Get.snackbar('Connecting', 'Connecting to WebRTC host...');
        await WebRTCManager.to.startConnection(targetDeviceId);
        return;
      }
    }

    if (host == null || port == null) {
      Get.snackbar('Error', 'Could not determine device address');
      return;
    }

    final url = 'http://$host:$port/download';

    if (kIsWeb) {
      // Prioritize WebRTC if it's a web-to-web or web-to-any connection
      final targetDeviceId =
          service.txt?['id'] != null ? utf8.decode(service.txt!['id']!) : null;

      if (targetDeviceId != null) {
        Get.snackbar('Connecting', 'Connecting to host via WebRTC...');
        await WebRTCManager.to.startConnection(targetDeviceId);
        return;
      }

      try {
        final dio = Dio();
        final response = await dio.get(
          url,
          options: Options(responseType: ResponseType.bytes),
        );

        if (response.data != null) {
          WebFileSaver.saveFile(response.data as List<int>, fileName);
          Get.snackbar('Success', 'Downloaded $fileName');
        }
      } catch (e) {
        Get.snackbar('Error', 'Failed to download $fileName: $e');
      }
      return;
    }

    final transferId = '${service.name}-$fileName';
    final transfer = {
      'id': transferId,
      'fileName': fileName,
      'status': 'Starting...',
      'progress': 0.0,
      'isDownload': true,
    }.obs;

    _addTransfer(transfer);

    try {
      final dio = Dio();
      final directory = await getApplicationDocumentsDirectory();
      final savePath = '${directory.path}/$fileName';

      await dio.download(
        url,
        savePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            transfer['progress'] = received / total;
            transfer['status'] = 'Downloading...';
          }
        },
      );

      transfer['status'] = 'Completed';
      transfer['progress'] = 1.0;

      // Schedule auto-removal of completed transfer
      _scheduleTransferCleanup(transferId);

      Get.snackbar(
        'Success',
        'Downloaded $fileName',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      transfer['status'] = 'Failed: $e';
      Get.snackbar(
        'Error',
        'Failed to download $fileName: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Adds a transfer to the list, enforcing max limit.
  void _addTransfer(Map<String, dynamic> transfer) {
    // Remove oldest transfers if at limit
    while (_activeTransfers.length >= _maxTransfers) {
      final oldest = _activeTransfers.first;
      final id = oldest['id'] as String?;
      if (id != null) {
        _transferCleanupTimers[id]?.cancel();
        _transferCleanupTimers.remove(id);
      }
      _activeTransfers.removeAt(0);
    }
    _activeTransfers.add(transfer);
  }

  /// Schedules auto-removal of a completed transfer.
  void _scheduleTransferCleanup(String transferId) {
    _transferCleanupTimers[transferId]?.cancel();
    _transferCleanupTimers[transferId] = Timer(
      const Duration(seconds: _completedTransferCleanupSeconds),
      () {
        _activeTransfers.removeWhere((t) => t['id'] == transferId);
        _transferCleanupTimers.remove(transferId);
        Get.log('Auto-removed completed transfer: $transferId');
      },
    );
  }
}
