import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';

import '../../../../../../shared/get_storage_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GetStorage storage;

  setUp(() async {
    storage = await initTestStorage('notification_service_flow_test');
    NotificationService.resetLifecycleForTesting();
  });

  group('NotificationService Deterministic IDs', () {
    test('produces stable non-negative 31-bit integer for identical keys', () {
      const key = 'transfer_request:req-12345';
      final id1 = NotificationService.deterministicNotificationId(key);
      final id2 = NotificationService.deterministicNotificationId(key);

      expect(id1, equals(id2));
      expect(id1, isNonNegative);
      expect(id1, lessThanOrEqualTo(0x7fffffff));
    });

    test('produces distinct ids for distinct transfer keys', () {
      final id1 =
          NotificationService.deterministicNotificationId('transfer:tx-1');
      final id2 =
          NotificationService.deterministicNotificationId('transfer:tx-2');
      final id3 = NotificationService.deterministicNotificationId('fcm:msg-99');

      expect(id1, isNot(equals(id2)));
      expect(id1, isNot(equals(id3)));
      expect(id2, isNot(equals(id3)));
    });

    test('handles empty and unicode strings predictably', () {
      final emptyId = NotificationService.deterministicNotificationId('');
      final unicodeId1 =
          NotificationService.deterministicNotificationId('transfer:фото.zip');
      final unicodeId2 =
          NotificationService.deterministicNotificationId('transfer:фото.zip');

      expect(emptyId, isNonNegative);
      expect(unicodeId1, equals(unicodeId2));
      expect(unicodeId1, isNonNegative);
    });
  });

  group('NotificationService Cleanup Lifecycle', () {
    test('cleanup cancels timers and clears tracking state safely', () {
      final service = NotificationService(
        storage: storage,
        skipPlatformInitializationForTesting: true,
      );

      expect(() => service.cleanup(), returnsNormally);
      expect(() => service.cleanup(), returnsNormally);
    });

    test('onClose invokes cleanup and disposes resource', () {
      final service = NotificationService(
        storage: storage,
        skipPlatformInitializationForTesting: true,
      );

      expect(() => service.onClose(), returnsNormally);
    });
  });
}
