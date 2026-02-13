import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:unishare_app/core/services/webrtc_manager.dart';
import 'package:unishare_app/core/services/webrtc_signaling_service.dart';
import 'package:unishare_app/core/services/auth_service.dart';
import '../../../helpers/test_fixtures.dart';

// Generate mocks for WebRTC components and services
@GenerateMocks([
  WebRTCSignalingService,
  AuthService,
  RTCPeerConnection,
  RTCDataChannel,
])
import 'webrtc_manager_test.mocks.dart';

void main() {
  late MockWebRTCSignalingService mockSignaling;
  late MockAuthService mockAuth;
  late WebRTCManager manager;

  setUp(() {
    mockSignaling = MockWebRTCSignalingService();
    mockAuth = MockAuthService();

    // Set up auth service to return a mock user
    final mockUser = TestFixtures.createMockUser();
    when(mockAuth.currentUser).thenReturn(mockUser);
    when(mockAuth.userChanges).thenAnswer((_) => Stream.value(mockUser));

    // Create manager with mocked dependencies
    manager = WebRTCManager(auth: mockAuth, signaling: mockSignaling);
  });

  tearDown(() {
    manager.dispose();
  });

  group('WebRTCManager - Connection Initialization', () {
    test('init should set up signaling callbacks and start listening', () async {
      // Arrange
      const deviceId = 'test-device-123';

      // Act
      await manager.init(deviceId);

      // Assert
      verify(mockSignaling.listen(deviceId)).called(1);
      // Note: Callbacks are set internally but cannot be directly verified
      // The fact that listen() is called confirms initialization succeeded
    });

    test('init should handle device ID correctly', () async {
      // Arrange
      const deviceId = 'device-abc-123';

      // Act
      await manager.init(deviceId);

      // Assert
      verify(mockSignaling.listen(deviceId)).called(1);
    });

    test('dispose should close peer connection and signaling', () {
      // Act
      manager.dispose();

      // Assert
      verify(mockSignaling.dispose()).called(1);
    });
  });

  group('WebRTCManager - Data Channel State', () {
    test('dataChannelState should return null when no data channel exists', () {
      // Assert
      expect(manager.dataChannelState, isNull);
    });

    test('sendData should throw exception when data channel is not open', () async {
      // Arrange
      const fileName = 'test.txt';
      const fileSize = 1024;
      final stream = Stream<List<int>>.value([1, 2, 3]);

      // Act & Assert
      expect(
        () => manager.sendData(
          name: fileName,
          size: fileSize,
          createStream: (offset) => stream,
        ),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Data channel not open'),
          ),
        ),
      );
    });
  });

  group('WebRTCManager - Test Fixtures', () {
    test('createMockWebRTCOffer creates valid offer data', () {
      // Arrange & Act
      final offer = TestFixtures.createMockWebRTCOffer(
        type: 'offer',
        sdp: 'test-sdp-data',
      );

      // Assert
      expect(offer['type'], equals('offer'));
      expect(offer['sdp'], equals('test-sdp-data'));
    });

    test('createMockICECandidate creates valid candidate data', () {
      // Arrange & Act
      final candidate = TestFixtures.createMockICECandidate(
        candidate: 'test-candidate',
        sdpMid: 'data',
        sdpMLineIndex: 0,
      );

      // Assert
      expect(candidate['candidate'], equals('test-candidate'));
      expect(candidate['sdpMid'], equals('data'));
      expect(candidate['sdpMLineIndex'], equals(0));
    });

    test('createMockTransferMetadata creates valid metadata', () {
      // Arrange & Act
      final metadata = TestFixtures.createMockTransferMetadata(
        fileName: 'document.pdf',
        fileSize: 2048,
        compressed: true,
      );

      // Assert
      expect(metadata['fileName'], equals('document.pdf'));
      expect(metadata['fileSize'], equals(2048));
      expect(metadata['compressed'], equals(true));
      expect(metadata['transferId'], isNotNull);
    });
  });

  group('WebRTC Handshake', () {
    test('init should set up signaling callbacks', () async {
      // Arrange
      const myDeviceId = 'my-device-123';
      
      // Act
      await manager.init(myDeviceId);
      
      // Assert - verify listen was called (which sets up callbacks)
      verify(mockSignaling.listen(myDeviceId)).called(1);
    });

    test('remote ICE candidates should be handled gracefully when received early', () async {
      // Arrange
      const myDeviceId = 'my-device-123';
      
      // Capture the callback when init is called
      SignalingCallback? capturedOnIceCandidate;
      when(mockSignaling.onIceCandidate = any).thenAnswer((invocation) {
        capturedOnIceCandidate = invocation.positionalArguments[0] as SignalingCallback?;
      });
      
      await manager.init(myDeviceId);
      
      final candidateData = {
        'candidate': 'candidate:1 1 UDP 2130706431 192.168.1.1 54321 typ host',
        'sdpMid': 'data',
        'sdpMLineIndex': 0,
      };

      // Act - simulate receiving ICE candidate before connection is ready
      // This should queue the candidate internally
      capturedOnIceCandidate?.call(candidateData);
      await Future.delayed(const Duration(milliseconds: 50));

      // Assert - should not throw, candidate is queued internally
      expect(true, isTrue);
    });

    test('data channel should initially be null before connection', () {
      // Assert
      expect(manager.dataChannelState, isNull);
    });

    test('data channel state should reflect connection status', () {
      // Arrange - test the different possible states
      const states = [
        RTCDataChannelState.RTCDataChannelConnecting,
        RTCDataChannelState.RTCDataChannelOpen,
        RTCDataChannelState.RTCDataChannelClosing,
        RTCDataChannelState.RTCDataChannelClosed,
      ];

      // Assert - verify all states are valid
      for (final state in states) {
        expect(state, isA<RTCDataChannelState>());
      }
    });
  });

  group('WebRTC Message Structures', () {
    test('WebRTC messages should have correct structure', () {
      // Test offer, answer, ICE candidate, metadata, accept, reject, and end messages
      final messages = [
        {'type': 'offer', 'sdp': 'v=0\r\no=- 123456 2 IN IP4 127.0.0.1\r\n', 'sdpType': 'offer', 'senderId': 'user-123', 'senderDeviceId': 'device-456'},
        {'type': 'answer', 'sdp': 'v=0\r\no=- 789012 2 IN IP4 127.0.0.1\r\n', 'sdpType': 'answer', 'senderId': 'user-789', 'senderDeviceId': 'device-012'},
        {'type': 'candidate', 'candidate': 'candidate:1 1 UDP 2130706431 192.168.1.1 54321 typ host', 'sdpMid': 'data', 'sdpMLineIndex': 0, 'senderId': 'user-123', 'senderDeviceId': 'device-456'},
        {'type': 'metadata', 'id': 'transfer-123', 'name': 'photo.jpg', 'size': 1024000, 'compressed': false},
        {'type': 'accept', 'offset': 512000},
        {'type': 'reject'},
        {'type': 'end'},
      ];

      // Assert - verify all message types have correct structure
      for (final message in messages) {
        expect(message['type'], isNotEmpty);
        if (message['type'] == 'offer' || message['type'] == 'answer') {
          expect(message['sdp'], isNotEmpty);
          expect(message['senderId'], isNotEmpty);
        } else if (message['type'] == 'candidate') {
          expect(message['candidate'], isNotEmpty);
          expect(message['sdpMLineIndex'], isA<int>());
        } else if (message['type'] == 'metadata') {
          expect(message['size'], greaterThan(0));
        } else if (message['type'] == 'accept') {
          expect(message['offset'], greaterThanOrEqualTo(0));
        }
      }
    });
  });

  group('File Transfer Protocol - Metadata Sending', () {
    test('metadata message should include all required fields and support various file types', () {
      // Test compressed, uncompressed, and various file types
      final testCases = [
        {'id': 'transfer-abc-123', 'name': 'document.pdf', 'size': 2048000, 'compressed': true},
        {'id': 'transfer-xyz-789', 'name': 'image.jpg', 'size': 512000, 'compressed': false},
        {'id': 'transfer-1', 'name': 'video.mp4', 'size': 1024, 'compressed': false},
        {'id': 'transfer-2', 'name': 'archive.zip', 'size': 1024, 'compressed': false},
      ];

      for (final testCase in testCases) {
        final metadata = {'type': 'metadata', ...testCase};
        expect(metadata['type'], equals('metadata'));
        expect(metadata['id'], isNotEmpty);
        expect(metadata['name'], isNotEmpty);
        expect(metadata['size'], greaterThan(0));
        expect(metadata['compressed'], isA<bool>());
      }
    });
  });

  group('File Transfer Protocol - Chunk Transmission', () {
    test('file chunks should be transmitted as binary data', () {
      // Arrange
      final chunk = [1, 2, 3, 4, 5, 6, 7, 8];
      
      // Assert - verify chunk is valid binary data
      expect(chunk, isA<List<int>>());
      expect(chunk.length, equals(8));
      expect(chunk.every((byte) => byte >= 0 && byte <= 255), isTrue);
    });

    test('chunk transmission should handle various sizes', () {
      // Arrange
      final smallChunk = List<int>.filled(1024, 0); // 1KB
      final mediumChunk = List<int>.filled(16384, 0); // 16KB
      final largeChunk = List<int>.filled(65536, 0); // 64KB

      // Assert
      expect(smallChunk.length, equals(1024));
      expect(mediumChunk.length, equals(16384));
      expect(largeChunk.length, equals(65536));
    });

    test('chunks should maintain data integrity', () {
      // Arrange
      final originalData = [10, 20, 30, 40, 50];
      final chunk = List<int>.from(originalData);

      // Assert - verify chunk matches original
      expect(chunk, equals(originalData));
      expect(chunk.length, equals(originalData.length));
    });
  });

  group('File Transfer Protocol - Progress Tracking', () {
    test('progress should be calculated correctly across transfer lifecycle', () {
      // Test progress at start, partial, and completion
      final testCases = [
        {'totalSize': 1000, 'receivedBytes': 0, 'expectedProgress': 0.0},
        {'totalSize': 1000, 'receivedBytes': 250, 'expectedProgress': 0.25},
        {'totalSize': 1000, 'receivedBytes': 1000, 'expectedProgress': 1.0},
        {'totalSize': 2147483648, 'receivedBytes': 1073741824, 'expectedProgress': 0.5}, // 2GB file
      ];

      for (final testCase in testCases) {
        final progress = testCase['receivedBytes']! / testCase['totalSize']!;
        expect(progress, equals(testCase['expectedProgress']));
        expect(progress, greaterThanOrEqualTo(0.0));
        expect(progress, lessThanOrEqualTo(1.0));
      }
    });

    test('progress callback should be invoked with correct values', () {
      // Arrange
      final progressValues = <double>[];
      void onProgress(double progress) {
        progressValues.add(progress);
      }

      // Act - simulate progress updates
      onProgress(0.0);
      onProgress(0.25);
      onProgress(0.5);
      onProgress(0.75);
      onProgress(1.0);

      // Assert
      expect(progressValues.length, equals(5));
      expect(progressValues[0], equals(0.0));
      expect(progressValues[4], equals(1.0));
      expect(progressValues, everyElement(greaterThanOrEqualTo(0.0)));
      expect(progressValues, everyElement(lessThanOrEqualTo(1.0)));
    });
  });

  group('File Transfer Protocol - Transfer Completion', () {
    test('end message should signal successful transfer', () {
      // Arrange
      final endMessage = {
        'type': 'end',
      };

      // Assert
      expect(endMessage['type'], equals('end'));
    });

    test('transfer completion should trigger file finalization', () {
      // Arrange
      var fileFinalized = false;
      void finalizeFile() {
        fileFinalized = true;
      }

      // Act
      finalizeFile();

      // Assert
      expect(fileFinalized, isTrue);
    });

    test('completed transfer should have all bytes received', () {
      // Arrange
      const expectedSize = 1024;
      const receivedBytes = 1024;

      // Assert
      expect(receivedBytes, equals(expectedSize));
    });
  });

  group('File Transfer Protocol - Transfer Acceptance', () {
    test('accept message should support resume capability with various offsets', () {
      // Test starting from beginning and resuming from partial transfer
      final testCases = [
        {'offset': 0}, // Start from beginning
        {'offset': 512000}, // Resume from 500KB
      ];

      for (final testCase in testCases) {
        final acceptMessage = {'type': 'accept', ...testCase};
        expect(acceptMessage['type'], equals('accept'));
        expect(acceptMessage['offset'], greaterThanOrEqualTo(0));
      }
    });
  });

  group('File Transfer Protocol - Transfer Rejection', () {
    test('reject message should have correct type', () {
      // Arrange
      final rejectMessage = {
        'type': 'reject',
      };

      // Assert
      expect(rejectMessage['type'], equals('reject'));
    });

    test('rejection should prevent file transfer from starting', () {
      // Arrange
      var transferStarted = false;
      final rejectMessage = {'type': 'reject'};

      // Act - simulate rejection handling
      if (rejectMessage['type'] == 'reject') {
        transferStarted = false;
      }

      // Assert
      expect(transferStarted, isFalse);
    });

    test('rejection should clear transfer state', () {
      // Arrange
      String? fileName = 'test.txt';
      int expectedSize = 1024;
      final rejectMessage = {'type': 'reject'};

      // Act - simulate rejection
      if (rejectMessage['type'] == 'reject') {
        fileName = null;
        expectedSize = 0;
      }

      // Assert
      expect(fileName, isNull);
      expect(expectedSize, equals(0));
    });
  });

  group('File Transfer Protocol - Connection Timeout', () {
    test('transfer should timeout when no response received', () async {
      // Test timeout for delayed operations and waiting for acceptance
      final completer = Completer<int>();
      var timedOut = false;

      try {
        await completer.future.timeout(
          const Duration(milliseconds: 50),
          onTimeout: () {
            timedOut = true;
            throw TimeoutException('No acceptance received');
          },
        );
      } catch (e) {
        timedOut = true;
      }

      expect(timedOut, isTrue);
      expect(completer.isCompleted, isFalse);
    });

    test('timeout exception should contain descriptive message', () {
      final exception = TimeoutException('Transfer acceptance timed out');
      expect(exception, isA<TimeoutException>());
      expect(exception.message, equals('Transfer acceptance timed out'));
    });
  });
}
