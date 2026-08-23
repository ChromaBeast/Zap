import 'dart:async';
import 'package:drift/drift.dart' as d;
import 'package:cloud_functions/cloud_functions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/notification/notification_service.dart';
import 'package:zap/shared/services/firebase/functions_auth_guard.dart';
import 'package:zap/shared/services/system/cloud_functions/zap_function_calls.dart';
import 'package:zap/shared/services/system/storage/sensitive_data_cipher_service.dart';
import 'package:zap/shared/models/realtime_presence_models.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/friends/models/friend_discovery_models.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/models/friend_request_model.dart';

part 'requests/friends_service_requests.dart';
part 'management/friends_service_management.dart';
part 'lifecycle/friends_service_lifecycle.dart';
part 'presence/friends_service_presence.dart';
part 'presence/friends_service_rtdb_sync.dart';
part 'presence/friends_service_visibility.dart';
part 'profiles/friends_service_profiles.dart';
part 'discovery/friends_service_discovery.dart';
part 'safety/friends_service_safety.dart';
part 'storage/friends_service_storage.dart';

/// Manages friends and friend requests using a subcollection layout.
class FriendsService extends AppResource {
  final FirebaseFirestore _firestore;
  final FirebaseDatabase _rtdb;
  final FirebaseAuth _auth;
  final AppDatabase _localDb;
  /// Nullable so Windows can run without the cloud_functions plugin; when
  /// null, [zapInvokeFunction] routes calls over its desktop REST fallback.
  final FirebaseFunctions? _functions;
  final SensitiveDataCipherService _cipher;

  FriendsService({
    FirebaseFirestore? firestore,
    FirebaseDatabase? rtdb,
    FirebaseAuth? auth,
    AppDatabase? localDb,
    FirebaseFunctions? functions,
    SensitiveDataCipherService? cipher,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _rtdb = rtdb ?? FirebaseDatabase.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _functions = functions,
        _cipher = cipher ??
            (Zap.isRegistered<SensitiveDataCipherService>()
                ? Zap.find<SensitiveDataCipherService>()
                : SensitiveDataCipherService()),
        _localDb = localDb ??
            (Zap.isRegistered<AppDatabase>()
                ? Zap.find<AppDatabase>()
                : Zap.put<AppDatabase>(AppDatabase(), permanent: true));

  static FriendsService get to => Zap.find<FriendsService>();

  final _friends = <Friend>[].signal;
  final _incomingRequests = <FriendRequest>[].signal;
  final _outgoingRequests = <FriendRequest>[].signal;
  final _isLoading = false.signal;

  AppSignalList<Friend> get friends => _friends;
  AppSignalList<FriendRequest> get incomingRequests => _incomingRequests;
  AppSignalList<FriendRequest> get outgoingRequests => _outgoingRequests;
  bool get isLoading => _isLoading.value;

  StreamSubscription? _friendsSub;
  final List<StreamSubscription> _requestSubs = [];
  final Map<String, StreamSubscription> _presenceSubs = {};
  final Map<String, StreamSubscription> _profileSubs = {};
  static const int _stalePresenceMs = DeviceModel.staleTTLSeconds * 1000;
  String? _currentUserId;
  String? _protectedCacheUserId;
  String? _visibilityHydratedForUserId;
  bool _cacheLoaded = false;

  CollectionReference<Map<String, dynamic>> _incomingCol(String uid) =>
      _firestore.collection('users').doc(uid).collection('incomingRequests');

  CollectionReference<Map<String, dynamic>> _outgoingCol(String uid) =>
      _firestore.collection('users').doc(uid).collection('outgoingRequests');

  CollectionReference<Map<String, dynamic>> _blockedCol(String uid) =>
      _firestore.collection('users').doc(uid).collection('blockedUsers');

  CollectionReference<Map<String, dynamic>> _inviteCol(String uid) =>
      _firestore.collection('users').doc(uid).collection('inviteRecords');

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
      final newFriendsByUserId = <String, Friend>{};
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final friendUserId = data['userId'] as String?;
        if (friendUserId == null || friendUserId.isEmpty) continue;

        final friendEmail = data['email'] as String? ?? '';
        if (friendUserId == userId ||
            (currentEmail != null &&
                friendEmail.toLowerCase() == currentEmail.toLowerCase())) {
          continue;
        }

        final existing =
            _friends.firstWhereOrNull((f) => f.friendUserId == friendUserId);
        final candidate = Friend(
          id: doc.id,
          userId: userId,
          friendUserId: friendUserId,
          friendEmail: friendEmail,
          friendDisplayName: data['displayName'] as String? ?? '',
          photoUrl: data['photoURL'] as String? ?? data['photoUrl'] as String?,
          isFavorite: data['isFavorite'] as bool? ?? false,
          addedAt: (data['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          isOnline: existing?.isOnline.value ?? false,
        );

        final current = newFriendsByUserId[friendUserId];
        final shouldReplace = current == null ||
            (candidate.id == candidate.friendUserId &&
                current.id != current.friendUserId);
        if (shouldReplace) {
          newFriendsByUserId[friendUserId] = candidate;
        }
      }

      final oldFriends = List<Friend>.from(_friends);
      final newFriends = newFriendsByUserId.values.toList();

      _friends.value = newFriends;
      // Await mirror sync before setting up presence listeners — the RTDB
      // security rules require users/{currentUserId}/friends/{friendId}==true,
      // which is exactly what this write sets. Firing listeners before the
      // write completes causes an immediate permission-denied on every friend.
      await _syncRealtimeFriendMirror(userId, newFriends);
      _updateProfileListeners(newFriends);
      _updatePresenceListeners(newFriends);

      for (final f in newFriends) {
        final existing = oldFriends.firstWhereOrNull((o) => o.friendUserId == f.friendUserId);
        if (existing == null ||
            existing.friendEmail != f.friendEmail ||
            existing.friendDisplayName != f.friendDisplayName ||
            existing.isFavorite != f.isFavorite ||
            existing.addedAt != f.addedAt) {
          await _upsertLocalFriend(f);
        }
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
      _incomingCol(userId).snapshots().listen((snapshot) async {
        final reqs = snapshot.docs
            .map((doc) => FriendRequest.fromFirestore(doc.data(), doc.id))
            .toList();
        _incomingRequests.value = reqs
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

        if (Zap.isRegistered<SystemNoticeService>()) {
          final noticeService = Zap.find<SystemNoticeService>();
          for (final req in reqs) {
            final exists =
                await noticeService.noticeExists('friend_request', req.id);
            if (!exists) {
              final senderName = req.fromDisplayName.isNotEmpty
                  ? req.fromDisplayName
                  : req.fromEmail;
              await noticeService.addNotice(
                title: 'New Friend Request',
                message: '$senderName sent you a friend request.',
                type: 'friend_request',
                metadata: req.id,
              );
            }
          }
        }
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
}
