import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_incoming_approvals.dart';

void main() {
  var now = DateTime(2026, 12, 4, 12);
  late WebRTCIncomingApprovals approvals;

  setUp(() {
    now = DateTime(2026, 12, 4, 12);
    approvals = WebRTCIncomingApprovals(clock: () => now);
    approvals.approve(const [
      ApprovedIncomingFile(fileName: 'photo.jpg', size: 10, transferId: 't1'),
    ], senderUid: 'friend');
  });

  bool take({
    String? sender = 'friend',
    String? id = 't1',
    String name = 'photo.jpg',
    int size = 10,
  }) =>
      approvals.take(
          senderUid: sender, transferId: id, fileName: name, size: size);

  test('the approved file from the approved sender goes through once', () {
    expect(take(), isTrue);
    expect(take(), isFalse);
    expect(approvals.isEmpty, isTrue);
  });

  test('another sender, id, name or size is not approved', () {
    expect(take(sender: 'stranger'), isFalse);
    expect(take(sender: null), isFalse);
    expect(take(id: 't2'), isFalse);
    expect(take(name: 'other.jpg'), isFalse);
    expect(take(size: 11), isFalse);
    expect(take(), isTrue);
  });

  test('names are compared the way the receiver saves them', () {
    approvals
        .approve(const [ApprovedIncomingFile(fileName: 'a/b.txt', size: 1)]);
    expect(take(id: null, name: 'a/b.txt', size: 1), isTrue);
  });

  test('an approval without an id still needs the name and size', () {
    approvals
        .approve(const [ApprovedIncomingFile(fileName: 'doc.pdf', size: 5)]);
    expect(take(id: 'any', name: 'doc.pdf', size: 6), isFalse);
    expect(take(id: 'any', name: 'doc.pdf', size: 5), isTrue);
  });

  test('approvals expire', () {
    now = now.add(WebRTCIncomingApprovals.lifetime);
    expect(take(), isFalse);
    expect(approvals.isEmpty, isTrue);
  });

  test('a cancelled transfer has to be approved again', () {
    approvals.revokeTransfer('other');
    approvals.revokeFromSender('t1', senderUid: 'stranger');
    approvals.revokeFromSender('t1', senderUid: null);
    expect(approvals.covers(senderUid: 'friend', transferId: 't1'), isTrue);
    expect(approvals.covers(senderUid: 'stranger', transferId: 't1'), isFalse);
    approvals.revokeTransfer('t1');
    expect(take(), isFalse);
  });

  test('a sender can cancel an approval that names no sender', () {
    approvals.approve(const [
      ApprovedIncomingFile(fileName: 'b.txt', size: 2, transferId: 't2'),
    ]);
    approvals.revokeFromSender('t2', senderUid: 'friend');
    expect(take(id: 't2', name: 'b.txt', size: 2), isFalse);
    expect(take(), isTrue);
  });

  test('cancelling the row withdraws an approval without a sender id', () {
    approvals.approve(const [
      ApprovedIncomingFile(fileName: 'b.txt', size: 2, rowId: 'recv_r_0'),
    ], senderUid: 'friend');
    approvals.revokeTransfer('recv_r_0');
    expect(take(id: 'any', name: 'b.txt', size: 2), isFalse);
  });

  test('a failed accept takes back only its own files', () {
    const second = [ApprovedIncomingFile(fileName: 'b.txt', size: 2)];
    approvals.approve(second, senderUid: 'friend');
    approvals.revoke(second, senderUid: 'friend');
    expect(take(id: null, name: 'b.txt', size: 2), isFalse);
    expect(approvals.hasSender('friend'), isTrue);
    expect(take(), isTrue);
    expect(approvals.hasSender('friend'), isFalse);
  });
}
