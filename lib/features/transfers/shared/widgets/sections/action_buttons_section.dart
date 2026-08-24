import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/state/zap.dart';

class ActionButtonsSection extends StatelessWidget {
  const ActionButtonsSection({super.key});

  Future<void> _beginSendFlow() async {
    final controller = Zap.maybeFind<RemoteShareWorkflow>(
      from: 'ActionButtonsSection._beginSendFlow',
    );
    if (controller == null) return;
    await controller.beginUnifiedSendFlow();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Primary "Send Files" Hero Card
        _HeroSendCard(onTap: _beginSendFlow, isDark: isDark),
        const SizedBox(height: AppTokens.space12),

        // 2. Secondary Quick Actions (Receive & Scan QR)
        Row(
          children: [
            Expanded(
              child: _SecondaryActionCard(
                icon: LucideIcons.arrow_down_left,
                label: 'Receive',
                subtitle: 'Show QR code',
                accentColor: AppTokens.signalGreen,
                onTap: () => Zap.toNamed(AppRoutes.showQr),
                isDark: isDark,
              ),
            ),
            const SizedBox(width: AppTokens.space12),
            Expanded(
              child: _SecondaryActionCard(
                icon: LucideIcons.qr_code,
                label: 'Scan QR',
                subtitle: 'Scan to connect',
                accentColor: AppTokens.signalPurple,
                onTap: () => Zap.toNamed(AppRoutes.scanQr),
                isDark: isDark,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroSendCard extends StatefulWidget {
  final VoidCallback onTap;
  final bool isDark;

  const _HeroSendCard({required this.onTap, required this.isDark});

  @override
  State<_HeroSendCard> createState() => _HeroSendCardState();
}

class _HeroSendCardState extends State<_HeroSendCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: AppMotion.quick,
        curve: AppMotion.spring,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTokens.r20),
            color: AppTokens.signalBlue.withValues(alpha: widget.isDark ? 0.12 : 0.08),
            border: Border.all(
              color: AppTokens.signalBlue.withValues(alpha: 0.3),
              width: 1.2,
            ),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space20,
            vertical: AppTokens.space16,
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTokens.signalBlue,
                  borderRadius: BorderRadius.circular(AppTokens.r14),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.arrow_up_right,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppTokens.space16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Send files',
                      style: AppTokens.titleLg.copyWith(
                        color: AppTokens.textFor(context),
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Photos, videos, or full directories',
                      style: AppTokens.bodyMd.copyWith(
                        color: AppTokens.mutedTextFor(context),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTokens.space8),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppTokens.signalBlue,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SecondaryActionCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color accentColor;
  final VoidCallback onTap;
  final bool isDark;

  const _SecondaryActionCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.accentColor,
    required this.onTap,
    required this.isDark,
  });

  @override
  State<_SecondaryActionCard> createState() => _SecondaryActionCardState();
}

class _SecondaryActionCardState extends State<_SecondaryActionCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: AppMotion.quick,
        curve: AppMotion.spring,
        child: AppGlassCard(
          blur: 20,
          opacity: widget.isDark ? 0.45 : 0.65,
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space12,
            vertical: AppTokens.space12,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: widget.accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppTokens.r10),
                ),
                alignment: Alignment.center,
                child: Icon(widget.icon, color: widget.accentColor, size: 18),
              ),
              const SizedBox(width: AppTokens.space8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTokens.bodyMd.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTokens.textFor(context),
                      ),
                    ),
                    Text(
                      widget.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTokens.label.copyWith(
                        color: AppTokens.mutedTextFor(context),
                        fontSize: 11,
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
