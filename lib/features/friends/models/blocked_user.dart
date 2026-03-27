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
