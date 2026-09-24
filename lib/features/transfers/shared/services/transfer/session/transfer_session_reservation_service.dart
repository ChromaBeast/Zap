import 'dart:async';

import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_service.dart';

class TransferSessionReservationService extends AppResource {
  static const Duration _fallbackReservationTtl = Duration(minutes: 2);

  final TransferSessionService _sessionService;
  final Map<String, _ReservedTransferSession> _reservations = {};

  TransferSessionReservationService({
    TransferSessionService? sessionService,
  }) : _sessionService = sessionService ?? Zap.find<TransferSessionService>();

  Future<TransferSessionCreateResult> reserveSession({
    required String recipientUid,
    required String recipientDeviceId,
    required String senderDeviceId,
  }) {
    final key = _reservationKey(
      recipientUid: recipientUid,
      recipientDeviceId: recipientDeviceId,
      senderDeviceId: senderDeviceId,
    );
    final existing = _reservations[key];
    if (existing != null && !existing.isExpired) {
      return existing.future;
    }

    final createdAt = DateTime.now();
    final future = _sessionService.createSessionResult(
      recipientUid: recipientUid,
      recipientDeviceId: recipientDeviceId,
      senderDeviceId: senderDeviceId,
    );
    _reservations[key] = _ReservedTransferSession(
      future: future,
      createdAt: createdAt,
    );

    unawaited(future.then<void>(
      (_) {},
      onError: (_, __) {
        final current = _reservations[key];
        if (identical(current?.future, future)) {
          _reservations.remove(key);
        }
      },
    ));
    return future;
  }

  Future<TransferSessionCreateResult?> takeReservedSession({
    required String recipientUid,
    required String recipientDeviceId,
    required String senderDeviceId,
  }) async {
    final key = _reservationKey(
      recipientUid: recipientUid,
      recipientDeviceId: recipientDeviceId,
      senderDeviceId: senderDeviceId,
    );
    final existing = _reservations[key];
    if (existing == null || existing.isExpired) {
      _reservations.remove(key);
      return null;
    }

    _reservations.remove(key);
    return existing.future;
  }

  Future<TransferSessionCreateResult> consumeOrCreateSession({
    required String recipientUid,
    required String recipientDeviceId,
    required String senderDeviceId,
    String? friendRequestId,
  }) async {
    if (friendRequestId != null) {
      return _sessionService.createSessionResult(
        recipientUid: recipientUid,
        recipientDeviceId: recipientDeviceId,
        senderDeviceId: senderDeviceId,
        friendRequestId: friendRequestId,
      );
    }
    final reserved = await takeReservedSession(
      recipientUid: recipientUid,
      recipientDeviceId: recipientDeviceId,
      senderDeviceId: senderDeviceId,
    );
    if (reserved != null) {
      return reserved;
    }
    return _sessionService.createSessionResult(
      recipientUid: recipientUid,
      recipientDeviceId: recipientDeviceId,
      senderDeviceId: senderDeviceId,
    );
  }

  void invalidateSession({
    required String recipientUid,
    required String recipientDeviceId,
    required String senderDeviceId,
  }) {
    _reservations.remove(_reservationKey(
      recipientUid: recipientUid,
      recipientDeviceId: recipientDeviceId,
      senderDeviceId: senderDeviceId,
    ));
  }

  @override
  void onClose() {
    _reservations.clear();
    super.onClose();
  }

  String _reservationKey({
    required String recipientUid,
    required String recipientDeviceId,
    required String senderDeviceId,
  }) {
    return '$recipientUid|$recipientDeviceId|$senderDeviceId';
  }
}

class _ReservedTransferSession {
  const _ReservedTransferSession({
    required this.future,
    required this.createdAt,
  });

  final Future<TransferSessionCreateResult> future;
  final DateTime createdAt;

  bool get isExpired {
    final now = DateTime.now();
    if (now.isAfter(createdAt
        .add(TransferSessionReservationService._fallbackReservationTtl))) {
      return true;
    }
    return false;
  }
}
