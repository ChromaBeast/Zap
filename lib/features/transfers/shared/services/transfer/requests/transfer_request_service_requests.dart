part of 'transfer_request_service.dart';

extension TransferRequestServiceRequests on TransferRequestService {
  Future<void> refreshPendingRequests() async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;

    final path = 'users/$uid/transfer_requests';
    final ref = _db.ref(path);

    try {
      final snapshot =
          await ref.orderByChild('status').equalTo('pending').get();
      final data = snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) {
        _dismissNoLongerPendingRequests(const <String>{});
        _incomingRequests.clear();
        return;
      }

      final requests = <TransferRequest>[];
      data.forEach((key, value) {
        if (value is Map) {
          final request = TransferRequest.fromMap(key.toString(), value);
          if (request.isPending) {
            requests.add(request);
          }
        }
      });

      requests.sort((a, b) => (a.timestamp ?? 0).compareTo(b.timestamp ?? 0));
      _dismissNoLongerPendingRequests(
        requests.map((request) => request.id).toSet(),
      );
      _incomingRequests.assignAll(requests);
    } catch (error) {
      _incomingRequests.clear();
      logReadError('refresh', path, error);
      if (isPermissionDeniedReadError(error)) {
        return;
      }
      rethrow;
    }
  }

  void _listenToRequests(String uid) {
    _requestsSub?.cancel();
    final path = 'users/$uid/transfer_requests';
    final ref = _db.ref(path);

    // Listen for pending requests only to avoid unbounded payload growth
    final pendingStream = ref
        .orderByChild('status')
        .equalTo('pending')
        .onValue
        .handleError((Object error, StackTrace stackTrace) {
      _dismissNoLongerPendingRequests(const <String>{});
      _incomingRequests.clear();
      logReadError('listen', path, error);
    });

    _requestsSub = pendingStream.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) {
        _dismissNoLongerPendingRequests(const <String>{});
        _incomingRequests.clear();
        return;
      }

      final requests = <TransferRequest>[];
      data.forEach((key, value) {
        if (value is Map) {
          final request = TransferRequest.fromMap(key.toString(), value);
          if (request.isPending) {
            requests.add(request);
          }
        }
      });

      // Sort by timestamp asc — handle oldest first
      requests.sort((a, b) => (a.timestamp ?? 0).compareTo(b.timestamp ?? 0));
      _dismissNoLongerPendingRequests(
        requests.map((request) => request.id).toSet(),
      );
      _incomingRequests.assignAll(requests);
    }, onError: (Object error) {
      _incomingRequests.clear();
      logReadError('listen', path, error);
    }, cancelOnError: true);
  }

  Future<String> sendRequest({
    required String recipientUid,
    required String fileName,
    required int fileSize,
    String? senderTransferId,
    List<TransferRequestFile>? files,
    String? senderDeviceId,
    String? recipientDeviceId,
  }) async {
    final result = await sendRequestDetailed(
      recipientUid: recipientUid,
      fileName: fileName,
      fileSize: fileSize,
      senderTransferId: senderTransferId,
      files: files,
      senderDeviceId: senderDeviceId,
      recipientDeviceId: recipientDeviceId,
    );
    return result.requestId;
  }

  /// Like [sendRequest] but also reports whether the server already notified
  /// the recipient, so the caller can skip a redundant nudge.
  Future<CreateTransferRequestResult> sendRequestDetailed({
    required String recipientUid,
    required String fileName,
    required int fileSize,
    String? senderTransferId,
    List<TransferRequestFile>? files,
    String? senderDeviceId,
    String? recipientDeviceId,
  }) async {
    final sender = _authService.currentUser;
    if (sender == null) throw Exception('Not authenticated');
    await _authGuard(requireVerifiedEmail: true);

    final payload = CreateTransferRequestPayload(
      recipientUid: recipientUid,
      senderDeviceId: senderDeviceId,
      recipientDeviceId: recipientDeviceId,
      fileName: fileName,
      fileSize: fileSize,
      senderTransferId: senderTransferId,
      files: files,
    );
    final result = await _callWithRetry(() {
      return zapInvokeFunction(
          _functions, 'CreateTransferRequest', payload.toJson());
    });

    return CreateTransferRequestResult.fromCallableResult(result);
  }

  Future<void> acceptRequest(
    String requestId,
    String myDeviceId, {
    List<String>? acceptedSenderTransferIds,
  }) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;
    await _authGuard(requireVerifiedEmail: true);

    final payload = RespondTransferRequestPayload(
      requestId: requestId,
      action: 'accepted',
      acceptedDeviceId: myDeviceId,
      acceptedSenderTransferIds: acceptedSenderTransferIds,
    );
    await _callWithRetry(() {
      return zapInvokeFunction(
          _functions, 'RespondTransferRequest', payload.toJson());
    });
  }

  /// Whether an [acceptRequest] that ended in [error] took effect all the
  /// same. A lost answer says nothing, so the request itself is read; a clear
  /// refusal from the server is taken at its word. Pass the same
  /// [acceptedSenderTransferIds] as to [acceptRequest]: an earlier accept of
  /// other files is not this one.
  Future<bool> acceptTookEffect(
    String requestId,
    String myDeviceId,
    Object error, {
    List<String>? acceptedSenderTransferIds,
  }) async {
    const unclear = {
      'unavailable',
      'deadline-exceeded',
      'internal',
      'unknown',
      'cancelled',
    };
    if (error is ZapCallableException && !unclear.contains(error.code)) {
      return false;
    }
    final uid = _authService.currentUser?.uid;
    if (uid == null) return false;
    final path = 'users/$uid/transfer_requests/$requestId';
    try {
      final snapshot =
          await _db.ref(path).get().timeout(const Duration(seconds: 5));
      final value = snapshot.value;
      if (value is! Map) return false;
      final request = TransferRequest.fromMap(requestId, value);
      final expected = {...?acceptedSenderTransferIds}..remove('');
      final recorded = request.acceptedSenderTransferIds.toSet();
      return request.status == TransferRequestStatus.accepted &&
          request.acceptedDeviceId == myDeviceId &&
          recorded.length == expected.length &&
          recorded.containsAll(expected);
    } catch (readError) {
      logReadError('confirm', path, readError);
      return false;
    }
  }

  Future<void> rejectRequest(String requestId) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;
    await _authGuard(requireVerifiedEmail: true);

    const action = 'rejected';
    await _callWithRetry(() {
      return zapInvokeFunction(
          _functions,
          'RespondTransferRequest',
          RespondTransferRequestPayload(requestId: requestId, action: action)
              .toJson());
    });
  }

  Future<void> cancelRequest(String requestId, {String? recipientUid}) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;
    await _authGuard(requireVerifiedEmail: true);

    final payload = RespondTransferRequestPayload(
      requestId: requestId,
      action: 'cancelled',
      recipientUid: recipientUid,
    );
    await _callWithRetry(() {
      return zapInvokeFunction(
          _functions, 'RespondTransferRequest', payload.toJson());
    });
  }

  // Sender listens to a specific request key to see if it's accepted
  Stream<TransferRequest?> watchRequest(String recipientUid, String requestId) {
    final path = 'users/$recipientUid/transfer_requests/$requestId';
    final ref = _db.ref(path);
    return Stream.multi((controller) {
      final subscription = ref.onValue.listen((event) {
        final value = event.snapshot.value;
        if (value is! Map) {
          controller.add(null);
          return;
        }
        controller.add(TransferRequest.fromMap(requestId, value));
      }, onError: (Object error) {
        logReadError('watch', path, error);
        controller.addError(error);
        controller.close();
      }, cancelOnError: true);

      controller.onCancel = () => subscription.cancel();
    });
  }

  void _dismissNoLongerPendingRequests(Set<String> nextPendingIds) {
    final resolvedIds = _lastPendingRequestIds.difference(nextPendingIds);
    _lastPendingRequestIds
      ..clear()
      ..addAll(nextPendingIds);
    if (resolvedIds.isEmpty || !Zap.isRegistered<NotificationService>()) {
      return;
    }
    final notifications = Zap.find<NotificationService>();
    for (final requestId in resolvedIds) {
      unawaited(notifications.dismissTransferRequestNotification(requestId));
    }
  }
}
