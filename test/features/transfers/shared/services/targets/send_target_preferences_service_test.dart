import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:unishare_app/shared/models/device_model.dart';

import '../../../../../shared/get_storage_test_support.dart';

void main() {
  late GetStorage storage;
  late SendTargetPreferencesService service;

  setUpAll(() async {
    storage = await initTestStorage(
      'send_target_preferences_service_test',
    );
  });

  setUp(() async {
    await storage.erase();
    service = SendTargetPreferencesService(storage: storage);
    service.onInit();
  });

  test('sorts recent targets and resolves devices before friends', () async {
    final now = DateTime.now();
    await storage.write(
      'send.targets',
      [
        StoredSendTarget(
          id: StoredSendTarget.deviceIdFor(
            userId: 'me',
            deviceId: 'device-a',
          ),
          kind: SendTargetKind.device,
          displayName: 'Tablet',
          lastUsedAt: now.subtract(const Duration(minutes: 12)),
          userId: 'me',
          deviceId: 'device-a',
          isFavorite: true,
        ).toJson(),
        StoredSendTarget(
          id: StoredSendTarget.friendIdFor('friend-1'),
          kind: SendTargetKind.friend,
          displayName: 'Alex',
          lastUsedAt: now.subtract(const Duration(minutes: 2)),
          userId: 'friend-1',
        ).toJson(),
        StoredSendTarget(
          id: StoredSendTarget.deviceIdFor(
            userId: 'me',
            deviceId: 'device-b',
          ),
          kind: SendTargetKind.device,
          displayName: 'Laptop',
          lastUsedAt: now.subtract(const Duration(minutes: 3)),
          userId: 'me',
          deviceId: 'device-b',
        ).toJson(),
      ],
    );

    service.onInit();

    expect(
      service.recentTargets.map((target) => target.id),
      [
        StoredSendTarget.deviceIdFor(userId: 'me', deviceId: 'device-a'),
        StoredSendTarget.friendIdFor('friend-1'),
        StoredSendTarget.deviceIdFor(userId: 'me', deviceId: 'device-b'),
      ],
    );

    final resolved = service.resolveRecents(
      devices: [
        DeviceModel(
          id: 'device-a',
          name: 'Tablet',
          os: 'android',
          lastSeen: now.subtract(const Duration(minutes: 4)),
          isOnline: true,
        ),
        DeviceModel(
          id: 'device-b',
          name: 'Laptop',
          os: 'windows',
          lastSeen: now.subtract(const Duration(minutes: 1)),
          isOnline: true,
        ),
      ],
      friends: <Friend>[
        Friend(
          id: 'friend-1',
          userId: 'me',
          friendUserId: 'friend-1',
          friendEmail: 'alex@example.com',
          friendDisplayName: 'Alex',
          addedAt: now.subtract(const Duration(days: 1)),
          isOnline: true,
        ),
      ],
    );

    expect(resolved.map((target) => target.id), [
        StoredSendTarget.deviceIdFor(userId: 'me', deviceId: 'device-a'),
        StoredSendTarget.deviceIdFor(userId: 'me', deviceId: 'device-b'),
        StoredSendTarget.friendIdFor('friend-1'),
      ]);
    expect(resolved.first.isDevice, isTrue);
    expect(resolved.last.isFriend, isTrue);
  });

  test('sorts devices and friends with favorites and activity', () {
    final now = DateTime.now();
    final devices = [
      DeviceModel(
        id: 'device-a',
        name: 'Tablet',
        os: 'android',
        lastSeen: now.subtract(const Duration(minutes: 4)),
        isOnline: true,
      ),
      DeviceModel(
        id: 'device-b',
        name: 'Laptop',
        os: 'windows',
        lastSeen: now.subtract(const Duration(minutes: 2)),
        isOnline: true,
      ),
      DeviceModel(
        id: 'device-c',
        name: 'Desktop',
        os: 'windows',
        lastSeen: now.subtract(const Duration(minutes: 1)),
        isOnline: false,
      ),
    ];

    final friends = <Friend>[
      Friend(
        id: 'friend-a',
        userId: 'me',
        friendUserId: 'friend-a',
        friendDisplayName: 'Zara',
        friendEmail: 'zara@example.com',
        addedAt: now.subtract(const Duration(days: 1)),
        isOnline: false,
      ),
      Friend(
        id: 'friend-b',
        userId: 'me',
        friendUserId: 'friend-b',
        friendDisplayName: 'Alex',
        friendEmail: 'alex@example.com',
        addedAt: now.subtract(const Duration(days: 1)),
        isOnline: true,
      ),
    ];

    service.toggleFavoriteForDevice(
      ownerUid: 'me',
      device: devices[1],
    );
    service.toggleFavoriteForFriend(friends[0]);

    final sortedDevices = service.sortDevices(
      devices,
      ownerUid: 'me',
    );
    final sortedFriends = service.sortFriends(friends);

    expect(sortedDevices.first.id, 'device-b');
    expect(sortedDevices.last.id, 'device-a');
    expect(sortedFriends.first.friendUserId, 'friend-a');
    expect(sortedFriends.last.friendUserId, 'friend-b');
  });
}
