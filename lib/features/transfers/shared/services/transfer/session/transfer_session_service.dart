import 'package:cloud_functions/cloud_functions.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:zap/shared/services/firebase/functions_auth_guard.dart';

class TransferSessionService extends AppResource {
  static const int _keepAliveThrottleMs = 5 * 60 * 1000;

  final FirebaseFunctions _functions;
  final AuthService _authService;
  final Future<void> Function({bool requireVerifiedEmail}) _authGuard;
  final Map<String, int> _lastKeepAliveAt = <String, int>{};

  TransferSessionService({
    FirebaseFunctions? functions,
    AuthService? authService,
    Future<void> Function({bool requireVerifiedEmail})? authGuard,
  })  : _functions = functions ?? FirebaseFunctions.instance,
        _authService = authService ?? Zap.find<AuthService>(),
        _authGuard = authGuard ?? ensureCallableAuthReady;

  Future<String> createSession({
    required String recipientUid,
    required String recipientDeviceId,
    required String senderDeviceId,
    String? transferId,
  }) async {
    final result = await createSessionResult(
      recipientUid: recipientUid,
      recipientDeviceId: recipientDeviceId,
      senderDeviceId: senderDeviceId,
      transferId: transferId,
    );
    return result.transferId;
  }

  Future<TransferSessionCreateResult> createSessionResult({
    required String recipientUid,
    required String recipientDeviceId,
    required String senderDeviceId,
    String? transferId,
  }) async {
    await _authGuard(requireVerifiedEmail: true);
    final callable = _functions.httpsCallable('CreateTransferSession');
    final result = await _callWithAuthRetry(() {
      return callable.call({
        'recipientUid': recipientUid,
        'recipientDeviceId': recipientDeviceId,
        'senderDeviceId': senderDeviceId,
        if (transferId != null) 'transferId': transferId,
      });
    });

    final sessionId = (result.data as Map?)?['transferId'] as String?;
    if (sessionId == null || sessionId.isEmpty) {
      throw Exception('Failed to create transfer session');
    }
    final authorizationMode =
        ((result.data as Map?)?['authorizationMode'] as String?) ??
            TransferAuthorizationMode.unknown;
    final networkHintHash =
        (result.data as Map?)?['networkHintHash'] as String?;
    final expiresAt = ((result.data as Map?)?['expiresAt'] as num?)?.toInt();

    final senderUid = _authService.currentUser?.uid;
    TransferSessionRecord? sessionRecord;
    if (senderUid != null) {
      final now = DateTime.now().millisecondsSinceEpoch;
      sessionRecord = TransferSessionRecord(
        recipientUid: recipientUid,
        recipientDeviceId: recipientDeviceId,
        senderDeviceId: senderDeviceId,
        createdAt: now,
        expiresAt: expiresAt ?? now,
        status: TransferProgressStatus.pending,
        authorizationMode: authorizationMode,
        networkHintHash: networkHintHash,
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
      final callable = _functions.httpsCallable('KeepTransferSessionAlive');
      await _callWithAuthRetry(() {
        return callable.call({'transferId': transferId});
      });
    } catch (error) {
      _lastKeepAliveAt.remove(transferId);
      Zap.log(
        'TransferSessionService keepalive failed for $transferId: $error',
      );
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
    } on FirebaseFunctionsException catch (error) {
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
