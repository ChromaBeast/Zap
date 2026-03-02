import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:unishare_app/core/database/database.dart';

/// Model representing a friend request
class FriendRequest {
  final String id;
  final String fromUserId;
  final String fromEmail;
  final String fromDisplayName;
  final String toUserId;
  final String toEmail;
  final String status; // 'pending', 'accepted', 'rejected', 'cancelled'
  final DateTime createdAt;

  FriendRequest({
    required this.id,
    required this.fromUserId,
    required this.fromEmail,
    required this.fromDisplayName,
    required this.toUserId,
    this.toEmail = '',
    required this.status,
    required this.createdAt,
  });

  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';
  bool get isRejected => status == 'rejected';
  bool get isCancelled => status == 'cancelled';

  /// Create from Drift database row
  factory FriendRequest.fromDrift(FriendRequestsTableData data) {
    return FriendRequest(
      id: data.id,
      fromUserId: data.fromUserId,
      fromEmail: data.fromEmail,
      fromDisplayName: data.fromDisplayName,
      toUserId: data.toUserId,
      status: data.status,
      createdAt: data.createdAt,
    );
  }

  /// Create from Firebase data
  factory FriendRequest.fromFirebase(String id, Map<dynamic, dynamic> data) {
    return FriendRequest(
      id: id,
      fromUserId: data['fromUserId'] as String? ?? '',
      fromEmail: data['fromEmail'] as String? ?? '',
      fromDisplayName: data['fromDisplayName'] as String? ?? '',
      toUserId: data['toUserId'] as String? ?? '',
      toEmail: data['toEmail'] as String? ?? '',
      status: data['status'] as String? ?? 'pending',
      createdAt: DateTime.fromMillisecondsSinceEpoch(
          data['createdAt'] as int? ?? DateTime.now().millisecondsSinceEpoch),
    );
  }

  /// Create from Firestore document
  factory FriendRequest.fromFirestore(Map<String, dynamic> data, String id) {
    return FriendRequest(
      id: id,
      fromUserId: data['fromUserId'] as String? ?? '',
      fromEmail: data['fromEmail'] as String? ?? '',
      fromDisplayName: data['fromDisplayName'] as String? ?? '',
      toUserId: data['toUserId'] as String? ?? '',
      toEmail: data['toEmail'] as String? ?? '',
      status: data['status'] as String? ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert to Firebase format
  Map<String, dynamic> toFirebase() {
    return {
      'fromUserId': fromUserId,
      'fromEmail': fromEmail,
      'fromDisplayName': fromDisplayName,
      'toUserId': toUserId,
      'toEmail': toEmail,
      'status': status,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  /// Convert to Drift companion for insertion
  FriendRequestsTableCompanion toDriftCompanion() {
    return FriendRequestsTableCompanion.insert(
      id: id,
      fromUserId: fromUserId,
      fromEmail: fromEmail,
      fromDisplayName: fromDisplayName,
      toUserId: toUserId,
      status: status,
      createdAt: createdAt,
    );
  }

  FriendRequest copyWith({
    String? id,
    String? fromUserId,
    String? fromEmail,
    String? fromDisplayName,
    String? toUserId,
    String? toEmail,
    String? status,
    DateTime? createdAt,
  }) {
    return FriendRequest(
      id: id ?? this.id,
      fromUserId: fromUserId ?? this.fromUserId,
      fromEmail: fromEmail ?? this.fromEmail,
      fromDisplayName: fromDisplayName ?? this.fromDisplayName,
      toUserId: toUserId ?? this.toUserId,
      toEmail: toEmail ?? this.toEmail,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
