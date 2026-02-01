import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:get/get.dart';
import '../../../core/services/local_discovery_service.dart';
import '../../../core/services/local_transfer_server.dart';
import '../../../core/services/file_picker_service.dart';

import 'package:nsd/nsd.dart' as nsd;
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

class LocalShareController extends GetxController {
  final LocalDiscoveryService _discoveryService;
  final LocalTransferServer _transferServer;
  final FilePickerService _filePickerService;

  LocalShareController({
    LocalDiscoveryService? discoveryService,
    LocalTransferServer? transferServer,
    FilePickerService? filePickerService,
  })  : _discoveryService = discoveryService ?? LocalDiscoveryService(),
        _transferServer = transferServer ?? LocalTransferServer(),
        _filePickerService = filePickerService ?? Get.put(FilePickerService());

  final _isSharing = false.obs;
  final _sharedFileName = Rx<String?>(null);
  final _serverPort = Rx<int?>(null);
  final _discoveredServices = <nsd.Service>[].obs;
  final _activeTransfers = <Map<String, dynamic>>[].obs;

  bool get isSharing => _isSharing.value;
  String? get sharedFileName => _sharedFileName.value;
  List<nsd.Service> get discoveredServices => _discoveredServices;
  List<Map<String, dynamic>> get activeTransfers => _activeTransfers;

  @override
  void onInit() {
    super.onInit();
    _setupDiscoveryListener();
    startDiscovery();
  }

  void _setupDiscoveryListener() {
    _discoveryService.servicesStream.listen((services) {
      _discoveredServices.assignAll(services);
    });
  }

  @override
  void onClose() {
    stopSharing();
    stopDiscovery();
    super.onClose();
  }

  Future<void> startDiscovery() async {
    try {
      await _discoveryService.startDiscovery();
    } catch (e) {
      Get.log('Error starting discovery: $e');
    }
  }

  Future<void> stopDiscovery() async {
    try {
      await _discoveryService.stopDiscovery();
    } catch (e) {
      Get.log('Error stopping discovery: $e');
    }
  }

  Future<void> stopSharing() async {
    try {
      await _transferServer.stopServer();
      await _discoveryService.unregisterService();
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
      // 1. Pick File
      final result = await _filePickerService.pickFile();
      if (result == null || result.files.single.path == null) return;

      final file = File(result.files.single.path!);
      final fileName = result.files.single.name;

      _isSharing.value = true;

      // 2. Start Server
      final port = await _transferServer.startServer(file.path);
      _serverPort.value = port;
      _sharedFileName.value = fileName;

      // 3. Register Service (Advertise)
      await _discoveryService.registerService(
        port,
        txt: {
          'file': Uint8List.fromList(utf8.encode(fileName)),
        },
      );

      Get.snackbar(
        'Sharing Started',
        'Sharing $fileName. Others can now see you.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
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

    final host = service.addresses?.first.address;
    final port = service.port;
    if (host == null || port == null) {
      Get.snackbar('Error', 'Could not determine device address');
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

    _activeTransfers.add(transfer);

    try {
      final dio = Dio();
      final directory = await getApplicationDocumentsDirectory();
      final savePath = '${directory.path}/$fileName';

      await dio.download(
        'http://$host:$port/download',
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

      Get.snackbar(
        'Success',
        'Downloaded $fileName to $savePath',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      transfer['status'] = 'Failed: $e';
      Get.snackbar(
        'Error',
        'Failed to download $fileName: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      // Keep it in the list for a while so user sees completion, or remove it.
      // For now, let's keep it until they leave the screen or we add a "clear" button.
    }
  }
}
