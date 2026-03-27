part of '../webrtc_manager.dart';

extension WebRTCTransferLoggingPretty on WebRTCManager {
  String? _buildPrettySessionLine(
    String stage,
    String? transferId,
    Map<String, dynamic> data,
  ) {
    const prettyStages = {
      'transfer_admission_acquired',
      'connect_requested',
      'offer_sent',
      'answer_sent',
      'selected_candidate_pair',
      'data_channel_state_changed',
      'wait_open_completed',
      'wait_open_failed_state',
      'wait_open_timed_out',
      'send_started',
      'send_end_sent',
      'receive_metadata',
      'receive_finalize_saved',
      'receive_finalize_web_saved',
      'receive_finalize_fallback_path',
      'transfer_admission_released',
      'connection_artifacts_reset',
    };
    if (!prettyStages.contains(stage)) return null;

    final summary = [
      '[${DateTime.now().toIso8601String()}]',
      _prettyStageLabel(stage),
      'tx=${transferId ?? '-'}',
      'sess=${data['sessionId'] ?? '-'}',
      'peer=${data['remoteDeviceId'] ?? '-'}',
      'role=${(data['initiator'] == true) ? 'initiator' : 'receiver'}',
      'conn=${_shortValue(data['connectionState'])}',
      'ice=${_shortValue(data['iceConnectionState'])}',
      'dc=${_shortValue(data['dataChannelState'])}',
      if (data['route'] != null) 'net=${data['route']}',
      if (data['candidateType'] != null) 'cand=${data['candidateType']}',
      if (data['localCandidateType'] != null &&
          data['remoteCandidateType'] != null)
        'pair=${data['localCandidateType']}->${data['remoteCandidateType']}',
      if (data['localAddress'] != null && data['remoteAddress'] != null)
        'path=${data['localAddress']}=>${data['remoteAddress']}',
      if (data['state'] != null && stage == 'data_channel_state_changed')
        'state=${_shortValue(data['state'])}',
      if (data['forceRelay'] != null)
        'route=${data['forceRelay'] == true ? 'relay' : 'direct'}',
      if (data['fileName'] != null) 'file="${data['fileName']}"',
      if (data['path'] != null) 'path="${data['path']}"',
      if (data['reason'] != null) 'reason=${data['reason']}',
    ];
    return '=== ${summary.join(' | ')} ===';
  }

  String _prettyStageLabel(String stage) {
    switch (stage) {
      case 'transfer_admission_acquired':
        return 'SESSION START';
      case 'connect_requested':
        return 'CONNECT';
      case 'offer_sent':
        return 'OFFER';
      case 'answer_sent':
        return 'ANSWER';
      case 'selected_candidate_pair':
        return 'SELECTED PAIR';
      case 'data_channel_state_changed':
        return 'DATA CHANNEL';
      case 'wait_open_completed':
        return 'CHANNEL OPEN';
      case 'wait_open_failed_state':
        return 'CHANNEL FAILED';
      case 'wait_open_timed_out':
        return 'CHANNEL TIMEOUT';
      case 'send_started':
        return 'SEND START';
      case 'send_end_sent':
        return 'SEND DONE';
      case 'receive_metadata':
        return 'RECEIVE START';
      case 'receive_finalize_saved':
      case 'receive_finalize_web_saved':
      case 'receive_finalize_fallback_path':
        return 'RECEIVE DONE';
      case 'transfer_admission_released':
        return 'SESSION END';
      case 'connection_artifacts_reset':
        return 'SESSION RESET';
      default:
        return stage.toUpperCase();
    }
  }

  String _shortValue(Object? value) {
    final text = value?.toString() ?? '-';
    final lastDot = text.split('.').last;
    return lastDot
        .replaceAll('RTCPeerConnectionState', '')
        .replaceAll('RTCIceConnectionState', '');
  }
}
