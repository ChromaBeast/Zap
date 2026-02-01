import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:unishare_app/features/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/core/services/local_discovery_service.dart';
import 'package:unishare_app/core/services/local_transfer_server.dart';
import 'package:unishare_app/core/services/file_picker_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:nsd/nsd.dart' as nsd;
import 'package:unishare_app/core/services/webrtc_manager.dart';
import 'dart:convert';
import 'dart:typed_data';

import 'package:unishare_app/core/models/device_model.dart';
import '../../../../mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockLocalDiscoveryService mockDiscovery;
  late MockLocalTransferServer mockServer;
  late MockFilePickerService mockFilePicker;
  late MockDeviceService mockDevice;
  late MockWebRTCManager mockWebRTC;
  late LocalShareController controller;

  setUp(() {
    mockDiscovery = MockLocalDiscoveryService();
    mockServer = MockLocalTransferServer();
    mockFilePicker = MockFilePickerService();
    mockDevice = MockDeviceService();
    mockWebRTC = MockWebRTCManager();

    // GetX Lifecycle stubs
    final voidCallback = InternalFinalCallback<void>(callback: () async {});
    when(mockWebRTC.onStart).thenReturn(voidCallback);
    when(mockWebRTC.onDelete).thenReturn(voidCallback);

    Get.put<WebRTCManager>(mockWebRTC);

    when(mockDiscovery.servicesStream).thenAnswer((_) => Stream.value([]));
    when(mockDevice.myDevices).thenReturn(<DeviceModel>[].obs);
    when(mockDevice.updateSharingStatus(any, any)).thenAnswer((_) async => {});
    when(mockDevice.clearSharingStatus()).thenAnswer((_) async => {});
    when(mockWebRTC.setHostedFile(any)).thenReturn({});
    when(mockWebRTC.init(any)).thenAnswer((_) async => {});

    controller = LocalShareController(
      discoveryService: mockDiscovery,
      transferServer: mockServer,
      filePickerService: mockFilePicker,
      deviceService: mockDevice,
    );
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('startSharingFile should pick file and start server', (
    tester,
  ) async {
    await tester.pumpWidget(GetMaterialApp(home: Container()));
    await tester.pump();

    // Mock File Picker Result
    final file = FilePickerResult([
      PlatformFile(name: 'test.txt', size: 1024, path: '/path/to/test.txt'),
    ]);
    when(mockFilePicker.pickFile()).thenAnswer((_) async => file);

    when(mockServer.startServer(any)).thenAnswer((_) async => 8080);
    when(
      mockDiscovery.registerService(any, txt: anyNamed('txt')),
    ).thenAnswer((_) async => {});

    await controller.startSharingFile();
    await tester.pump(const Duration(seconds: 4));

    expect(controller.isSharing, true);
    verify(mockServer.startServer(any)).called(1);
    verify(mockDiscovery.registerService(8080, txt: anyNamed('txt'))).called(1);
  });

  testWidgets('downloadFile should prioritize WebRTC on Web', (tester) async {
    await tester.pumpWidget(GetMaterialApp(home: Container()));
    await tester.pump();

    // Mock WebRTC to be enabled for Web
    // Mock WebRTC to be valid target (implied by targetDeviceId logic in controller)

    // Even if port is NOT 0, Web should use WebRTC to avoid Mixed Content
    final service = nsd.Service(
      name: 'Test Device',
      type: '_unishare._tcp',
      port: 8080, // Non-zero port
      txt: {
        'file': Uint8List.fromList(utf8.encode('test.txt')),
        'id': Uint8List.fromList(utf8.encode('target-device-id')),
      },
    );

    await controller.downloadFile(service);

    verify(mockWebRTC.startConnection('target-device-id')).called(1);
    verifyNever(mockWebRTC.init(any)); // Should not re-init
  });

  testWidgets('stopSharing should stop server and discovery', (tester) async {
    await tester.pumpWidget(GetMaterialApp(home: Container()));
    await tester.pump();

    // Initial state: sharing
    final file = FilePickerResult([
      PlatformFile(name: 'test.txt', size: 1024, path: '/path/to/test.txt'),
    ]);
    when(mockFilePicker.pickFile()).thenAnswer((_) async => file);
    when(mockServer.startServer(any)).thenAnswer((_) async => 8080);
    when(
      mockDiscovery.registerService(any, txt: anyNamed('txt')),
    ).thenAnswer((_) async => {});

    await controller.startSharingFile();
    await tester.pump(const Duration(seconds: 4));

    // Stop sharing
    await controller.stopSharing();
    await tester.pump(
      const Duration(seconds: 1),
    ); // Wait for any closing animations

    expect(controller.isSharing, false);
    verify(mockServer.stopServer()).called(1);
    verify(mockDiscovery.unregisterService()).called(1);
  });
}
