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

class FriendSearchResult {
  const FriendSearchResult({
    required this.kind,
    required this.email,
    this.userId,
    this.displayName = '',
    this.identifier = '',
    this.matchedBy = '',
    this.canRequest = false,
    this.canInvite = true,
    this.acceptsInvites = true,
    this.relationship = FriendRelationshipState.eligible,
    this.lookupToken,
  });

  final FriendSearchKind kind;
  final String email;
  final String? userId;
  final String displayName;

  /// The identifier safe to show for this match, chosen by the server based
  /// on the matched field's visibility.
  final String identifier;
  final String matchedBy;
  final bool canRequest;
  final bool canInvite;
  final bool acceptsInvites;
  final FriendRelationshipState relationship;
  final String? lookupToken;

  String get primaryLabel {
    final trimmedDisplay = displayName.trim();
    if (trimmedDisplay.isNotEmpty) return trimmedDisplay;
    return identifier.trim().isNotEmpty ? identifier.trim() : email.trim();
  }

  String get matchingIdentifier =>
      identifier.trim().isNotEmpty ? identifier.trim() : email.trim();

  bool get isSelf => relationship == FriendRelationshipState.self;
  bool get isFriend => relationship == FriendRelationshipState.friend;
  bool get hasOutgoingRequest =>
      relationship == FriendRelationshipState.outgoingRequest;
  bool get hasIncomingRequest =>
      relationship == FriendRelationshipState.incomingRequest;

  bool get canSendRequest {
    if (kind == FriendSearchKind.invite) return false;
    if (isSelf || isFriend || hasOutgoingRequest || hasIncomingRequest) {
      return false;
    }
    return canRequest && acceptsInvites;
  }

  FriendSearchResult copyWith({
    FriendSearchKind? kind,
    String? email,
    String? userId,
    String? displayName,
    String? identifier,
    String? matchedBy,
    bool? canRequest,
    bool? canInvite,
    bool? acceptsInvites,
    FriendRelationshipState? relationship,
    String? lookupToken,
  }) {
    return FriendSearchResult(
      kind: kind ?? this.kind,
      email: email ?? this.email,
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      identifier: identifier ?? this.identifier,
      matchedBy: matchedBy ?? this.matchedBy,
      canRequest: canRequest ?? this.canRequest,
      canInvite: canInvite ?? this.canInvite,
      acceptsInvites: acceptsInvites ?? this.acceptsInvites,
      relationship: relationship ?? this.relationship,
      lookupToken: lookupToken ?? this.lookupToken,
    );
  }

  factory FriendSearchResult.fromCallable(Map data) {
    final kindRaw =
        (data['status'] ?? data['kind'])?.toString().trim().toLowerCase();
    final relationshipRaw =
        data['relationship']?.toString().trim().toLowerCase();

    FriendRelationshipState relationship;
    switch (relationshipRaw) {
      case 'self':
        relationship = FriendRelationshipState.self;
        break;
      case 'friend':
        relationship = FriendRelationshipState.friend;
        break;
      case 'outgoing_request':
      case 'outgoingrequest':
      case 'outgoing':
        relationship = FriendRelationshipState.outgoingRequest;
        break;
      case 'incoming_request':
      case 'incomingrequest':
      case 'incoming':
        relationship = FriendRelationshipState.incomingRequest;
        break;
      default:
        relationship = FriendRelationshipState.eligible;
    }

    return FriendSearchResult(
      kind: kindRaw == 'invite'
          ? FriendSearchKind.invite
          : FriendSearchKind.found,
      email: (data['email'] ?? '').toString(),
      userId: (data['userId'] ?? data['uid'])?.toString(),
      displayName: (data['displayName'] ?? '').toString(),
      identifier: (data['identifier'] ?? data['email'] ?? '').toString(),
      matchedBy: (data['matchedBy'] ?? '').toString(),
      canRequest: data['canRequest'] as bool? ?? true,
      canInvite: data['canInvite'] as bool? ?? true,
      acceptsInvites: data['acceptsInvites'] as bool? ?? true,
      relationship: relationship,
      lookupToken: data['lookupToken']?.toString(),
    );
  }
}
