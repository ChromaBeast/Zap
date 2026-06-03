import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/app_runtime.dart';

class GlobalSearchScreen extends ConsumerStatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  ConsumerState<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends ConsumerState<GlobalSearchScreen> {
  final _queryController = TextEditingController();
  final _recentSearches = <String>['Nearby devices', 'Recent PDFs', 'Friends'];
  String _query = '';

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appShellServicesProvider);

    return AppSignalBuilder(() {
      final devices = _matchingDevices();
      final friends = _matchingFriends();
      final history = _matchingHistory();
      final hasQuery = _query.trim().isNotEmpty;
      final hasResults =
          devices.isNotEmpty || friends.isNotEmpty || history.isNotEmpty;
      final ambientColor = devices.isNotEmpty
          ? ZapTokens.signalBlue
          : friends.isNotEmpty
              ? ZapTokens.signalPurple
              : history.isNotEmpty
                  ? ZapTokens.signalGreen
                  : ZapTokens.signalBlue;

      return ZapScaffold(
        ambient: AmbientMode.breathe,
        ambientColor: ambientColor,
        dynamicColor: true,
        padding: EdgeInsets.zero,
        safeArea: false,
        body: SafeArea(
          child: Column(
            children: [
              _SearchHeader(
                controller: _queryController,
                onChanged: (value) => setState(() => _query = value),
                onBack: () => Navigator.maybePop(context),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: ZapMotion.normal,
                  switchInCurve: ZapMotion.ease,
                  switchOutCurve: ZapMotion.ease,
                  child: !hasQuery
                      ? _EmptyQueryState(
                          key: const ValueKey('empty-query'),
                          recentSearches: _recentSearches,
                          onSelect: _setQuery,
                        )
                      : !hasResults
                          ? const ZapEmptyState(
                              key: ValueKey('no-results'),
                              iconData: LucideIcons.searchX,
                              headline: 'No matches',
                              subtext: 'Try a device, friend, or file name.',
                            )
                          : ListView(
                              key: const ValueKey('results'),
                              padding: const EdgeInsets.fromLTRB(
                                ZapTokens.space16,
                                ZapTokens.space8,
                                ZapTokens.space16,
                                ZapTokens.space40,
                              ),
                              children: [
                                if (devices.isNotEmpty)
                                  _SearchSection(
                                    title: 'Devices',
                                    count: devices.length,
                                    children: [
                                      for (final device in devices.take(3))
                                        ZapDeviceTile(
                                          name: device.name,
                                          os: device.os,
                                          subtitle: device.isRecentlyActive
                                              ? 'Active now'
                                              : 'Last seen device',
                                          signalStrength:
                                              device.isRecentlyActive
                                                  ? 1
                                                  : 0.35,
                                          onSend: () => _sendToDevice(device),
                                        ),
                                    ],
                                  ),
                                if (friends.isNotEmpty)
                                  _SearchSection(
                                    title: 'Friends',
                                    count: friends.length,
                                    children: [
                                      for (final friend in friends.take(3))
                                        ZapFriendTile(
                                          name: _friendName(friend),
                                          subtitle: friend.friendEmail,
                                          isOnline: friend.isOnline.value,
                                          onSend: _sendToFriend,
                                        ),
                                    ],
                                  ),
                                if (history.isNotEmpty)
                                  _SearchSection(
                                    title: 'History',
                                    count: history.length,
                                    children: [
                                      for (final entry in history.take(3))
                                        ZapTransferTile(
                                          fileName: entry.fileName,
                                          sizeLabel: _sizeLabel(entry.fileSize),
                                          peerName: entry.userOrDeviceName,
                                          timestamp: entry.timestamp,
                                          direction: entry.isSender
                                              ? ZapTransferDirection.sent
                                              : ZapTransferDirection.received,
                                          status: _statusFor(entry.status),
                                          onTap: () => Zap.toNamed(
                                            AppRoutes.history,
                                            arguments: {
                                              'historySearch': entry.fileName,
                                            },
                                          ),
                                        ),
                                    ],
                                  ),
                              ],
                            ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  void _setQuery(String value) {
    _queryController.text = value;
    _queryController.selection = TextSelection.collapsed(offset: value.length);
    setState(() => _query = value);
  }

  List<dynamic> _matchingDevices() {
    if (!Zap.isRegistered<DeviceService>()) return const [];
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return Zap.find<DeviceService>()
        .myDevices
        .where(
          (device) =>
              device.name.toLowerCase().contains(q) ||
              device.os.toLowerCase().contains(q),
        )
        .take(6)
        .toList(growable: false);
  }

  List<dynamic> _matchingFriends() {
    if (!Zap.isRegistered<FriendsService>()) return const [];
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return Zap.find<FriendsService>()
        .friends
        .where(
          (friend) =>
              _friendName(friend).toLowerCase().contains(q) ||
              friend.friendEmail.toLowerCase().contains(q),
        )
        .take(6)
        .toList(growable: false);
  }

  List<dynamic> _matchingHistory() {
    if (!Zap.isRegistered<HistoryFeatureState>()) return const [];
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return Zap.find<HistoryFeatureState>()
        .history
        .where(
          (entry) =>
              entry.fileName.toLowerCase().contains(q) ||
              entry.userOrDeviceName.toLowerCase().contains(q),
        )
        .take(8)
        .toList(growable: false);
  }

  String _friendName(dynamic friend) {
    final displayName = friend.friendDisplayName.trim();
    if (displayName.isNotEmpty) return displayName;
    final email = friend.friendEmail.trim();
    if (email.contains('@')) return email.split('@').first;
    return email.isEmpty ? 'Friend' : email;
  }

  Future<void> _sendToDevice(dynamic device) async {
    final workflow = Zap.maybeFind<RemoteShareWorkflow>(
      from: 'GlobalSearchScreen._sendToDevice',
    );
    if (workflow == null) return;
    await workflow.pickAndSendToDevice(device);
  }

  Future<void> _sendToFriend() async {
    final workflow = Zap.maybeFind<RemoteShareWorkflow>(
      from: 'GlobalSearchScreen._sendToFriend',
    );
    if (workflow == null) return;
    await workflow.beginUnifiedSendFlow();
  }

  ZapStatus _statusFor(String status) {
    final normalized = status.toLowerCase();
    if (normalized.contains('fail') ||
        normalized.contains('cancel') ||
        normalized.contains('timeout')) {
      return ZapStatus.error;
    }
    if (normalized.contains('partial')) return ZapStatus.warning;
    if (normalized.contains('pending') || normalized.contains('progress')) {
      return ZapStatus.pending;
    }
    return ZapStatus.success;
  }

  String _sizeLabel(int bytes) {
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    final mb = kb / 1024;
    if (mb < 1024) return '${mb.toStringAsFixed(1)} MB';
    return '${(mb / 1024).toStringAsFixed(1)} GB';
  }
}

class _SearchHeader extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onBack;

  const _SearchHeader({
    required this.controller,
    required this.onChanged,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ZapTokens.space8,
        ZapTokens.space8,
        ZapTokens.space16,
        ZapTokens.space8,
      ),
      child: Row(
        children: [
          ZapIconButton(
            icon: LucideIcons.chevronLeft,
            tooltip: 'Back',
            onTap: onBack,
          ),
          const SizedBox(width: ZapTokens.space8),
          Expanded(
            child: Hero(
              tag: 'global-search',
              child: ZapSearchBar(
                controller: controller,
                autoFocus: true,
                hint: 'Search devices, friends, history',
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyQueryState extends StatelessWidget {
  final List<String> recentSearches;
  final ValueChanged<String> onSelect;

  const _EmptyQueryState({
    super.key,
    required this.recentSearches,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        ZapTokens.space16,
        ZapTokens.space16,
        ZapTokens.space16,
        ZapTokens.space40,
      ),
      children: [
        const ZapEmptyState(
          iconData: LucideIcons.search,
          headline: 'Search Zap',
          subtext: 'Find nearby devices, friends, and previous transfers.',
        ),
        const SizedBox(height: ZapTokens.space24),
        const ZapSectionHeader(title: 'Recent Searches', dim: true),
        for (final item in recentSearches)
          ZapSettingsTile(
            icon: LucideIcons.history,
            title: item,
            onTap: () => onSelect(item),
            trailing: const Icon(LucideIcons.arrowUpRight, size: 18),
          ),
      ],
    );
  }
}

class _SearchSection extends StatelessWidget {
  final String title;
  final int count;
  final List<Widget> children;

  const _SearchSection({
    required this.title,
    required this.count,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: ZapTokens.space20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ZapSectionHeader(title: '$title ($count)', dim: true),
          const SizedBox(height: ZapTokens.space4),
          for (var i = 0; i < children.length; i++)
            _StaggeredResult(index: i, child: children[i]),
          if (count > children.length)
            Align(
              alignment: Alignment.centerLeft,
              child: ZapButton(
                label: 'See all $count',
                variant: ZapButtonVariant.ghost,
                size: ZapButtonSize.sm,
                onTap: () {},
              ),
            ),
        ],
      ),
    );
  }
}

class _StaggeredResult extends StatelessWidget {
  final int index;
  final Widget child;

  const _StaggeredResult({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: ZapMotion.normal + Duration(milliseconds: index * 30),
      curve: ZapMotion.ease,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
