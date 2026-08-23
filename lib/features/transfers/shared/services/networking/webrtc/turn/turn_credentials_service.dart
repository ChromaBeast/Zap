import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:zap/shared/services/system/cloud_functions/zap_function_calls.dart';
import 'package:zap/shared/services/system/notification/notification_service.dart'
    as sys;
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/firebase/functions_auth_guard.dart';

class TurnCredentials {
  TurnCredentials({
    required this.username,
    required this.credential,
    required this.expiresAt,
    required this.urls,
  });

  factory TurnCredentials.fromCallableData(
    dynamic data, {
    required DateTime now,
  }) {
    if (data is! Map) {
      throw const FormatException('TURN credentials response must be a map');
    }

    final username = data['username']?.toString().trim() ?? '';
    final credential = data['credential']?.toString().trim() ?? '';
    final expiresAtRaw = data['expiresAt'];
    final expiresAtMillis = expiresAtRaw is num ? expiresAtRaw.toInt() : null;

    if (username.isEmpty || credential.isEmpty || expiresAtMillis == null) {
      throw const FormatException('TURN credentials response is incomplete');
    }

    final expiresAt = DateTime.fromMillisecondsSinceEpoch(expiresAtMillis);
    if (!expiresAt.isAfter(now)) {
      throw const FormatException('TURN credentials are already expired');
    }

    final urlsRaw = data['urls'];
    final urls = <String>[];
    if (urlsRaw is List) {
      for (final url in urlsRaw) {
        if (url is String && url.trim().isNotEmpty) {
          urls.add(url.trim());
        }
      }
    }

    return TurnCredentials(
      username: username,
      credential: credential,
      expiresAt: expiresAt,
      urls: urls,
    );
  }

  static const Duration expirySkew = Duration(seconds: 60);

  final String username;
  final String credential;
  final DateTime expiresAt;
  final List<String> urls;

  bool needsRefreshAt(
    DateTime now, {
    Duration refreshWindow = expirySkew,
  }) =>
      now.add(refreshWindow).isAfter(expiresAt);

  bool isExpiredAt(DateTime now) => !expiresAt.isAfter(now);
}

class TurnCredentialsService {
  TurnCredentialsService({
    FirebaseFunctions? functions,
    DateTime Function()? clock,
    bool Function()? hasAuthenticatedUser,
    Future<void> Function({bool requireVerifiedEmail})? authGuard,
  })  : _functions = functions ?? FirebaseFunctions.instance,
        _clock = clock ?? DateTime.now,
        _hasAuthenticatedUser =
            hasAuthenticatedUser ?? _defaultHasAuthenticatedUser,
        _authGuard = authGuard ?? ensureCallableAuthReady;

  static const Duration defaultTtl = Duration(hours: 1);
  static const Duration minTtl = Duration(minutes: 1);
  static const Duration maxTtl = Duration(hours: 6);

  final FirebaseFunctions _functions;
  final DateTime Function() _clock;
  final bool Function() _hasAuthenticatedUser;
  final Future<void> Function({bool requireVerifiedEmail}) _authGuard;

  TurnCredentials? _cachedCredentials;
  Future<TurnCredentials?>? _refresh;

  /// One-shot guard: the relay-unavailable notice is surfaced at most once
  /// per app session no matter how often refreshes fail.
  static bool _relayUnavailableNotified = false;

  void _notifyRelayUnavailableOnce() {
    if (_relayUnavailableNotified) return;
    _relayUnavailableNotified = true;
    if (!Zap.isRegistered<sys.SystemNoticeService>()) return;
    unawaited(
      Zap.find<sys.SystemNoticeService>().addNotice(
        title: 'Direct connections only',
        message:
            'Relay servers are unreachable right now. Transfers will use '
            'direct connections and may fail on strict networks.',
        type: 'turn_unavailable',
        metadata: 'turn_unavailable_session',
      ),
    );
  }

  Future<TurnCredentials?> getCredentials({
    bool force = false,
    Duration ttl = defaultTtl,
    Duration refreshWindow = TurnCredentials.expirySkew,
  }) async {
    if (!force) {
      final cachedCredentials = _cachedCredentials;
      if (cachedCredentials != null &&
          !cachedCredentials.needsRefreshAt(
            _clock(),
            refreshWindow: refreshWindow,
          )) {
        return cachedCredentials;
      }

      final inFlightRefresh = _refresh;
      if (inFlightRefresh != null) {
        return inFlightRefresh;
      }
    }

    if (!_hasAuthenticatedUser()) {
      return _fallbackCachedCredentials();
    }

    final refresh = () async {
      try {
        await _authGuard(requireVerifiedEmail: true);
        final result = await _invokeWithAuthRetry(
          'GetTurnCredentials',
          <String, Object>{
            'ttlSeconds': _normalizeTtl(ttl).inSeconds,
          },
        );

        final credentials = TurnCredentials.fromCallableData(
          result,
          now: _clock(),
        );
        _cachedCredentials = credentials;
        return credentials;
      } on ZapCallableException catch (error) {
        Zap.log('WebRTC: Failed to fetch TURN credentials: $error');
        _notifyRelayUnavailableOnce();
        return _fallbackCachedCredentials();
      } catch (error) {
        Zap.log('WebRTC: Failed to parse TURN credentials: $error');
        return _fallbackCachedCredentials();
      } finally {
        _refresh = null;
      }
    }();

    _refresh = refresh;
    return refresh;
  }

  void clearCache() {
    _cachedCredentials = null;
    _refresh = null;
  }

  bool cachedCredentialsExpireWithin(Duration window) {
    final cachedCredentials = _cachedCredentials;
    if (cachedCredentials == null) return true;
    return cachedCredentials.expiresAt.isBefore(_clock().add(window));
  }

  TurnCredentials? _fallbackCachedCredentials() {
    final cachedCredentials = _cachedCredentials;
    if (cachedCredentials != null && !cachedCredentials.isExpiredAt(_clock())) {
      return cachedCredentials;
    }
    return null;
  }

  Duration _normalizeTtl(Duration ttl) {
    if (ttl < minTtl) return minTtl;
    if (ttl > maxTtl) return maxTtl;
    return ttl;
  }

  static bool _defaultHasAuthenticatedUser() {
    if (!Zap.isRegistered<AuthService>()) {
      return true;
    }
    return Zap.find<AuthService>().hasVerifiedSession;
  }

  Future<dynamic> _invokeWithAuthRetry(
    String name,
    Map<String, Object> args,
  ) async {
    try {
      return await zapInvokeFunction(_functions, name, args);
    } on ZapCallableException catch (error) {
      if (error.code != 'unauthenticated') rethrow;
      Zap.log(
        'TurnCredentialsService: callable returned unauthenticated; '
        'refreshing auth token and retrying once.',
      );
      await _authGuard(requireVerifiedEmail: true);
      return await zapInvokeFunction(_functions, name, args);
    }
  }
}
