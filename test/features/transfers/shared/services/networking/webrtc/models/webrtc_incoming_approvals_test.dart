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

  test('approvals expire and can be cleared', () {
    now = now.add(WebRTCIncomingApprovals.lifetime);
    expect(take(), isFalse);
    approvals.approve(const [ApprovedIncomingFile(fileName: 'x', size: 1)]);
    approvals.clear();
    expect(approvals.isEmpty, isTrue);
  });
}
