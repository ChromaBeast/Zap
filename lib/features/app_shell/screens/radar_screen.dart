import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/widgets/tabs/friends_tab.dart';
import 'package:zap/features/friends/widgets/tabs/requests_tab.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/core/widgets/zap_search_bar.dart';
import 'package:zap/core/widgets/zap_chip.dart';
import 'package:zap/core/widgets/zap_section_header.dart';
import 'package:zap/core/widgets/zap_list_tile.dart';
import 'package:zap/core/widgets/zap_avatar.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/core/widgets/zap_empty_state.dart';
import 'package:zap/core/widgets/zap_badge.dart';
import 'package:zap/core/widgets/zap_app_bar.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';

enum RadarFilterSegment { all, myDevices, people, guests }

class RadarScreen extends StatefulWidget {
  const RadarScreen({super.key});

  @override
  State<RadarScreen> createState() => _RadarScreenState();
}

class _RadarScreenState extends State<RadarScreen> {
  String _query = '';
  RadarFilterSegment _segment = RadarFilterSegment.all;

  @override
  Widget build(BuildContext context) {
    final authService = Zap.find<AuthService>();
    final friendsService = Zap.find<FriendsService>();
    final deviceService = Zap.find<DeviceService>();
    final discovery = Zap.find<OfflineNearbyService>();
    final nativeDiscovery = Zap.find<NearbyNativeTransportService>();
    final remoteShare = Zap.find<RemoteShareWorkflow>();
    final friendsController = Zap.find<FriendsFeatureState>();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkSurfaceAlt : AppColors.surfaceAlt;

    return AppSignalBuilder(() {
      final incomingCount = friendsController.incomingRequests.length;
      final myUid = authService.currentUser?.uid;

      return DefaultTabController(
        length: 3,
        child: Scaffold(
          backgroundColor: bg,
          appBar: ZapAppBar(
            titleText: 'People & Devices',
            actions: [
              IconButton(
                icon: const Icon(LucideIcons.userPlus),
                onPressed: () => Zap.toNamed(AppRoutes.addFriend),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                // Custom Tab Bar (Pill style)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.radiusFull),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.border,
                    ),
                  ),
                  child: TabBar(
                    dividerColor: Colors.transparent,
                    indicator: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppRadius.radiusFull),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelColor: Colors.white,
                    unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    labelStyle: AppTextStyles.labelLarge,
                    tabs: [
                      const Tab(text: 'Nearby'),
                      const Tab(text: 'Friends'),
                      Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Requests'),
                            if (incomingCount > 0) ...[
                              const SizedBox(width: AppSpacing.xs),
                              ZapBadge(
                                count: incomingCount,
                                color: AppColors.primary,
                                child: const SizedBox(width: 8),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildNearbyTab(
                        authService: authService,
                        friendsService: friendsService,
                        deviceService: deviceService,
                        discovery: discovery,
                        nativeDiscovery: nativeDiscovery,
                        remoteShare: remoteShare,
                        myUid: myUid,
                      ),
                      FriendsTab(controller: friendsController),
                      RequestsTab(controller: friendsController),
                    ],
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => Zap.toNamed(AppRoutes.addFriend),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.radiusFull),
            ),
            child: const Icon(LucideIcons.plus),
          ),
        ),
      );
    });
  }

  Widget _buildNearbyTab({
    required AuthService authService,
    required FriendsService friendsService,
    required DeviceService deviceService,
    required OfflineNearbyService discovery,
    required NearbyNativeTransportService nativeDiscovery,
    required RemoteShareWorkflow remoteShare,
    required String? myUid,
  }) {
    final deviceById = {for (final device in deviceService.myDevices) device.id: device};
    final friendByUid = {for (final friend in friendsService.friends) friend.friendUserId: friend};
    
    final mergedPeers = <String, LocalNearbyPeer>{};
    for (final peer in discovery.nearbyPeers) {
      mergedPeers['${peer.uid}::${peer.deviceId}'] = peer;
    }
    for (final peer in nativeDiscovery.nearbyPeers) {
      mergedPeers['${peer.uid}::${peer.deviceId}'] = peer;
    }

    final nearbyDevices = <_RadarTarget>[];
    final nearbyContacts = <_RadarTarget>[];
    final nearbyGuests = <_RadarTarget>[];

    for (final peer in mergedPeers.values) {
      final matchedDevice = peer.uid == myUid ? deviceById[peer.deviceId] : null;
      final matchedFriend = friendByUid[peer.uid];
      if (matchedDevice != null) {
        nearbyDevices.add(_RadarTarget(kind: 'device', label: matchedDevice.name, subtitle: 'My Device', peer: peer, device: matchedDevice));
        continue;
      }
      if (matchedFriend != null) {
        final name = matchedFriend.friendDisplayName.isNotEmpty ? matchedFriend.friendDisplayName : matchedFriend.friendEmail.split('@').first;
        nearbyContacts.add(_RadarTarget(kind: 'friend', label: name, subtitle: 'Contact', peer: peer, friend: matchedFriend));
        continue;
      }
      nearbyGuests.add(_RadarTarget(kind: 'guest', label: peer.displayName, subtitle: 'Guest Device', peer: peer));
    }

    final filteredDevices = _applyFilters(nearbyDevices);
    final filteredContacts = _applyFilters(nearbyContacts);
    final filteredGuests = _applyFilters(nearbyGuests);

    final showEmpty = filteredDevices.isEmpty && filteredContacts.isEmpty && filteredGuests.isEmpty;

    return RefreshIndicator(
      onRefresh: () async {
        discovery.startWatchingNearby();
        await Future.delayed(const Duration(milliseconds: 800));
      },
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ZapSearchBar(
                    hint: 'Filter by name or device...',
                    onChanged: (val) => setState(() => _query = val),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ZapChip(label: 'All', isSelected: _segment == RadarFilterSegment.all, onTap: () => setState(() => _segment = RadarFilterSegment.all)),
                        const SizedBox(width: AppSpacing.sm),
                        ZapChip(label: 'My Devices', isSelected: _segment == RadarFilterSegment.myDevices, onTap: () => setState(() => _segment = RadarFilterSegment.myDevices)),
                        const SizedBox(width: AppSpacing.sm),
                        ZapChip(label: 'People', isSelected: _segment == RadarFilterSegment.people, onTap: () => setState(() => _segment = RadarFilterSegment.people)),
                        const SizedBox(width: AppSpacing.sm),
                        ZapChip(label: 'Guests', isSelected: _segment == RadarFilterSegment.guests, onTap: () => setState(() => _segment = RadarFilterSegment.guests)),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const _RadarSweep(),
                ],
              ),
            ),
          ),
          if (showEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: ZapEmptyState(
                iconData: LucideIcons.radar,
                headline: 'No Devices Found',
                subtext: 'Make sure both devices are connected to the same network and discovery is active.',
              ),
            )
          else ...[
            if (filteredDevices.isNotEmpty && (_segment == RadarFilterSegment.all || _segment == RadarFilterSegment.myDevices))
              _buildSliverSection('My Devices Nearby', filteredDevices, (t) => remoteShare.pickAndSendToDevice(t.device!)),
            if (filteredContacts.isNotEmpty && (_segment == RadarFilterSegment.all || _segment == RadarFilterSegment.people))
              _buildSliverSection('People Nearby', filteredContacts, (t) => remoteShare.sendSelectedFilesToNearbyPeer(t.peer)),
            if (filteredGuests.isNotEmpty && (_segment == RadarFilterSegment.all || _segment == RadarFilterSegment.guests))
              _buildSliverSection('Guests Nearby', filteredGuests, (t) => remoteShare.sendSelectedFilesToNearbyPeer(t.peer)),
          ]
        ],
      ),
    );
  }

  List<_RadarTarget> _applyFilters(List<_RadarTarget> targets) {
    return targets.where((t) {
      if (_query.trim().isEmpty) return true;
      return t.label.toLowerCase().contains(_query.toLowerCase()) ||
          t.subtitle.toLowerCase().contains(_query.toLowerCase());
    }).toList();
  }

  Widget _buildSliverSection(String title, List<_RadarTarget> targets, Function(_RadarTarget) onTap) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          if (index == 0) return ZapSectionHeader(title: title);
          final t = targets[index - 1];
          IconData fallback = LucideIcons.smartphone;
          if (t.kind == 'device') {
            final os = t.device?.os.toLowerCase() ?? '';
            if (os.contains('windows') || os.contains('mac')) fallback = LucideIcons.laptop;
          }
          return ZapListTile(
            leading: ZapAvatar(
              size: 40,
              fallbackIcon: fallback,
            ),
            title: t.label,
            subtitle: t.subtitle,
            trailing: ZapButton(
              label: 'Send',
              variant: ZapButtonVariant.ghost,
              compact: true,
              onTap: () => onTap(t),
            ),
          );
        },
        childCount: targets.length + 1,
      ),
    );
  }
}

class _RadarTarget {
  final String kind;
  final String label;
  final String subtitle;
  final LocalNearbyPeer peer;
  final DeviceModel? device;
  final Friend? friend;

  _RadarTarget({required this.kind, required this.label, required this.subtitle, required this.peer, this.device, this.friend});
}

class _RadarSweep extends StatefulWidget {
  const _RadarSweep();
  @override
  State<_RadarSweep> createState() => _RadarSweepState();
}

class _RadarSweepState extends State<_RadarSweep> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _RadarPainter(_controller.value),
          child: const SizedBox(height: 120, width: double.infinity),
        );
      },
    );
  }
}

class _RadarPainter extends CustomPainter {
  final double progress;
  _RadarPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.15 * (1.0 - progress))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.height * 0.9;

    for (int i = 0; i < 3; i++) {
      final p = (progress + i / 3) % 1.0;
      canvas.drawCircle(center, maxRadius * p, paint..color = AppColors.primary.withValues(alpha: 0.15 * (1.0 - p)));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
