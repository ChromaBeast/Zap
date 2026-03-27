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
