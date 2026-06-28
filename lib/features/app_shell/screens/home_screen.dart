import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/features/app_shell/widgets/clipboard_send_card.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/features/app_shell/widgets/discovery_card.dart';
import 'package:zap/features/app_shell/widgets/home_header.dart';
import 'package:zap/features/app_shell/widgets/first_transfer_card.dart';
import 'package:zap/features/app_shell/screens/home_screen_warmup_placeholders.dart';
import 'package:zap/features/transfers/shared/services/transfer_workflow_warmup_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/widgets/sections/action_buttons_section.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_section.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_section.dart';
import 'package:zap/features/transfers/shared/widgets/sections/past_activity_section.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';
import 'package:zap/core/widgets/zap_entrance_stagger.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  late final TransferWorkflowWarmupService _warmupService;
  late bool _warmupReady;
  String? _clipboardText;
  String? _dismissedText;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _warmupService = ref.read(transferWorkflowWarmupServiceProvider);
    _warmupReady = _warmupService.hasWarmControllers;
    _logCriticalHomeDependencies();
    unawaited(_warmupService.warmConnectivity());
    unawaited(_checkClipboard());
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
      unawaited(_checkClipboard());
    }
  }

  Future<void> _checkClipboard() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final text = data?.text;
      if (text != null && text.trim().isNotEmpty) {
        if (text != _dismissedText && mounted) {
          setState(() {
            _clipboardText = text;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _clipboardText = null;
          });
        }
      }
    } catch (e) {
      Zap.log('Silent catch: Clipboard access failed => $e');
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
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AppScreenBackground(
        child: SafeArea(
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
                            onRadarTap: () =>
                                Zap.maybeFind<MainShellState>()?.showRadar(),
                            clipboardText: _clipboardText,
                            onDismissClipboard: () {
                              setState(() {
                                _dismissedText = _clipboardText;
                                _clipboardText = null;
                              });
                            },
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
      ),
    );
  }
}

class _HomeBodyContent extends StatelessWidget {
  final bool warmupReady;
  final VoidCallback onRadarTap;
  final String? clipboardText;
  final VoidCallback onDismissClipboard;

  const _HomeBodyContent({
    required this.warmupReady,
    required this.onRadarTap,
    required this.clipboardText,
    required this.onDismissClipboard,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final historyController = Zap.maybeFind<HistoryFeatureState>();
    final showFirstTransferCard = historyController == null ||
        historyController.recentActivityEntries(limit: 1).isEmpty;

    final leftPane = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showFirstTransferCard) ...[
          const ZapEntranceStagger(
            delay: Duration.zero,
            child: FirstTransferCard(),
          ),
          const SizedBox(height: ZapTokens.space16),
        ],
        ZapEntranceStagger(
          delay: const Duration(milliseconds: 50),
          child: DiscoveryCard(onTap: onRadarTap),
        ),
        const SizedBox(height: ZapTokens.space16),
        if (clipboardText != null) ...[
          ZapEntranceStagger(
            delay: const Duration(milliseconds: 75),
            child: ClipboardSendCard(
              text: clipboardText!,
              onDismiss: onDismissClipboard,
            ),
          ),
          const SizedBox(height: ZapTokens.space16),
        ],
        const ZapEntranceStagger(
          delay: Duration(milliseconds: 100),
          child: ActionButtonsSection(),
        ),
        const SizedBox(height: ZapTokens.space24),
        if (warmupReady) ...[
          const ZapEntranceStagger(
            delay: Duration(milliseconds: 150),
            child: DevicePickerSection(),
          ),
        ] else ...[
          const ZapEntranceStagger(
            delay: Duration(milliseconds: 150),
            child: HomeWarmupSectionStack(),
          ),
          const SizedBox(height: ZapTokens.space24),
        ],
      ],
    );

    final rightPane = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ZapEntranceStagger(
          delay: const Duration(milliseconds: 200),
          child: warmupReady
              ? const ActiveTransfersSection()
              : const ActiveTransfersSection(isLoading: true),
        ),
        const SizedBox(height: ZapTokens.space24),
        const ZapEntranceStagger(
          delay: Duration(milliseconds: 250),
          child: PastActivitySection(),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, ZapTokens.space8, 0, 0),
      child: appUsesTwoPaneLayout(width)
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 11, child: leftPane),
                const SizedBox(width: ZapTokens.space24),
                Expanded(
                  flex: 9,
                  child: Padding(
                    padding: const EdgeInsets.only(top: ZapTokens.space24),
                    child: rightPane,
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                leftPane,
                const SizedBox(height: ZapTokens.space20),
                Padding(
                  padding: const EdgeInsets.only(top: ZapTokens.space24),
                  child: rightPane,
                ),
              ],
            ),
    );
  }
}
