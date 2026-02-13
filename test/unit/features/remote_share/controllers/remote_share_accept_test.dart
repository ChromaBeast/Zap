import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mockito/mockito.dart';
import 'package:unishare_app/core/models/device_model.dart';
import 'package:unishare_app/core/services/webrtc_manager.dart';
import 'package:unishare_app/core/services/transfer_request_service.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';
import '../../../../mocks.mocks.dart';

void main() {
  late MockAuthService mockAuth;
  late MockDeviceService mockDevice;
  late MockWebRTCManager mockWebRTC;
  late MockTransferRequestService mockTransferRequest;
  late RemoteShareController controller;

  setUp(() {
    mockAuth = MockAuthService();
    mockDevice = MockDeviceService();
    mockWebRTC = MockWebRTCManager();
    mockTransferRequest = MockTransferRequestService();

    Get.reset();
    // Stub GetxService lifecycle methods BEFORE Get.put
    // Stub WebRTCManager lifecycle (needed for Get.put)
    when(mockWebRTC.onStart)
        .thenReturn(InternalFinalCallback<void>(callback: () {}));
    when(mockWebRTC.onDelete)
        .thenReturn(InternalFinalCallback<void>(callback: () {}));
    when(mockTransferRequest.onStart)
        .thenReturn(InternalFinalCallback<void>(callback: () {}));
    when(mockTransferRequest.onDelete)
        .thenReturn(InternalFinalCallback<void>(callback: () {}));

    Get.put<WebRTCManager>(mockWebRTC);
    Get.put<TransferRequestService>(mockTransferRequest);

    // Stub TransferRequestService properties
    when(mockTransferRequest.incomingRequests).thenReturn(RxList());

    // Stub properties
    when(mockDevice.currentDeviceId).thenReturn('my-device-id');
    when(mockDevice.myDevices).thenReturn(RxList<DeviceModel>());
  });

  tearDown(() {
    Get.closeAllSnackbars(); // Cancel any pending timers
    Get.reset();
  });

  testWidgets('RemoteShareController binds onIncomingFileRequest on init',
      (tester) async {
    await tester.pumpWidget(GetMaterialApp(home: Container()));

    // Capture the callback setter
    void Function(String, String, int)? capturedCallback;

    when(mockWebRTC.onIncomingFileRequest = any).thenAnswer((invocation) {
      capturedCallback = invocation.positionalArguments.first;
    });

    // Initialize controller with mocks directly
    controller = RemoteShareController(
      authService: mockAuth,
      deviceService: mockDevice,
    );
    // Be careful: controller.onInit calls _initWebRTC which accesses WebRTCManager.to (Get.find)
    // We already put mockWebRTC, so it should work.

    Get.put(controller); // This triggers onInit

    // Verify setter called
    verify(mockWebRTC.onIncomingFileRequest = any).called(1);
    expect(capturedCallback, isNotNull);

    // Simulate incoming request
    capturedCallback!('test_file.txt', 'sender-123', 1024);
    await tester.pump(); // frame for dialog

    // Verify Dialog is shown
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Incoming File Request'), findsOneWidget);
    expect(find.text('File: test_file.txt'), findsOneWidget);

    // Test Accept
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle(const Duration(seconds: 4)); // Wait for snackbar
    verify(mockWebRTC.acceptIncomingTransfer()).called(1);
  });
}
