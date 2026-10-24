part of 'remote_share_direct_transfer_batch_test.dart';

void _registerRecipientDeviceTests(
  RemoteShareWorkflow Function() controller,
  _ScriptedDirectTransferService Function() direct,
  Future<ShareableFile> Function(String) makeFile,
  DeviceModel Function() device,
) {
  Friend friend(String ownerUid) => Friend(
        id: 'friend-1',
        userId: ownerUid,
        friendUserId: 'friend-1',
        friendEmail: 'friend@example.com',
        friendDisplayName: 'Friend',
        addedAt: DateTime.now(),
      );

  test('targeted friend workflow binds both devices and relay preference',
      () async {
    final files = [await makeFile('friend.txt')];
    for (final deviceId in ['friend-phone', 'friend-laptop']) {
      await controller().sendFilesToFriendDeviceBatch(
        files,
        friend('sender-1'),
        recipientDeviceId: deviceId,
        forceRelay: true,
      );
    }
    expect(direct().targets.map((t) => (t.recipientUid, t.recipientDeviceId)),
        [('friend-1', 'friend-phone'), ('friend-1', 'friend-laptop')]);
    expect(direct().targets.map((t) => t.preference),
        everyElement(DirectTransferPreference.preferRelay));
    expect(
        direct().targets.map((t) => t.friendRequestId), everyElement(isNull));
  });

  test('targeted friend workflow rejects a friendship from another account',
      () async {
    await expectLater(
        controller().sendFilesToFriendDeviceBatch(
          [await makeFile('stale-friend.txt')],
          friend('another-account'),
          recipientDeviceId: 'friend-phone',
        ),
        throwsStateError);
    expect(direct().targets, isEmpty);
  });

  test('empty batch is a no-op', () async {
    await controller().sendFilesToDeviceBatch(const [], device());
    expect(controller().activeRemoteTransfers, isEmpty);
    expect(direct().connectCount, 0);
  });
}
