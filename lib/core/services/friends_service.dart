import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/database/database.dart';
import 'package:unishare_app/core/widgets/app_toast.dart';
import 'package:unishare_app/core/models/device_model.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/friends/models/friend_request_model.dart';

/// Manages friends and friend requests using a subcollection layout:
///
///   Incoming: users/{toUid}/incomingRequests/{fromUid}
///   Outgoing: users/{fromUid}/outgoingRequests/{toUid}
///
/// Both subcollections are owned by their respective user, secured by
/// `isOwner(userId)` rules — no composite indexes or broad list rules needed.
class FriendsService extends GetxService {
  final FirebaseFirestore _firestore;
  final FirebaseDatabase _rtdb;
  final FirebaseAuth _auth;
  final AppDatabase _localDb;

  FriendsService({
    FirebaseFirestore? firestore,
    FirebaseDatabase? rtdb,
    FirebaseAuth? auth,
    AppDatabase? localDb,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _rtdb = rtdb ?? FirebaseDatabase.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _localDb = localDb ?? Get.find<AppDatabase>();

  static FriendsService get to => Get.find<FriendsService>();

  final _friends = <Friend>[].obs;
  final _incomingRequests = <FriendRequest>[].obs;
  final _outgoingRequests = <FriendRequest>[].obs;
  final _isLoading = false.obs;

  RxList<Friend> get friends => _friends;
  RxList<FriendRequest> get incomingRequests => _incomingRequests;
  RxList<FriendRequest> get outgoingRequests => _outgoingRequests;
  bool get isLoading => _isLoading.value;

  StreamSubscription? _friendsSub;
  final List<StreamSubscription> _requestSubs = [];
  final Map<String, StreamSubscription> _presenceSubs = {};
  static const int _stalePresenceMs =
      DeviceModel.staleTTLSeconds * 1000;

  // ── Subcollection path helpers ──────────────────────────────────────────────

  CollectionReference _incomingCol(String uid) =>
      _firestore.collection('users').doc(uid).collection('incomingRequests');

  CollectionReference _outgoingCol(String uid) =>
      _firestore.collection('users').doc(uid).collection('outgoingRequests');

  // ── Lifecycle ───────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    _listenToFriends();
    _listenToFriendRequests();
  }

  @override
  void onClose() {
    _friendsSub?.cancel();
    for (final sub in _requestSubs) {
      sub.cancel();
    }
    _requestSubs.clear();
    for (final sub in _presenceSubs.values) {
      sub.cancel();
    }
    _presenceSubs.clear();
    super.onClose();
  }

  // ── Private listeners ───────────────────────────────────────────────────────

  void _listenToFriends() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    _friendsSub = _firestore
        .collection('users')
        .doc(userId)
        .collection('friends')
        .snapshots()
        .listen((snapshot) async {
      final newFriends = snapshot.docs.map((doc) {
        final data = doc.data();
        final friendUserId = data['userId'] as String;
        final existing = _friends.firstWhereOrNull((f) => f.friendUserId == friendUserId);

        return Friend(
          id: doc.id,
          userId: userId,
          friendUserId: friendUserId,
          friendEmail: data['email'] as String,
          friendDisplayName: data['displayName'] as String? ?? '',
          isFavorite: data['isFavorite'] as bool? ?? false,
          addedAt: (data['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          isOnline: existing?.isOnline.value ?? false,
        );
      }).toList();
      
      _friends.value = newFriends;
      _updatePresenceListeners(newFriends);

      for (final f in _friends) {
        await _localDb.into(_localDb.friendsTable).insertOnConflictUpdate(
              f.toDriftCompanion(),
            );
      }
    });
  }

  void _updatePresenceListeners(List<Friend> newFriends) {
    final currentIds = newFriends.map((f) => f.friendUserId).toSet();
    
    // Remove old listeners
    _presenceSubs.keys.toList().forEach((id) {
      if (!currentIds.contains(id)) {
        _presenceSubs[id]?.cancel();
        _presenceSubs.remove(id);
      }
    });

    // Add new listeners
    for (final friend in newFriends) {
      final friendUserId = friend.friendUserId;
      if (!_presenceSubs.containsKey(friendUserId)) {
        _presenceSubs[friendUserId] = _rtdb
            .ref('presence/$friendUserId')
            .onValue
            .listen((event) {
          final data = event.snapshot.value as Map?;
          final isOnline = _isPresenceOnline(data);
          final idx =
              _friends.indexWhere((f) => f.friendUserId == friendUserId);
          if (idx != -1) {
            _friends[idx].isOnline.value = isOnline;
          }
        });
      }
    }
  }

  void _listenToFriendRequests() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    _requestSubs.clear();

    // Incoming: users/{me}/incomingRequests — secured by isOwner(me)
    _requestSubs.add(
      _incomingCol(userId).snapshots().listen((snapshot) {
        _incomingRequests.value = snapshot.docs
            .map((doc) => FriendRequest.fromFirestore(
                doc.data() as Map<String, dynamic>, doc.id))
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      }),
    );

    // Outgoing: users/{me}/outgoingRequests — secured by isOwner(me)
    _requestSubs.add(
      _outgoingCol(userId).snapshots().listen((snapshot) {
        _outgoingRequests.value = snapshot.docs
            .map((doc) => FriendRequest.fromFirestore(
                doc.data() as Map<String, dynamic>, doc.id))
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      }),
    );
  }

  // ── Public API ──────────────────────────────────────────────────────────────

  /// Send a friend request.
  /// Writes to both subcollections atomically so each side has the full data.
  Future<void> sendFriendRequest(String email) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Not authenticated');

    _isLoading.value = true;
    try {
      Get.log('Searching for user: $email');

      // Resolve target user by email
      var userQuery = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (userQuery.docs.isEmpty) {
        userQuery = await _firestore
            .collection('users')
            .where('searchableEmail', isEqualTo: email.toLowerCase())
            .limit(1)
            .get();
      }

      if (userQuery.docs.isEmpty) {
        throw Exception(
            'User not found. Ask them to open the app to sync their profile.');
      }

      final targetUserId = userQuery.docs.first.id;
      final targetData = userQuery.docs.first.data();

      if (targetUserId == currentUser.uid) {
        throw Exception("You can't send a friend request to yourself.");
      }

      // Already friends? (single-doc read, no index needed)
      final existingFriend = await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .collection('friends')
          .doc(targetUserId)
          .get();
      if (existingFriend.exists) {
        throw Exception('Already friends with this user');
      }

      // Already sent a request? Check our own outgoing subcollection
      final existingOutgoing =
          await _outgoingCol(currentUser.uid).doc(targetUserId).get();
      if (existingOutgoing.exists) {
        throw Exception('Friend request already sent');
      }

      // Did they send us one? Check our own incoming subcollection
      final existingIncoming =
          await _incomingCol(currentUser.uid).doc(targetUserId).get();
      if (existingIncoming.exists) {
        throw Exception(
            'This user already sent you a friend request. Check the Requests tab.');
      }

      // Atomic write to both subcollections
      final request = FriendRequest(
        id: targetUserId,
        fromUserId: currentUser.uid,
        fromEmail: currentUser.email ?? '',
        fromDisplayName: currentUser.displayName ?? '',
        toUserId: targetUserId,
        toEmail: targetData['email'] as String? ?? email,
        createdAt: DateTime.now(),
      );

      final batch = _firestore.batch();

      // Recipient gets an incoming request doc (doc ID = sender UID)
      batch.set(
        _incomingCol(targetUserId).doc(currentUser.uid),
        request.toFirestore(),
      );

      // Sender gets an outgoing request doc (doc ID = recipient UID)
      batch.set(
        _outgoingCol(currentUser.uid).doc(targetUserId),
        request.toFirestore(),
      );

      await batch.commit();
      AppToast.success('Friend request sent! 🎉');
    } finally {
      _isLoading.value = false;
    }
  }

  /// Accept an incoming friend request.
  /// Deletes both subcollection docs and adds both users as friends.
  Future<void> acceptFriendRequest(FriendRequest request) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    _isLoading.value = true;
    try {
      final batch = _firestore.batch();

      // Remove both request docs
      batch.delete(_incomingCol(currentUser.uid).doc(request.fromUserId));
      batch.delete(_outgoingCol(request.fromUserId).doc(currentUser.uid));

      // Add to both users' friends subcollections
      batch.set(
        _firestore
            .collection('users')
            .doc(currentUser.uid)
            .collection('friends')
            .doc(request.fromUserId),
        {
          'userId': request.fromUserId,
          'email': request.fromEmail,
          'displayName': request.fromDisplayName,
          'isFavorite': false,
          'addedAt': FieldValue.serverTimestamp(),
        },
      );

      batch.set(
        _firestore
            .collection('users')
            .doc(request.fromUserId)
            .collection('friends')
            .doc(currentUser.uid),
        {
          'userId': currentUser.uid,
          'email': currentUser.email,
          'displayName': currentUser.displayName ?? '',
          'isFavorite': false,
          'addedAt': FieldValue.serverTimestamp(),
        },
      );

      await batch.commit();
      AppToast.success('Friend request accepted');
    } catch (e) {
      AppToast.error('Failed to accept request', detail: e.toString());
      rethrow;
    } finally {
      _isLoading.value = false;
    }
  }

  /// Reject an incoming friend request — deletes both subcollection docs.
  Future<void> rejectFriendRequest(FriendRequest request) async {
    _isLoading.value = true;
    try {
      final batch = _firestore.batch();
      batch.delete(_incomingCol(request.toUserId).doc(request.fromUserId));
      batch.delete(_outgoingCol(request.fromUserId).doc(request.toUserId));
      await batch.commit();
      AppToast.success('Friend request rejected');
    } catch (e) {
      AppToast.error('Failed to reject request', detail: e.toString());
      rethrow;
    } finally {
      _isLoading.value = false;
    }
  }

  /// Cancel an outgoing friend request — deletes both subcollection docs.
  Future<void> cancelFriendRequest(FriendRequest request) async {
    _isLoading.value = true;
    try {
      final batch = _firestore.batch();
      batch.delete(_outgoingCol(request.fromUserId).doc(request.toUserId));
      batch.delete(_incomingCol(request.toUserId).doc(request.fromUserId));
      await batch.commit();
      AppToast.success('Friend request cancelled');
    } catch (e) {
      AppToast.error('Failed to cancel request', detail: e.toString());
      rethrow;
    } finally {
      _isLoading.value = false;
    }
  }

  /// Remove a friend from both users' friends subcollections.
  Future<void> removeFriend(Friend friend) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    _isLoading.value = true;
    try {
      final batch = _firestore.batch();
      batch.delete(
        _firestore
            .collection('users')
            .doc(currentUser.uid)
            .collection('friends')
            .doc(friend.friendUserId),
      );
      batch.delete(
        _firestore
            .collection('users')
            .doc(friend.friendUserId)
            .collection('friends')
            .doc(currentUser.uid),
      );
      await batch.commit();

      await (_localDb.delete(_localDb.friendsTable)
            ..where((tbl) => tbl.id.equals(friend.id)))
          .go();

      AppToast.success('Friend removed');
    } catch (e) {
      AppToast.error('Failed to remove friend', detail: e.toString());
      rethrow;
    } finally {
      _isLoading.value = false;
    }
  }

  /// Toggle favorite status for a friend.
  Future<void> toggleFavorite(Friend friend) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .collection('friends')
          .doc(friend.friendUserId)
          .update({'isFavorite': !friend.isFavorite});
    } catch (e) {
      AppToast.error('Failed to update favourite', detail: e.toString());
      rethrow;
    }
  }

  /// One-time friends list fetch (for cases that don't need a live stream).
  Future<List<Friend>> getFriends() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('friends')
          .get();

      final futures = snapshot.docs.map((doc) async {
        final data = doc.data();
        final friendUserId = data['userId'] as String;
        final friend = Friend(
          id: doc.id,
          userId: userId,
          friendUserId: friendUserId,
          friendEmail: data['email'] as String,
          friendDisplayName: data['displayName'] as String? ?? '',
          isFavorite: data['isFavorite'] as bool? ?? false,
          addedAt: (data['addedAt'] as Timestamp).toDate(),
        );
        
        // Use cached online status if available to avoid N+1 queries
        final existing = _friends.firstWhereOrNull((f) => f.friendUserId == friendUserId);
        if (existing != null) {
          friend.isOnline.value = existing.isOnline.value;
        } else {
          friend.isOnline.value = await _checkOnlineStatus(friendUserId);
        }
        
        return friend;
      });

      return await Future.wait(futures);
    } catch (e) {
      Get.log('Error getting friends: $e');
      return [];
    }
  }

  // ── Private helpers ─────────────────────────────────────────────────────────

  Future<bool> _checkOnlineStatus(String userId) async {
    try {
      final snapshot = await _rtdb.ref('presence/$userId').get();
      if (!snapshot.exists) return false;
      return _isPresenceOnline(snapshot.value as Map?);
    } catch (e) {
      Get.log('Error checking online status: $e');
      return false;
    }
  }

  bool _isPresenceOnline(Map? data) {
    if (data == null) return false;
    final devices = Map<String, dynamic>.from(data);
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final staleCutoffMs = nowMs - _stalePresenceMs;
    return devices.values.any((d) {
      final isOnline = d['isOnline'] == true;
      final lastSeen = d['lastSeen'] as int? ?? 0;
      return isOnline && lastSeen >= staleCutoffMs;
    });
  }

  bool isFriendOnline(String friendUid) {
    final friend =
        _friends.firstWhereOrNull((f) => f.friendUserId == friendUid);
    return friend?.isOnline.value ?? false;
  }
}
