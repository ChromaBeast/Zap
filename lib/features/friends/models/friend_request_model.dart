import 'package:cloud_firestore/cloud_firestore.dart';

/// Model representing a pending friend request.
///
/// Storage layout (subcollection pattern):
///   Incoming: users/{toUserId}/incomingRequests/{fromUserId}
///   Outgoing: users/{fromUserId}/outgoingRequests/{toUserId}
///
/// Documents are deleted on accept / reject / cancel — no status field needed.
/// The [id] field holds the OTHER user's UID (the document ID in the subcollection).
class FriendRequest {
  final String id;
  final String fromUserId;
  final String fromEmail;
  final String fromDisplayName;
  final String toUserId;
  final String toEmail;
  final String toDisplayName;
  final String toIdentifier;
  final DateTime createdAt;

  const FriendRequest({
    required this.id,
    required this.fromUserId,
    required this.fromEmail,
    required this.fromDisplayName,
    required this.toUserId,
    this.toEmail = '',
    this.toDisplayName = '',
    this.toIdentifier = '',
    required this.createdAt,
  });

  /// Create from a Firestore document snapshot inside the subcollection.
  factory FriendRequest.fromFirestore(Map<String, dynamic> data, String id) {
    return FriendRequest(
      id: id,
      fromUserId: data['fromUserId'] as String? ?? '',
      fromEmail: data['fromEmail'] as String? ?? '',
      fromDisplayName: data['fromDisplayName'] as String? ?? '',
      toUserId: data['toUserId'] as String? ?? '',
      toEmail: data['toEmail'] as String? ?? '',
      toDisplayName: data['toDisplayName'] as String? ?? '',
      toIdentifier: data['toIdentifier'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Data written to BOTH subcollection documents so each side has full context.
  Map<String, dynamic> toFirestore() {
    return {
      'fromUserId': fromUserId,
      'fromEmail': fromEmail,
      'fromDisplayName': fromDisplayName,
      'toUserId': toUserId,
      'toEmail': toEmail,
      'toDisplayName': toDisplayName,
      'toIdentifier': toIdentifier,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  FriendRequest copyWith({
    String? id,
    String? fromUserId,
    String? fromEmail,
    String? fromDisplayName,
    String? toUserId,
    String? toEmail,
    String? toDisplayName,
    String? toIdentifier,
    DateTime? createdAt,
  }) {
    return FriendRequest(
      id: id ?? this.id,
      fromUserId: fromUserId ?? this.fromUserId,
      fromEmail: fromEmail ?? this.fromEmail,
      fromDisplayName: fromDisplayName ?? this.fromDisplayName,
      toUserId: toUserId ?? this.toUserId,
      toEmail: toEmail ?? this.toEmail,
      toDisplayName: toDisplayName ?? this.toDisplayName,
      toIdentifier: toIdentifier ?? this.toIdentifier,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
