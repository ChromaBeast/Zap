import 'package:zap/l10n/app_copy.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/features/app_shell/widgets/home_body_content.dart';
import 'package:zap/features/app_shell/widgets/home_header.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer_workflow_warmup_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _warmupService = ref.read(transferWorkflowWarmupServiceProvider);
    _warmupReady = _warmupService.hasWarmControllers;
    _logCriticalHomeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startHomeWarmups());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_warmupService.warmConnectivity());
      });
    }
  }

  void _startHomeWarmups() {
    if (!mounted) return;
    unawaited(_warmupService.warmConnectivity());
    if (_warmupReady) return;
    unawaited(_warmupService.warmControllers().whenComplete(() {
      if (mounted) setState(() => _warmupReady = true);
    }));
  }

  Future<void> _pasteClipboard() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final text = data?.text;
      if (text != null && text.trim().isNotEmpty) {
        if (mounted) setState(() => _clipboardText = text);
      } else {
        AppToast.info(AppCopy.text('ui545ead3e'));
      }
    } catch (e) {
      Zap.log('Clipboard paste action failed: $e');
      AppToast.error(AppCopy.text('uicdff6b87'));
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
          bottom: false,
          child: Column(
            children: [
              const ResponsiveContent(
                padding: EdgeInsets.zero,
                child: HomeHeader(),
              ),
              Expanded(
                child: CustomScrollView(
                  physics: switch (Theme.of(context).platform) {
                    TargetPlatform.iOS ||
                    TargetPlatform.android =>
                      const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                    _ => const ClampingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                  },
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.only(bottom: 112),
                      sliver: SliverToBoxAdapter(
                        child: ResponsiveContent(
                          child: HomeBodyContent(
                            warmupReady: _warmupReady,
                            clipboardText: _clipboardText,
                            onDismissClipboard: () {
                              setState(() {
                                _clipboardText = null;
                              });
                            },
                            onPasteClipboard: _pasteClipboard,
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
