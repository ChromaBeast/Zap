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

import 'package:unishare_app/core/models/device_model.dart';
import '../../../../mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockLocalDiscoveryService mockDiscovery;
  late MockLocalTransferServer mockServer;
  late MockFilePickerService mockFilePicker;
  late MockDeviceService mockDevice;
  late LocalShareController controller;

  setUp(() {
    mockDiscovery = MockLocalDiscoveryService();
    mockServer = MockLocalTransferServer();
    mockFilePicker = MockFilePickerService();
    mockDevice = MockDeviceService();

    when(mockDiscovery.servicesStream).thenAnswer((_) => Stream.value([]));
    when(mockDevice.myDevices).thenReturn(<DeviceModel>[].obs);
    when(mockDevice.updateSharingStatus(any, any)).thenAnswer((_) async => {});
    when(mockDevice.clearSharingStatus()).thenAnswer((_) async => {});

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
