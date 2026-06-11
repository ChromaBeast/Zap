import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/app_runtime.dart';

class GlobalSearchUtils {
  static List<dynamic> matchingDevices(String query) {
    if (!Zap.isRegistered<DeviceService>()) return const [];
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return Zap.find<DeviceService>()
        .myDevices
        .where((device) => device.name.toLowerCase().contains(q) || device.os.toLowerCase().contains(q))
        .take(6)
        .toList(growable: false);
  }

  static List<dynamic> matchingFriends(String query) {
    if (!Zap.isRegistered<FriendsService>()) return const [];
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return Zap.find<FriendsService>()
        .friends
        .where((friend) => friendName(friend).toLowerCase().contains(q) || friend.friendEmail.toLowerCase().contains(q))
        .take(6)
        .toList(growable: false);
  }

  static List<dynamic> matchingHistory(String query) {
    if (!Zap.isRegistered<HistoryFeatureState>()) return const [];
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return Zap.find<HistoryFeatureState>()
        .history
        .where((entry) => entry.fileName.toLowerCase().contains(q) || entry.userOrDeviceName.toLowerCase().contains(q))
        .take(8)
        .toList(growable: false);
  }

  static String friendName(dynamic friend) {
    final displayName = friend.friendDisplayName.trim();
    if (displayName.isNotEmpty) return displayName;
    final email = friend.friendEmail.trim();
    if (email.contains('@')) return email.split('@').first;
    return email.isEmpty ? 'Friend' : email;
  }

  static ZapStatus statusFor(String status) {
    final n = status.toLowerCase();
    if (n.contains('fail') || n.contains('cancel') || n.contains('timeout')) return ZapStatus.error;
    if (n.contains('partial')) return ZapStatus.warning;
    if (n.contains('pending') || n.contains('progress')) return ZapStatus.pending;
    return ZapStatus.success;
  }

  static String sizeLabel(int bytes) {
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    final mb = kb / 1024;
    if (mb < 1024) return '${mb.toStringAsFixed(1)} MB';
    return '${(mb / 1024).toStringAsFixed(1)} GB';
  }
}
