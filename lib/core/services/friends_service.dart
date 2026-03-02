import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/database/database.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/friends/models/friend_request_model.dart';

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

  StreamSubscription? _friendsSubscription;
  // Fix #2: store ALL request subscriptions so both are cancelled on close
  final List<StreamSubscription> _requestSubscriptions = [];

  @override
  void onInit() {
    super.onInit();
    _listenToFriends();
    _listenToFriendRequests();
  }

  @override
  void onClose() {
    _friendsSubscription?.cancel();
    // Fix #2: cancel all request subscriptions
    for (final sub in _requestSubscriptions) {
      sub.cancel();
    }
    _requestSubscriptions.clear();
    super.onClose();
  }

  /// Listen to friends list from Firestore
  void _listenToFriends() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    _friendsSubscription = _firestore
        .collection('users')
        .doc(userId)
        .collection('friends')
        .snapshots()
        .listen((snapshot) async {
      // Fix #3: fetch all presence statuses in parallel instead of serially
      final futures = snapshot.docs.map((doc) async {
        final data = doc.data();
        final friend = Friend(
          id: doc.id,
          userId: userId,
          friendUserId: data['userId'] as String,
          friendEmail: data['email'] as String,
          friendDisplayName: data['displayName'] as String? ?? '',
          isFavorite: data['isFavorite'] as bool? ?? false,
          addedAt: (data['addedAt'] as Timestamp).toDate(),
        );
        friend.isOnline = await _checkOnlineStatus(friend.friendUserId);
        return friend;
      });
      final friendsList = await Future.wait(futures);
      _friends.value = friendsList;

      // Sync to local database
      for (var friend in friendsList) {
        await _localDb.into(_localDb.friendsTable).insertOnConflictUpdate(
              friend.toDriftCompanion(),
            );
      }
    });
  }

  /// Listen to friend requests from Firestore
  void _listenToFriendRequests() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    // Fix #2: push each subscription into the list so both are cancelled
    _requestSubscriptions.clear();
    _requestSubscriptions.add(
      _firestore
          .collection('friendRequests')
          .where('toUserId', isEqualTo: userId)
          .where('status', isEqualTo: 'pending')
          .snapshots()
          .listen((snapshot) {
        _incomingRequests.value = snapshot.docs
            .map((doc) => FriendRequest.fromFirestore(doc.data(), doc.id))
            .toList();
      }),
    );

    _requestSubscriptions.add(
      _firestore
          .collection('friendRequests')
          .where('fromUserId', isEqualTo: userId)
          .where('status', isEqualTo: 'pending')
          .snapshots()
          .listen((snapshot) {
        _outgoingRequests.value = snapshot.docs
            .map((doc) => FriendRequest.fromFirestore(doc.data(), doc.id))
            .toList();
      }),
    );
  }

  /// Check if a user is online using RTDB
  Future<bool> _checkOnlineStatus(String userId) async {
    try {
      final snapshot = await _rtdb.ref('users/$userId/devices').get();
      if (!snapshot.exists) return false;

      final devices = Map<String, dynamic>.from(snapshot.value as Map);
      return devices.values.any((device) => device['isOnline'] == true);
    } catch (e) {
      Get.log('Error checking online status: $e');
      return false;
    }
  }

  /// Send a friend request
  Future<void> sendFriendRequest(String email) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Not authenticated');

    _isLoading.value = true;
    try {
      Get.log('Searching for user: $email');

      // Try exact match on 'email' first
      var userQuery = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      // If not found, try case-insensitive match on 'searchableEmail'
      if (userQuery.docs.isEmpty) {
        userQuery = await _firestore
            .collection('users')
            .where('searchableEmail', isEqualTo: email.toLowerCase())
            .limit(1)
            .get();
      }

      if (userQuery.docs.isEmpty) {
        Get.log('User not found in Firestore');
        throw Exception(
            'User not found. Ask them to open the app to sync their profile.');
      }

      final targetUser = userQuery.docs.first;
      final targetUserId = targetUser.id;

      // Check if already friends
      final existingFriend = await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .collection('friends')
          .doc(targetUserId)
          .get();

      if (existingFriend.exists) {
        throw Exception('Already friends with this user');
      }

      // Check for existing pending request
      final existingRequest = await _firestore
          .collection('friendRequests')
          .where('fromUserId', isEqualTo: currentUser.uid)
          .where('toUserId', isEqualTo: targetUserId)
          .where('status', isEqualTo: 'pending')
          .get();

      if (existingRequest.docs.isNotEmpty) {
        throw Exception('Friend request already sent');
      }

      // Create friend request
      await _firestore.collection('friendRequests').add({
        'fromUserId': currentUser.uid,
        'fromEmail': currentUser.email,
        'fromDisplayName': currentUser.displayName ?? '',
        'toUserId': targetUserId,
        'toEmail': email,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      Get.snackbar('Success', 'Friend request sent');
    } catch (e) {
      Get.snackbar('Error', e.toString());
      rethrow;
    } finally {
      _isLoading.value = false;
    }
  }

  /// Accept a friend request
  Future<void> acceptFriendRequest(FriendRequest request) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    _isLoading.value = true;
    try {
      // Use batch write for atomicity
      final batch = _firestore.batch();

      // Update request status
      batch.update(
        _firestore.collection('friendRequests').doc(request.id),
        {
          'status': 'accepted',
          'updatedAt': FieldValue.serverTimestamp(),
        },
      );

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
      Get.snackbar('Success', 'Friend request accepted');
    } catch (e) {
      Get.snackbar('Error', 'Failed to accept request: $e');
      rethrow;
    } finally {
      _isLoading.value = false;
    }
  }

  /// Reject a friend request.
  /// Fix #17: delete the document instead of marking it 'rejected' to prevent
  /// accumulation of stale documents in Firestore.
  Future<void> rejectFriendRequest(FriendRequest request) async {
    _isLoading.value = true;
    try {
      await _firestore.collection('friendRequests').doc(request.id).delete();
      Get.snackbar('Success', 'Friend request rejected');
    } catch (e) {
      Get.snackbar('Error', 'Failed to reject request: $e');
      rethrow;
    } finally {
      _isLoading.value = false;
    }
  }

  /// Cancel an outgoing friend request
  Future<void> cancelFriendRequest(FriendRequest request) async {
    _isLoading.value = true;
    try {
      await _firestore.collection('friendRequests').doc(request.id).delete();
      Get.snackbar('Success', 'Friend request cancelled');
    } catch (e) {
      Get.snackbar('Error', 'Failed to cancel request: $e');
      rethrow;
    } finally {
      _isLoading.value = false;
    }
  }

  /// Remove a friend
  Future<void> removeFriend(Friend friend) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    _isLoading.value = true;
    try {
      final batch = _firestore.batch();

      // Remove from both users' friends subcollections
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

      // Remove from local database
      await (_localDb.delete(_localDb.friendsTable)
            ..where((tbl) => tbl.id.equals(friend.id)))
          .go();

      Get.snackbar('Success', 'Friend removed');
    } catch (e) {
      Get.snackbar('Error', 'Failed to remove friend: $e');
      rethrow;
    } finally {
      _isLoading.value = false;
    }
  }

  /// Toggle favorite status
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
      Get.snackbar('Error', 'Failed to update favorite: $e');
      rethrow;
    }
  }

  /// Get friends list (for one-time reads)
  Future<List<Friend>> getFriends() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('friends')
          .get();

      final friendsList = <Friend>[];
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final friend = Friend(
          id: doc.id,
          userId: userId,
          friendUserId: data['userId'] as String,
          friendEmail: data['email'] as String,
          friendDisplayName: data['displayName'] as String? ?? '',
          isFavorite: data['isFavorite'] as bool? ?? false,
          addedAt: (data['addedAt'] as Timestamp).toDate(),
        );

        final isOnline = await _checkOnlineStatus(friend.friendUserId);
        friend.isOnline = isOnline;

        friendsList.add(friend);
      }

      return friendsList;
    } catch (e) {
      Get.log('Error getting friends: $e');
      return [];
    }
  }
}
