import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_avatar.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_empty_state.dart';
import 'package:zap/core/widgets/zap_section_header.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/shared/state/app_runtime.dart';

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
        padding: const EdgeInsets.all(ZapTokens.space16),
        children: [
          if (incoming.isNotEmpty) ...[
            ZapSectionHeader(
              title: 'Incoming Requests',
              actionLabel: 'Accept All',
              onAction: controller.acceptAllIncomingRequests,
            ),
            const SizedBox(height: ZapTokens.space8),
            ...incoming.map((req) {
              final name = req.fromDisplayName.isNotEmpty
                  ? req.fromDisplayName
                  : req.fromEmail.split('@').first;
              return Padding(
                padding: const EdgeInsets.only(bottom: ZapTokens.space8),
                child: ZapCard(
                  child: Row(
                    children: [
                      ZapAvatar(initials: name.substring(0, 1), size: 40),
                      const SizedBox(width: ZapTokens.space16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: ZapTokens.titleMd.copyWith(
                                color: ZapTokens.textFor(context),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              req.fromEmail,
                              style: ZapTokens.bodyMd.copyWith(
                                color: ZapTokens.mutedTextFor(context),
                                fontSize: 12,
                              ),
                            ),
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
                          const SizedBox(width: ZapTokens.space4),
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
            const SizedBox(height: ZapTokens.space16),
          ],
          if (outgoing.isNotEmpty) ...[
            const ZapSectionHeader(title: 'Sent Requests'),
            const SizedBox(height: ZapTokens.space8),
            ...outgoing.map((req) {
              final name = req.toEmail.isNotEmpty
                  ? req.toEmail.split('@').first
                  : 'Pending Friend';
              return Padding(
                padding: const EdgeInsets.only(bottom: ZapTokens.space8),
                child: ZapCard(
                  child: Row(
                    children: [
                      ZapAvatar(initials: name.substring(0, 1), size: 40),
                      const SizedBox(width: ZapTokens.space16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: ZapTokens.titleMd.copyWith(
                                color: ZapTokens.textFor(context),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              req.toEmail,
                              style: ZapTokens.bodyMd.copyWith(
                                color: ZapTokens.mutedTextFor(context),
                                fontSize: 12,
                              ),
                            ),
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
