part of 'transfer_request_service.dart';

extension TransferRequestServiceRequests on TransferRequestService {
  void _listenToRequests(String uid) {
    _requestsSub?.cancel();
    final ref = _db.ref('users/$uid/transfer_requests');

    // Listen for pending requests only to avoid unbounded payload growth
    _requestsSub = ref.orderByChild('status').equalTo('pending').onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) {
        _incomingRequests.clear();
        return;
      }

      final requests = <Map<String, dynamic>>[];
      data.forEach((key, value) {
        final map = Map<String, dynamic>.from(value as Map);
        map['id'] = key;
        // The server-side query should only return pending requests,
        // but we double check defensively.
        if (map['status'] == 'pending') {
          requests.add(map);
        }
      });

      // Sort by timestamp asc — handle oldest first
      requests
          .sort((a, b) => (a['timestamp'] ?? 0).compareTo(b['timestamp'] ?? 0));
      _incomingRequests.assignAll(requests);
    });
  }

  Future<String> sendRequest({
    required String recipientUid,
    required String fileName,
    required int fileSize,
    String? senderTransferId,
    List<Map<String, dynamic>>? files,
  }) async {
    final sender = _authService.currentUser;
    if (sender == null) throw Exception('Not authenticated');

    final callable = _functions.httpsCallable('CreateTransferRequest');
    final result = await _callWithRetry(() {
      return callable.call({
        'recipientUid': recipientUid,
        'fileName': fileName,
        'fileSize': fileSize,
        'senderTransferId': senderTransferId,
        if (files != null) 'files': files,
      });
    });

    final requestId = (result.data as Map?)?['requestId'] as String?;
    if (requestId == null) {
      throw Exception('Failed to create transfer request');
    }
    return requestId;
  }

  Future<void> acceptRequest(String requestId, String myDeviceId) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;

    final callable = _functions.httpsCallable('RespondTransferRequest');
    await _callWithRetry(() {
      return callable.call({
        'requestId': requestId,
        'action': 'accepted',
        'acceptedDeviceId': myDeviceId,
      });
    });
  }

  Future<void> rejectRequest(String requestId) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;

    final callable = _functions.httpsCallable('RespondTransferRequest');
    await _callWithRetry(() {
      return callable.call({
        'requestId': requestId,
        'action': 'rejected',
      });
    });
  }

  // Sender listens to a specific request key to see if it's accepted
  Stream<DatabaseEvent> watchRequest(String recipientUid, String requestId) {
    return _db.ref('users/$recipientUid/transfer_requests/$requestId').onValue;
  }

  /// Deletes a finished request node from RTDB to prevent unbounded growth
  /// and avoid stale re-triggers on the next app start.
  Future<void> deleteRequest(String requestId, {String? recipientUid}) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;
    final callable = _functions.httpsCallable('RespondTransferRequest');
    await _callWithRetry(() {
      return callable.call({
        'requestId': requestId,
        'action': 'delete',
        if (recipientUid != null) 'recipientUid': recipientUid,
      });
    });
  }
}
