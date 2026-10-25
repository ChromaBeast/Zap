import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/shared/services/system/analytics/analytics_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/capability_detector.dart';

/// Collects connection phase timings and reports them to Firebase Performance
/// and Crashlytics when the user has opted in to product improvement telemetry.
class TransferPerformanceReportingService {
  static const String storageKey = 'help_improve_product';

  /// Whether the user has opted in to sharing performance metrics.
  /// Defaults to true (opt-out).
  static bool isEnabled() {
    return GetStorage().read<bool>(storageKey) ?? true;
  }

  /// Sets the user's preference for sharing performance metrics.
  static void setEnabled(bool enabled) {
    GetStorage().write(storageKey, enabled);
  }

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
      final events = manager.debugEvents;
      DateTime? tStart;
      DateTime? tOfferSent;
      DateTime? tAnswerApplied;
      DateTime? tIceConnected;
      DateTime? tChannelOpen;
      DateTime? tCryptoInit;
      DateTime? tCryptoReady;
      DateTime? tFirstByte;
      var relayDetected =
          manager.currentConnectionRoute == WebRTCConnectionRoute.relayed;

      for (final event in events) {
        final stage = event.stage;
        final ts = event.timestamp;

        switch (stage) {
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
            final state =
                (event.data['iceConnectionState'] ?? '').toString();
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

      final signalingRttMs = (tOfferSent != null && tAnswerApplied != null)
          ? tAnswerApplied.difference(tOfferSent).inMilliseconds.clamp(0, 60000)
          : 0;
      final iceConnectMs = (tOfferSent != null && tIceConnected != null)
          ? tIceConnected.difference(tOfferSent).inMilliseconds.clamp(0, 60000)
          : 0;
      final dataChannelOpenMs = (tStart != null && tChannelOpen != null)
          ? tChannelOpen.difference(tStart).inMilliseconds.clamp(0, 60000)
          : 0;
      final cryptoHandshakeMs = (tCryptoInit != null && tCryptoReady != null)
          ? tCryptoReady.difference(tCryptoInit).inMilliseconds.clamp(0, 60000)
          : 0;
      final timeToFirstByteMs = (tStart != null && tFirstByte != null)
          ? tFirstByte.difference(tStart).inMilliseconds.clamp(0, 120000)
          : dataChannelOpenMs;

      Zap.log(
        'TransferPerformance: transfer=$transferId '
        'route=${relayDetected ? "relay" : "direct"} '
        'signaling=${signalingRttMs}ms ice=${iceConnectMs}ms '
        'dcOpen=${dataChannelOpenMs}ms crypto=${cryptoHandshakeMs}ms '
        'ttfb=${timeToFirstByteMs}ms',
      );

      // Report to Firebase Crashlytics custom keys
      if (CapabilityDetector.hasFirebaseCrashlyticsSupport() &&
          Firebase.apps.isNotEmpty) {
        final crashlytics = FirebaseCrashlytics.instance;
        crashlytics.setCustomKey(
            'last_transfer_route', relayDetected ? 'relay' : 'direct');
        crashlytics.setCustomKey('last_transfer_ttfb_ms', timeToFirstByteMs);
        crashlytics.setCustomKey('last_transfer_is_relay', relayDetected);
      }

      // Report to Firebase Performance Monitoring custom trace
      if (CapabilityDetector.hasFirebasePerformanceSupport() &&
          Firebase.apps.isNotEmpty) {
        final trace =
            FirebasePerformance.instance.newTrace('webrtc_transfer');
        await trace.start();
        trace.putAttribute('route', relayDetected ? 'relay' : 'direct');
        trace.putAttribute('role', isSender ? 'sender' : 'receiver');
        if (signalingRttMs > 0) {
          trace.setMetric('signaling_ms', signalingRttMs);
        }
        if (iceConnectMs > 0) {
          trace.setMetric('ice_connect_ms', iceConnectMs);
        }
        if (dataChannelOpenMs > 0) {
          trace.setMetric('dc_open_ms', dataChannelOpenMs);
        }
        if (cryptoHandshakeMs > 0) {
          trace.setMetric('crypto_ms', cryptoHandshakeMs);
        }
        final throughputKbps = (fileSizeBytes != null &&
                durationMs != null &&
                durationMs > 0)
            ? ((fileSizeBytes * 8.0) / (durationMs / 1000.0) / 1000.0).round()
            : 0;

        if (timeToFirstByteMs > 0) {
          trace.setMetric('ttfb_ms', timeToFirstByteMs);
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

      if (Zap.isRegistered<AnalyticsService>()) {
        final mbps = (fileSizeBytes != null &&
                durationMs != null &&
                durationMs > 0)
            ? (fileSizeBytes * 8.0) / (durationMs / 1000.0) / 1000000.0
            : 0.0;
        unawaited(AnalyticsService.to.logTransferCompleted(
          transferType: 'webrtc',
          fileCount: 1,
          totalBytes: fileSizeBytes ?? 0,
          duration: Duration(milliseconds: durationMs ?? 0),
          throughputMbps: mbps,
          transport: relayDetected ? 'relay' : 'direct',
        ));
      }
    } catch (e) {
      Zap.log('TransferPerformanceReportingService: failed to report: $e');
    }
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
        if (fileSizeBytes > 0) trace.setMetric('size_kb', fileSizeBytes ~/ 1024);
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
        if (fileSizeBytes > 0) trace.setMetric('size_kb', fileSizeBytes ~/ 1024);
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
      Zap.log('TransferPerformanceReportingService: failed to report Nearby: $e');
    }
  }
}
