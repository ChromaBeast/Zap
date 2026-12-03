import 'package:flutter/widgets.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_performance_reporting_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/capability_detector.dart';

/// Centralized service for logging analytics events, screen views, and user flows.
///
/// Features:
/// - Strictly respects user consent ('help_improve_product' privacy setting).
/// - Platform-guarded via [CapabilityDetector.hasFirebaseAnalyticsSupport].
/// - Safely no-ops on desktop (Windows, macOS) and when disabled.
class AnalyticsService extends AppResource {
  AnalyticsService({
    FirebaseAnalytics? analytics,
    GetStorage? storage,
  })  : _analytics = analytics,
        _storage = storage;

  static AnalyticsService get to => Zap.find<AnalyticsService>();

  final FirebaseAnalytics? _analytics;
  final GetStorage? _storage;

  bool _isInitialized = false;
  bool _collectionEnabled = false;

  bool get isCollectionEnabled => _collectionEnabled;

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  void _init() {
    if (_isInitialized) return;
    _isInitialized = true;

    final hasSupport = CapabilityDetector.hasFirebaseAnalyticsSupport();
    if (!hasSupport) {
      Zap.log('AnalyticsService: analytics unsupported on this platform');
      return;
    }

    final box = _storage ?? GetStorage();
    // Default to true unless the user disabled telemetry in Settings -> Privacy.
    final consent = box.read<bool>(
          TransferPerformanceReportingService.storageKey,
        ) ??
        true;

    _updateCollectionState(consent);
  }

  /// Update telemetry collection state based on user privacy consent.
  Future<void> setCollectionEnabled(bool enabled) async {
    _updateCollectionState(enabled);
    if (!CapabilityDetector.hasFirebaseAnalyticsSupport()) return;

    try {
      final analytics = _analytics ?? FirebaseAnalytics.instance;
      await analytics.setAnalyticsCollectionEnabled(enabled);
      Zap.log('AnalyticsService: collection enabled = $enabled');
    } catch (e) {
      Zap.log('AnalyticsService: setAnalyticsCollectionEnabled failed: $e');
    }
  }

  void _updateCollectionState(bool enabled) {
    _collectionEnabled =
        enabled && CapabilityDetector.hasFirebaseAnalyticsSupport();
  }

  /// Navigation observer for GoRouter / Navigator.
  /// Returns null when running on unsupported platforms or when disabled.
  NavigatorObserver? get navigationObserver {
    if (!CapabilityDetector.hasFirebaseAnalyticsSupport()) return null;
    try {
      final analytics = _analytics ?? FirebaseAnalytics.instance;
      return FirebaseAnalyticsObserver(analytics: analytics);
    } catch (e) {
      Zap.log('AnalyticsService: navigationObserver unavailable: $e');
      return null;
    }
  }

  /// Log screen transition.
  Future<void> logScreen(String screenName) async {
    if (!_collectionEnabled) return;
    try {
      final analytics = _analytics ?? FirebaseAnalytics.instance;
      await analytics.logScreenView(screenName: screenName);
    } catch (e) {
      Zap.log('AnalyticsService: logScreen $screenName failed: $e');
    }
  }

  /// Log transfer initiation.
  Future<void> logTransferStarted({
    required String transferType,
    required int fileCount,
    required int totalBytes,
    String? transport,
  }) async {
    if (!_collectionEnabled) return;
    try {
      final analytics = _analytics ?? FirebaseAnalytics.instance;
      await analytics.logEvent(
        name: 'transfer_started',
        parameters: {
          'transfer_type': transferType,
          'file_count': fileCount,
          'total_bytes': totalBytes,
          if (transport != null) 'transport': transport,
        },
      );
    } catch (e) {
      Zap.log('AnalyticsService: logTransferStarted failed: $e');
    }
  }

  /// Log transfer completion with throughput telemetry.
  Future<void> logTransferCompleted({
    required String transferType,
    required int fileCount,
    required int totalBytes,
    required Duration duration,
    double? throughputMbps,
    String? transport,
  }) async {
    if (!_collectionEnabled) return;
    try {
      final analytics = _analytics ?? FirebaseAnalytics.instance;
      final mbps = throughputMbps ??
          (duration.inMilliseconds > 0
              ? (totalBytes * 8.0) /
                  (duration.inMilliseconds / 1000.0) /
                  1000000.0
              : 0.0);

      await analytics.logEvent(
        name: 'transfer_completed',
        parameters: {
          'transfer_type': transferType,
          'file_count': fileCount,
          'total_bytes': totalBytes,
          'duration_ms': duration.inMilliseconds,
          'throughput_mbps': double.parse(mbps.toStringAsFixed(2)),
          if (transport != null) 'transport': transport,
        },
      );
    } catch (e) {
      Zap.log('AnalyticsService: logTransferCompleted failed: $e');
    }
  }

  /// Log transfer failure.
  Future<void> logTransferFailed({
    required String transferType,
    required String reason,
    String? transport,
  }) async {
    if (!_collectionEnabled) return;
    try {
      final analytics = _analytics ?? FirebaseAnalytics.instance;
      await analytics.logEvent(
        name: 'transfer_failed',
        parameters: {
          'transfer_type': transferType,
          'reason': reason,
          if (transport != null) 'transport': transport,
        },
      );
    } catch (e) {
      Zap.log('AnalyticsService: logTransferFailed failed: $e');
    }
  }

  /// Log cold-start timing, measured from `bootstrapZapApp`: [preRunMs] up to
  /// `runApp`, [firstFrameMs] up to the first rendered frame.
  Future<void> logStartupTiming({
    required int preRunMs,
    required int firstFrameMs,
  }) async {
    if (!_collectionEnabled) return;
    try {
      final analytics = _analytics ?? FirebaseAnalytics.instance;
      await analytics.logEvent(
        name: 'startup_timing',
        parameters: {'pre_run_ms': preRunMs, 'first_frame_ms': firstFrameMs},
      );
    } catch (e) {
      Zap.log('AnalyticsService: logStartupTiming failed: $e');
    }
  }

  /// Log a custom feature interaction event.
  Future<void> logFeatureUsed(
    String featureName, {
    Map<String, Object>? parameters,
  }) async {
    if (!_collectionEnabled) return;
    try {
      final analytics = _analytics ?? FirebaseAnalytics.instance;
      await analytics.logEvent(
        name: 'feature_used',
        parameters: {
          'feature_name': featureName,
          ...?parameters,
        },
      );
    } catch (e) {
      Zap.log('AnalyticsService: logFeatureUsed $featureName failed: $e');
    }
  }
}
