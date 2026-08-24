import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    if (kIsWeb) return;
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
          bottom: false,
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
                          child: HomeBodyContent(
                            warmupReady: _warmupReady,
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

