part of '../friends_service.dart';

extension FriendsServiceDiscovery on FriendsService {
  static final Map<String,
          ({List<FriendSearchResult> results, DateTime expiresAt})>
      _searchCache = {};
  static final Map<String, Future<List<FriendSearchResult>>> _searchInFlight =
      {};

  static final Map<String, ({FriendSearchResult result, DateTime expiresAt})>
      _emailSearchCache = {};
  static final Map<String, Future<FriendSearchResult>> _emailSearchInFlight =
      {};

  static const Duration _searchTtl = Duration(minutes: 5);

  Future<List<FriendSearchResult>> searchPeople(String query) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Not authenticated');
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return const [];

    final now = DateTime.now();
    final cached = _searchCache[normalized];
    if (cached != null && cached.expiresAt.isAfter(now)) {
      return cached.results;
    }

    final inFlight = _searchInFlight[normalized];
    if (inFlight != null) return inFlight;

    final future = _executeSearchPeople(query.trim());
    _searchInFlight[normalized] = future;
    try {
      final results = await future;
      _searchCache[normalized] =
          (results: results, expiresAt: DateTime.now().add(_searchTtl));
      return results;
    } finally {
      _searchInFlight.remove(normalized);
    }
  }

  Future<List<FriendSearchResult>> _executeSearchPeople(
      String trimmedQuery) async {
    await ensureCallableAuthReady(auth: _auth, requireVerifiedEmail: true);
    final result = await zapInvokeFunction(
      _functions,
      'SearchPeople',
      {'query': trimmedQuery},
    );
    final payload = (result as Map?) ?? const <String, dynamic>{};
    final rows = payload['results'];
    if (rows is! List) return const [];
    return rows
        .whereType<Map>()
        .map(FriendSearchResult.fromCallable)
        .take(10)
        .toList(growable: false);
  }

  Future<FriendSearchResult> findPersonByEmail(String email) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Not authenticated');

    final normalizedEmail = _normalizeDiscoveryEmail(email);
    if (!AppUtils.isEmail(normalizedEmail)) {
      throw Exception('Please enter a valid email address');
    }

    final now = DateTime.now();
    final cached = _emailSearchCache[normalizedEmail];
    if (cached != null && cached.expiresAt.isAfter(now)) {
      return cached.result;
    }

    final inFlight = _emailSearchInFlight[normalizedEmail];
    if (inFlight != null) return inFlight;

    final future = _executeFindPersonByEmail(normalizedEmail);
    _emailSearchInFlight[normalizedEmail] = future;
    try {
      final result = await future;
      _emailSearchCache[normalizedEmail] =
          (result: result, expiresAt: DateTime.now().add(_searchTtl));
      return result;
    } finally {
      _emailSearchInFlight.remove(normalizedEmail);
    }
  }

  Future<FriendSearchResult> _executeFindPersonByEmail(
      String normalizedEmail) async {
    await ensureCallableAuthReady(auth: _auth, requireVerifiedEmail: true);
    final result = await zapInvokeFunction(
        _functions, 'FindPeopleByEmail', {'email': normalizedEmail});
    return FriendSearchResult.fromCallable(
      (result as Map?) ?? const <String, dynamic>{},
    );
  }

  Future<void> sendFriendRequestToIdentity({
    String? targetUserId,
    String email = '',
    required String displayName,
    String? lookupToken,
  }) async {
    if (_auth.currentUser == null) throw Exception('Not authenticated');
    await ensureCallableAuthReady(auth: _auth, requireVerifiedEmail: true);

    _isLoading.value = true;
    try {
      final payload = <String, Object?>{
        if (lookupToken != null && lookupToken.isNotEmpty)
          'lookupToken': lookupToken,
        if (targetUserId != null && targetUserId.isNotEmpty)
          'targetUid': targetUserId,
        if (email.isNotEmpty) 'email': email,
        'displayName': displayName,
      };
      await zapInvokeFunction(_functions, 'SendFriendRequest', payload);
      AppToast.success(AppCopy.text('ui47a22ca6'));
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> recordInvite(String email) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Not authenticated');

    final normalizedEmail = _normalizeDiscoveryEmail(email);
    await _inviteCol(currentUser.uid).doc(normalizedEmail).set({
      'email': email.trim(),
      'normalizedEmail': normalizedEmail,
      'status': 'shared',
      'inviteCount': FieldValue.increment(1),
      'lastInvitedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}

String _normalizeDiscoveryEmail(String email) => email.trim().toLowerCase();
