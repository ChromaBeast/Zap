import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/auth_service.dart';

enum TransferRequestStatus { pending, accepted, rejected, cancelled, expired }

class TransferRequestService extends GetxService {
  final FirebaseDatabase _db;
  final AuthService _authService;
  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  TransferRequestService({
    FirebaseDatabase? db,
    AuthService? authService,
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  })  : _db = db ?? FirebaseDatabase.instance,
        _authService = authService ?? Get.find<AuthService>(),
        _firestore = firestore ?? FirebaseFirestore.instance,
        _functions = functions ?? FirebaseFunctions.instance;

  StreamSubscription? _requestsSub;
  final _incomingRequests = <Map<String, dynamic>>[].obs;
  RxList<Map<String, dynamic>> get incomingRequests => _incomingRequests;

  static const int _clientRateLimitMax = 3;
  static const Duration _clientRateLimitWindow = Duration(minutes: 1);
  final Map<String, List<int>> _recentRequestTimes = {};
  final Map<String, int> _cooldownUntilMs = {};
  String? _rateLimitOwnerUid;

  int get clientRateLimitMax => _clientRateLimitMax;
  Duration get clientRateLimitWindow => _clientRateLimitWindow;

  // Callback when a request is accepted by SOMEONE (could be me or another device)
  // If it's ME, I will handle it in the UI/Controller logic.
  // If it's another device, I should dismiss the UI.

  @override
  void onInit() {
    super.onInit();
    _authService.userChanges.listen((user) {
      if (user?.uid != _rateLimitOwnerUid) {
        _rateLimitOwnerUid = user?.uid;
        _recentRequestTimes.clear();
        _cooldownUntilMs.clear();
      }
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

  Future<Map<String, String>?> searchUserByEmail(String email) async {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty) return null;

    // Primary lookup by searchableEmail (lowercased)
    var query = await _firestore
        .collection('users')
        .where('searchableEmail', isEqualTo: normalized)
        .limit(1)
        .get();

    // Fallback to exact email match if searchableEmail is missing
    if (query.docs.isEmpty) {
      query = await _firestore
          .collection('users')
          .where('email', isEqualTo: email.trim())
          .limit(1)
          .get();
    }

    if (query.docs.isEmpty) return null;

    final doc = query.docs.first;
    final data = doc.data();
    final foundEmail = (data['email'] as String?) ?? email.trim();
    return {
      'uid': doc.id,
      'email': foundEmail,
    };
  }

  @override
  void onClose() {
    _requestsSub?.cancel();
    super.onClose();
  }

  Future<T> _callWithRetry<T>(Future<T> Function() action) async {
    const retryable = {
      'unavailable',
      'deadline-exceeded',
      'internal',
    };
    var attempt = 0;
    var delayMs = 400;

    while (true) {
      try {
        return await action();
      } on FirebaseFunctionsException catch (e) {
        attempt += 1;
        if (!retryable.contains(e.code) || attempt >= 3) rethrow;
        await Future.delayed(Duration(milliseconds: delayMs));
        delayMs *= 2;
      }
    }
  }

  Duration? rateLimitRemaining(String recipientUid) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final key = _rateLimitKey(recipientUid);

    final cooldownUntil = _cooldownUntilMs[key];
    if (cooldownUntil != null) {
      if (cooldownUntil > now) {
        return Duration(milliseconds: cooldownUntil - now);
      }
      _cooldownUntilMs.remove(key);
    }

    _pruneOldEntries(key, now);
    final times = _recentRequestTimes[key];
    if (times == null || times.length < _clientRateLimitMax) {
      return null;
    }

    times.sort();
    final earliest = times.first;
    final remainingMs =
        _clientRateLimitWindow.inMilliseconds - (now - earliest);
    if (remainingMs <= 0) return null;
    return Duration(milliseconds: remainingMs);
  }

  void recordRequestSent(String recipientUid) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final key = _rateLimitKey(recipientUid);
    _pruneOldEntries(key, now);
    final times = _recentRequestTimes.putIfAbsent(key, () => []);
    times.add(now);
    times.sort();
    if (times.length > _clientRateLimitMax) {
      times.removeRange(0, times.length - _clientRateLimitMax);
    }
  }

  void markRateLimited(String recipientUid) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final key = _rateLimitKey(recipientUid);
    _cooldownUntilMs[key] = now + _clientRateLimitWindow.inMilliseconds;
  }

  String _rateLimitKey(String recipientUid) {
    final uid = _authService.currentUser?.uid ?? _rateLimitOwnerUid ?? 'anon';
    return '$uid:$recipientUid';
  }

  void _pruneOldEntries(String key, int now) {
    final times = _recentRequestTimes[key];
    if (times == null) return;
    times.removeWhere(
        (timestamp) => now - timestamp > _clientRateLimitWindow.inMilliseconds);
    if (times.isEmpty) {
      _recentRequestTimes.remove(key);
    }
  }
}
