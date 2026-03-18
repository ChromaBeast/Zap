part of 'transfer_request_service.dart';

extension TransferRequestServiceRequests on TransferRequestService {
  Future<void> refreshPendingRequests() async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;

    final ref = _db.ref('users/$uid/transfer_requests');
    final snapshot = await ref.orderByChild('status').equalTo('pending').get();
    final data = snapshot.value as Map<dynamic, dynamic>?;
    if (data == null) {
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
    _incomingRequests.assignAll(requests);
  }

  void _listenToRequests(String uid) {
    _requestsSub?.cancel();
    final ref = _db.ref('users/$uid/transfer_requests');

    // Listen for pending requests only to avoid unbounded payload growth
    _requestsSub =
        ref.orderByChild('status').equalTo('pending').onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) {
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
      _incomingRequests.assignAll(requests);
    }, onError: (e) {
      _incomingRequests.clear();
      Get.log(
          'TransferRequestService: listen failed for users/$uid/transfer_requests: $e');
    });
  }

  Future<String> sendRequest({
    required String recipientUid,
    required String fileName,
    required int fileSize,
    String? senderTransferId,
    List<TransferRequestFile>? files,
  }) async {
    final sender = _authService.currentUser;
    if (sender == null) throw Exception('Not authenticated');

    final callable = _functions.httpsCallable('CreateTransferRequest');
    final payload = CreateTransferRequestPayload(
      recipientUid: recipientUid,
      fileName: fileName,
      fileSize: fileSize,
      senderTransferId: senderTransferId,
      files: files,
    );
    final result = await _callWithRetry(() {
      return callable.call(payload.toJson());
    });

    return CreateTransferRequestResult.fromCallableResult(result.data).requestId;
  }

  Future<void> acceptRequest(String requestId, String myDeviceId) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;

    final callable = _functions.httpsCallable('RespondTransferRequest');
    final payload = RespondTransferRequestPayload(
      requestId: requestId,
      action: 'accepted',
      acceptedDeviceId: myDeviceId,
    );
    await _callWithRetry(() {
      return callable.call(payload.toJson());
    });
  }

  Future<void> rejectRequest(String requestId) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;

    final callable = _functions.httpsCallable('RespondTransferRequest');
    const action = 'rejected';
    await _callWithRetry(() {
      return callable.call(
          RespondTransferRequestPayload(requestId: requestId, action: action)
              .toJson());
    });
  }

  Future<void> cancelRequest(String requestId, {String? recipientUid}) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;

    final callable = _functions.httpsCallable('RespondTransferRequest');
    final payload = RespondTransferRequestPayload(
      requestId: requestId,
      action: 'cancelled',
      recipientUid: recipientUid,
    );
    await _callWithRetry(() {
      return callable.call(payload.toJson());
    });
  }

  // Sender listens to a specific request key to see if it's accepted
  Stream<TransferRequest?> watchRequest(String recipientUid, String requestId) {
    return _db
        .ref('users/$recipientUid/transfer_requests/$requestId')
        .onValue
        .map((event) {
      final value = event.snapshot.value;
      if (value is! Map) return null;
      return TransferRequest.fromMap(requestId, value);
    });
  }

  /// Deletes a finished request node from RTDB to prevent unbounded growth
  /// and avoid stale re-triggers on the next app start.
  Future<void> deleteRequest(String requestId, {String? recipientUid}) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;
    final callable = _functions.httpsCallable('RespondTransferRequest');
    final payload = RespondTransferRequestPayload(
      requestId: requestId,
      action: 'delete',
      recipientUid: recipientUid,
    );
    await _callWithRetry(() {
      return callable.call(payload.toJson());
    });
  }
}
