import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/background/background_transfer_runner.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_payload.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/background/background_transfer_job_store.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';

TransferRequest _request(List<(String, int)> files) =>
    TransferRequest.fromMap('request-1', {
      'status': 'pending',
      'senderId': 'sender',
      'fileName': files.first.$1,
      'fileSize': files.first.$2,
      'files': [
        for (final (name, size) in files) {'fileName': name, 'fileSize': size},
      ],
    });

BackgroundAcceptJob _job({
  String senderId = 'sender',
  int? fileCount,
  int? totalSize,
}) =>
    BackgroundAcceptJob(
      requestId: 'request-1',
      senderId: senderId,
      filename: 'photo.jpg',
      timestampMs: 0,
      fileCount: fileCount,
      totalSize: totalSize,
    );

void main() {
  test('Accept covers only the one file the notification named', () {
    const shown = TransferRequestNotificationPayload(
        senderName: 'Ana', filename: 'photo.jpg');
    bool covers(List<(String, int)> files) =>
        notificationShowsWholeRequest(shown, _request(files));

    expect(covers([('photo.jpg', 1)]), isTrue);
    expect(covers([('other.jpg', 1)]), isFalse);
    expect(covers([('photo.jpg', 1), ('setup.exe', 1)]), isFalse);
  });

  test('a background accept refuses risky, oversized or changed offers', () {
    final photos = _request([('photo.jpg', 10), ('b.jpg', 5)]);
    expect(canAcceptInBackground(_job(), photos), isTrue);
    expect(
        canAcceptInBackground(_job(fileCount: 2, totalSize: 15), photos),
        isTrue);
    expect(canAcceptInBackground(_job(fileCount: 1), photos), isFalse);
    expect(canAcceptInBackground(_job(totalSize: 10), photos), isFalse);
    expect(canAcceptInBackground(_job(senderId: 'other'), photos), isFalse);
    expect(canAcceptInBackground(_job(), _request([('photo.jpg', 1)])), isTrue);
    // Safe, but not the file the notification named.
    expect(
        canAcceptInBackground(_job(), _request([('other.jpg', 1)])), isFalse);
    expect(
        canAcceptInBackground(
            _job(), _request([('photo.jpg', 1), ('setup.apk', 1)])),
        isFalse);
    expect(canAcceptInBackground(_job(), _request([('photo.jpg', 1 << 31)])),
        isFalse);
  });

  test('a push for another account is dropped', () {
    bool foreign(String? recipient, String? signedIn, {bool pending = false}) =>
        isPushForAnotherAccount(
          recipientUid: recipient,
          signedInUid: signedIn,
          revocationPending: pending,
        );
    expect(foreign('me', 'me'), isFalse);
    expect(foreign('old', 'me'), isTrue);
    expect(foreign('old', null, pending: true), isTrue);
    // No user yet is not proof of a sign-out.
    expect(foreign('me', null), isFalse);
    expect(foreign(null, 'me'), isFalse);
  });

  test('push data with text numbers still parses', () {
    final payload = TransferRequestNotificationPayload.fromMap(
        const {'fileCount': '3', 'totalSize': '2048'});
    expect((payload.fileCount, payload.totalSize), (3, 2048));
  });
}
