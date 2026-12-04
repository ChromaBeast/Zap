import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:zap/shared/state/zap.dart';

/// Asks the store for its rating prompt after the user's third successful
/// transfer, and then at most once every 90 days. Only ever called on a
/// success, so nobody is asked straight after something went wrong. The
/// store decides whether the prompt actually shows.
class ReviewPrompt {
  ReviewPrompt(
      {GetStorage? storage, InAppReview? review, DateTime Function()? now})
      : _storage = storage,
        _review = review,
        _now = now ?? DateTime.now;

  static const successesBeforeAsking = 3;
  static const minDaysBetweenAsks = 90;
  static const _countKey = 'review_prompt.successes';
  static const _recentKey = 'review_prompt.recent_ids';
  static const _askedKey = 'review_prompt.last_asked_ms';

  final GetStorage? _storage;
  final InAppReview? _review;
  final DateTime Function() _now;

  static ReviewPrompt instance = ReviewPrompt();

  /// Records one completed transfer (by its history id, so repeated writes of
  /// the same row count once) and returns whether the prompt was requested.
  Future<bool> recordSuccess(String transferId) async {
    if (kIsWeb || Zap.testMode && _storage == null) return false;
    try {
      final box = _storage ?? GetStorage();
      final recent = List<String>.from(box.read<List>(_recentKey) ?? const []);
      if (recent.contains(transferId)) return false;
      recent.add(transferId);
      await box.write(_recentKey,
          recent.sublist(recent.length > 20 ? recent.length - 20 : 0));
      final count = (box.read<int>(_countKey) ?? 0) + 1;
      await box.write(_countKey, count);
      if (count < successesBeforeAsking) return false;

      final lastMs = box.read<int>(_askedKey);
      final now = _now();
      if (lastMs != null &&
          now.difference(DateTime.fromMillisecondsSinceEpoch(lastMs)).inDays <
              minDaysBetweenAsks) {
        return false;
      }
      final review = _review ?? InAppReview.instance;
      if (!await review.isAvailable()) return false;
      await box.write(_askedKey, now.millisecondsSinceEpoch);
      await review.requestReview();
      return true;
    } catch (error) {
      Zap.log('Review prompt skipped: ${error.runtimeType}');
      return false;
    }
  }
}
