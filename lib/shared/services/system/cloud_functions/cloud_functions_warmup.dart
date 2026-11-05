import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:zap/shared/state/zap.dart';

import 'zap_function_calls.dart';

/// Wakes the Cloud Functions on the send path ahead of a real call, hiding
/// cold-start latency without paying for `minInstances`.
///
/// Each function is its own instance, so each is pinged. A ping carries
/// `{warmup: true}` and the server returns immediately without doing work.
class CloudFunctionsWarmup {
  CloudFunctionsWarmup({
    Future<dynamic> Function(String name, Map<String, Object?> data)? invoke,
    DateTime Function()? clock,
    bool Function()? isReady,
  })  : _invoke = invoke ?? _defaultInvoke,
        _clock = clock ?? DateTime.now,
        _isReady = isReady ?? _defaultIsReady;

  /// Functions used when starting a transfer to a friend or another device.
  static const List<String> sendPathFunctions = [
    'CreateTransferRequest',
    'CreateTransferSession',
    'SocialNudge',
  ];

  /// Instances stay warm for a few minutes; re-pinging sooner is wasted.
  static const Duration minInterval = Duration(minutes: 4);

  final Future<dynamic> Function(String, Map<String, Object?>) _invoke;
  final DateTime Function() _clock;
  final bool Function() _isReady;
  DateTime? _lastWarmedAt;

  static Future<dynamic> _defaultInvoke(
          String name, Map<String, Object?> data) =>
      zapInvokeFunction(null, name, data);

  static bool _defaultIsReady() => Firebase.apps.isNotEmpty;

  /// Pings every send-path function in parallel. Never throws.
  Future<void> warm() async {
    if (!_isReady()) return;
    final now = _clock();
    final last = _lastWarmedAt;
    if (last != null && now.difference(last) < minInterval) return;
    _lastWarmedAt = now;

    await Future.wait(sendPathFunctions.map((name) async {
      try {
        await _invoke(name, const {'warmup': true});
      } catch (error) {
        Zap.log('CloudFunctionsWarmup: $name failed: $error');
      }
    }));
  }
}
