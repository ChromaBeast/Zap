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

    // A peer on the same network can also show up as `prflx`, when its check
    // arrives before its candidate, or on its public IPv6 address.
    const onLink = {'host', 'prflx'};
    if (onLink.contains(localType) &&
        onLink.contains(remoteType) &&
        (_isPrivateAddress(localAddress) && _isPrivateAddress(remoteAddress) ||
            _sameIpv6Network(localAddress, remoteAddress))) {
      return WebRTCConnectionRoute.localNetwork;
    }

    if (localType.isNotEmpty || remoteType.isNotEmpty) {
      return WebRTCConnectionRoute.directInternet;
    }

    return WebRTCConnectionRoute.unknown;
  }

  /// Whether both are IPv6 addresses with the same /64 network prefix.
  bool _sameIpv6Network(String? local, String? remote) {
    List<int>? prefix(String? address) {
      final bare = (address ?? '').replaceAll(RegExp(r'[\[\]]|%.*$'), '');
      if (!bare.contains(':')) return null;
      try {
        return Uri.parseIPv6Address(bare).sublist(0, 8);
      } on FormatException {
        return null;
      }
    }

    final a = prefix(local);
    final b = prefix(remote);
    return a != null && b != null && listEquals(a, b);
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
