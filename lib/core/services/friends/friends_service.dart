import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/database/database.dart';
import 'package:unishare_app/core/models/realtime_presence_models.dart';
import 'package:unishare_app/core/widgets/feedback/app_toast.dart';
import 'package:unishare_app/core/models/device_model.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/friends/models/friend_request_model.dart';

part 'requests/friends_service_requests.dart';
part 'management/friends_service_management.dart';
part 'presence/friends_service_presence.dart';
part 'profiles/friends_service_profiles.dart';

/// Manages friends and friend requests using a subcollection layout.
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
  final Map<String, StreamSubscription> _profileSubs = {};
  static const int _stalePresenceMs = DeviceModel.staleTTLSeconds * 1000;
  String? _currentUserId;

  CollectionReference<Map<String, dynamic>> _incomingCol(String uid) =>
      _firestore.collection('users').doc(uid).collection('incomingRequests');

  CollectionReference<Map<String, dynamic>> _outgoingCol(String uid) =>
      _firestore.collection('users').doc(uid).collection('outgoingRequests');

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
    _clearProfileListeners();
    super.onClose();
  }

  void _listenToFriends() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    _friendsSub?.cancel();
    _friendsSub = null;

    final currentEmail = _auth.currentUser?.email;
    _friendsSub = _firestore
        .collection('users')
        .doc(userId)
        .collection('friends')
        .withConverter<Map<String, dynamic>>(
          fromFirestore: (snapshot, _) => snapshot.data() ?? const {},
          toFirestore: (value, _) => value,
        )
        .snapshots()
        .listen((snapshot) async {
      final newFriends = snapshot.docs
          .map((doc) {
            final data = doc.data();
            final friendUserId = data['userId'] as String;
            final friendEmail = data['email'] as String? ?? '';

            if (friendUserId == userId ||
                (currentEmail != null &&
                    friendEmail.toLowerCase() ==
                        currentEmail.toLowerCase())) {
              return null;
            }

            final existing =
                _friends.firstWhereOrNull((f) => f.friendUserId == friendUserId);

            return Friend(
              id: doc.id,
              userId: userId,
              friendUserId: friendUserId,
              friendEmail: friendEmail,
              friendDisplayName: data['displayName'] as String? ?? '',
              isFavorite: data['isFavorite'] as bool? ?? false,
              addedAt:
                  (data['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
              isOnline: existing?.isOnline.value ?? false,
            );
          })
          .whereType<Friend>()
          .toList();

      _friends.value = newFriends;
      _updateProfileListeners(newFriends);
      _updatePresenceListeners(newFriends);

      for (final f in _friends) {
        await _localDb.into(_localDb.friendsTable).insertOnConflictUpdate(
              f.toDriftCompanion(),
            );
      }
    });
  }

  void _listenToFriendRequests() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    for (final sub in _requestSubs) {
      sub.cancel();
    }
    _requestSubs.clear();

    _requestSubs.add(
      _incomingCol(userId).snapshots().listen((snapshot) {
        _incomingRequests.value = snapshot.docs
            .map((doc) => FriendRequest.fromFirestore(doc.data(), doc.id))
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      }),
    );

    _requestSubs.add(
      _outgoingCol(userId).snapshots().listen((snapshot) {
        _outgoingRequests.value = snapshot.docs
            .map((doc) => FriendRequest.fromFirestore(doc.data(), doc.id))
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      }),
    );
  }

  /// Ensure listeners are active for the current user (useful after login).
  void ensureListening() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    if (_currentUserId != userId) {
      _friendsSub?.cancel();
      _friendsSub = null;
      for (final sub in _requestSubs) {
        sub.cancel();
      }
      _requestSubs.clear();
      for (final sub in _presenceSubs.values) {
        sub.cancel();
      }
      _presenceSubs.clear();
      _clearProfileListeners();
      _friends.clear();
      _incomingRequests.clear();
      _outgoingRequests.clear();
    }

    if (_friendsSub == null) {
      _listenToFriends();
    }

    if (_requestSubs.isEmpty) {
      _listenToFriendRequests();
    }

    _currentUserId = userId;
  }

  /// Load cached friends from local storage for fast initial render.
  Future<void> loadCachedFriends() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    final rows = await (_localDb.select(_localDb.friendsTable)
          ..where((tbl) => tbl.userId.equals(userId)))
        .get();

    final newFriends = rows.map((row) {
      final existing =
          _friends.firstWhereOrNull((f) => f.friendUserId == row.friendUserId);
      return Friend.fromDrift(row,
          isOnline: existing?.isOnline.value ?? false);
    }).toList();

    _friends.value = newFriends;
  }

  /// Stop live listeners to reduce background reads.
  void stopListening() {
    _friendsSub?.cancel();
    _friendsSub = null;
    for (final sub in _requestSubs) {
      sub.cancel();
    }
    _requestSubs.clear();
    for (final sub in _presenceSubs.values) {
      sub.cancel();
    }
    _presenceSubs.clear();
    _clearProfileListeners();
  }
}

