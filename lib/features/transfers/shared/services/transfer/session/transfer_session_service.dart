import 'package:cloud_functions/cloud_functions.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:zap/shared/services/firebase/functions_auth_guard.dart';
import 'package:zap/shared/services/system/cloud_functions/zap_function_calls.dart';

class TransferSessionService extends AppResource {
  static const int _keepAliveThrottleMs = 5 * 60 * 1000;

  /// Nullable so Windows can run without the cloud_functions plugin; when
  /// null, [zapInvokeFunction] routes calls over its desktop REST fallback.
  final FirebaseFunctions? _functions;
  final AuthService _authService;
  final Future<void> Function({bool requireVerifiedEmail}) _authGuard;
  final Map<String, int> _lastKeepAliveAt = <String, int>{};

  TransferSessionService({
    FirebaseFunctions? functions,
    AuthService? authService,
    Future<void> Function({bool requireVerifiedEmail})? authGuard,
  })  : _functions = functions,
        _authService = authService ?? Zap.find<AuthService>(),
        _authGuard = authGuard ?? ensureCallableAuthReady;

  Future<String> createSession({
    required String recipientUid,
    required String recipientDeviceId,
    required String senderDeviceId,
    String? transferId,
    String? friendRequestId,
  }) async {
    final result = await createSessionResult(
      recipientUid: recipientUid,
      recipientDeviceId: recipientDeviceId,
      senderDeviceId: senderDeviceId,
      transferId: transferId,
      friendRequestId: friendRequestId,
    );
    return result.transferId;
  }

  Future<TransferSessionCreateResult> createSessionResult({
    required String recipientUid,
    required String recipientDeviceId,
    required String senderDeviceId,
    String? transferId,
    String? friendRequestId,
  }) async {
    await _authGuard(requireVerifiedEmail: true);
    final result = await _callWithAuthRetry(() {
      return zapInvokeFunction(_functions, 'CreateTransferSession', {
        'recipientUid': recipientUid,
        'recipientDeviceId': recipientDeviceId,
        'senderDeviceId': senderDeviceId,
        if (transferId != null) 'transferId': transferId,
        if (friendRequestId != null) 'friendRequestId': friendRequestId,
      });
    });

    final data = result as Map?;
    final sessionId = data?['transferId'] as String?;
    if (sessionId == null || sessionId.isEmpty) {
      throw Exception('Failed to create transfer session');
    }
    final authorizationMode = (data?['authorizationMode'] as String?) ??
        TransferAuthorizationMode.unknown;
    final networkHintHash = data?['networkHintHash'] as String?;
    final expiresAt = (data?['expiresAt'] as num?)?.toInt();
    final lanSecret = data?['lanSecret'] as String?;

    final senderUid = _authService.currentUser?.uid;
    TransferSessionRecord? sessionRecord;
    if (senderUid != null) {
      final now = DateTime.now().millisecondsSinceEpoch;
      sessionRecord = TransferSessionRecord(
        senderUid: senderUid,
        recipientUid: recipientUid,
        recipientDeviceId: recipientDeviceId,
        senderDeviceId: senderDeviceId,
        createdAt: now,
        expiresAt: expiresAt ?? now,
        status: TransferProgressStatus.pending,
        authorizationMode: authorizationMode,
        networkHintHash: networkHintHash,
        lanSecret: lanSecret,
        friendRequestId: friendRequestId,
      );
    }

    return TransferSessionCreateResult(
      transferId: sessionId,
      sessionRecord: sessionRecord,
    );
  }

  Future<void> keepAliveActiveSession(String transferId) async {
    if (!_authService.hasVerifiedSession || transferId.isEmpty) {
      return;
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final lastKeepAliveAt = _lastKeepAliveAt[transferId];
    if (lastKeepAliveAt != null &&
        now - lastKeepAliveAt < _keepAliveThrottleMs) {
      return;
    }

    _lastKeepAliveAt[transferId] = now;
    try {
      await _authGuard(requireVerifiedEmail: true);
      await _callWithAuthRetry(() {
        return zapInvokeFunction(
            _functions, 'KeepTransferSessionAlive', {'transferId': transferId});
      });
    } catch (error) {
      _lastKeepAliveAt.remove(transferId);
      // Log the error only: the transferId is PII-adjacent and would
      // end up in Crashlytics breadcrumbs on every user's device.
      Zap.log('TransferSessionService keepalive failed: $error');
    }
  }

  /// Best-effort removal of a session that was never used, so its LAN secret
  /// does not stay valid until expiry. Failures are logged, never thrown: the
  /// session still expires on its own.
  Future<void> cancelSession(String transferId) async {
    if (transferId.isEmpty) return;
    _lastKeepAliveAt.remove(transferId);
    try {
      await _authGuard(requireVerifiedEmail: true);
      await _callWithAuthRetry(() {
        return zapInvokeFunction(
            _functions, 'CancelTransferSession', {'transferId': transferId});
      });
    } catch (error) {
      Zap.log('TransferSessionService cancel failed: $error');
    }
  }

  void clearKeepAliveState(String transferId) {
    _lastKeepAliveAt.remove(transferId);
  }

  Future<T> _callWithAuthRetry<T>(
    Future<T> Function() action,
  ) async {
    try {
      return await action();
    } on ZapCallableException catch (error) {
      if (error.code != 'unauthenticated') rethrow;
      Zap.log(
        'TransferSessionService callable returned unauthenticated; '
        'refreshing auth token and retrying once.',
      );
      await _authGuard(requireVerifiedEmail: true);
      return await action();
    }
  }
}
