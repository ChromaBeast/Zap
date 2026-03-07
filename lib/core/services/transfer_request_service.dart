import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/auth_service.dart';

enum TransferRequestStatus { pending, accepted, rejected, cancelled, expired }

class TransferRequestService extends GetxService {
  final FirebaseDatabase _db;
  final AuthService _authService;

  TransferRequestService({
    FirebaseDatabase? db,
    AuthService? authService,
  })  : _db = db ?? FirebaseDatabase.instance,
        _authService = authService ?? Get.find<AuthService>();

  StreamSubscription? _requestsSub;
  final _incomingRequests = <Map<String, dynamic>>[].obs;
  RxList<Map<String, dynamic>> get incomingRequests => _incomingRequests;

  // Callback when a request is accepted by SOMEONE (could be me or another device)
  // If it's ME, I will handle it in the UI/Controller logic.
  // If it's another device, I should dismiss the UI.

  @override
  void onInit() {
    super.onInit();
    _authService.userChanges.listen((user) {
      if (user != null) {
        _listenToRequests(user.uid);
      } else {
        _requestsSub?.cancel();
        _incomingRequests.clear();
      }
    });
  }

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
  }) async {
    final sender = _authService.currentUser;
    if (sender == null) throw Exception('Not authenticated');

    final ref = _db.ref('users/$recipientUid/transfer_requests').push();
    await ref.set({
      'senderId': sender.uid,
      'senderName': sender.displayName ?? 'Unknown User',
      'fileName': fileName,
      'fileSize': fileSize,
      'timestamp': ServerValue.timestamp,
      'status': 'pending',
      if (senderTransferId != null) 'senderTransferId': senderTransferId,
    });

    return ref.key!;
  }

  Future<void> acceptRequest(String requestId, String myDeviceId) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;

    await _db.ref('users/$uid/transfer_requests/$requestId').update({
      'status': 'accepted',
      'acceptedDeviceId': myDeviceId,
      'acceptedTimestamp': ServerValue.timestamp,
    });
  }

  Future<void> rejectRequest(String requestId) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;

    await _db.ref('users/$uid/transfer_requests/$requestId').update({
      'status': 'rejected',
      'rejectedTimestamp': ServerValue.timestamp,
    });
  }

  // Sender listens to a specific request key to see if it's accepted
  Stream<DatabaseEvent> watchRequest(String recipientUid, String requestId) {
    return _db.ref('users/$recipientUid/transfer_requests/$requestId').onValue;
  }

  /// Deletes a finished request node from RTDB to prevent unbounded growth
  /// and avoid stale re-triggers on the next app start.
  Future<void> deleteRequest(String requestId) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return;
    await _db.ref('users/$uid/transfer_requests/$requestId').remove();
  }

  Future<Map<String, String>?> searchUserByEmail(String email) async {
    final snapshot = await _db
        .ref('user_directory')
        .orderByChild('email')
        .equalTo(email)
        .limitToFirst(1)
        .get();

    if (snapshot.exists && snapshot.value != null) {
      final Map<dynamic, dynamic> values =
          snapshot.value as Map<dynamic, dynamic>;
      final key = values.keys.first;
      final data = Map<String, dynamic>.from(values[key] as Map);
      return {
        'uid': data['uid'] as String,
        'email': data['email'] as String,
      };
    }
    return null;
  }

  @override
  void onClose() {
    _requestsSub?.cancel();
    super.onClose();
  }
}
