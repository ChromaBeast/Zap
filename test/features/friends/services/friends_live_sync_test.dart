import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' show DocumentChangeType;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/storage/sensitive_data_cipher_service.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../shared/get_storage_test_support.dart';
import 'friends_live_sync_fakes.dart';

void main() {
  late AppDatabase db;
  late SyncFirestore firestore;
  late SyncDatabase rtdb;
  late FriendsService service;

  setUp(() async {
    await Zap.reset();
    await initTestStorage('friends_live_sync');
    await GetStorage.init();
    await GetStorage().erase();
    db = AppDatabase(NativeDatabase.memory());
    firestore = SyncFirestore();
    rtdb = SyncDatabase();
    service = FriendsService(
      firestore: firestore,
      rtdb: rtdb,
      auth: SyncAuth(),
      localDb: db,
      cipher: _PlainCipher(),
    );
    for (final id in ['ana', 'bob']) {
      await db.into(db.friendsTable).insert(_cached(id, 'me'));
    }
  });

  tearDown(() async {
    service.stopListening();
    // Not awaited: a stream nobody listened to never reports done.
    unawaited(firestore.friends.close());
    await db.close();
    await GetStorage().save();
  });

  Future<void> emit(SyncSnapshot snapshot) async {
    firestore.friends.add(snapshot);
    // One turn for the stream to deliver it, then until it is applied.
    await Future<void>.delayed(Duration.zero);
    await service.friendSnapshotsApplied;
  }

  List<String> friendIds() =>
      service.friends.map((friend) => friend.friendUserId).toList()..sort();

  test('a friend removed elsewhere does not come back from the cache',
      () async {
    await service.loadCachedFriends();
    expect(friendIds(), ['ana', 'bob']);

    service.ensureListening();
    expect(friendIds(), ['ana', 'bob'], reason: 'the warm-up list stays');
    await emit(SyncSnapshot([SyncChange(DocumentChangeType.added, 'ana')]));
    expect(friendIds(), ['ana']);

    await service.loadCachedFriends();
    await service.refreshPresence();
    expect(friendIds(), ['ana']);
    expect(rtdb.writes.single.$1, 'users/me/friends');
    expect(rtdb.writes.single.$2, {'ana': true});
    final rows = await db.select(db.friendsTable).get();
    expect(rows.map((row) => row.friendUserId), ['ana']);
  });

  test('cached friends never write the presence mirror', () async {
    await service.loadCachedFriends();
    service.ensureListening();
    await service.refreshPresence();
    await emit(SyncSnapshot(const [], docs: 0, fromCache: true));
    expect(friendIds(), ['ana', 'bob'], reason: 'offline keeps the list');
    await emit(SyncSnapshot(
      [
        SyncChange(DocumentChangeType.added, 'ana'),
        SyncChange(DocumentChangeType.added, 'bob'),
      ],
      docs: 2,
      fromCache: true,
    ));
    await service.refreshPresence();
    expect(rtdb.writes, isEmpty);

    // The server confirms the list: bob is gone.
    await emit(SyncSnapshot([SyncChange(DocumentChangeType.removed, 'bob')]));
    expect(rtdb.writes.single.$1, 'users/me/friends');
    expect(rtdb.writes.single.$2, {'ana': true});
  });

  test('an empty list the server confirms after a restart clears friends',
      () async {
    service.ensureListening();
    await emit(SyncSnapshot([SyncChange(DocumentChangeType.added, 'ana')]));
    expect(friendIds(), ['ana']);

    service.stopListening();
    unawaited(firestore.friends.close());
    firestore.friends = StreamController();
    service.ensureListening();
    await emit(SyncSnapshot(const [], docs: 0));
    expect(friendIds(), isEmpty);
  });

  test('a large stale cache is pruned, but only for this account', () async {
    await db.batch((batch) => batch.insertAll(db.friendsTable, [
          for (var i = 0; i < 1200; i++) _cached('old$i', 'me'),
          _cached('theirs', 'someone-else'),
        ]));
    service.ensureListening();
    await emit(SyncSnapshot([SyncChange(DocumentChangeType.added, 'ana')]));
    final rows = await db.select(db.friendsTable).get();
    expect(rows.map((row) => row.friendUserId),
        unorderedEquals(['ana', 'theirs']));
  });

  test('friend requests an older build cached as text are encrypted', () async {
    const key = 'zap_friend_reqs_in_me';
    await GetStorage().write(key, [
      {'id': 'cy', 'fromUserId': 'cy', 'fromEmail': 'cy@example.com'},
    ]);
    await service.loadCachedFriends();
    await Future<void>.delayed(Duration.zero);
    expect(service.incomingRequests.single.id, 'cy');
    expect(GetStorage().read<dynamic>(key), isA<String>());
  });

  test('a slow visibility read never overrides a newer one', () async {
    final device = _Device(rtdb);
    Zap.put<DeviceService>(device);
    firestore.documents['users/me'] = {'shareOnlineStatus': true};
    final gate = firestore.readGate = Completer<void>();
    expect(
        await service.refreshOnlineStatusSharing(
            timeout: const Duration(milliseconds: 1)),
        isFalse);

    // Meanwhile the user went hidden on another device.
    firestore
      ..readGate = null
      ..documents['users/me'] = {'shareOnlineStatus': false};
    expect(await service.refreshOnlineStatusSharing(), isTrue);
    expect(device.shareOnlineStatus.value, isFalse);

    gate.complete();
    await Future<void>.delayed(Duration.zero);
    expect(device.shareOnlineStatus.value, isFalse);
    expect(device.publishesPresence, isFalse);
  });

  test('a slow visibility answer still counts when nothing replaced it',
      () async {
    final device = _Device(rtdb);
    Zap.put<DeviceService>(device);
    firestore.documents['users/me'] = {'shareOnlineStatus': true};
    final gate = firestore.readGate = Completer<void>();
    await service.refreshOnlineStatusSharing(
        timeout: const Duration(milliseconds: 1));
    expect(device.publishesPresence, isFalse);
    gate.complete();
    await Future<void>.delayed(Duration.zero);
    expect(device.publishesPresence, isTrue);
  });

  test('preferences that cannot be read throw instead of reading as public',
      () async {
    firestore.offline = true;
    await expectLater(service.loadDiscoveryPreferences(), throwsStateError);
    firestore
      ..offline = false
      ..documents['users/me'] = {'shareOnlineStatus': false};
    expect((await service.loadDiscoveryPreferences()).shareOnlineStatus,
        isFalse);
    expect(service.cachedDiscoveryPreferences()!.shareOnlineStatus, isFalse);
  });
}

FriendsTableCompanion _cached(String id, String userId) => Friend(
      id: id,
      userId: userId,
      friendUserId: id,
      friendEmail: '$id@example.com',
      friendDisplayName: id,
      addedAt: DateTime(2026),
    ).toDriftCompanion();

class _Device extends DeviceService {
  _Device(SyncDatabase db)
      : super(db: db, auth: SyncAuth(), storage: GetStorage());
  @override
  void onInit() {}
}

/// Stands in for the keystore-backed cipher.
class _PlainCipher extends SensitiveDataCipherService {
  @override
  Future<SensitiveDataCipherResult> encryptString(String value) async =>
      SensitiveDataCipherResult.success(value);
  @override
  Future<String> decryptString(String value) async => value;
}
