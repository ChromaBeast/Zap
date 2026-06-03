import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/app_runtime.dart';

class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCountAsync = ref.watch(unreadNotificationsCountProvider);
    final unreadCount = unreadCountAsync.value ?? 0;

    return AppSignalBuilder(() {
      final authService = Zap.find<AuthService>();
      final user = authService.currentUser;
      final name = user?.displayName?.split(' ').first ??
          user?.email?.split('@').first ??
          'Friend';
      final nearbyCount = Zap.isRegistered<LocalNearbyService>()
          ? Zap.find<LocalNearbyService>().nearbyPeers.length
          : Zap.isRegistered<DeviceService>()
              ? Zap.find<DeviceService>()
                  .myDevices
                  .where((device) => device.isRecentlyActive)
                  .length
              : 0;

      return Padding(
        padding: const EdgeInsets.fromLTRB(
          ZapTokens.space20,
          ZapTokens.space16,
          ZapTokens.space20,
          ZapTokens.space8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  'Zap',
                  style: ZapTokens.titleMd.copyWith(
                    color: ZapTokens.tertiaryTextFor(context),
                  ),
                ),
                const Spacer(),
                Hero(
                  tag: 'global-search',
                  child: ZapIconButton(
                    icon: LucideIcons.search,
                    tooltip: 'Search',
                    onTap: () => Zap.toNamed(AppRoutes.globalSearch),
                  ),
                ),
                const SizedBox(width: ZapTokens.space8),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ZapIconButton(
                      icon: LucideIcons.bell,
                      tooltip: 'Notifications',
                      onTap: () => Zap.toNamed(AppRoutes.notifications),
                    ),
                    if (unreadCount > 0)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          width: 18,
                          height: 18,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: ZapTokens.signalRose,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            unreadCount > 9 ? '9+' : '$unreadCount',
                            style: ZapTokens.label.copyWith(
                              color: Colors.white,
                              fontSize: 9,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: ZapTokens.space8),
                GestureDetector(
                  onTap: () => Zap.toNamed(AppRoutes.profile),
                  child: ZapAvatar(
                    size: 40,
                    initials: name.isEmpty ? 'Z' : name.substring(0, 1),
                    statusColor: ZapTokens.signalGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: ZapTokens.space24),
            _LetterReveal(
              text: 'Hey, $name',
              style: ZapTokens.hero.copyWith(
                color: ZapTokens.textFor(context),
              ),
            ),
            const SizedBox(height: ZapTokens.space8),
            Row(
              children: [
                ZapStatusBadge(
                  status: ZapStatus.pending,
                  label: '$nearbyCount devices nearby',
                ),
                const SizedBox(width: ZapTokens.space12),
                Text(
                  '4 GB free',
                  style: ZapTokens.bodyMd.copyWith(
                    color: ZapTokens.mutedTextFor(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

class _LetterReveal extends StatefulWidget {
  final String text;
  final TextStyle style;

  const _LetterReveal({
    required this.text,
    required this.style,
  });

  @override
  State<_LetterReveal> createState() => _LetterRevealState();
}

class _LetterRevealState extends State<_LetterReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.text.length * 20 + 240),
    )..forward();
  }

  @override
  void didUpdateWidget(covariant _LetterReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _controller
        ..duration = Duration(milliseconds: widget.text.length * 20 + 240)
        ..forward(from: 0);
    }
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
      builder: (context, _) {
        final visible = (_controller.value * widget.text.length)
            .ceil()
            .clamp(0, widget.text.length);
        return AnimatedOpacity(
          opacity: _controller.value == 0 ? 0 : 1,
          duration: ZapMotion.quick,
          child: Text(
            widget.text.substring(0, visible),
            style: widget.style,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
    );
  }
}
