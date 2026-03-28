import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';

import '../../../../../../shared/get_storage_test_support.dart';

void main() {
  late GetStorage storage;
  late ReceivePreferencesService service;

  setUpAll(() async {
    storage = await initTestStorage('receive_preferences_service_test');
  });

  setUp(() async {
    await storage.erase();
    service = ReceivePreferencesService(storage: storage);
  });

  test('persists receive defaults without leaking friend auto-accept', () {
    service.updateDefaults(
      destinationDirectory: '/downloads/unishare',
      duplicatePolicy: DuplicateNamePolicy.skip,
      autoOpenOnReceive: true,
      autoAcceptSameAccount: true,
      silentReceiveTrusted: true,
    );

    expect(service.defaultDirectory, '/downloads/unishare');
    expect(service.lastDirectory, '/downloads/unishare');
    expect(service.duplicatePolicy, DuplicateNamePolicy.skip);
    expect(service.autoOpenOnReceive, isTrue);
    expect(service.autoAcceptSameAccount, isTrue);
    expect(service.silentReceiveTrusted, isTrue);

    expect(service.shouldAutoAcceptFriend('friend-1'), isFalse);

    service.setFriendAutoAccept('friend-1', true);

    expect(service.isFriendTrusted('friend-1'), isTrue);
    expect(service.shouldAutoAcceptFriend('friend-1'), isTrue);

    service.setFriendAutoAccept('friend-1', false);

    expect(service.isFriendTrusted('friend-1'), isFalse);
    expect(service.shouldAutoAcceptFriend('friend-1'), isFalse);
  });

  test('tracks pending receive plans and completes them one transfer at a time',
      () {
    service.setPendingPlan(
      PendingReceivePlan(
        destinationDirectory: '/downloads/unishare',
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
    expect(service.defaultDirectory, '/downloads/unishare');
  });
}
