import 'package:unishare_app/features/friends/models/friend_discovery_visibility.dart';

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
