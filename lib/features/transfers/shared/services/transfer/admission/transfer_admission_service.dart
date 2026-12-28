import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/state/zap.dart';

enum TransferAdmissionDecisionKind {
  autoAccept,
  notifyForClaim,
  reject,
}

class TransferAdmissionDecision {
  const TransferAdmissionDecision._(this.kind, this.reason);

  final TransferAdmissionDecisionKind kind;
  final String reason;

  bool get shouldAutoAccept => kind == TransferAdmissionDecisionKind.autoAccept;
  bool get shouldNotifyForClaim =>
      kind == TransferAdmissionDecisionKind.notifyForClaim;
  bool get shouldReject => kind == TransferAdmissionDecisionKind.reject;

  static const sameAccount = TransferAdmissionDecision._(
    TransferAdmissionDecisionKind.autoAccept,
    'same_account_selected_device',
  );

  static const trustedFriend = TransferAdmissionDecision._(
    TransferAdmissionDecisionKind.autoAccept,
    'trusted_friend_auto_accept',
  );

  static const friendClaim = TransferAdmissionDecision._(
    TransferAdmissionDecisionKind.notifyForClaim,
    'friend_requires_claim',
  );

  static const unauthorized = TransferAdmissionDecision._(
    TransferAdmissionDecisionKind.reject,
    'unauthorized_sender',
  );

  static const wrongTargetDevice = TransferAdmissionDecision._(
    TransferAdmissionDecisionKind.reject,
    'wrong_target_device',
  );
}

class TransferAdmissionService extends AppResource {
  TransferAdmissionService({
    AuthService? authService,
    ReceivePreferencesService? receivePreferences,
    FriendsService? friendsService,
  })  : _authService = authService ??
            (Zap.isRegistered<AuthService>() ? Zap.find<AuthService>() : null),
        _receivePreferences = receivePreferences ??
            (Zap.isRegistered<ReceivePreferencesService>()
                ? Zap.find<ReceivePreferencesService>()
                : null),
        _friendsService = friendsService ??
            (Zap.isRegistered<FriendsService>()
                ? Zap.find<FriendsService>()
                : null);

  final AuthService? _authService;
  final ReceivePreferencesService? _receivePreferences;
  final FriendsService? _friendsService;

  static TransferAdmissionService resolve() {
    if (Zap.isRegistered<TransferAdmissionService>()) {
      return Zap.find<TransferAdmissionService>();
    }
    return TransferAdmissionService();
  }

  TransferAdmissionDecision evaluateIncoming({
    required String? senderUid,
    String? recipientUid,
    String? targetDeviceId,
    String? currentDeviceId,
    bool allowFriendClaim = false,
    bool allowTrustedFriendAutoAccept = false,
  }) {
    final myUid = recipientUid ?? _authService?.currentUserId;
    final normalizedSender = _normalize(senderUid);
    final normalizedRecipient = _normalize(myUid);
    if (normalizedSender == null || normalizedRecipient == null) {
      return TransferAdmissionDecision.unauthorized;
    }

    final normalizedTargetDevice = _normalize(targetDeviceId);
    final normalizedCurrentDevice = _normalize(currentDeviceId);
    final hasTargetDevice = normalizedTargetDevice != null;
    final isTargetedToThisDevice = !hasTargetDevice ||
        normalizedCurrentDevice != null &&
            normalizedTargetDevice == normalizedCurrentDevice;

    if (normalizedSender == normalizedRecipient) {
      return isTargetedToThisDevice
          ? TransferAdmissionDecision.sameAccount
          : TransferAdmissionDecision.wrongTargetDevice;
    }

    if (!_isAcceptedFriend(normalizedSender)) {
      return TransferAdmissionDecision.unauthorized;
    }

    final receivePreferences = _receivePreferences;
    if (allowTrustedFriendAutoAccept &&
        receivePreferences != null &&
        receivePreferences.shouldAutoAcceptFriend(normalizedSender)) {
      return TransferAdmissionDecision.trustedFriend;
    }

    if (allowFriendClaim) {
      return TransferAdmissionDecision.friendClaim;
    }

    return TransferAdmissionDecision.unauthorized;
  }

  /// What this account calls the friend [uid], or null when it is not one.
  String? friendName(String uid) {
    final wanted = _normalize(uid);
    for (final friend in _friendsService?.friends ?? const <Friend>[]) {
      if (friend.friendUserId == wanted) return friend.friendDisplayName;
    }
    return null;
  }

  bool _isAcceptedFriend(String uid) {
    final friendsService = _friendsService;
    if (friendsService == null) return false;
    return friendsService.friends.any((friend) => friend.friendUserId == uid);
  }

  String? _normalize(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
