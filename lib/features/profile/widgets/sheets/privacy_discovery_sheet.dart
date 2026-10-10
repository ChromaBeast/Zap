import 'package:zap/l10n/app_copy.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/friends/models/friend_discovery_models.dart';
import 'package:zap/features/auth/services/account_handle_service.dart';
import 'package:zap/features/profile/widgets/sheets/profile_sheet_scaffold.dart';
import 'package:zap/features/profile/widgets/sheets/handle_change_dialog.dart';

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
  String? _currentHandle;
  late final _handleService = widget.handleService ?? AccountHandleService();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final prefs = _preferences;
    return ProfileSheetScaffold(
      title: AppCopy.text('uida76db83'),
      subtitle: AppCopy.text('uifff00206'),
      child: prefs == null
          ? const Center(child: AppProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppListTile(
                  title: AppCopy.text('ui1c08d4d9'),
                  subtitle: _currentHandle == null
                      ? AppCopy.text('uiedfc4af6')
                      : '@$_currentHandle',
                  trailing: AppButton(
                    onTap: _isSaving ? null : _changeHandle,
                    label: AppCopy.text('uia1de2fdd'),
                    variant: AppButtonVariant.ghost,
                    size: AppButtonSize.sm,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: AppToggle(
                    value: prefs.handleSearchEnabled,
                    onChanged: _isSaving ? null : _updateHandleSearch,
                    label: AppCopy.text('uia9ac1cbb'),
                    subtitle: AppCopy.text('uia70e3092'),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  AppCopy.text('ui83fd046f'),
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
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: AppToggle(
                    value: prefs.acceptsInvites,
                    onChanged: _isSaving ? null : _updateAcceptsInvites,
                    label: AppCopy.text('ui1ac70285'),
                    subtitle: AppCopy.text('ui432b5f5c'),
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: AppToggle(
                    value: prefs.shareOnlineStatus,
                    onChanged: _isSaving ? null : _updateShareOnlineStatus,
                    label: AppCopy.text('ui21e3bb05'),
                    subtitle: AppCopy.text('ui9e3aa962'),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  AppCopy.text('ui1fc1a882'),
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                if (_blockedUsers.isEmpty)
                  Text(
                    AppCopy.text('ui4a4ae4ba'),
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
