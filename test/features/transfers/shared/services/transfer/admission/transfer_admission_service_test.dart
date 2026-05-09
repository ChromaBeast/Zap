import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/admission/transfer_admission_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/state/app_runtime.dart';

import '../../../../../../shared/get_storage_test_support.dart';

void main() {
  late GetStorage storage;

  setUp(() async {
    Zap.reset();
    Zap.testMode = true;
    storage = await initTestStorage('transfer_admission_service_test');
  });

  tearDown(() {
    Zap.reset();
  });

  test('auto-accepts same-account transfers targeted to this device', () {
    final service = TransferAdmissionService();

    final decision = service.evaluateIncoming(
      senderUid: 'user-1',
      recipientUid: 'user-1',
      targetDeviceId: 'phone',
      currentDeviceId: 'phone',
    );

    expect(decision.kind, TransferAdmissionDecisionKind.autoAccept);
    expect(decision.reason, 'same_account_selected_device');
  });

  test('rejects same-account transfers targeted to another device', () {
    final service = TransferAdmissionService();

    final decision = service.evaluateIncoming(
      senderUid: 'user-1',
      recipientUid: 'user-1',
      targetDeviceId: 'tablet',
      currentDeviceId: 'phone',
    );

    expect(decision.kind, TransferAdmissionDecisionKind.reject);
    expect(decision.reason, 'wrong_target_device');
  });

  test('routes friend transfers to claimable notification by default', () {
    final service = TransferAdmissionService(
      friendsService: _FakeFriendsService(['friend-1']),
    );

    final decision = service.evaluateIncoming(
      senderUid: 'friend-1',
      recipientUid: 'user-1',
      allowFriendClaim: true,
    );

    expect(decision.kind, TransferAdmissionDecisionKind.notifyForClaim);
  });

  test('auto-accepts trusted friends only when explicit preference is enabled',
      () {
    final preferences = ReceivePreferencesService(storage: storage)
      ..updateDefaults(silentReceiveTrusted: true)
      ..setFriendAutoAccept('friend-1', true);
    final service = TransferAdmissionService(
      receivePreferences: preferences,
      friendsService: _FakeFriendsService(['friend-1']),
    );

    final decision = service.evaluateIncoming(
      senderUid: 'friend-1',
      recipientUid: 'user-1',
      allowFriendClaim: true,
      allowTrustedFriendAutoAccept: true,
    );

    expect(decision.kind, TransferAdmissionDecisionKind.autoAccept);
    expect(decision.reason, 'trusted_friend_auto_accept');
  });

  test('rejects unknown senders', () {
    final service = TransferAdmissionService(
      friendsService: _FakeFriendsService(['friend-1']),
    );

    final decision = service.evaluateIncoming(
      senderUid: 'stranger',
      recipientUid: 'user-1',
      allowFriendClaim: true,
    );

    expect(decision.kind, TransferAdmissionDecisionKind.reject);
    expect(decision.reason, 'unauthorized_sender');
  });
}

class _FakeFriendsService extends Fake implements FriendsService {
  _FakeFriendsService(List<String> friendIds)
      : _friends = friendIds
            .map(
              (id) => Friend(
                id: id,
                userId: 'user-1',
                friendUserId: id,
                friendEmail: '$id@example.com',
                friendDisplayName: id,
                addedAt: DateTime(2026),
              ),
            )
            .toList(growable: false)
            .signal;

  final AppSignalList<Friend> _friends;

  @override
  AppSignalList<Friend> get friends => _friends;
}
