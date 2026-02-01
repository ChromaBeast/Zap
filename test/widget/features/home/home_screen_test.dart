import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:unishare_app/features/home/screens/home_screen.dart';
import 'package:unishare_app/features/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/core/services/auth_service.dart';
import 'package:unishare_app/core/services/device_service.dart';
import 'package:unishare_app/core/services/local_discovery_service.dart';
import 'package:unishare_app/core/services/local_transfer_server.dart';
import 'package:unishare_app/core/services/webrtc_manager.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';

import 'package:unishare_app/core/services/file_picker_service.dart';
import 'package:unishare_app/core/models/device_model.dart';

@GenerateNiceMocks([
  MockSpec<AuthService>(),
  MockSpec<DeviceService>(),
  MockSpec<LocalDiscoveryService>(),
  MockSpec<LocalTransferServer>(),
  MockSpec<WebRTCManager>(),
  MockSpec<FilePickerService>(),
])
import '../../../mocks.dart';

void main() {
  late MockAuthService mockAuth;
  late MockDeviceService mockDevice;
  late MockLocalDiscoveryService mockDiscovery;
  late MockLocalTransferServer mockServer;
  late MockWebRTCManager mockWebRTC;
  late MockFilePickerService mockFilePicker;

  setUp(() {
    mockAuth = MockAuthService();
    mockDevice = MockDeviceService();
    mockDiscovery = MockLocalDiscoveryService();
    mockServer = MockLocalTransferServer();
    mockFilePicker = MockFilePickerService();

    // Stubbing required streams/lists/methods/lifecycle
    when(mockDiscovery.servicesStream).thenAnswer((_) => const Stream.empty());
    when(mockDiscovery.startDiscovery()).thenAnswer((_) async => {});
    when(mockDevice.myDevices).thenReturn(<DeviceModel>[].obs);
    when(mockAuth.currentUser).thenReturn(null);
    mockWebRTC = MockWebRTCManager();
    when(mockWebRTC.init(any)).thenAnswer((_) async => {});
    when(mockWebRTC.dispose()).thenAnswer((_) {});

    // GetX Lifecycle stubs - onStart/onDelete are Getters returning InternalFinalCallback
    final voidCallback = InternalFinalCallback<void>(callback: () async {});
    when(mockAuth.onStart).thenReturn(voidCallback);
    when(mockAuth.onDelete).thenReturn(voidCallback);
    when(mockDevice.onStart).thenReturn(voidCallback);
    when(mockDevice.onDelete).thenReturn(voidCallback);
    when(mockWebRTC.onStart).thenReturn(voidCallback);
    when(mockWebRTC.onDelete).thenReturn(voidCallback);

    Get.put<AuthService>(mockAuth);
    Get.put<WebRTCManager>(mockWebRTC);
    Get.put<DeviceService>(mockDevice);

    Get.put(
      LocalShareController(
        discoveryService: mockDiscovery,
        transferServer: mockServer,
        filePickerService: mockFilePicker,
        deviceService: mockDevice,
      ),
    );

    Get.put(
      RemoteShareController(authService: mockAuth, deviceService: mockDevice),
    );
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('HomeScreen shows Unified Dashboard sections', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const GetMaterialApp(home: HomeScreen()));

    // Instead of Tabs, we expect Section Headers
    expect(find.text('Nearby Downloads'), findsOneWidget);
    expect(find.text('My Devices'), findsOneWidget);

    // We also expect the Floating Action Button
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('Broadcast File'), findsOneWidget);
  });
}
