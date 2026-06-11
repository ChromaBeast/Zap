import 'package:flutter/material.dart';
import 'package:zap/features/app_shell/widgets/home_header.dart';
import 'package:zap/features/app_shell/widgets/discovery_card.dart';
import 'package:zap/features/app_shell/widgets/device_carousel.dart';
import 'package:zap/features/app_shell/widgets/active_transfers_list.dart';
import 'package:zap/features/app_shell/widgets/recent_activity.dart';
import 'package:zap/features/app_shell/widgets/first_transfer_card.dart';
import 'package:zap/features/transfers/shared/widgets/sections/action_buttons_section.dart';
import 'package:zap/features/transfers/shared/widgets/discovery/discovery_mode_banner.dart';
import 'package:zap/features/transfers/shared/widgets/sections/transfer_diagnostics_section.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/shared/state/app_runtime.dart';

/// Builds the list of slivers for the home tab's [CustomScrollView].
List<Widget> buildHomeSlivers({
  required BuildContext context,
  required bool showDiagnostics,
}) {
  final hasActiveTransfers = _checkActiveTransfers();
  final showOnboarding = _shouldShowOnboarding();

  return [
    _sliver(const HomeHeader(), delay: Duration.zero),
    const SliverToBoxAdapter(child: SizedBox(height: ZapTokens.space12)),
    if (showOnboarding) ...[
      _sliver(
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: ZapTokens.space20),
          child: FirstTransferCard(),
        ),
        delay: const Duration(milliseconds: 50),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: ZapTokens.space16)),
    ],
    _sliver(
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: ZapTokens.space20),
        child: ActionButtonsSection(),
      ),
      delay: const Duration(milliseconds: 100),
    ),
    const SliverToBoxAdapter(child: SizedBox(height: ZapTokens.space20)),
    _sliver(
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DiscoveryCard(),
            const DiscoveryModeBanner(),
            const SizedBox(height: ZapTokens.space24),
            const ZapSectionHeader(title: 'Nearby'),
            const SizedBox(height: ZapTokens.space12),
          ],
        ),
      ),
      delay: const Duration(milliseconds: 150),
    ),
    const SliverToBoxAdapter(
      child: ZapEntranceStagger(
        delay: Duration(milliseconds: 200),
        child: DeviceCarousel(),
      ),
    ),
    if (hasActiveTransfers) ...[
      const SliverToBoxAdapter(child: SizedBox(height: ZapTokens.space24)),
      _sliver(
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: ZapTokens.space20),
          child: ZapSectionHeader(title: 'Active Transfers'),
        ),
        delay: const Duration(milliseconds: 250),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: ZapTokens.space8)),
      const SliverToBoxAdapter(
        child: ZapEntranceStagger(
          delay: Duration(milliseconds: 250),
          child: ActiveTransfersList(),
        ),
      ),
    ],
    const SliverToBoxAdapter(child: SizedBox(height: ZapTokens.space16)),
    const SliverToBoxAdapter(
      child: ZapEntranceStagger(
        delay: Duration(milliseconds: 300),
        child: RecentActivity(),
      ),
    ),
    if (showDiagnostics) ...[
      const SliverToBoxAdapter(child: SizedBox(height: ZapTokens.space24)),
      const SliverToBoxAdapter(
        child: ZapEntranceStagger(
          delay: Duration(milliseconds: 350),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: ZapTokens.space20),
            child: TransferDiagnosticsSection(),
          ),
        ),
      ),
    ],
    const SliverToBoxAdapter(child: SizedBox(height: 120)),
  ];
}

SliverToBoxAdapter _sliver(Widget child, {required Duration delay}) {
  return SliverToBoxAdapter(
    child: ZapEntranceStagger(delay: delay, child: child),
  );
}

bool _checkActiveTransfers() {
  final remote = Zap.maybeFind<RemoteShareWorkflow>();
  final friend = Zap.maybeFind<FriendShareWorkflow>();
  final offline = Zap.maybeFind<OfflineNearbyService>();
  final lan = Zap.maybeFind<LanDirectTransportService>();
  final native = Zap.maybeFind<NearbyNativeTransportService>();
  return (remote?.activeRemoteTransfers.isNotEmpty == true) ||
      (friend?.transfers.isNotEmpty == true) ||
      (offline?.activeTransfers.isNotEmpty == true) ||
      (lan?.activeTransfers.isNotEmpty == true) ||
      (native?.activeTransfers.isNotEmpty == true);
}

bool _shouldShowOnboarding() {
  final history = Zap.maybeFind<HistoryFeatureState>();
  return history == null || history.recentActivityEntries().isEmpty;
}
