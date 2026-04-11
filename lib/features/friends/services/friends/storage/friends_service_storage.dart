part of '../friends_service.dart';

extension FriendsServiceStorage on FriendsService {
  Future<void> _ensureLocalCacheProtected(String userId) async {
    if (_protectedCacheUserId == userId) return;
    _protectedCacheUserId = userId;
    final rows = await (_localDb.select(_localDb.friendsTable)
          ..where((tbl) => tbl.userId.equals(userId)))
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

  Future<FriendsTableData> _decryptCachedFriendRow(FriendsTableData row) async {
    return row.copyWith(
      friendEmail: await _cipher.decryptString(row.friendEmail),
      friendDisplayName:
          await _cipher.decryptString(row.friendDisplayName),
    );
  }

  Future<FriendsTableData> _protectCachedFriendRowIfNeeded(
    FriendsTableData row,
  ) async {
    final nextFriendEmail = row.friendEmail.isEmpty ||
            _cipher.isEncryptedString(row.friendEmail)
        ? row.friendEmail
        : await _cipher.encryptString(row.friendEmail);
    final nextFriendDisplayName = row.friendDisplayName.isEmpty ||
            _cipher.isEncryptedString(row.friendDisplayName)
        ? row.friendDisplayName
        : await _cipher.encryptString(row.friendDisplayName);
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
        ? await _cipher.encryptString(entry.friendEmail.value)
        : null;
    final friendDisplayName = entry.friendDisplayName.present
        ? await _cipher.encryptString(entry.friendDisplayName.value)
        : null;
    final d.Value<String> protectedFriendEmail = friendEmail == null
        ? entry.friendEmail
        : d.Value<String>(friendEmail);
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
