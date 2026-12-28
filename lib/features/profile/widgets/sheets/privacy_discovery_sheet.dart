import 'package:zap/l10n/app_copy.dart';
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/friends/models/friend_discovery_models.dart';
import 'package:zap/features/auth/services/account_handle_service.dart';
import 'package:zap/features/profile/widgets/sheets/profile_sheet_scaffold.dart';
import 'package:zap/features/profile/widgets/sheets/handle_change_dialog.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

part 'privacy_discovery_sheet_tiles.dart';

class PrivacyDiscoverySheet extends StatefulWidget {
  const PrivacyDiscoverySheet({super.key, this.handleService});

  final AccountHandleService? handleService;

  static void show() {
    Zap.bottomSheet(
      const PrivacyDiscoverySheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  State<PrivacyDiscoverySheet> createState() => _PrivacyDiscoverySheetState();
}

class _PrivacyDiscoverySheetState extends State<PrivacyDiscoverySheet> {
  final FriendsService _friendsService = Zap.find<FriendsService>();

  FriendDiscoveryPreferences? _preferences;
  List<BlockedUser> _blockedUsers = const [];
  bool _isSaving = false;

  /// False while only the copy cached on this device is on screen.
  bool _isCurrent = false;
  bool _loadFailed = false;
  String? _currentHandle;
  late final _handleService = widget.handleService ?? AccountHandleService();

  @override
  void initState() {
    super.initState();
    _preferences = _friendsService.cachedDiscoveryPreferences();
    unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final prefs = _preferences;
    final isLocked = _isSaving || !_isCurrent;
    return ProfileSheetScaffold(
      title: AppCopy.text('uida76db83'),
      subtitle: AppCopy.text('uiPrivacySheetSummary'),
      child: prefs == null
          ? Center(
              child: _loadFailed
                  ? AppButton(
                      onTap: _load,
                      label: AppCopy.text('ui213e90fa'),
                      variant: AppButtonVariant.ghost,
                    )
                  : const AppProgressIndicator(),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HandleSection(
                  prefs: prefs,
                  currentHandle: _currentHandle,
                  isSaving: isLocked,
                  changeHandle: _changeHandle,
                  updateHandleSearch: _updateHandleSearch,
                ),
                _VisibilitySection(
                  prefs: prefs,
                  isSaving: isLocked,
                  updateVisibility: _updateVisibility,
                  updateAcceptsInvites: _updateAcceptsInvites,
                  updateShareOnlineStatus: _updateShareOnlineStatus,
                ),
                _BlockedUsersSection(
                  blockedUsers: _blockedUsers,
                  isSaving: isLocked,
                  unblock: _unblock,
                ),
              ],
            ),
    );
  }

  Future<void> _load() async {
    if (_loadFailed) setState(() => _loadFailed = false);
    try {
      // An offline copy must not unlock controls that write it back.
      final prefs =
          await _friendsService.loadDiscoveryPreferences(fromServer: true);
      final blockedUsers = await _friendsService.getBlockedUsers();
      final currentHandle = await _handleService.currentHandle();
      if (!mounted) return;
      setState(() {
        _preferences = prefs;
        _blockedUsers = blockedUsers;
        _currentHandle = currentHandle;
        _isCurrent = true;
      });
    } catch (e) {
      Zap.log('Privacy sheet: load failed: ${e.runtimeType}');
      // Drop the cached copy, so the retry button shows instead of controls
      // that never unlock.
      if (!mounted) return;
      setState(() {
        _preferences = null;
        _loadFailed = true;
      });
    }
  }

  Future<void> _changeHandle() async {
    final handle = await HandleChangeDialog.show(
      context,
      service: _handleService,
    );
    if (handle != null && mounted) {
      setState(() => _currentHandle = handle);
    }
  }

  Future<void> _updateHandleSearch(bool value) async {
    final prefs = _preferences;
    if (prefs == null) return;
    await _savePreferences(
      prefs.copyWith(handleSearchEnabled: value),
      write: () => _friendsService.updateDiscoveryPreferences(
          handleSearchEnabled: value),
      successMessage: value
          ? AppCopy.text('uiDiscoveryOn')
          : AppCopy.text('uiDiscoveryOff'),
    );
  }

  Future<void> _updateVisibility(FriendDiscoveryVisibility value) async {
    final prefs = _preferences;
    if (prefs == null) return;
    await _savePreferences(
      prefs.copyWith(visibility: value),
      write: () =>
          _friendsService.updateDiscoveryPreferences(visibility: value),
      successMessage: AppCopy.text('uiVisibilityUpdated'),
    );
  }

  Future<void> _updateAcceptsInvites(bool value) async {
    final prefs = _preferences;
    if (prefs == null) return;
    await _savePreferences(
      prefs.copyWith(acceptsInvites: value),
      write: () =>
          _friendsService.updateDiscoveryPreferences(acceptsInvites: value),
      successMessage:
          AppCopy.text(value ? 'uiFriendRequestsOn' : 'uiFriendRequestsOff'),
    );
  }

  Future<void> _updateShareOnlineStatus(bool value) async {
    final prefs = _preferences;
    if (prefs == null) return;
    await _savePreferences(
      prefs.copyWith(shareOnlineStatus: value),
      successMessage:
          AppCopy.text(value ? 'uiPresenceOnline' : 'uiPresenceOffline'),
      // Routed through FriendsService so the RTDB presence node is rewritten
      // straight away, not just the Firestore preference.
      write: () => _friendsService.setOnlineStatusSharing(value),
    );
  }

  Future<void> _savePreferences(
    FriendDiscoveryPreferences next, {
    required String successMessage,
    required Future<void> Function() write,
  }) async {
    setState(() => _isSaving = true);
    try {
      await write();
      if (!mounted) return;
      setState(() => _preferences = next);
      AppToast.success(successMessage);
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('ui96b112a1'),
        fallbackDetail: AppCopy.text('ui743c7de0'),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _unblock(BlockedUser user) async {
    setState(() => _isSaving = true);
    try {
      await _friendsService.unblockUser(user.userId);
      if (!mounted) return;
      setState(() {
        _blockedUsers = _blockedUsers
            .where((blockedUser) => blockedUser.userId != user.userId)
            .toList(growable: false);
      });
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('uif74b459a'),
        fallbackDetail: AppCopy.text('ui743c7de0'),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}

class _HandleSection extends StatelessWidget {
  const _HandleSection({
    required this.prefs,
    required this.currentHandle,
    required this.isSaving,
    required this.changeHandle,
    required this.updateHandleSearch,
  });

  final FriendDiscoveryPreferences prefs;
  final String? currentHandle;
  final bool isSaving;
  final Future<void> Function() changeHandle;
  final Future<void> Function(bool) updateHandleSearch;

  @override
  Widget build(BuildContext context) {
    final currentHandle = this.currentHandle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppListTile(
          title: AppCopy.text('ui1c08d4d9'),
          subtitle: currentHandle == null
              ? AppCopy.text('uiedfc4af6')
              : '@$currentHandle',
          trailing: AppButton(
            onTap: isSaving ? null : changeHandle,
            label: AppCopy.text('uia1de2fdd'),
            variant: AppButtonVariant.ghost,
            size: AppButtonSize.sm,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: AppToggle(
            value: prefs.handleSearchEnabled,
            onChanged: isSaving ? null : updateHandleSearch,
            label: AppCopy.text('uia9ac1cbb'),
          ),
        ),
      ],
    );
  }
}

class _VisibilitySection extends StatelessWidget {
  const _VisibilitySection({
    required this.prefs,
    required this.isSaving,
    required this.updateVisibility,
    required this.updateAcceptsInvites,
    required this.updateShareOnlineStatus,
  });

  final FriendDiscoveryPreferences prefs;
  final bool isSaving;
  final Future<void> Function(FriendDiscoveryVisibility) updateVisibility;
  final Future<void> Function(bool) updateAcceptsInvites;
  final Future<void> Function(bool) updateShareOnlineStatus;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),
        Text(
          AppCopy.text('ui83fd046f'),
          style: AppTokens.titleLg.copyWith(
            color: AppTokens.textFor(context),
          ),
        ),
        const SizedBox(height: 12),
        _VisibilityTile(
          value: FriendDiscoveryVisibility.discoverableByExactEmail,
          groupValue: prefs.visibility,
          onChanged: isSaving ? null : updateVisibility,
        ),
        const SizedBox(height: 10),
        _VisibilityTile(
          value: FriendDiscoveryVisibility.hidden,
          groupValue: prefs.visibility,
          onChanged: isSaving ? null : updateVisibility,
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: AppToggle(
            value: prefs.acceptsInvites,
            onChanged: isSaving ? null : updateAcceptsInvites,
            label: AppCopy.text('ui1ac70285'),
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: AppToggle(
            value: prefs.shareOnlineStatus,
            onChanged: isSaving ? null : updateShareOnlineStatus,
            label: AppCopy.text('ui21e3bb05'),
          ),
        ),
      ],
    );
  }
}

class _BlockedUsersSection extends StatelessWidget {
  const _BlockedUsersSection({
    required this.blockedUsers,
    required this.isSaving,
    required this.unblock,
  });

  final List<BlockedUser> blockedUsers;
  final bool isSaving;
  final Future<void> Function(BlockedUser) unblock;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 20),
        Text(
          AppCopy.text('ui1fc1a882'),
          style: AppTokens.titleLg.copyWith(
            color: AppTokens.textFor(context),
          ),
        ),
        const SizedBox(height: 12),
        if (blockedUsers.isEmpty)
          Text(
            AppCopy.text('ui4a4ae4ba'),
            style: AppTokens.bodyMd.copyWith(
              color: AppTokens.mutedTextFor(context),
            ),
          )
        else
          Column(
            children: blockedUsers
                .map(
                  (user) => _BlockedUserTile(
                    user: user,
                    onUnblock: isSaving ? null : () => unblock(user),
                  ),
                )
                .toList(growable: false),
          ),
      ],
    );
  }
}
