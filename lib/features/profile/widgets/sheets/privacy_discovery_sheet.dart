import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/features/friends/models/friend_discovery_models.dart';
import 'package:zap/features/auth/services/account_handle_service.dart';
import 'package:zap/features/profile/widgets/sheets/profile_sheet_scaffold.dart';
import 'package:zap/features/profile/widgets/sheets/handle_change_dialog.dart';

part 'privacy_discovery_sheet_tiles.dart';

class PrivacyDiscoverySheet extends StatefulWidget {
  const PrivacyDiscoverySheet({super.key});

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
  String? _currentHandle;
  final _handleService = AccountHandleService();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final prefs = _preferences;
    return ProfileSheetScaffold(
      title: 'Privacy & Discovery',
      subtitle: 'Control username and email discovery, requests, and blocks',
      child: prefs == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Username'),
                  subtitle: Text(_currentHandle == null
                      ? 'No username set'
                      : '@$_currentHandle'),
                  trailing: TextButton(
                    onPressed: _isSaving ? null : _changeHandle,
                    child: const Text('Change'),
                  ),
                ),
                SwitchListTile(
                  value: prefs.handleSearchEnabled,
                  onChanged: _isSaving ? null : _updateHandleSearch,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Find me by username'),
                  subtitle: const Text(
                    'People can find your account by username prefix. This does not change email search visibility.',
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Email search visibility',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                _VisibilityTile(
                  value: FriendDiscoveryVisibility.discoverableByExactEmail,
                  groupValue: prefs.visibility,
                  onChanged: _isSaving ? null : _updateVisibility,
                ),
                const SizedBox(height: 10),
                _VisibilityTile(
                  value: FriendDiscoveryVisibility.hidden,
                  groupValue: prefs.visibility,
                  onChanged: _isSaving ? null : _updateVisibility,
                ),
                const SizedBox(height: 20),
                SwitchListTile(
                  value: prefs.acceptsInvites,
                  onChanged: _isSaving ? null : _updateAcceptsInvites,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Accept new friend requests'),
                  subtitle: const Text(
                    'Turn this off to stop new Find People and QR requests.',
                  ),
                  thumbIcon: const WidgetStateProperty<Icon?>.fromMap({
                    WidgetState.selected: Icon(
                      Icons.person_add_rounded,
                    ),
                    WidgetState.any: Icon(
                      Icons.person_add_disabled_rounded,
                    ),
                  }),
                ),
                const SizedBox(height: 4),
                SwitchListTile(
                  value: prefs.shareOnlineStatus,
                  onChanged: _isSaving ? null : _updateShareOnlineStatus,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show my online status'),
                  subtitle: const Text(
                    'Turn this off to appear offline to friends while you use '
                    'Zap.',
                  ),
                  thumbIcon: const WidgetStateProperty<Icon?>.fromMap({
                    WidgetState.selected: Icon(
                      Icons.visibility_rounded,
                    ),
                    WidgetState.any: Icon(
                      Icons.visibility_off_rounded,
                    ),
                  }),
                ),
                const SizedBox(height: 20),
                Text(
                  'Blocked people',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                if (_blockedUsers.isEmpty)
                  Text(
                    'Nobody is blocked right now.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.62),
                        ),
                  )
                else
                  Column(
                    children: _blockedUsers
                        .map(
                          (user) => _BlockedUserTile(
                            user: user,
                            onUnblock: _isSaving ? null : () => _unblock(user),
                          ),
                        )
                        .toList(growable: false),
                  ),
              ],
            ),
    );
  }

  Future<void> _load() async {
    final prefs = await _friendsService.loadDiscoveryPreferences();
    final blockedUsers = await _friendsService.getBlockedUsers();
    final currentHandle = await _handleService.currentHandle();
    if (!mounted) return;
    setState(() {
      _preferences = prefs;
      _blockedUsers = blockedUsers;
      _currentHandle = currentHandle;
    });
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
      successMessage: value
          ? 'People can now find you by username'
          : 'Username discovery turned off',
    );
  }

  Future<void> _updateVisibility(FriendDiscoveryVisibility value) async {
    final prefs = _preferences;
    if (prefs == null) return;
    await _savePreferences(
      prefs.copyWith(visibility: value),
      successMessage: 'Visibility updated',
    );
  }

  Future<void> _updateAcceptsInvites(bool value) async {
    final prefs = _preferences;
    if (prefs == null) return;
    await _savePreferences(
      prefs.copyWith(acceptsInvites: value),
      successMessage:
          value ? 'Friend requests turned on' : 'Friend requests turned off',
    );
  }

  Future<void> _updateShareOnlineStatus(bool value) async {
    final prefs = _preferences;
    if (prefs == null) return;
    await _savePreferences(
      prefs.copyWith(shareOnlineStatus: value),
      successMessage:
          value ? 'You appear online to friends' : 'You now appear offline',
      // Routed through FriendsService so the RTDB presence node is rewritten
      // straight away, not just the Firestore preference.
      write: () => _friendsService.setOnlineStatusSharing(value),
    );
  }

  Future<void> _savePreferences(
    FriendDiscoveryPreferences next, {
    required String successMessage,
    Future<void> Function()? write,
  }) async {
    setState(() => _isSaving = true);
    try {
      if (write != null) {
        await write();
      } else {
        await _friendsService.updateDiscoveryPreferences(next);
      }
      if (!mounted) return;
      setState(() => _preferences = next);
      AppToast.success(successMessage);
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: 'Could not update settings',
        fallbackDetail: 'Please try again.',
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
        fallbackTitle: 'Could not unblock user',
        fallbackDetail: 'Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}
