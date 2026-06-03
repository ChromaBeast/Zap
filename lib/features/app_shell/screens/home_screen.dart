import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/features/app_shell/widgets/home_header.dart';
import 'package:zap/features/app_shell/widgets/discovery_card.dart';
import 'package:zap/features/app_shell/widgets/device_carousel.dart';
import 'package:zap/features/app_shell/widgets/active_transfers_list.dart';
import 'package:zap/features/app_shell/widgets/recent_activity.dart';
import 'package:zap/features/transfers/shared/services/transfer_workflow_warmup_service.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/app/providers/feature_providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final TransferWorkflowWarmupService _warmupService;

  @override
  void initState() {
    super.initState();
    _warmupService = ref.read(transferWorkflowWarmupServiceProvider);
    unawaited(_warmupService.warmConnectivity());
    unawaited(_warmupService.warmControllers());
  }

  @override
  Widget build(BuildContext context) {
    return ZapScaffold(
      ambient: AmbientMode.breathe,
      padding: EdgeInsets.zero,
      safeArea: false,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: ZapEntranceStagger(
                delay: Duration.zero,
                child: const HomeHeader(),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: ZapTokens.space12)),
            SliverToBoxAdapter(
              child: ZapEntranceStagger(
                delay: const Duration(milliseconds: 100),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const DiscoveryCard(),
                      const SizedBox(height: ZapTokens.space24),
                      const ZapSectionHeader(title: 'Nearby'),
                      const SizedBox(height: ZapTokens.space12),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: ZapEntranceStagger(
                delay: const Duration(milliseconds: 150),
                child: const DeviceCarousel(),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: ZapTokens.space24)),
            SliverToBoxAdapter(
              child: ZapEntranceStagger(
                delay: const Duration(milliseconds: 200),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: ZapTokens.space20),
                  child: ZapSectionHeader(title: 'Active Transfers'),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: ZapTokens.space8)),
            const ActiveTransfersList(),
            const SliverToBoxAdapter(child: SizedBox(height: ZapTokens.space16)),
            SliverToBoxAdapter(
              child: ZapEntranceStagger(
                delay: const Duration(milliseconds: 300),
                child: const RecentActivity(),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 120)), // Space for floating nav bar
          ],
        ),
      ),
    );
  }
}
