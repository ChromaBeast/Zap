import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/shared/utils/capability_detector.dart';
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
        title: AppCopy.text('uie90c6bba'),
        onTap: () => context.push(AppRoutes.fileSelection),
      ),
      ChecklistDiscoveryItem(
        icon: Icons.person_add_outlined,
        title: AppCopy.text('ui829f4dad'),
        onTap: () => context.push(AppRoutes.addFriend),
      ),
      if (CapabilityDetector.hasNotificationSupport())
        ChecklistDiscoveryItem(
          icon: Icons.notifications_none_rounded,
          title: AppCopy.text('ui3c004cbe'),
          onTap: () => context.push(AppRoutes.notifications),
        ),
      ChecklistDiscoveryItem(
        icon: Icons.qr_code_scanner_rounded,
        title: AppCopy.text('ui9978a05f'),
        onTap: () => context.push(AppRoutes.scanQr),
      ),
      ChecklistDiscoveryItem(
        icon: Icons.qr_code_2_rounded,
        title: AppCopy.text('ui547179c9'),
        onTap: () => context.push(AppRoutes.showQr),
      ),
      ChecklistDiscoveryItem(
        icon: Icons.badge_outlined,
        title: AppCopy.text('ui9eacf9c8'),
        onTap: () => context.push(AppRoutes.profile),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final items = customItems ?? _defaultItems(context);
    final isDark = AppTokens.isDark(context);
    final cardBg = isDark ? AppTokens.surfaceDark : AppTokens.bg;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(AppTokens.r28),
        border: Border.all(
          color: AppTokens.borderFor(context).withValues(alpha: 0.12),
        ),
        boxShadow: isDark ? AppTokens.shadowMd : AppTokens.shadowSm,
      ),
      padding: const EdgeInsets.all(AppTokens.space24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppCopy.text('uib281961f'),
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
