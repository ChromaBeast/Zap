import 'package:drift/drift.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/database/database.dart';

/// Model representing a friend relationship
class Friend {
  final String id;
  final String userId;
  final String friendUserId;
  final String friendEmail;
  final String friendDisplayName;
  final String? photoUrl;
  final DateTime addedAt;
  final bool isFavorite;
  final AppSignalBool isOnline;

  Friend({
    required this.id,
    required this.userId,
    required this.friendUserId,
    required this.friendEmail,
    required this.friendDisplayName,
    this.photoUrl,
    required this.addedAt,
    this.isFavorite = false,
    bool isOnline = false,
  }) : isOnline = isOnline.signal;

  /// Create from Drift database row
  factory Friend.fromDrift(FriendsTableData data, {bool isOnline = false}) {
    return Friend(
      id: data.id,
      userId: data.userId,
      friendUserId: data.friendUserId,
      friendEmail: data.friendEmail,
      friendDisplayName: data.friendDisplayName,
      addedAt: data.addedAt,
      isFavorite: data.isFavorite,
      isOnline: isOnline,
    );
  }

  /// Create from Firebase data
  factory Friend.fromFirebase(
    String id,
    String userId,
    Map<dynamic, dynamic> data, {
    bool isOnline = false,
  }) {
    return Friend(
      id: id,
      userId: userId,
      friendUserId: id,
      friendEmail: data['email'] as String? ?? '',
      friendDisplayName: data['displayName'] as String? ?? '',
      photoUrl: data['photoURL'] as String? ?? data['photoUrl'] as String?,
      addedAt: DateTime.fromMillisecondsSinceEpoch(
          data['addedAt'] as int? ?? DateTime.now().millisecondsSinceEpoch),
      isFavorite: data['isFavorite'] as bool? ?? false,
      isOnline: isOnline,
    );
  }

  /// Convert to Firebase format
  Map<String, dynamic> toFirebase() {
    return {
      'email': friendEmail,
      'displayName': friendDisplayName,
      'photoURL': photoUrl,
      'addedAt': addedAt.millisecondsSinceEpoch,
      'isFavorite': isFavorite,
    };
  }

  /// Convert to Drift companion for insertion
  FriendsTableCompanion toDriftCompanion() {
    return FriendsTableCompanion.insert(
      id: id,
      userId: userId,
      friendUserId: friendUserId,
      friendEmail: friendEmail,
      friendDisplayName: friendDisplayName,
      addedAt: addedAt,
      isFavorite: Value(isFavorite),
    );
  }

  Friend copyWith({
    String? id,
    String? userId,
    String? friendUserId,
    String? friendEmail,
    String? friendDisplayName,
    String? photoUrl,
    DateTime? addedAt,
    bool? isFavorite,
    bool? isOnline,
  }) {
    return Friend(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      friendUserId: friendUserId ?? this.friendUserId,
      friendEmail: friendEmail ?? this.friendEmail,
      friendDisplayName: friendDisplayName ?? this.friendDisplayName,
      photoUrl: photoUrl ?? this.photoUrl,
      addedAt: addedAt ?? this.addedAt,
      isFavorite: isFavorite ?? this.isFavorite,
      isOnline: isOnline ?? this.isOnline.value,
    );
  }
}
