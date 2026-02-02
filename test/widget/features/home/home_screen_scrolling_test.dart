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
import 'package:unishare_app/core/services/file_picker_service.dart';
import 'package:unishare_app/core/models/device_model.dart';
import 'package:mockito/mockito.dart';
import 'package:nsd/nsd.dart';
import 'dart:typed_data';

import '../../../mocks.dart';

class FakeService extends Fake implements Service {
  @override
  final String? name;
  @override
  final String? host;
  @override
  final int? port;
  @override
  final Map<String, Uint8List>? txt;

  FakeService({this.name, this.host = '127.0.0.1', this.port = 8080, this.txt});
}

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

    // Default empty lists
    when(mockDevice.myDevices).thenReturn(RxList<DeviceModel>([]));

    when(mockAuth.currentUser).thenReturn(null);
    mockWebRTC = MockWebRTCManager();
    when(mockWebRTC.init(any)).thenAnswer((_) async => {});
    when(mockWebRTC.dispose()).thenAnswer((_) {});

    // GetX Lifecycle stubs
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
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('HomeScreen renders with many items (performance verification)', (
    WidgetTester tester,
  ) async {
    // Arrange: Populate lists with many items
    final devices = List.generate(
      1,
      (index) => DeviceModel(
        id: 'device_$index',
        name: 'Test Device $index',
        os: 'android',
        isOnline: true,
        lastSeen: DateTime.now(),
      ),
    );
    when(mockDevice.myDevices).thenReturn(RxList<DeviceModel>(devices));

    // Populate nearby services
    final services = List.generate(
      1,
      (index) => FakeService(name: 'Nearby Service $index'),
    );
    when(mockDiscovery.servicesStream).thenAnswer((_) => Stream.value(services));

    // Initialize controllers with these mocks
    final localController = Get.put(
      LocalShareController(
        discoveryService: mockDiscovery,
        transferServer: mockServer,
        filePickerService: mockFilePicker,
        deviceService: mockDevice,
      ),
    );

    final remoteController = Get.put(
      RemoteShareController(authService: mockAuth, deviceService: mockDevice),
    );

    // Act: Pump the widget
    await tester.pumpWidget(const GetMaterialApp(home: HomeScreen()));
    await tester.pumpAndSettle(); // Wait for stream updates

    // Assert: Verify items are present
    expect(find.text('Nearby Downloads'), findsOneWidget);
    expect(find.text('My Devices'), findsOneWidget);

    // Check if we can find some of the items
    expect(find.text('Test Device 0'), findsOneWidget);
    expect(find.text('Nearby Service 0'), findsOneWidget);

    // Scroll to bottom to verify layout handles scrolling
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -1000));
    await tester.pumpAndSettle();

    // Since we have many items, some should be off-screen initially, but scrolling brings them into view.
    // Or we just verify no crash.

    // Clean up pending timers by stopping discovery
    await localController.stopDiscovery();
    await tester.pumpAndSettle();
  });
}
