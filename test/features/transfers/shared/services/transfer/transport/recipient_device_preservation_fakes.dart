import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/nearby_send_result.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_gateways.dart';
import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/remote_send_workflow_service.dart';
import 'package:zap/shared/models/shareable_file.dart';

import '../../../../../../support/smart_transfer_test_support.dart';

class TargetedRemoteGateway extends FakeRemoteGateway
    implements SmartTransferTargetedRemoteGateway, RemoteSendRuntime {
  final targetedSends = <(String, String, bool)>[];
  int readyCalls = 0;
  @override
  bool get supportsTargetedFriendSend => true;
  @override
  void ensureReady() => readyCalls++;
  @override
  Future<void> sendFilesToFriendDeviceBatch(
    List<ShareableFile> files,
    Friend friend, {
    required String recipientDeviceId,
    bool forceRelay = false,
  }) async {
    targetedSends.add((friend.friendUserId, recipientDeviceId, forceRelay));
  }
}

class RecipientNearbyService extends Fake implements LocalNearbyService {
  NearbySendResult sendResult =
      const NearbySendResult(NearbySendStatus.started);
  LocalNearbyPeer? devicePeer;
  LocalNearbyPeer? userPeer;
  final deviceLookups = <(String, String)>[];
  final userLookups = <String>[];
  final sent = <LocalNearbyPeer>[];
  @override
  Future<LocalNearbyPeer?> waitForDevicePeer({
    required String uid,
    required String deviceId,
    Duration timeout = const Duration(milliseconds: 1500),
  }) async {
    deviceLookups.add((uid, deviceId));
    return devicePeer;
  }

  @override
  Future<LocalNearbyPeer?> waitForUserPeer(String uid,
      {Duration timeout = const Duration(milliseconds: 1500)}) async {
    userLookups.add(uid);
    return userPeer;
  }

  @override
  Future<NearbySendResult> sendFilesToPeerWithResult(
      LocalNearbyPeer peer, List<ShareableFile> files,
      {List<String>? transferIds,
      Duration handshakeTimeout = const Duration(seconds: 4),
      bool silentFailure = false,
      String? friendSessionId,
      String? friendSecret,
      void Function()? onTransferStarted}) async {
    expect(friendSessionId, 'friend-session');
    expect(friendSecret, 'secret');
    sent.add(peer);
    return sendResult;
  }
}

class RecipientSessions extends Fake implements TransferSessionService {
  final recipients = <(String, String)>[];
  final cancelled = <String>[];
  @override
  Future<void> cancelSession(String transferId) async {
    cancelled.add(transferId);
  }

  @override
  Future<TransferSessionCreateResult> createSessionResult({
    required String recipientUid,
    required String recipientDeviceId,
    required String senderDeviceId,
    String? transferId,
    String? friendRequestId,
  }) async {
    recipients.add((recipientUid, recipientDeviceId));
    return TransferSessionCreateResult(
      transferId: 'friend-session',
      sessionRecord: TransferSessionRecord(
        senderUid: 'me',
        recipientUid: recipientUid,
        recipientDeviceId: recipientDeviceId,
        senderDeviceId: senderDeviceId,
        createdAt: 1,
        expiresAt: DateTime(2100).millisecondsSinceEpoch,
        status: TransferProgressStatus.pending,
        authorizationMode: TransferAuthorizationMode.friends,
        lanSecret: 'secret',
      ),
    );
  }
}
