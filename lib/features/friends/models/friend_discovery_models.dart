import 'package:cloud_firestore/cloud_firestore.dart';

enum FriendDiscoveryVisibility {
  discoverableByExactEmail,
  hidden,
}

FriendDiscoveryVisibility friendDiscoveryVisibilityFromFirestore(
  String? value,
) {
  switch (value) {
    case 'hidden':
      return FriendDiscoveryVisibility.hidden;
    case 'discoverable_by_exact_email':
    default:
      return FriendDiscoveryVisibility.discoverableByExactEmail;
  }
}

extension FriendDiscoveryVisibilityX on FriendDiscoveryVisibility {
  String get firestoreValue {
    switch (this) {
      case FriendDiscoveryVisibility.discoverableByExactEmail:
        return 'discoverable_by_exact_email';
      case FriendDiscoveryVisibility.hidden:
        return 'hidden';
    }
  }

  String get label {
    switch (this) {
      case FriendDiscoveryVisibility.discoverableByExactEmail:
        return 'Exact Email';
      case FriendDiscoveryVisibility.hidden:
        return 'Hidden';
    }
  }

  String get description {
    switch (this) {
      case FriendDiscoveryVisibility.discoverableByExactEmail:
        return 'People can only find you when they search for your exact email.';
      case FriendDiscoveryVisibility.hidden:
        return 'Your profile will not appear in Find People email search.';
    }
  }
}

class FriendDiscoveryPreferences {
  const FriendDiscoveryPreferences({
    required this.visibility,
    required this.acceptsInvites,
  });

  final FriendDiscoveryVisibility visibility;
  final bool acceptsInvites;

  factory FriendDiscoveryPreferences.fromFirestore(Map<String, dynamic>? data) {
    return FriendDiscoveryPreferences(
      visibility: friendDiscoveryVisibilityFromFirestore(
        data?['visibility'] as String?,
      ),
      acceptsInvites: data?['acceptsInvites'] as bool? ?? true,
    );
  }

  FriendDiscoveryPreferences copyWith({
    FriendDiscoveryVisibility? visibility,
    bool? acceptsInvites,
  }) {
    return FriendDiscoveryPreferences(
      visibility: visibility ?? this.visibility,
      acceptsInvites: acceptsInvites ?? this.acceptsInvites,
    );
  }
}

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
    this.displayName = '',
    this.acceptsInvites = true,
    this.visibility = FriendDiscoveryVisibility.discoverableByExactEmail,
    this.relationship = FriendRelationshipState.eligible,
  });

  final FriendSearchKind kind;
  final String email;
  final String? userId;
  final String displayName;
  final bool acceptsInvites;
  final FriendDiscoveryVisibility visibility;
  final FriendRelationshipState relationship;

  factory FriendSearchResult.fromCallable(Map<dynamic, dynamic> data) {
    final status = (data['status'] as String?)?.trim() ?? 'invite';
    if (status == 'invite') {
      return FriendSearchResult(
        kind: FriendSearchKind.invite,
        email: (data['email'] as String?)?.trim() ?? '',
      );
    }

    return FriendSearchResult(
      kind: FriendSearchKind.found,
      email: (data['email'] as String?)?.trim() ?? '',
      userId: (data['uid'] as String?)?.trim(),
      displayName: (data['displayName'] as String?)?.trim() ?? '',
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
      !isSelf &&
      !isFriend &&
      !hasOutgoingRequest &&
      !hasIncomingRequest &&
      acceptsInvites &&
      (userId?.isNotEmpty ?? false);

  FriendSearchResult copyWith({
    FriendSearchKind? kind,
    String? email,
    String? userId,
    String? displayName,
    bool? acceptsInvites,
    FriendDiscoveryVisibility? visibility,
    FriendRelationshipState? relationship,
  }) {
    return FriendSearchResult(
      kind: kind ?? this.kind,
      email: email ?? this.email,
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      acceptsInvites: acceptsInvites ?? this.acceptsInvites,
      visibility: visibility ?? this.visibility,
      relationship: relationship ?? this.relationship,
    );
  }
}

class BlockedUser {
  const BlockedUser({
    required this.userId,
    required this.email,
    required this.displayName,
    required this.blockedAt,
  });

  final String userId;
  final String email;
  final String displayName;
  final DateTime blockedAt;

  String get primaryLabel {
    final trimmedName = displayName.trim();
    if (trimmedName.isNotEmpty) {
      return trimmedName;
    }
    return email;
  }

  factory BlockedUser.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return BlockedUser(
      userId: doc.id,
      email: (data['email'] as String?)?.trim() ?? '',
      displayName: (data['displayName'] as String?)?.trim() ?? '',
      blockedAt: (data['blockedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
