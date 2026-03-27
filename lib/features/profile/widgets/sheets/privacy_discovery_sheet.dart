import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/sharing/friends/friends_service.dart';
import 'package:unishare_app/core/widgets/feedback/app_toast.dart';
import 'package:unishare_app/features/friends/models/friend_discovery_models.dart';
import 'package:unishare_app/features/profile/widgets/sheets/profile_sheet_scaffold.dart';

class PrivacyDiscoverySheet extends StatefulWidget {
  const PrivacyDiscoverySheet({super.key});

  static void show() {
    Get.bottomSheet(
      const PrivacyDiscoverySheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  State<PrivacyDiscoverySheet> createState() => _PrivacyDiscoverySheetState();
}

class _PrivacyDiscoverySheetState extends State<PrivacyDiscoverySheet> {
  final FriendsService _friendsService = Get.find<FriendsService>();

  FriendDiscoveryPreferences? _preferences;
  List<BlockedUser> _blockedUsers = const [];
  bool _isSaving = false;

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
      subtitle: 'Control email search, requests, and blocked people',
      child: prefs == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Visibility',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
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
                SwitchListTile.adaptive(
                  value: prefs.acceptsInvites,
                  onChanged: _isSaving ? null : _updateAcceptsInvites,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Accept new friend requests'),
                  subtitle: const Text(
                    'Turn this off to stop new Find People and QR requests.',
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Blocked People',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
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
    if (!mounted) return;
    setState(() {
      _preferences = prefs;
      _blockedUsers = blockedUsers;
    });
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

  Future<void> _savePreferences(
    FriendDiscoveryPreferences next, {
    required String successMessage,
  }) async {
    setState(() => _isSaving = true);
    try {
      await _friendsService.updateDiscoveryPreferences(next);
      if (!mounted) return;
      setState(() => _preferences = next);
      AppToast.success(successMessage);
    } catch (e) {
      AppToast.error('Could not update settings', detail: e.toString());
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
      AppToast.error('Could not unblock user', detail: e.toString());
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}

class _VisibilityTile extends StatelessWidget {
  const _VisibilityTile({
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  final FriendDiscoveryVisibility value;
  final FriendDiscoveryVisibility groupValue;
  final ValueChanged<FriendDiscoveryVisibility>? onChanged;

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    return InkWell(
      onTap: onChanged == null ? null : () => onChanged!(value),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).dividerColor,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: selected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.42),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value.label,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value.description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.62),
                          height: 1.4,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlockedUserTile extends StatelessWidget {
  const _BlockedUserTile({
    required this.user,
    required this.onUnblock,
  });

  final BlockedUser user;
  final VoidCallback? onUnblock;

  @override
  Widget build(BuildContext context) {
    final initial =
        user.primaryLabel.isNotEmpty ? user.primaryLabel[0].toUpperCase() : 'U';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor:
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
            child: Text(
              initial,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.primaryLabel,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                if (user.email.trim().isNotEmpty)
                  Text(
                    user.email,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.62),
                        ),
                  ),
              ],
            ),
          ),
          TextButton(
            onPressed: onUnblock,
            child: const Text('Unblock'),
          ),
        ],
      ),
    );
  }
}
