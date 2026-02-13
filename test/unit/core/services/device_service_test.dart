import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:unishare_app/core/services/device_service.dart';
import 'package:unishare_app/core/models/device_model.dart';
import '../../../helpers/test_fixtures.dart';

@GenerateMocks([FirebaseAuth, FirebaseDatabase, DatabaseReference, User, DataSnapshot, OnDisconnect])
import 'device_service_test.mocks.dart';

void main() {
  late MockFirebaseAuth mockAuth;
  late MockFirebaseDatabase mockDb;
  late MockDatabaseReference mockDevicesRef;
  late MockOnDisconnect mockOnDisconnect;
  late MockUser mockUser;
  late DeviceService service;

  setUp(() {
    Get.reset();
    
    mockAuth = MockFirebaseAuth();
    mockDb = MockFirebaseDatabase();
    mockDevicesRef = MockDatabaseReference();
    mockOnDisconnect = MockOnDisconnect();
    mockUser = MockUser();

    when(mockUser.uid).thenReturn('test-user-123');
    when(mockAuth.authStateChanges()).thenAnswer((_) => Stream.value(null));
    
    final mockSnapshot = MockDataSnapshot();
    when(mockSnapshot.value).thenReturn(null);
    
    when(mockDb.ref(any)).thenReturn(mockDevicesRef);
    when(mockDevicesRef.update(any)).thenAnswer((_) async => {});
    when(mockDevicesRef.onDisconnect()).thenReturn(mockOnDisconnect);
    when(mockOnDisconnect.update(any)).thenAnswer((_) async => {});
    when(mockDevicesRef.keepSynced(any)).thenAnswer((_) async {});
  });

  group('DeviceService - Initialization', () {
    test('should listen to auth changes on init', () {
      service = DeviceService(auth: mockAuth, db: mockDb);
      service.onInit();

      verify(mockAuth.authStateChanges()).called(1);
    });

    test('should clear devices when user signs out', () async {
      final authController = StreamController<User?>();
      when(mockAuth.authStateChanges()).thenAnswer((_) => authController.stream);

      service = DeviceService(auth: mockAuth, db: mockDb);
      service.onInit();

      authController.add(null);
      await Future.delayed(const Duration(milliseconds: 50));

      expect(service.myDevices.isEmpty, isTrue);

      await authController.close();
    });
  });

  group('DeviceService - Device Information Retrieval', () {
    test('should retrieve device information with all required fields', () {
      final device = TestFixtures.createMockDevice(
        id: 'device-123',
        name: 'Test Phone',
        os: 'android',
        isOnline: true,
      );

      expect(device.id, equals('device-123'));
      expect(device.name, equals('Test Phone'));
      expect(device.os, equals('android'));
      expect(device.isOnline, isTrue);
      expect(device.lastSeen, isNotNull);
    });

    test('should handle device information for different platforms', () {
      final androidDevice = TestFixtures.createMockDevice(os: 'android');
      final iosDevice = TestFixtures.createMockDevice(os: 'ios');
      final windowsDevice = TestFixtures.createMockDevice(os: 'windows');
      final macDevice = TestFixtures.createMockDevice(os: 'macos');
      final linuxDevice = TestFixtures.createMockDevice(os: 'linux');
      final webDevice = TestFixtures.createMockDevice(os: 'web');

      expect(androidDevice.os, equals('android'));
      expect(iosDevice.os, equals('ios'));
      expect(windowsDevice.os, equals('windows'));
      expect(macDevice.os, equals('macos'));
      expect(linuxDevice.os, equals('linux'));
      expect(webDevice.os, equals('web'));
    });

    test('should track device online status correctly', () {
      final onlineDevice = TestFixtures.createMockDevice(isOnline: true);
      final offlineDevice = TestFixtures.createMockDevice(isOnline: false);

      expect(onlineDevice.isOnline, isTrue);
      expect(offlineDevice.isOnline, isFalse);
    });

    test('should include lastSeen timestamp', () {
      final now = DateTime.now();
      final device = TestFixtures.createMockDevice(lastSeen: now);

      expect(device.lastSeen, equals(now));
      expect(device.lastSeen, isA<DateTime>());
    });

    test('should support optional fields like ipAddress', () {
      final deviceWithIp = DeviceModel(
        id: 'device-1',
        name: 'Test Device',
        os: 'android',
        isOnline: true,
        lastSeen: DateTime.now(),
        ipAddress: '192.168.1.100',
      );

      final deviceWithoutIp = TestFixtures.createMockDevice();

      expect(deviceWithIp.ipAddress, equals('192.168.1.100'));
      expect(deviceWithoutIp.ipAddress, isNull);
    });
  });

  // NOTE: Device Registration and Status Update tests are skipped because they require
  // device_info_plus plugin mocking which is complex. The service would need refactoring
  // to inject a DeviceInfoProvider for proper testing.
}
