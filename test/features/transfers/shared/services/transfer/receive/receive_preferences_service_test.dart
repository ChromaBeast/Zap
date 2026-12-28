import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';

import '../../../../../../shared/get_storage_test_support.dart';

void main() {
  late GetStorage storage;
  late ReceivePreferencesService service;

  setUp(() async {
    storage = await initTestStorage('receive_preferences_service_test');
    service = ReceivePreferencesService(storage: storage);
  });

  test('persists receive defaults without leaking friend auto-accept', () {
    service.updateDefaults(
      destinationDirectory: '/downloads/Zap',
      duplicatePolicy: DuplicateNamePolicy.skip,
      autoOpenOnReceive: true,
      autoAcceptSameAccount: true,
      silentReceiveTrusted: true,
    );

    expect(service.defaultDirectory, '/downloads/Zap');
    expect(service.lastDirectory, '/downloads/Zap');
    expect(service.duplicatePolicy, DuplicateNamePolicy.skip);
    expect(service.autoOpenOnReceive, isTrue);
    expect(service.autoAcceptSameAccount, isTrue);
    expect(service.silentReceiveTrusted, isTrue);

    // The global flag alone never auto-accepts anyone.
    expect(service.shouldAutoAcceptFriend('friend-1'), isFalse);

    service.setFriendAutoAccept('friend-1', true);

    expect(service.isFriendTrusted('friend-1'), isTrue);
    expect(service.shouldAutoAcceptFriend('friend-1'), isTrue);

    service.setFriendAutoAccept('friend-1', false);

    expect(service.isFriendTrusted('friend-1'), isFalse);
    expect(service.shouldAutoAcceptFriend('friend-1'), isFalse);
  });

  test('quick accept is off by default but keeps an explicit stored value', () {
    expect(service.quickAccept, isFalse);
    service.updateDefaults(quickAccept: true);
    expect(service.quickAccept, isTrue);
  });

  test('per-friend trust auto-accepts without the global flag', () {
    expect(service.silentReceiveTrusted, isFalse);
    service.setFriendAutoAccept('friend-1', true);
    expect(service.shouldAutoAcceptFriend('friend-1'), isTrue);
    expect(service.shouldAutoAcceptFriend('friend-2'), isFalse);
    expect(service.silentReceiveTrusted, isFalse);
  });

  test('migration keeps trusted friends only for users with the global flag',
      () async {
    final legacyOn = await initTestStorage('receive_prefs_migrate_on');
    legacyOn.write('receive.noApprovalDefaults.v1', true);
    legacyOn.write('receive.silentReceiveTrusted', true);
    legacyOn.write('receive.trustedFriendIds', ['f1']);
    expect(ReceivePreferencesService(storage: legacyOn).isFriendTrusted('f1'),
        isTrue);

    final legacyOff = await initTestStorage('receive_prefs_migrate_off');
    legacyOff.write('receive.noApprovalDefaults.v1', true);
    legacyOff.write('receive.silentReceiveTrusted', false);
    legacyOff.write('receive.trustedFriendIds', ['f1']);
    final migrated = ReceivePreferencesService(storage: legacyOff);
    expect(migrated.isFriendTrusted('f1'), isFalse);
    // Runs once: trust granted afterwards survives a restart.
    migrated.setFriendAutoAccept('f1', true);
    expect(ReceivePreferencesService(storage: legacyOff).isFriendTrusted('f1'),
        isTrue);
  });

  test('accepting a second request keeps the first one planned', () {
    PendingReceivePlan plan(String id, {String directory = '/downloads/Zap'}) =>
        PendingReceivePlan(
          destinationDirectory: directory,
          duplicatePolicy: DuplicateNamePolicy.rename,
          files: [
            ReceiveFilePlan(fileName: '$id.jpg', size: 1, transferId: id)
          ],
        );
    List<String?> ids() =>
        service.pendingPlan!.files.map((file) => file.transferId).toList();

    service.addPendingPlan(plan('a'));
    service.addPendingPlan(plan('b'));
    service.addPendingPlan(plan('a'));
    expect(ids(), ['b', 'a']);
    // One plan has one folder, so a different one starts over.
    service.addPendingPlan(plan('c', directory: '/elsewhere'));
    expect(ids(), ['c']);
  });

  test('tracks pending receive plans and completes them one transfer at a time',
      () {
    service.setPendingPlan(
      PendingReceivePlan(
        destinationDirectory: '/downloads/Zap',
        duplicatePolicy: DuplicateNamePolicy.rename,
        files: [
          const ReceiveFilePlan(
            fileName: 'photo.jpg',
            size: 12,
            transferId: 'transfer-a',
          ),
          const ReceiveFilePlan(
            fileName: 'doc.pdf',
            size: 42,
            transferId: 'transfer-b',
          ),
        ],
      ),
    );

    expect(service.pendingPlan, isNotNull);
    expect(service.pendingPlan!.files, hasLength(2));

    service.completeTransfer('transfer-a');

    expect(service.pendingPlan, isNotNull);
    expect(service.pendingPlan!.files, hasLength(1));
    expect(service.pendingPlan!.files.single.transferId, 'transfer-b');

    service.completeTransfer('transfer-b');

    expect(service.pendingPlan, isNull);
    expect(service.defaultDirectory, '/downloads/Zap');
  });
}
