import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/services/local_discovery_service.dart';
import '../../../core/services/local_transfer_server.dart';

import 'package:nsd/nsd.dart' as nsd;

class LocalShareController extends GetxController {
  final LocalDiscoveryService _discoveryService = LocalDiscoveryService();
  final LocalTransferServer _transferServer = LocalTransferServer();

  final _isSharing = false.obs;
  final _sharedFileName = Rx<String?>(null);
  final _serverPort = Rx<int?>(null);
  final _discoveredServices = <nsd.Service>[].obs;

  bool get isSharing => _isSharing.value;
  String? get sharedFileName => _sharedFileName.value;
  List<nsd.Service> get discoveredServices => _discoveredServices;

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
      final result = await FilePicker.platform.pickFiles();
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
    // TODO: Implement download logic using Dio
    final fileName = service.txt?['file'] != null
        ? utf8.decode(service.txt!['file']!)
        : 'downloaded_file';

    Get.snackbar(
      'Download',
      'Starting download of $fileName from ${service.name}',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
