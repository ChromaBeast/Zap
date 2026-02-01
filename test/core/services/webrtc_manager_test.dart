import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:unishare_app/core/services/webrtc_manager.dart';
import 'package:unishare_app/core/services/webrtc_signaling_service.dart';

@GenerateMocks([WebRTCSignalingService])
import 'webrtc_manager_test.mocks.dart';

void main() {
  late MockWebRTCSignalingService mockSignaling;
  late WebRTCManager manager;

  setUp(() {
    mockSignaling = MockWebRTCSignalingService();
    manager = WebRTCManager(mockSignaling);
  });

  group('WebRTCManager', () {
    test('init should listen to signaling', () async {
      await manager.init();
      verify(mockSignaling.listen()).called(1);
    });

    test('sendFile should throw error if data channel is null', () async {
      final file = File('dummy.txt');
      expect(() => manager.sendFile(file), throwsA(isA<Exception>()));
    });

    test('dispose should close signaling', () {
      manager.dispose();
      verify(mockSignaling.dispose()).called(1);
    });
  });
}
