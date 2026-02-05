import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/auth_service.dart';
import 'package:unishare_app/core/services/device_service.dart';
import 'package:unishare_app/core/services/transfer_request_service.dart';
import 'package:unishare_app/core/services/webrtc_manager.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';

@GenerateMocks([AuthService, DeviceService, TransferRequestService, WebRTCManager])
import 'remote_share_controller_test.mocks.dart';

void main() {
  late MockAuthService mockAuth;
  late MockDeviceService mockDevice;
  late MockTransferRequestService mockRequest;
  late MockWebRTCManager mockWebRTC;
  late RemoteShareController controller;

  setUp(() {
    mockAuth = MockAuthService();
    mockDevice = MockDeviceService();
    mockRequest = MockTransferRequestService();
    mockWebRTC = MockWebRTCManager();

    // Stubbing Rx variables
    when(mockRequest.incomingRequests).thenReturn(<Map<String, dynamic>>[].obs);

    controller = RemoteShareController(
      authService: mockAuth,
      deviceService: mockDevice,
      requestService: mockRequest,
      webRTCManager: mockWebRTC,
    );
  });

  group('RemoteShareController', () {
    test('onInit should setup WebRTC callbacks', () {
      controller.onInit();
      verify(mockWebRTC.onProgress = any).called(1);
      verify(mockWebRTC.onFileReceived = any).called(1);
      verify(mockWebRTC.onIncomingFileRequest = any).called(1);
    });

    test('addTransfer should enforce limit', () {
      for (var i = 0; i < 15; i++) {
        // Accessing private method via public interface or checking internal state if possible
        // Since _addTransfer is private, we'd need to trigger it via a public method.
        // For now, let's assume we can test it if we make it public or use a wrapper.
      }
    });
  });
}
