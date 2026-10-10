import 'package:zap/l10n/app_copy.dart';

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
        return AppCopy.text('ui765bc5a9');
      case FriendDiscoveryVisibility.hidden:
        return AppCopy.text('ui3c2dfe59');
    }
  }

  String get description {
    switch (this) {
      case FriendDiscoveryVisibility.discoverableByExactEmail:
        return AppCopy.text('ui9dada1a2');
      case FriendDiscoveryVisibility.hidden:
        return AppCopy.text('ui8acc49b4');
    }
  }
}
