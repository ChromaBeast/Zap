part of '../webrtc_manager.dart';

extension WebRTCConnectionDiagnosticsHelpers on WebRTCManager {
  String? _readStatValue(Map<dynamic, dynamic> values, List<String> keys) {
    for (final key in keys) {
      if (values.containsKey(key) && values[key] != null) {
        return values[key].toString();
      }
    }
    return null;
  }

  bool _readBoolStat(Map<dynamic, dynamic> values, List<String> keys) {
    final raw = _readStatValue(values, keys);
    return raw == 'true' || raw == '1';
  }

  WebRTCConnectionRoute _classifyConnectionRoute({
    required String? localCandidateType,
    required String? remoteCandidateType,
    required String? localAddress,
    required String? remoteAddress,
  }) {
    final localType = (localCandidateType ?? '').toLowerCase();
    final remoteType = (remoteCandidateType ?? '').toLowerCase();

    if (localType == 'relay' || remoteType == 'relay') {
      return WebRTCConnectionRoute.relayed;
    }

    final hostOnly = localType == 'host' && remoteType == 'host';
    if (hostOnly &&
        _isPrivateAddress(localAddress) &&
        _isPrivateAddress(remoteAddress)) {
      return WebRTCConnectionRoute.localNetwork;
    }

    if (localType.isNotEmpty || remoteType.isNotEmpty) {
      return WebRTCConnectionRoute.directInternet;
    }

    return WebRTCConnectionRoute.unknown;
  }

  bool _isPrivateAddress(String? address) {
    if (address == null || address.isEmpty) return false;
    final normalized = address
        .replaceAll('[', '')
        .replaceAll(']', '')
        .split(':')
        .first
        .trim()
        .toLowerCase();

    if (normalized.startsWith('10.') ||
        normalized.startsWith('192.168.') ||
        RegExp(r'^172\.(1[6-9]|2\d|3[0-1])\.').hasMatch(normalized)) {
      return true;
    }

    if (normalized == 'localhost' ||
        normalized.startsWith('127.') ||
        normalized == '::1' ||
        normalized.startsWith('fd') ||
        normalized.startsWith('fc') ||
        normalized.startsWith('fe80:')) {
      return true;
    }

    return false;
  }

  String _buildTurnDiagnosticsSummary({
    required WebRTCConnectionRoute route,
    required String? localCandidateType,
    required String? remoteCandidateType,
    required String? localAddress,
    required String? remoteAddress,
  }) {
    final existing = turnDiagnostics.value;
    final parts = <String>[];
    if (existing.isNotEmpty) {
      parts.add(existing);
    }
    parts.add('route=${route.label}');
    if (localCandidateType != null && localCandidateType.isNotEmpty) {
      parts.add('localType=$localCandidateType');
    }
    if (remoteCandidateType != null && remoteCandidateType.isNotEmpty) {
      parts.add('remoteType=$remoteCandidateType');
    }
    if (localAddress != null && localAddress.isNotEmpty) {
      parts.add('localAddr=$localAddress');
    }
    if (remoteAddress != null && remoteAddress.isNotEmpty) {
      parts.add('remoteAddr=$remoteAddress');
    }
    return parts.join(' | ');
  }
}
