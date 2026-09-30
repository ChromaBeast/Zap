import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';

class QuickActionsSheet extends ConsumerWidget {
  const QuickActionsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (context) => const QuickActionsSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppBottomSheet(
      title: 'Quick actions',
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppTokens.space16),
        child: GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.25,
          children: [
            _QuickActionCard(
              icon: Icons.cloud_upload_outlined,
              title: 'Send files',
              subtitle: 'Share any file or media',
              accentColor: AppTokens.signalBlue,
              onTap: () {
                Navigator.pop(context);
                ref.read(remoteShareWorkflowProvider).beginUnifiedSendFlow();
              },
            ),
            _QuickActionCard(
              icon: Icons.qr_code_rounded,
              title: 'Receive files',
              subtitle: 'Show QR code to connect',
              accentColor: AppTokens.mutedTextFor(context),
              onTap: () {
                Navigator.pop(context);
                Zap.toNamed(AppRoutes.showQr);
              },
            ),
            if (!kIsWeb)
              _QuickActionCard(
                icon: Icons.qr_code_scanner_rounded,
                title: 'Scan QR',
                subtitle: 'Scan a device QR code',
                accentColor: AppTokens.mutedTextFor(context),
                onTap: () {
                  Navigator.pop(context);
                  Zap.toNamed(AppRoutes.scanQr);
                },
              ),
            _QuickActionCard(
              icon: Icons.settings_outlined,
              title: 'Settings',
              subtitle: 'Manage preferences',
              accentColor: AppTokens.mutedTextFor(context),
              onTap: () {
                Navigator.pop(context);
                Zap.toNamed(AppRoutes.settings);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.accentColor,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final cardBg = isDark
        ? AppTokens.surfaceDark.withValues(alpha: 0.65)
        : AppTokens.surface.withValues(alpha: 0.8);

    return Material(
      color: cardBg,
      child: InkWell(
        onTap: onTap,
        focusColor: AppTokens.signalBlue.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(AppTokens.space16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.15),
              width: 1.2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accentColor, size: 24),
              ),
              const SizedBox(height: AppTokens.space12),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTokens.titleMd.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTokens.textFor(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Flexible(
                      child: Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTokens.label.copyWith(
                          color: AppTokens.mutedTextFor(context),
                          fontWeight: FontWeight.normal,
                          fontSize: 12,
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
