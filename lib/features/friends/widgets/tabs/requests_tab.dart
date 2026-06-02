import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/core/widgets/zap_section_header.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_avatar.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/core/widgets/zap_empty_state.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';

class RequestsTab extends StatelessWidget {
  final FriendsFeatureState controller;

  const RequestsTab({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final incoming = controller.incomingRequests;
      final outgoing = controller.outgoingRequests;

      if (incoming.isEmpty && outgoing.isEmpty) {
        return const ZapEmptyState(
          iconData: LucideIcons.inbox,
          headline: 'No Pending Requests',
          subtext: 'You have no incoming or outgoing friend requests.',
        );
      }

      return ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          if (incoming.isNotEmpty) ...[
            ZapSectionHeader(
              title: 'Incoming Requests',
              actionLabel: 'Accept All',
              onAction: () => controller.acceptAllIncomingRequests(),
            ),
            const SizedBox(height: AppSpacing.sm),
            ...incoming.map((req) {
              final name = req.fromDisplayName.isNotEmpty
                  ? req.fromDisplayName
                  : req.fromEmail.split('@').first;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: ZapCard(
                  child: Row(
                    children: [
                      ZapAvatar(initials: name.substring(0, 1), size: 40),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text(req.fromEmail, style: TextStyle(color: AppColors.getTextSecondary(context), fontSize: 12)),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          ZapButton(
                            label: 'Accept',
                            variant: ZapButtonVariant.primary,
                            compact: true,
                            onTap: () => controller.acceptRequest(req),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          ZapButton(
                            label: 'Decline',
                            variant: ZapButtonVariant.ghost,
                            compact: true,
                            onTap: () => controller.rejectRequest(req),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: AppSpacing.md),
          ],
          if (outgoing.isNotEmpty) ...[
            const ZapSectionHeader(title: 'Sent Requests'),
            const SizedBox(height: AppSpacing.sm),
            ...outgoing.map((req) {
              final name = req.toEmail.isNotEmpty
                  ? req.toEmail.split('@').first
                  : 'Pending Friend';
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: ZapCard(
                  child: Row(
                    children: [
                      ZapAvatar(initials: name.substring(0, 1), size: 40),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text(req.toEmail, style: TextStyle(color: AppColors.getTextSecondary(context), fontSize: 12)),
                          ],
                        ),
                      ),
                      ZapButton(
                        label: 'Cancel',
                        variant: ZapButtonVariant.ghost,
                        compact: true,
                        onTap: () => controller.cancelOutgoingRequest(req),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ],
      );
    });
  }
}
