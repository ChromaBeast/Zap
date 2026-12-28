import 'dart:io' show Directory, File, Platform;
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:zap/features/transfers/shared/services/transfer/receive/auto_accept_guard.dart';
import 'package:zap/shared/utils/download_directory.dart';

part 'receive_preferences_models.dart';

class ReceivePreferencesService extends AppResource {
  ReceivePreferencesService({GetStorage? storage})
      : _storage = storage ?? GetStorage() {
    _migrateNoApprovalDefaults();
    _migratePerFriendTrust();
  }

  static const _lastDirectoryKey = 'receive.lastDirectory';
  static const _defaultDirectoryKey = 'receive.defaultDirectory';
  static const _duplicatePolicyKey = 'receive.duplicatePolicy';
  static const _autoOpenOnReceiveKey = 'receive.autoOpenOnReceive';
  static const _autoAcceptSameAccountKey = 'receive.autoAcceptSameAccount';
  static const _silentReceiveTrustedKey = 'receive.silentReceiveTrusted';
  static const _trustedFriendIdsKey = 'receive.trustedFriendIds';
  static const _pendingPlanKey = 'receive.pendingPlan';
  static const _noApprovalDefaultsMigrationKey =
      'receive.noApprovalDefaults.v1';
  static const _perFriendTrustMigrationKey = 'receive.perFriendTrust.v1';
  static const _backgroundReceiveEnabledKey = 'receive.backgroundReceive.v1';
  static const _quickAcceptKey = 'receive.quickAccept';
  static const defaultDesktopFallbackDirectory = 'Zap';
  static const _maxOtherPlannedFiles = 200;

  final GetStorage _storage;
  PendingReceivePlan? _pendingPlan;

  /// Shared by every receive path, so they draw on one allowance per sender.
  late final autoAcceptLedger = AutoAcceptLedger(storage: _storage);

  String? get lastDirectory => _storage.read<String>(_lastDirectoryKey);
  String? get defaultDirectory =>
      _storage.read<String>(_defaultDirectoryKey) ??
      _storage.read<String>(_lastDirectoryKey);

  DuplicateNamePolicy get duplicatePolicy {
    final value = _storage.read<String>(_duplicatePolicyKey);
    return DuplicateNamePolicy.values.firstWhereOrNull(
          (policy) => policy.storageValue == value,
        ) ??
        DuplicateNamePolicy.rename;
  }

  bool get autoOpenOnReceive =>
      _storage.read<bool>(_autoOpenOnReceiveKey) ?? false;

  bool get autoAcceptSameAccount =>
      _storage.read<bool>(_autoAcceptSameAccountKey) ?? true;

  bool get silentReceiveTrusted =>
      _storage.read<bool>(_silentReceiveTrustedKey) ?? false;

  bool get quickAccept => _storage.read<bool>(_quickAcceptKey) ?? false;

  bool get backgroundReceiveEnabled =>
      _storage.read<bool>(_backgroundReceiveEnabledKey) ?? true;

  void setBackgroundReceive(bool value) =>
      _storage.write(_backgroundReceiveEnabledKey, value);

  List<String> get trustedFriendIds {
    final raw = _storage.read<List<dynamic>>(_trustedFriendIdsKey) ?? const [];
    return raw
        .whereType<String>()
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList(growable: false);
  }

  int get trustedFriendCount => trustedFriendIds.length;

  bool isFriendTrusted(String? friendUserId) {
    if (friendUserId == null || friendUserId.trim().isEmpty) {
      return false;
    }
    return trustedFriendIds.contains(friendUserId.trim());
  }

  /// Per-friend trust alone enables auto-accept. [silentReceiveTrusted] is no
  /// longer a gate; see [_migratePerFriendTrust] for legacy users.
  bool shouldAutoAcceptFriend(String? friendUserId) {
    return isFriendTrusted(friendUserId);
  }

  Future<String> initialDirectory() async {
    if (kIsWeb) return 'Browser Downloads';
    final stored = defaultDirectory;
    if (stored != null && stored.isNotEmpty) {
      try {
        final dir = Directory(stored);
        if (await dir.exists()) {
          final probe =
              File('${dir.path}${Platform.pathSeparator}zap_probe.tmp');
          await probe.writeAsString('ok', flush: true);
          await probe.delete();
          return stored;
        }
      } catch (_) {
        // Stored directory is not writable, fall back to default
      }
    }
    final defaultDir = await getZapDownloadDirectory();
    return defaultDir.path;
  }

  void remember({
    required String destinationDirectory,
    required DuplicateNamePolicy duplicatePolicy,
  }) {
    _storage.write(_lastDirectoryKey, destinationDirectory);
    _storage.write(_defaultDirectoryKey, destinationDirectory);
    _storage.write(_duplicatePolicyKey, duplicatePolicy.storageValue);
  }

  void updateDefaults({
    String? destinationDirectory,
    DuplicateNamePolicy? duplicatePolicy,
    bool? autoOpenOnReceive,
    bool? autoAcceptSameAccount,
    bool? silentReceiveTrusted,
    bool? quickAccept,
  }) {
    if (destinationDirectory != null &&
        destinationDirectory.trim().isNotEmpty) {
      _storage.write(_defaultDirectoryKey, destinationDirectory);
      _storage.write(_lastDirectoryKey, destinationDirectory);
    }
    if (duplicatePolicy != null) {
      _storage.write(_duplicatePolicyKey, duplicatePolicy.storageValue);
    }
    if (autoOpenOnReceive != null) {
      _storage.write(_autoOpenOnReceiveKey, autoOpenOnReceive);
    }
    if (autoAcceptSameAccount != null) {
      _storage.write(_autoAcceptSameAccountKey, autoAcceptSameAccount);
    }
    if (silentReceiveTrusted != null) {
      _storage.write(_silentReceiveTrustedKey, silentReceiveTrusted);
    }
    if (quickAccept != null) {
      _storage.write(_quickAcceptKey, quickAccept);
    }
  }

  void setFriendAutoAccept(String friendUserId, bool enabled) {
    final normalizedId = friendUserId.trim();
    if (normalizedId.isEmpty) return;
    final nextIds = trustedFriendIds.toSet();
    if (enabled) {
      nextIds.add(normalizedId);
    } else {
      nextIds.remove(normalizedId);
    }
    if (nextIds.isEmpty) {
      _storage.remove(_trustedFriendIdsKey);
      return;
    }
    _storage.write(
      _trustedFriendIdsKey,
      nextIds.toList(growable: false),
    );
  }

  void clearTrustedFriends() {
    _storage.remove(_trustedFriendIdsKey);
  }

  void setPendingPlan(PendingReceivePlan? plan) {
    _pendingPlan = plan;
    if (plan != null) {
      remember(
        destinationDirectory: plan.destinationDirectory,
        duplicatePolicy: plan.duplicatePolicy,
      );
      _storage.write(_pendingPlanKey, plan.toJson());
    } else {
      _storage.remove(_pendingPlanKey);
    }
  }

  /// Sets [plan] without dropping the files of another request that is still
  /// waiting, as long as both go to the same folder under the same rule.
  void addPendingPlan(PendingReceivePlan plan) {
    final waiting = pendingPlan;
    final sameTarget = waiting != null &&
        waiting.destinationDirectory == plan.destinationDirectory &&
        waiting.duplicatePolicy == plan.duplicatePolicy;
    final others = [
      if (sameTarget)
        for (final file in waiting.files)
          if (file.transferId != null &&
              plan.fileForTransfer(file.transferId) == null)
            file,
    ];
    // Bounded: a request whose sender never came leaves its files behind.
    final surplus = others.length - _maxOtherPlannedFiles;
    setPendingPlan(PendingReceivePlan(
      destinationDirectory: plan.destinationDirectory,
      duplicatePolicy: plan.duplicatePolicy,
      files: [...others.skip(surplus > 0 ? surplus : 0), ...plan.files],
    ));
  }

  PendingReceivePlan? get pendingPlan => _pendingPlan ??= _readPendingPlan();

  void completeTransfer(String? transferId) {
    final plan = _pendingPlan;
    if (plan == null) return;
    final nextPlan = plan.removeTransfer(transferId);
    setPendingPlan(nextPlan.files.isEmpty ? null : nextPlan);
  }

  void clearPendingPlan() {
    setPendingPlan(null);
  }

  PendingReceivePlan? _readPendingPlan() {
    final raw = _storage.read(_pendingPlanKey);
    if (raw is! Map) {
      return null;
    }
    final plan = PendingReceivePlan.fromJson(raw);
    return plan.files.isEmpty ? null : plan;
  }

  void _migrateNoApprovalDefaults() {
    if (_storage.read<bool>(_noApprovalDefaultsMigrationKey) == true) {
      return;
    }
    _storage.write(_autoAcceptSameAccountKey, true);
    _storage.write(_silentReceiveTrustedKey, false);
    _storage.remove(_pendingPlanKey);
    _storage.write(_noApprovalDefaultsMigrationKey, true);
  }

  /// Auto-accept used to need the global [silentReceiveTrusted] flag AND a
  /// per-friend flag, and ticking "Always accept" silently set the global one.
  /// Now only the per-friend flag counts. Users who had the global switch off
  /// never auto-accepted, so their trusted list is cleared once rather than
  /// suddenly starting to auto-accept.
  void _migratePerFriendTrust() {
    if (_storage.read<bool>(_perFriendTrustMigrationKey) == true) return;
    if (!silentReceiveTrusted) {
      _storage.remove(_trustedFriendIdsKey);
    }
    _storage.write(_perFriendTrustMigrationKey, true);
  }
}
