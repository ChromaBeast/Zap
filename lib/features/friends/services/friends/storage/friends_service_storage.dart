part of '../friends_service.dart';

extension FriendsServiceStorage on FriendsService {
  Future<String> _encryptForPersistenceOrThrow(String value) async {
    final encrypted = await _cipher.encryptString(value);
    if (!encrypted.ok || encrypted.value == null) {
      throw StateError(
        'Sensitive cache persistence unavailable: ${encrypted.errorCode ?? 'unknown'}',
      );
    }
    return encrypted.value!;
  }

  Future<void> _ensureLocalCacheProtected(String userId) async {
    if (_protectedCacheUserId == userId) return;
    _protectedCacheUserId = userId;
    final rows = await (_localDb.select(_localDb.friendsTable)
          ..where((tbl) =>
              tbl.userId.equals(userId) &
              (tbl.friendEmail.like('enc:v1:%').not() |
                  tbl.friendDisplayName.like('enc:v1:%').not())))
        .get();
    final updates = <FriendsTableData>[];
    for (final row in rows) {
      final nextRow = await _protectCachedFriendRowIfNeeded(row);
      if (nextRow != row) {
        updates.add(nextRow);
      }
    }
    if (updates.isEmpty) return;
    await _localDb.batch((batch) {
      batch.replaceAll(_localDb.friendsTable, updates);
    });
  }

  Future<void> _upsertLocalFriend(Friend friend) async {
    await _localDb.into(_localDb.friendsTable).insertOnConflictUpdate(
          await _protectFriendCompanion(friend.toDriftCompanion()),
        );
  }

  /// Deletes cached rows for people who are no longer friends, so a later
  /// start cannot bring back someone who was removed or blocked elsewhere.
  Future<void> _pruneLocalFriends(String userId, Set<String> keepIds) async {
    final rows = await (_localDb.select(_localDb.friendsTable)
          ..where((tbl) => tbl.userId.equals(userId)))
        .get();
    final staleIds = [
      for (final row in rows)
        if (!keepIds.contains(row.friendUserId)) row.id,
    ];
    // In chunks: SQLite limits how many values one statement may bind.
    const chunk = 500;
    for (var i = 0; i < staleIds.length; i += chunk) {
      final ids = staleIds.skip(i).take(chunk);
      await (_localDb.delete(_localDb.friendsTable)
            ..where((tbl) => tbl.userId.equals(userId) & tbl.id.isIn(ids)))
          .go();
    }
  }

  Future<FriendsTableData> _decryptCachedFriendRow(FriendsTableData row) async {
    return row.copyWith(
      friendEmail: await _cipher.decryptString(row.friendEmail),
      friendDisplayName: await _cipher.decryptString(row.friendDisplayName),
    );
  }

  Future<FriendsTableData> _protectCachedFriendRowIfNeeded(
    FriendsTableData row,
  ) async {
    final nextFriendEmail =
        row.friendEmail.isEmpty || _cipher.isEncryptedString(row.friendEmail)
            ? row.friendEmail
            : (await _cipher.encryptString(row.friendEmail)).value ??
                row.friendEmail;
    final nextFriendDisplayName = row.friendDisplayName.isEmpty ||
            _cipher.isEncryptedString(row.friendDisplayName)
        ? row.friendDisplayName
        : (await _cipher.encryptString(row.friendDisplayName)).value ??
            row.friendDisplayName;
    if (nextFriendEmail == row.friendEmail &&
        nextFriendDisplayName == row.friendDisplayName) {
      return row;
    }
    return row.copyWith(
      friendEmail: nextFriendEmail,
      friendDisplayName: nextFriendDisplayName,
    );
  }

  Future<FriendsTableCompanion> _protectFriendCompanion(
    FriendsTableCompanion entry,
  ) async {
    final friendEmail = entry.friendEmail.present
        ? await _encryptForPersistenceOrThrow(entry.friendEmail.value)
        : null;
    final friendDisplayName = entry.friendDisplayName.present
        ? await _encryptForPersistenceOrThrow(entry.friendDisplayName.value)
        : null;
    final d.Value<String> protectedFriendEmail =
        friendEmail == null ? entry.friendEmail : d.Value<String>(friendEmail);
    final d.Value<String> protectedFriendDisplayName = friendDisplayName == null
        ? entry.friendDisplayName
        : d.Value<String>(friendDisplayName);
    return FriendsTableCompanion(
      id: entry.id,
      userId: entry.userId,
      friendUserId: entry.friendUserId,
      friendEmail: protectedFriendEmail,
      friendDisplayName: protectedFriendDisplayName,
      addedAt: entry.addedAt,
      isFavorite: entry.isFavorite,
    );
  }
}
