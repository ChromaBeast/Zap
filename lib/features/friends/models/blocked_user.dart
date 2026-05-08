import 'package:cloud_firestore/cloud_firestore.dart';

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
  final DateTime? blockedAt;

  String get primaryLabel {
    final trimmedDisplay = displayName.trim();
    if (trimmedDisplay.isNotEmpty) return trimmedDisplay;
    final trimmedEmail = email.trim();
    if (trimmedEmail.isNotEmpty) return trimmedEmail;
    return userId;
  }

  factory BlockedUser.fromFirestore(
      QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final timestamp = data['blockedAt'];
    DateTime? blockedAt;
    if (timestamp is Timestamp) {
      blockedAt = timestamp.toDate();
    }

    return BlockedUser(
      userId: (data['targetUid'] ?? doc.id).toString(),
      email: (data['email'] ?? '').toString(),
      displayName: (data['displayName'] ?? '').toString(),
      blockedAt: blockedAt,
    );
  }
}
