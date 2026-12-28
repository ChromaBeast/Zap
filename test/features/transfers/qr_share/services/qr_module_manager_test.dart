import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/state/zap.dart';

class _Friends extends Fake implements FriendsService {
  @override
  void onInit() {}
  @override
  void onClose() {}
  @override
  final AppSignalList<Friend> friends = [
    Friend(
      id: 'friend-1',
      userId: 'me',
      friendUserId: 'friend-1',
      friendEmail: '',
      friendDisplayName: 'Asha',
      addedAt: DateTime(2026),
    ),
  ].signal;
}

void main() {
  setUp(() {
    Zap.put<PermissionService>(PermissionService());
    Zap.put<QRModuleManager>(QRModuleManager());
  });

  tearDown(() async {
    await Zap.reset();
  });

  group('QRModuleManager.parseConnectionTarget', () {
    test('successfully parses valid connection URI', () {
      final manager = QRModuleManager.to;
      const uri =
          'Zap://connect?id=dev-abc-12345&name=Work%20Laptop&uid=user-xyz-987';

      final target = manager.parseConnectionTarget(uri);

      expect(target, isNotNull);
      expect(target!.deviceId, 'dev-abc-12345');
      expect(target.displayName, 'Work Laptop');
      expect(target.uid, 'user-xyz-987');
      expect(target.shortDeviceId, 'dev-ab…');
      expect(target.shortUid, 'user-x…');
    });

    test('a name only the code vouches for is cleaned and marked unknown', () {
      final target = QRModuleManager.to.parseConnectionTarget(
          'zap://connect?id=dev-1&uid=uid-1&name=Mum%E2%80%AE%0Aphone${'x' * 80}');

      expect(target!.isKnown, isFalse);
      expect(target.displayName, startsWith('Mum phone'));
      expect(target.displayName.runes.length, lessThanOrEqualTo(41));
    });

    test('a friend is shown under the name the app knows, not the code\'s', () {
      Zap.put<FriendsService>(_Friends());

      final target = QRModuleManager.to.parseConnectionTarget(
          'zap://connect?id=dev-1&uid=friend-1&name=Somebody%20Else');

      expect(target!.isKnown, isTrue);
      expect(target.displayName, startsWith('Asha'));
      expect(target.uid, 'friend-1');
    });

    test('handles lowercase scheme zap://connect', () {
      final manager = QRModuleManager.to;
      const uri = 'zap://connect?id=device-001&name=Phone&uid=uid-002';

      final target = manager.parseConnectionTarget(uri);

      expect(target, isNotNull);
      expect(target!.deviceId, 'device-001');
      expect(target.displayName, 'Phone');
      expect(target.uid, 'uid-002');
    });

    test('returns null for missing device id', () {
      final manager = QRModuleManager.to;
      const uri = 'Zap://connect?name=Phone&uid=uid-002';

      final target = manager.parseConnectionTarget(uri);

      expect(target, isNull);
    });

    test('returns null for non-zap URI', () {
      final manager = QRModuleManager.to;
      const uri = 'https://example.com?id=device-001&uid=uid-002';

      final target = manager.parseConnectionTarget(uri);

      expect(target, isNull);
    });

    test('onError receives the single failure message instead of a toast',
        () {
      final messages = <String>[];
      final target = QRModuleManager.to.parseConnectionTarget(
        'zap://connect?name=Phone&uid=uid-002',
        onError: messages.add,
      );

      expect(target, isNull);
      expect(messages, hasLength(1));
      expect(messages.single, isNotEmpty);
    });
  });
}
