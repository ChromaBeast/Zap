import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/features/app_shell/widgets/home_header.dart';
import 'package:zap/features/app_shell/widgets/first_transfer_card.dart';
import 'package:zap/features/app_shell/screens/home_screen_warmup_placeholders.dart';
import 'package:zap/features/transfers/shared/services/transfer_workflow_warmup_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/widgets/discovery/discovery_mode_banner.dart';
import 'package:zap/features/transfers/shared/widgets/discovery/discovery_mode_selector.dart';
import 'package:zap/features/transfers/shared/widgets/sections/action_buttons_section.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_section.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_section.dart';
import 'package:zap/features/transfers/shared/widgets/sections/past_activity_section.dart';
import 'package:zap/features/transfers/shared/widgets/sections/transfer_diagnostics_section.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

import 'package:zap/app/providers/core_providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  late final TransferWorkflowWarmupService _warmupService;
  late bool _warmupReady;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _warmupService = ref.read(transferWorkflowWarmupServiceProvider);
    _warmupReady = _warmupService.hasWarmControllers;
    _logCriticalHomeDependencies();
    unawaited(_warmupService.warmConnectivity());
    if (!_warmupReady) {
      unawaited(
        _warmupService.warmControllers().whenComplete(() {
          if (!mounted) return;
          setState(() {
            _warmupReady = true;
          });
        }),
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_warmupService.warmConnectivity());
    }
  }

  void _logCriticalHomeDependencies() {
    final checks = <String, bool>{
      'LocalNearbyService': Zap.isRegistered<LocalNearbyService>(),
      'RemoteShareWorkflow': Zap.isRegistered<RemoteShareWorkflow>(),
      'FriendsService': Zap.isRegistered<FriendsService>(),
      'HistoryFeatureState': Zap.isRegistered<HistoryFeatureState>(),
      'DeviceService': Zap.isRegistered<DeviceService>(),
    };
    Zap.log('Auth lifecycle: Home dependency snapshot => $checks');
  }

  @override
  Widget build(BuildContext context) {
    return ZapScaffold(
      ambient: AmbientMode.breathe,
      ambientColor: ZapTokens.signalBlue,
      padding: EdgeInsets.zero,
      safeArea: false,
      body: SafeArea(
        child: Column(
          children: [
            const ResponsiveContent(
              padding: EdgeInsets.zero,
              child: HomeHeader(),
            ),
            Expanded(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.only(bottom: 112),
                    sliver: SliverToBoxAdapter(
                      child: ResponsiveContent(
                        child: _HomeBodyContent(
                          warmupReady: _warmupReady,
                        ),
                      ),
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

class _HomeBodyContent extends StatelessWidget {
  final bool warmupReady;

  const _HomeBodyContent({required this.warmupReady});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final leftPane = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FirstTransferCard(),
        const SizedBox(height: 14),
        const ActionButtonsSection(),
        const SizedBox(height: 18),
        const DiscoveryModeSelector(),
        const DiscoveryModeBanner(),
        const SizedBox(height: 22),
        if (warmupReady) ...[
          const DevicePickerSection(),
        ] else ...[
          const HomeWarmupSectionStack(),
          const SizedBox(height: 22),
        ],
      ],
    );

    final rightPane = Consumer(
      builder: (context, ref, child) {
        final showDiagnostics =
            ref.watch(themeSettingsProvider).showDeveloperDiagnostics;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            warmupReady
                ? const ActiveTransfersSection()
                : const ActiveTransfersSection(isLoading: true),
            if (showDiagnostics) ...[
              const TransferDiagnosticsSection(),
              const SizedBox(height: 24),
            ],
            const PastActivitySection(),
          ],
        );
      },
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 6, 0, 0),
      child: appUsesTwoPaneLayout(width)
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 11, child: leftPane),
                const SizedBox(width: 24),
                Expanded(
                  flex: 9,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 22),
                    child: rightPane,
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                leftPane,
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.only(top: 22),
                  child: rightPane,
                ),
              ],
            ),
    );
  }
}
