import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart'
    show AppWidthSize, appWidthSizeFor;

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
    final items = [
      _ActionTileData(
        icon: LucideIcons.arrow_up_right,
        label: 'Send files',
        sub: 'Share anything',
        onTap: _beginSendFlow,
        accentColor: AppTokens.signalBlue,
        gradient: const LinearGradient(
          colors: [AppTokens.signalBlue, AppTokens.signalBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      _ActionTileData(
        icon: LucideIcons.arrow_down_left,
        label: 'Receive',
        sub: 'Show QR code',
        onTap: () => Zap.toNamed(AppRoutes.showQr),
        accentColor: AppTokens.signalGreen,
        gradient: const LinearGradient(
          colors: [AppTokens.signalGreen, AppTokens.signalGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      _ActionTileData(
        icon: LucideIcons.qr_code,
        label: 'Scan QR',
        sub: 'Scan to connect',
        onTap: () => Zap.toNamed(AppRoutes.scanQr),
        accentColor: AppTokens.signalAmber,
        gradient: const LinearGradient(
          colors: [AppTokens.signalAmber, AppTokens.signalAmber],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    ];

    final row = Row(
      children: items.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              left: index == 0 ? 0 : AppTokens.space4,
              right: index == items.length - 1 ? 0 : AppTokens.space4,
            ),
            child: _GlassActionCard(data: item),
          ),
        );
      }).toList(),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // Cap the trio so glass cards don't balloon on wide windows.
        final capped =
            appWidthSizeFor(constraints.maxWidth) != AppWidthSize.compact;
        if (!capped) return row;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: row,
          ),
        );
      },
    );
  }
}

class _GlassActionCard extends StatefulWidget {
  final _ActionTileData data;

  const _GlassActionCard({required this.data});

  @override
  State<_GlassActionCard> createState() => _GlassActionCardState();
}

class _GlassActionCardState extends State<_GlassActionCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final item = widget.data;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: item.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1.0,
        duration: AppMotion.quick,
        curve: AppMotion.spring,
        child: AppGlassCard(
          blur: 24,
          opacity: isDark ? 0.55 : 0.75,
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space12,
            vertical: AppTokens.space16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: item.gradient,
                  borderRadius: BorderRadius.circular(AppTokens.r12),
                  boxShadow: AppTokens.glow(item.accentColor, 12),
                ),
                alignment: Alignment.center,
                child: Icon(item.icon, color: Colors.white, size: 20),
              ),
              const SizedBox(height: AppTokens.space12),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTokens.bodyMd.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppTokens.textFor(context),
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTokens.label.copyWith(
                  color: AppTokens.mutedTextFor(context),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionTileData {
  final IconData icon;
  final String label;
  final String sub;
  final VoidCallback onTap;
  final Color accentColor;
  final Gradient gradient;

  _ActionTileData({
    required this.icon,
    required this.label,
    required this.sub,
    required this.onTap,
    required this.accentColor,
    required this.gradient,
  });
}
