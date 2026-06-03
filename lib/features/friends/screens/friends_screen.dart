import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/friends/widgets/tabs/friends_tab.dart';
import 'package:zap/features/friends/widgets/tabs/requests_tab.dart';
import 'package:zap/shared/state/app_runtime.dart';

class FriendsScreen extends ConsumerWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(friendsStateProvider);

    return AppSignalBuilder(() {
      final requestCount = controller.incomingRequests.length;

      return DefaultTabController(
        length: 2,
        child: ZapScaffold(
          ambient: AmbientMode.breathe,
          ambientColor: ZapTokens.signalPurple,
          padding: EdgeInsets.zero,
          safeArea: false,
          appBar: ZapAppBar(
            titleText: 'Friends',
            actions: [
              if (requestCount > 0)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(right: ZapTokens.space8),
                    child: ZapStatusBadge(
                      status: ZapStatus.pending,
                      label: '$requestCount requests',
                    ),
                  ),
                ),
              ZapIconButton(
                icon: LucideIcons.userPlus,
                tooltip: 'Add friend',
                onTap: () => Zap.toNamed(AppRoutes.addFriend),
              ),
              const SizedBox(width: ZapTokens.space8),
            ],
          ),
          body: SafeArea(
            top: false,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(
                    ZapTokens.space16,
                    ZapTokens.space8,
                    ZapTokens.space16,
                    ZapTokens.space12,
                  ),
                  child: ZapTabBar(tabs: ['Friends', 'Requests']),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      FriendsTab(controller: controller),
                      RequestsTab(controller: controller),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
