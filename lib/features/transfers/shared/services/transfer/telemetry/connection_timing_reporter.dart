import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/connection_timing_report.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_performance_reporting_service.dart';
import 'package:zap/shared/services/system/cloud_functions/zap_function_calls.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/platform_detector.dart';

typedef ConnectionTimingInvoker = Future<void> Function(
  Map<String, Object> report,
);

/// Sends one anonymous `connect_timing` report per connect attempt through the
/// `ReportConnectionTiming` Cloud Function, which relays it to PostHog.
///
/// It works on every platform (including Windows, which has no Firebase
/// Analytics) because it uses the shared callable gateway. It honours the
/// "help improve product" opt-out and never throws into the connect flow.
class ConnectionTimingReporter {
  ConnectionTimingReporter._();

  static const int _maxRememberedSessions = 50;
  static final List<String> _reportedSessions = <String>[];
  static String? _cachedVersion;

  /// Replaces the network call in tests.
  @visibleForTesting
  static ConnectionTimingInvoker? invokerOverride;

  /// Replaces the connectivity probe in tests.
  @visibleForTesting
  static Future<String> Function()? networkProbeOverride;

  /// Whether to also report from debug builds. Release builds always report.
  @visibleForTesting
  static bool reportInDebug = false;

  @visibleForTesting
  static void resetForTest() {
    _reportedSessions.clear();
    invokerOverride = null;
    networkProbeOverride = null;
    reportInDebug = false;
  }

  /// Reports the connect attempt for [sessionKey] at most once.
  static void report({
    required String sessionKey,
    required List<WebRTCDebugEvent> events,
    required ConnectionTimingOutcome outcome,
    required bool relayed,
    DateTime? endedAt,
  }) {
    if (kDebugMode && !reportInDebug) return;
    if (!TransferPerformanceReportingService.isEnabled()) return;
    if (_reportedSessions.contains(sessionKey)) return;
    _reportedSessions.add(sessionKey);
    if (_reportedSessions.length > _maxRememberedSessions) {
      _reportedSessions.removeAt(0);
    }
    unawaited(_send(events, outcome, relayed, endedAt ?? DateTime.now()));
  }

  static Future<void> _send(
    List<WebRTCDebugEvent> events,
    ConnectionTimingOutcome outcome,
    bool relayed,
    DateTime endedAt,
  ) async {
    try {
      final payload = ConnectionTimingReport.build(
        events: events,
        outcome: outcome,
        endedAt: endedAt,
        relayed: relayed,
        platform: PlatformDetector.platformName,
        appVersion: await _appVersion(),
        network: await _networkType(),
      );
      final invoker = invokerOverride;
      if (invoker != null) {
        await invoker(payload);
      } else {
        await zapInvokeFunction(null, 'ReportConnectionTiming', payload);
      }
    } catch (error) {
      Zap.log('ConnectionTimingReporter: report failed: $error');
    }
  }

  /// Coarse network label. Cellular wins over Wi-Fi when both are active,
  /// since that is the link that limits relay and direct connectivity.
  static Future<String> _networkType() async {
    final probe = networkProbeOverride;
    if (probe != null) return probe();
    try {
      final results = await Connectivity()
          .checkConnectivity()
          .timeout(const Duration(seconds: 1));
      return networkLabelFor(results);
    } catch (_) {
      return 'unknown';
    }
  }

  @visibleForTesting
  static String networkLabelFor(List<ConnectivityResult> results) {
    if (results.contains(ConnectivityResult.mobile)) return 'cellular';
    if (results.contains(ConnectivityResult.wifi)) return 'wifi';
    if (results.contains(ConnectivityResult.ethernet)) return 'ethernet';
    return 'unknown';
  }

  static Future<String?> _appVersion() async {
    if (_cachedVersion != null) return _cachedVersion;
    try {
      final info = await PackageInfo.fromPlatform();
      _cachedVersion = info.version;
    } catch (_) {
      _cachedVersion = '';
    }
    return _cachedVersion;
  }
}
