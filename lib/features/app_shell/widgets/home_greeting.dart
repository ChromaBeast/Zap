import 'package:get_storage/get_storage.dart';
import 'package:zap/shared/state/zap.dart';

/// Decides whether the home app bar shows "Hey, name" instead of the
/// wordmark. The greeting appears for the first app run only; the answer is
/// fixed for the whole process so the title never flips mid-session.
abstract final class HomeGreeting {
  static const _seenKey = 'home_greeting_seen';
  static bool? _showThisRun;

  static bool get showThisRun => _showThisRun ??= _consume();

  static bool _consume() {
    try {
      final box = GetStorage();
      if (box.read<bool>(_seenKey) == true) return false;
      box.write(_seenKey, true);
      return true;
    } catch (e) {
      Zap.log('HomeGreeting: storage unavailable => $e');
      return false;
    }
  }
}
