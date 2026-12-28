import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_friend_approval.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_request_guard.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';

void main() {
  TransferRequest request({
    String status = 'accepted',
    List<String>? acceptedIds = const ['a', 'b'],
    bool batch = true,
  }) =>
      TransferRequest.fromMap('r1', {
        'status': status,
        'senderId': 'alice',
        'acceptedDeviceId': 'laptop',
        'fileName': 'photo.jpg',
        'fileSize': 10,
        'senderTransferId': 'a',
        if (acceptedIds != null) 'acceptedSenderTransferIds': acceptedIds,
        if (batch)
          'files': [
            {
              'fileName': 'photo.jpg',
              'fileSize': 10,
              'senderTransferId': 'a',
              'relativePath': 'trip/photo.jpg',
            },
            {'fileName': 'b.txt', 'fileSize': 2, 'senderTransferId': 'b'},
            {'fileName': 'c.txt', 'fileSize': 3, 'senderTransferId': 'c'},
          ],
      });

  List<NearbyOfferedFile> approved(TransferRequest request,
          {String sender = 'alice', String device = 'laptop'}) =>
      approvedFriendFiles(request, senderUid: sender, deviceId: device);

  NearbyOfferedFile offer({
    String id = 'a',
    String name = 'photo.jpg',
    int size = 10,
    String? path = 'trip/photo.jpg',
  }) =>
      NearbyOfferedFile(
          transferId: id, fileName: name, size: size, relativePath: path);

  test('only the files the user picked count as approved', () {
    expect(approved(request()).map((file) => file.transferId), ['a', 'b']);
    expect(approved(request(batch: false)).single.fileName, 'photo.jpg');
  });

  test('a batch without a recorded choice approves nothing', () {
    expect(approved(request(acceptedIds: const [])), isEmpty);
    expect(approved(request(acceptedIds: null)), isEmpty);
  });

  test('another sender, device or an unaccepted request approves nothing', () {
    expect(approved(request(), sender: 'mallory'), isEmpty);
    expect(approved(request(), device: 'phone'), isEmpty);
    expect(approved(request(status: 'pending')), isEmpty);
  });

  test('an offer must match by id, name, path and size', () {
    final files = approved(request());
    expect(matchesFriendApproval([offer()], files), isTrue);
    expect(matchesFriendApproval([], files), isFalse);
    expect(matchesFriendApproval([offer(id: 'b')], files), isFalse);
    expect(matchesFriendApproval([offer(size: 11)], files), isFalse);
    expect(matchesFriendApproval([offer(path: 'other/photo.jpg')], files),
        isFalse);
    // Only folders come from the path, so this still saves as trip/photo.jpg.
    expect(matchesFriendApproval([offer(path: 'trip/setup.exe')], files),
        isTrue);
    expect(matchesFriendApproval([offer(), offer(id: 'c')], files), isFalse);
  });

  test('a single file sent with its name as path matches', () {
    final files = approved(request(batch: false));
    expect(matchesFriendApproval([offer(path: 'photo.jpg')], files), isTrue);
    expect(matchesFriendApproval([offer(name: 'x.exe', path: null)], files),
        isFalse);
  });

  group('used ids', () {
    var now = DateTime(2030);
    setUp(() => now = DateTime(2030));

    test('an id is good once, also after a restart', () {
      final used = NearbyUsedIds(clock: () => now);
      expect(used.addAll(['a', 'b']), isTrue);
      expect(used.addAll(['c', 'a']), isFalse);
      expect(used.contains('c'), isFalse);
      final restored =
          NearbyUsedIds.fromJson(used.toJson(), clock: () => now);
      expect(restored.addAll(['b']), isFalse);
      now = now.add(const Duration(hours: 25));
      expect(restored.contains('b'), isFalse);
    });

    test('malformed storage is ignored', () {
      expect(NearbyUsedIds.fromJson('x').contains('x'), isFalse);
      expect(NearbyUsedIds.fromJson({'x': 'soon'}).contains('x'), isFalse);
    });

    test('many later ids never push out one that has not expired', () {
      final used = NearbyUsedIds(clock: () => now);
      used.addAll(['first']);
      for (var i = 0; i < 2000; i++) {
        used.addAll(['later$i']);
      }
      expect(used.addAll(['first']), isFalse);
      now = now.add(const Duration(hours: 25));
      expect(used.addAll(['first']), isTrue);
      expect(used.toJson().keys, ['first']);
    });
  });

  test('offers with bad sizes or ids are not valid', () {
    bool valid(List<({String id, int size})> files) =>
        areNearbyOfferFilesValid(files);
    expect(valid([(id: 'a', size: 0), (id: 'b', size: 5)]), isTrue);
    expect(valid([]), isFalse);
    expect(valid([(id: 'a', size: -1)]), isFalse);
    expect(valid([(id: '', size: 1)]), isFalse);
    expect(valid([(id: 'a', size: 1), (id: 'a', size: 1)]), isFalse);
    expect(valid([(id: 'a', size: maxNearbyFileBytes + 1)]), isFalse);
    expect(valid([(id: 'a', size: maxNearbyFileBytes), (id: 'b', size: 1)]),
        isFalse);
    expect(valid([(id: 'a' * maxNearbyTransferIdLength, size: 1)]), isTrue);
    expect(valid([(id: 'a' * (maxNearbyTransferIdLength + 1), size: 1)]),
        isFalse);
  });
}
