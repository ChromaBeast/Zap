import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/shared/services/system/analytics/analytics_service.dart';
import 'package:zap/shared/services/system/analytics/telemetry_consent.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/capability_detector.dart';

/// Collects connection phase timings and reports them to Firebase Performance
/// and Crashlytics when the user has opted in to product improvement telemetry.
class TransferPerformanceReportingService {
  static const String storageKey = TelemetryConsent.storageKey;

  /// Whether the user has opted in to sharing performance metrics.
  /// Defaults to false (opt-in); unset means no collection.
  static bool isEnabled() => TelemetryConsent.isEnabled();

  /// Sets the user's preference and applies it to Firebase SDKs.
  static Future<void> setEnabled(bool enabled) =>
      TelemetryConsent.setEnabled(enabled);

  /// Extracts connection phase timings from WebRTC debug events and emits a trace.
  static Future<void> reportTransfer({
    required String transferId,
    required WebRTCManager manager,
    int? fileSizeBytes,
    int? durationMs,
    bool isSender = true,
  }) async {
    if (!isEnabled()) {
      return;
    }

    try {
      final timings = _TransferTimings(
        relayDetected:
            manager.currentConnectionRoute == WebRTCConnectionRoute.relayed,
      );
      manager.debugEvents.forEach(timings.add);
      final route = timings.route;

      Zap.log(
        'TransferPerformance: transfer=$transferId '
        'route=$route '
        'signaling=${timings.signalingRttMs}ms ice=${timings.iceConnectMs}ms '
        'dcOpen=${timings.dataChannelOpenMs}ms '
        'crypto=${timings.cryptoHandshakeMs}ms '
        'ttfb=${timings.timeToFirstByteMs}ms',
      );

      // Report to Firebase Crashlytics custom keys
      if (CapabilityDetector.hasFirebaseCrashlyticsSupport() &&
          Firebase.apps.isNotEmpty) {
        final crashlytics = FirebaseCrashlytics.instance;
        crashlytics.setCustomKey('last_transfer_route', route);
        crashlytics.setCustomKey(
            'last_transfer_ttfb_ms', timings.timeToFirstByteMs);
        crashlytics.setCustomKey(
            'last_transfer_is_relay', timings.relayDetected);
      }

      // Report to Firebase Performance Monitoring custom trace
      if (CapabilityDetector.hasFirebasePerformanceSupport() &&
          Firebase.apps.isNotEmpty) {
        await _recordPerformanceTrace(
          timings,
          isSender: isSender,
          fileSizeBytes: fileSizeBytes,
          durationMs: durationMs,
        );
      }

      if (Zap.isRegistered<AnalyticsService>()) {
        final mbps =
            (fileSizeBytes != null && durationMs != null && durationMs > 0)
                ? (fileSizeBytes * 8.0) / (durationMs / 1000.0) / 1000000.0
                : 0.0;
        unawaited(AnalyticsService.to.logTransferCompleted(
          transferType: 'webrtc',
          fileCount: 1,
          totalBytes: fileSizeBytes ?? 0,
          duration: Duration(milliseconds: durationMs ?? 0),
          throughputMbps: mbps,
          transport: route,
        ));
      }
    } catch (e) {
      Zap.log('TransferPerformanceReportingService: failed to report: $e');
    }
  }

  static Future<void> _recordPerformanceTrace(
    _TransferTimings timings, {
    required bool isSender,
    required int? fileSizeBytes,
    required int? durationMs,
  }) async {
    final trace = FirebasePerformance.instance.newTrace('webrtc_transfer');
    await trace.start();
    trace.putAttribute('route', timings.route);
    trace.putAttribute('role', isSender ? 'sender' : 'receiver');
    if (timings.signalingRttMs > 0) {
      trace.setMetric('signaling_ms', timings.signalingRttMs);
    }
    if (timings.iceConnectMs > 0) {
      trace.setMetric('ice_connect_ms', timings.iceConnectMs);
    }
    if (timings.dataChannelOpenMs > 0) {
      trace.setMetric('dc_open_ms', timings.dataChannelOpenMs);
    }
    if (timings.cryptoHandshakeMs > 0) {
      trace.setMetric('crypto_ms', timings.cryptoHandshakeMs);
    }
    final throughputKbps =
        (fileSizeBytes != null && durationMs != null && durationMs > 0)
            ? ((fileSizeBytes * 8.0) / (durationMs / 1000.0) / 1000.0).round()
            : 0;

    if (timings.timeToFirstByteMs > 0) {
      trace.setMetric('ttfb_ms', timings.timeToFirstByteMs);
    }
    if (durationMs != null && durationMs > 0) {
      trace.setMetric('duration_ms', durationMs);
    }
    if (fileSizeBytes != null && fileSizeBytes > 0) {
      trace.setMetric('size_kb', fileSizeBytes ~/ 1024);
    }
    if (throughputKbps > 0) {
      trace.setMetric('throughput_kbps', throughputKbps);
    }
    await trace.stop();
  }

  /// Reports LAN direct transfer metrics.
  static Future<void> reportLanTransfer({
    required String transferId,
    required int fileSizeBytes,
    required int durationMs,
    required bool isSender,
    bool isSuccess = true,
  }) async {
    if (!isEnabled()) return;
    try {
      final throughputMbps = durationMs > 0
          ? (fileSizeBytes * 8.0) / (durationMs / 1000.0) / 1000000.0
          : 0.0;
      if (CapabilityDetector.hasFirebasePerformanceSupport() &&
          Firebase.apps.isNotEmpty) {
        final trace =
            FirebasePerformance.instance.newTrace('lan_direct_transfer');
        await trace.start();
        trace.putAttribute('role', isSender ? 'sender' : 'receiver');
        trace.putAttribute('status', isSuccess ? 'success' : 'failed');
        if (durationMs > 0) trace.setMetric('duration_ms', durationMs);
        if (fileSizeBytes > 0) {
          trace.setMetric('size_kb', fileSizeBytes ~/ 1024);
        }
        if (throughputMbps > 0) {
          trace.setMetric('throughput_kbps', (throughputMbps * 1000).round());
        }
        await trace.stop();
      }
      if (Zap.isRegistered<AnalyticsService>()) {
        unawaited(AnalyticsService.to.logTransferCompleted(
          transferType: 'lan_direct',
          fileCount: 1,
          totalBytes: fileSizeBytes,
          duration: Duration(milliseconds: durationMs),
          throughputMbps: throughputMbps,
          transport: 'lan_http',
        ));
      }
    } catch (e) {
      Zap.log('TransferPerformanceReportingService: failed to report LAN: $e');
    }
  }

  /// Reports Nearby offline transfer metrics.
  static Future<void> reportNearbyTransfer({
    required String transferId,
    required int fileSizeBytes,
    required int durationMs,
    required bool isSender,
    bool isSuccess = true,
  }) async {
    if (!isEnabled()) return;
    try {
      final throughputMbps = durationMs > 0
          ? (fileSizeBytes * 8.0) / (durationMs / 1000.0) / 1000000.0
          : 0.0;
      if (CapabilityDetector.hasFirebasePerformanceSupport() &&
          Firebase.apps.isNotEmpty) {
        final trace =
            FirebasePerformance.instance.newTrace('nearby_offline_transfer');
        await trace.start();
        trace.putAttribute('role', isSender ? 'sender' : 'receiver');
        trace.putAttribute('status', isSuccess ? 'success' : 'failed');
        if (durationMs > 0) trace.setMetric('duration_ms', durationMs);
        if (fileSizeBytes > 0) {
          trace.setMetric('size_kb', fileSizeBytes ~/ 1024);
        }
        if (throughputMbps > 0) {
          trace.setMetric('throughput_kbps', (throughputMbps * 1000).round());
        }
        await trace.stop();
      }
      if (Zap.isRegistered<AnalyticsService>()) {
        unawaited(AnalyticsService.to.logTransferCompleted(
          transferType: 'nearby_offline',
          fileCount: 1,
          totalBytes: fileSizeBytes,
          duration: Duration(milliseconds: durationMs),
          throughputMbps: throughputMbps,
          transport: 'nearby_connections',
        ));
      }
    } catch (e) {
      Zap.log(
          'TransferPerformanceReportingService: failed to report Nearby: $e');
    }
  }
}

/// Connect milestones from one transfer's WebRTC debug events; the first
/// occurrence of each wins.
class _TransferTimings {
  _TransferTimings({required this.relayDetected});

  DateTime? tStart;
  DateTime? tOfferSent;
  DateTime? tAnswerApplied;
  DateTime? tIceConnected;
  DateTime? tChannelOpen;
  DateTime? tCryptoInit;
  DateTime? tCryptoReady;
  DateTime? tFirstByte;
  bool relayDetected;

  String get route => relayDetected ? 'relay' : 'direct';

  int get signalingRttMs => _gapMs(tOfferSent, tAnswerApplied, 60000);
  int get iceConnectMs => _gapMs(tOfferSent, tIceConnected, 60000);
  int get dataChannelOpenMs => _gapMs(tStart, tChannelOpen, 60000);
  int get cryptoHandshakeMs => _gapMs(tCryptoInit, tCryptoReady, 60000);

  /// Falls back to the data channel open time when no byte was seen.
  int get timeToFirstByteMs => (tStart != null && tFirstByte != null)
      ? _gapMs(tStart, tFirstByte, 120000)
      : dataChannelOpenMs;

  static int _gapMs(DateTime? from, DateTime? to, int max) {
    if (from == null || to == null) return 0;
    return to.difference(from).inMilliseconds.clamp(0, max);
  }

  void add(WebRTCDebugEvent event) {
    final ts = event.timestamp;
    switch (event.stage) {
      case 'connect_requested':
      case 'offer_handling_started':
        tStart ??= ts;
        break;
      case 'offer_sent':
        tOfferSent ??= ts;
        break;
      case 'answer_applied':
      case 'answer_sent':
        tAnswerApplied ??= ts;
        break;
      case 'ice_connection_state_changed':
        final state = (event.data['iceConnectionState'] ?? '').toString();
        if (state.contains('Connected') || state.contains('Completed')) {
          tIceConnected ??= ts;
        }
        break;
      case 'wait_open_completed':
      case 'data_channel_setup':
        tChannelOpen ??= ts;
        break;
      case 'data_channel_message_text':
        final msgType = event.data['messageType']?.toString() ?? '';
        if (msgType == 'crypto_init') tCryptoInit ??= ts;
        if (msgType == 'crypto_ready') tCryptoReady ??= ts;
        break;
      case 'send_first_binary_chunk':
      case 'data_channel_first_binary_chunk':
        tFirstByte ??= ts;
        break;
      case 'relay_configuration_applied':
      case 'ice_stalled_watchdog_triggered':
        relayDetected = true;
        break;
    }
  }
}
