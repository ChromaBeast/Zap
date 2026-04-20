import 'package:zap/features/friends/models/friend_discovery_visibility.dart';

enum FriendSearchKind {
  found,
  invite,
}

enum FriendRelationshipState {
  self,
  friend,
  outgoingRequest,
  incomingRequest,
  eligible,
}

FriendRelationshipState friendRelationshipStateFromValue(String? value) {
  switch (value) {
    case 'self':
      return FriendRelationshipState.self;
    case 'friend':
      return FriendRelationshipState.friend;
    case 'outgoing':
      return FriendRelationshipState.outgoingRequest;
    case 'incoming':
      return FriendRelationshipState.incomingRequest;
    case 'eligible':
    default:
      return FriendRelationshipState.eligible;
  }
}

class FriendSearchResult {
  const FriendSearchResult({
    required this.kind,
    required this.email,
    this.userId,
    this.lookupToken,
    this.displayName = '',
    this.canInvite = true,
    this.canRequest = false,
    this.acceptsInvites = true,
    this.visibility = FriendDiscoveryVisibility.discoverableByExactEmail,
    this.relationship = FriendRelationshipState.eligible,
  });

  final FriendSearchKind kind;
  final String email;
  final String? userId;
  final String? lookupToken;
  final String displayName;
  final bool canInvite;
  final bool canRequest;
  final bool acceptsInvites;
  final FriendDiscoveryVisibility visibility;
  final FriendRelationshipState relationship;

  factory FriendSearchResult.fromCallable(Map<dynamic, dynamic> data) {
    final status = (data['status'] as String?)?.trim() ?? 'invite';
    if (status == 'invite') {
      return FriendSearchResult(
        kind: FriendSearchKind.invite,
        email: (data['email'] as String?)?.trim() ?? '',
        canInvite: data['canInvite'] as bool? ?? true,
        canRequest: data['canRequest'] as bool? ?? false,
      );
    }

    final canRequest = data['canRequest'] as bool? ?? false;
    return FriendSearchResult(
      kind: FriendSearchKind.found,
      email: (data['email'] as String?)?.trim() ?? '',
      userId: (data['uid'] as String?)?.trim(),
      lookupToken: (data['lookupToken'] as String?)?.trim(),
      displayName: (data['displayName'] as String?)?.trim() ?? '',
      canInvite: data['canInvite'] as bool? ?? true,
      canRequest: canRequest,
      acceptsInvites: data['acceptsInvites'] as bool? ?? true,
      visibility: friendDiscoveryVisibilityFromFirestore(
        data['visibility'] as String?,
      ),
      relationship: friendRelationshipStateFromValue(
        data['relationship'] as String?,
      ),
    );
  }

  String get primaryLabel {
    final trimmedName = displayName.trim();
    if (trimmedName.isNotEmpty) {
      return trimmedName;
    }
    return email;
  }

  bool get isSelf => relationship == FriendRelationshipState.self;
  bool get isFriend => relationship == FriendRelationshipState.friend;
  bool get hasOutgoingRequest =>
      relationship == FriendRelationshipState.outgoingRequest;
  bool get hasIncomingRequest =>
      relationship == FriendRelationshipState.incomingRequest;

  bool get canSendRequest =>
      kind == FriendSearchKind.found &&
      canRequest &&
      !isSelf &&
      !isFriend &&
      !hasOutgoingRequest &&
      !hasIncomingRequest &&
      acceptsInvites &&
      ((lookupToken?.isNotEmpty ?? false) || (userId?.isNotEmpty ?? false));

  FriendSearchResult copyWith({
    FriendSearchKind? kind,
    String? email,
    String? userId,
    String? lookupToken,
    String? displayName,
    bool? canInvite,
    bool? canRequest,
    bool? acceptsInvites,
    FriendDiscoveryVisibility? visibility,
    FriendRelationshipState? relationship,
  }) {
    return FriendSearchResult(
      kind: kind ?? this.kind,
      email: email ?? this.email,
      userId: userId ?? this.userId,
      lookupToken: lookupToken ?? this.lookupToken,
      displayName: displayName ?? this.displayName,
      canInvite: canInvite ?? this.canInvite,
      canRequest: canRequest ?? this.canRequest,
      acceptsInvites: acceptsInvites ?? this.acceptsInvites,
      visibility: visibility ?? this.visibility,
      relationship: relationship ?? this.relationship,
    );
  }
}
