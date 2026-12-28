part of '../friends_service.dart';

extension FriendsServiceDiscovery on FriendsService {
  static const Duration _searchTtl = Duration(minutes: 5);

  void _clearSearchCaches() {
    _searchCache.clear();
    _searchInFlight.clear();
    _emailSearchCache.clear();
    _emailSearchInFlight.clear();
  }

  Future<List<FriendSearchResult>> searchPeople(String query) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) throw Exception('Not authenticated');
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return const [];

    final now = DateTime.now();
    // Results depend on who asks, so another account never reads them.
    final cacheKey = '${currentUser.uid}|$normalized';
    final cached = _searchCache[cacheKey];
    if (cached != null && cached.expiresAt.isAfter(now)) {
      return cached.results;
    }

    final inFlight = _searchInFlight[cacheKey];
    if (inFlight != null) return inFlight;

    final future = _executeSearchPeople(query.trim());
    _searchInFlight[cacheKey] = future;
    try {
      final results = await future;
      // The caches are cleared when the account changes; an answer from
      // before that may have been fetched as either account.
      if (_auth.currentUser?.uid == currentUser.uid &&
          identical(_searchInFlight[cacheKey], future)) {
        _searchCache[cacheKey] =
            (results: results, expiresAt: DateTime.now().add(_searchTtl));
      }
      return results;
    } finally {
      if (identical(_searchInFlight[cacheKey], future)) {
        _searchInFlight.remove(cacheKey);
      }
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
    final cacheKey = '${currentUser.uid}|$normalizedEmail';
    final cached = _emailSearchCache[cacheKey];
    if (cached != null && cached.expiresAt.isAfter(now)) {
      return cached.result;
    }

    final inFlight = _emailSearchInFlight[cacheKey];
    if (inFlight != null) return inFlight;

    final future = _executeFindPersonByEmail(normalizedEmail);
    _emailSearchInFlight[cacheKey] = future;
    try {
      final result = await future;
      if (_auth.currentUser?.uid == currentUser.uid &&
          identical(_emailSearchInFlight[cacheKey], future)) {
        _emailSearchCache[cacheKey] =
            (result: result, expiresAt: DateTime.now().add(_searchTtl));
      }
      return result;
    } finally {
      if (identical(_emailSearchInFlight[cacheKey], future)) {
        _emailSearchInFlight.remove(cacheKey);
      }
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
