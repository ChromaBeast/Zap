import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';

/// Outcome of one WebRTC connect attempt, as understood by the analytics sink.
enum ConnectionTimingOutcome { success, failed, timeout }

/// Builds the anonymous, whitelisted property map for one `connect_timing`
/// analytics event from the WebRTC debug events of a single connect attempt.
///
/// It carries only timings, flags and coarse labels. Nothing here identifies a
/// user, device or peer, and the server relay drops any other field.
class ConnectionTimingReport {
  const ConnectionTimingReport._();

  static Map<String, Object> build({
    required List<WebRTCDebugEvent> events,
    required ConnectionTimingOutcome outcome,
    required DateTime endedAt,
    required bool relayed,
    required String platform,
    String? appVersion,
    String network = 'unknown',
  }) {
    final timeline = _ConnectTimeline(relayDetected: relayed);
    events.forEach(timeline.add);
    final profile = timeline.profile;
    final turnFetchMs = timeline.turnFetchMs;

    int? gap(DateTime? from, DateTime? to) {
      if (from == null || to == null) return null;
      return to.difference(from).inMilliseconds.clamp(0, 120000);
    }

    final totalMs = gap(timeline.tStart, endedAt);
    final signalingMs = gap(timeline.tOfferSent, timeline.tAnswerApplied);
    final iceMs = gap(timeline.tOfferSent, timeline.tIceConnected);
    final dcOpenMs = gap(timeline.tStart, timeline.tChannelOpen);

    return <String, Object>{
      'outcome': outcome.name,
      'route': timeline.relayDetected
          ? 'relay'
          : (outcome == ConnectionTimingOutcome.success ? 'direct' : 'unknown'),
      'platform': platform,
      'network': network,
      if (appVersion != null && appVersion.isNotEmpty)
        'app_version': appVersion,
      if (profile != null && profile.isNotEmpty) 'profile': profile,
      if (totalMs != null) 'total_ms': totalMs,
      if (turnFetchMs != null) 'turn_fetch_ms': turnFetchMs,
      if (signalingMs != null) 'signaling_ms': signalingMs,
      if (iceMs != null) 'ice_ms': iceMs,
      if (dcOpenMs != null) 'dc_open_ms': dcOpenMs,
      'turn_deadline_missed': timeline.turnDeadlineMissed,
      'watchdog_fired': timeline.watchdogFired,
      'ice_restarts': timeline.iceRestarts,
    };
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.round();
    return null;
  }
}

/// Milestones and flags gathered from one connect attempt's debug events.
/// The first occurrence of each milestone wins.
class _ConnectTimeline {
  _ConnectTimeline({required this.relayDetected});

  DateTime? tStart;
  DateTime? tOfferSent;
  DateTime? tAnswerApplied;
  DateTime? tIceConnected;
  DateTime? tChannelOpen;
  int? turnFetchMs;
  String? profile;
  var turnDeadlineMissed = false;
  var watchdogFired = false;
  var iceRestarts = 0;
  bool relayDetected;

  void add(WebRTCDebugEvent event) {
    final ts = event.timestamp;
    switch (event.stage) {
      case 'connect_turn_refresh_started':
      case 'connect_requested':
      case 'offer_handling_started':
        tStart ??= ts;
        break;
      case 'connect_turn_refresh_completed':
        turnFetchMs ??= ConnectionTimingReport._asInt(event.data['elapsedMs']);
        break;
      case 'connect_configuration_built':
        profile ??= event.data['connectionProfile']?.toString();
        break;
      case 'turn_deadline_missed':
        turnDeadlineMissed = true;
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
      case 'ice_stalled_watchdog_triggered':
        watchdogFired = true;
        relayDetected = true;
        break;
      case 'relay_configuration_applied':
        relayDetected = true;
        break;
      case 'ice_restart_offer_created':
        iceRestarts++;
        break;
    }
  }
}
