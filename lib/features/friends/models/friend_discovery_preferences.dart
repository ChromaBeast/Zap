import 'friend_discovery_visibility.dart';

class FriendDiscoveryPreferences {
  const FriendDiscoveryPreferences({
    required this.visibility,
    required this.acceptsInvites,
    this.shareOnlineStatus = true,
    this.handleSearchEnabled = true,
  });

  final FriendDiscoveryVisibility visibility;
  final bool acceptsInvites;

  /// When false, presence writes are suppressed so friends see this account as
  /// offline even while the app is open.
  final bool shareOnlineStatus;

  /// Controls handle prefix search independently from email visibility.
  final bool handleSearchEnabled;

  factory FriendDiscoveryPreferences.fromFirestore(Map<String, dynamic>? data) {
    return FriendDiscoveryPreferences(
      visibility: friendDiscoveryVisibilityFromFirestore(
        data?['visibility']?.toString(),
      ),
      acceptsInvites: data?['acceptsInvites'] as bool? ?? true,
      shareOnlineStatus: data?['shareOnlineStatus'] as bool? ?? true,
      handleSearchEnabled: data?['handleSearchEnabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'visibility': visibility.firestoreValue,
        'acceptsInvites': acceptsInvites,
        'shareOnlineStatus': shareOnlineStatus,
        'handleSearchEnabled': handleSearchEnabled,
      };

  FriendDiscoveryPreferences copyWith({
    FriendDiscoveryVisibility? visibility,
    bool? acceptsInvites,
    bool? shareOnlineStatus,
    bool? handleSearchEnabled,
  }) {
    return FriendDiscoveryPreferences(
      visibility: visibility ?? this.visibility,
      acceptsInvites: acceptsInvites ?? this.acceptsInvites,
      shareOnlineStatus: shareOnlineStatus ?? this.shareOnlineStatus,
      handleSearchEnabled: handleSearchEnabled ?? this.handleSearchEnabled,
    );
  }
}
