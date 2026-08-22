import 'friend_discovery_visibility.dart';

class FriendDiscoveryPreferences {
  const FriendDiscoveryPreferences({
    required this.visibility,
    required this.acceptsInvites,
    this.shareOnlineStatus = true,
  });

  final FriendDiscoveryVisibility visibility;
  final bool acceptsInvites;

  /// When false, presence writes are suppressed so friends see this account as
  /// offline even while the app is open.
  final bool shareOnlineStatus;

  factory FriendDiscoveryPreferences.fromFirestore(Map<String, dynamic>? data) {
    return FriendDiscoveryPreferences(
      visibility: friendDiscoveryVisibilityFromFirestore(
        data?['visibility']?.toString(),
      ),
      acceptsInvites: data?['acceptsInvites'] as bool? ?? true,
      shareOnlineStatus: data?['shareOnlineStatus'] as bool? ?? true,
    );
  }

  FriendDiscoveryPreferences copyWith({
    FriendDiscoveryVisibility? visibility,
    bool? acceptsInvites,
    bool? shareOnlineStatus,
  }) {
    return FriendDiscoveryPreferences(
      visibility: visibility ?? this.visibility,
      acceptsInvites: acceptsInvites ?? this.acceptsInvites,
      shareOnlineStatus: shareOnlineStatus ?? this.shareOnlineStatus,
    );
  }
}
