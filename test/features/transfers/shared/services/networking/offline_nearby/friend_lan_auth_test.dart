import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';

void main() {
  TransferSessionRecord record({
    String senderUid = 'alice',
    String recipientDeviceId = 'laptop',
    int expiresAt = 2000,
  }) => TransferSessionRecord(
        senderUid: senderUid,
        recipientUid: 'bob',
        recipientDeviceId: recipientDeviceId,
        senderDeviceId: 'phone',
        createdAt: 100,
        expiresAt: expiresAt,
        status: TransferProgressStatus.pending,
        authorizationMode: TransferAuthorizationMode.friends,
      );

  bool valid(TransferSessionRecord session) => isAuthorizedFriendLanSession(
        session,
        senderUid: 'alice',
        senderDeviceId: 'phone',
        recipientUid: 'bob',
        recipientDeviceId: 'laptop',
        nowMs: 1000,
      );

  test('accepts the intended friend and device', () {
    expect(valid(record()), isTrue);
  });

  test('rejects claimed sender, wrong device, and expired session', () {
    expect(valid(record(senderUid: 'mallory')), isFalse);
    expect(valid(record(recipientDeviceId: 'other')), isFalse);
    expect(valid(record(expiresAt: 999)), isFalse);
  });
}
