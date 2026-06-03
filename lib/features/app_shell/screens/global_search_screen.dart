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
import 'global_search_widgets.dart';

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
      final hasResults = devices.isNotEmpty || friends.isNotEmpty || history.isNotEmpty;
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
              SearchHeader(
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
                      ? EmptyQueryState(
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
                                  SearchSection(
                                    title: 'Devices',
                                    count: devices.length,
                                    children: [
                                      for (final device in devices.take(3))
                                        ZapDeviceTile(
                                          name: device.name,
                                          os: device.os,
                                          subtitle: device.isRecentlyActive ? 'Active now' : 'Last seen device',
                                          signalStrength: device.isRecentlyActive ? 1.0 : 0.35,
                                          onSend: () => _sendToDevice(device),
                                        ),
                                    ],
                                  ),
                                if (friends.isNotEmpty)
                                  SearchSection(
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
                                  SearchSection(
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
        .where((device) => device.name.toLowerCase().contains(q) || device.os.toLowerCase().contains(q))
        .take(6)
        .toList(growable: false);
  }

  List<dynamic> _matchingFriends() {
    if (!Zap.isRegistered<FriendsService>()) return const [];
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return Zap.find<FriendsService>()
        .friends
        .where((friend) => _friendName(friend).toLowerCase().contains(q) || friend.friendEmail.toLowerCase().contains(q))
        .take(6)
        .toList(growable: false);
  }

  List<dynamic> _matchingHistory() {
    if (!Zap.isRegistered<HistoryFeatureState>()) return const [];
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return Zap.find<HistoryFeatureState>()
        .history
        .where((entry) => entry.fileName.toLowerCase().contains(q) || entry.userOrDeviceName.toLowerCase().contains(q))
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
    final workflow = Zap.maybeFind<RemoteShareWorkflow>(from: 'GlobalSearchScreen._sendToDevice');
    if (workflow == null) return;
    await workflow.pickAndSendToDevice(device);
  }

  Future<void> _sendToFriend() async {
    final workflow = Zap.maybeFind<RemoteShareWorkflow>(from: 'GlobalSearchScreen._sendToFriend');
    if (workflow == null) return;
    await workflow.beginUnifiedSendFlow();
  }

  ZapStatus _statusFor(String status) {
    final n = status.toLowerCase();
    if (n.contains('fail') || n.contains('cancel') || n.contains('timeout')) return ZapStatus.error;
    if (n.contains('partial')) return ZapStatus.warning;
    if (n.contains('pending') || n.contains('progress')) return ZapStatus.pending;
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
