import 'package:cloud_functions/cloud_functions.dart';
import 'package:zap/features/friends/models/friend_discovery_models.dart';
import 'package:zap/shared/state/app_runtime.dart';

class FriendsSearchHelper {
  static String? resolveSearchEmail(String input, {required String mode}) {
    final value = input.trim();
    if (value.isEmpty) return null;
    if (AppUtils.isEmail(value)) return value;

    if (mode == 'username') {
      final normalized =
          value.startsWith('@') ? value.substring(1).trim() : value;
      if (normalized.isEmpty) return null;
      if (normalized.contains('@')) return normalized;
      return null;
    }

    if (value.contains('://')) {
      final uri = Uri.tryParse(value);
      final email = uri?.queryParameters['email'];
      if (email != null && email.isNotEmpty) return email.trim();
    }

    if (value.contains('@')) return value;

    return '$value@example.com';
  }

  static List<FriendSearchResult> rankSearchResults(
    Iterable<FriendSearchResult> source,
  ) {
    final list = source.toList(growable: false);
    list.sort((left, right) {
      final leftScore = scoreSearchResult(left);
      final rightScore = scoreSearchResult(right);
      if (leftScore != rightScore) return rightScore.compareTo(leftScore);
      return left.primaryLabel
          .trim()
          .toLowerCase()
          .compareTo(right.primaryLabel.trim().toLowerCase());
    });
    return list;
  }

  static int scoreSearchResult(FriendSearchResult item) {
    if (item.canSendRequest) return 4;
    if (item.hasIncomingRequest) return 3;
    if (item.isFriend) return 2;
    if (item.kind == FriendSearchKind.invite) return 1;
    return 0;
  }

  static String friendErrorMessage(Object error) {
    if (error is FirebaseFunctionsException) {
      final message = error.message?.trim();
      if (message != null && message.isNotEmpty) {
        return message;
      }
    }

    final raw = error.toString().trim();
    const exceptionPrefix = 'Exception: ';
    if (raw.startsWith(exceptionPrefix)) {
      return raw.substring(exceptionPrefix.length).trim();
    }
    return raw;
  }
}
