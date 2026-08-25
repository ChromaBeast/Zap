import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_discovery_item.dart';

class ChecklistMoreThingsCard extends StatelessWidget {
  final List<ChecklistDiscoveryItem>? customItems;

  const ChecklistMoreThingsCard({
    super.key,
    this.customItems,
  });

  List<ChecklistDiscoveryItem> _defaultItems(BuildContext context) {
    return [
      ChecklistDiscoveryItem(
        icon: Icons.file_upload_outlined,
        title: 'Send your first file',
        onTap: () => context.push(AppRoutes.fileSelection),
      ),
      ChecklistDiscoveryItem(
        icon: Icons.person_add_outlined,
        title: 'Add a friend',
        onTap: () => context.push(AppRoutes.addFriend),
      ),
      ChecklistDiscoveryItem(
        icon: Icons.notifications_none_rounded,
        title: 'Set up transfer alerts',
        onTap: () => context.push(AppRoutes.notifications),
      ),
      ChecklistDiscoveryItem(
        icon: Icons.qr_code_scanner_rounded,
        title: 'Scan a QR code',
        onTap: () => context.push(AppRoutes.scanQr),
      ),
      ChecklistDiscoveryItem(
        icon: Icons.qr_code_2_rounded,
        title: 'Connect QR receiver',
        onTap: () => context.push(AppRoutes.showQr),
      ),
      ChecklistDiscoveryItem(
        icon: Icons.badge_outlined,
        title: 'Customize profile & avatar',
        onTap: () => context.push(AppRoutes.profile),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final items = customItems ?? _defaultItems(context);
    final isDark = AppTokens.isDark(context);
    final cardBg = isDark ? const Color(0xFF1C1B1A) : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(AppTokens.r28),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.04),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.04),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppTokens.space24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'More things to try',
            style: AppTokens.titleLg.copyWith(
              color: AppTokens.textFor(context),
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: AppTokens.space16 + 2),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: AppTokens.space8 + 2),
            itemBuilder: (context, index) {
              return ChecklistDiscoveryTile(item: items[index]);
            },
          ),
        ],
      ),
    );
  }
}
