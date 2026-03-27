import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/sharing/qr/qr_module_manager.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/widgets/surfaces/custom_app_bar.dart';
import 'package:unishare_app/features/friends/controllers/friends_controller.dart';
import 'package:unishare_app/features/friends/models/friend_discovery_models.dart';

class AddFriendScreen extends GetView<FriendsController> {
  const AddFriendScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qrManager = QRModuleManager.to;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: const CustomAppBar(
        title: 'Find People',
        implyLeading: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Find by Email',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Search by exact email. Hidden profiles will not appear here.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.62),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller.emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => controller.searchForPerson(),
                    decoration: InputDecoration(
                      hintText: 'friend@example.com',
                      prefixIcon: const Icon(Icons.email_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Obx(
                    () => FilledButton.icon(
                      onPressed: controller.isSearching.value
                          ? null
                          : controller.searchForPerson,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(double.infinity, 52),
                        backgroundColor: AppTheme.primaryColor,
                      ),
                      icon: controller.isSearching.value
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.search_rounded),
                      label: Text(
                        controller.isSearching.value
                            ? 'Searching...'
                            : 'Find Person',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Obx(() {
              final result = controller.searchResult.value;
              if (result == null) {
                return const SizedBox.shrink();
              }
              return _SearchResultCard(
                result: result,
                onSendRequest: controller.sendSearchResultRequest,
                onInvite: controller.sendInvite,
                onBlock: result.kind == FriendSearchKind.found &&
                        !result.isSelf &&
                        (result.userId?.isNotEmpty ?? false)
                    ? controller.blockSearchResult
                    : null,
                isProcessing: controller.isProcessing.value ||
                    controller.isInviting.value,
              );
            }),
            const SizedBox(height: 18),
            _SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add by QR Code',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Scan a contact QR for a direct add flow, or let someone scan yours.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.62),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Obx(
                    () => OutlinedButton.icon(
                      onPressed: controller.isProcessing.value
                          ? null
                          : controller.scanPersonQr,
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                      label: const Text('Scan Contact QR'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (controller.contactQrPayload == null)
                    Text(
                      'Add an email to your account to generate a contact QR.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.62),
                      ),
                    )
                  else ...[
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: theme.scaffoldBackgroundColor,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: qrManager.generateQRCode(
                          controller.contactQrPayload!,
                          size: 180,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      controller.contactQrLabel,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({
    required this.result,
    required this.onSendRequest,
    required this.onInvite,
    required this.onBlock,
    required this.isProcessing,
  });

  final FriendSearchResult result;
  final VoidCallback onSendRequest;
  final VoidCallback onInvite;
  final VoidCallback? onBlock;
  final bool isProcessing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = _statusText(result);
    final subtitleColor = theme.colorScheme.onSurface.withValues(alpha: 0.62);
    final initial = result.primaryLabel.isNotEmpty
        ? result.primaryLabel[0].toUpperCase()
        : 'U';

    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            result.kind == FriendSearchKind.invite ? 'Invite' : 'Search Result',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.primaryLabel,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (result.displayName.trim().isNotEmpty &&
                        result.displayName.trim().toLowerCase() !=
                            result.email.trim().toLowerCase()) ...[
                      const SizedBox(height: 4),
                      Text(
                        result.email,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: subtitleColor,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      status,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: subtitleColor,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (result.kind == FriendSearchKind.invite)
            FilledButton.icon(
              onPressed: isProcessing ? null : onInvite,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text('Share Invite'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: AppTheme.primaryColor,
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: isProcessing || !result.canSendRequest
                        ? null
                        : onSendRequest,
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: const Text('Send Request'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 50),
                      backgroundColor: AppTheme.primaryColor,
                    ),
                  ),
                ),
                if (onBlock != null) ...[
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: isProcessing ? null : onBlock,
                    icon: const Icon(Icons.block_rounded),
                    label: const Text('Block'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 50),
                      foregroundColor: AppTheme.errorColor,
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }

  String _statusText(FriendSearchResult result) {
    if (result.kind == FriendSearchKind.invite) {
      return 'No UniShare account was found for this email yet. You can send an invite instead.';
    }

    switch (result.relationship) {
      case FriendRelationshipState.self:
        return 'This is your account.';
      case FriendRelationshipState.friend:
        return 'You are already connected.';
      case FriendRelationshipState.outgoingRequest:
        return 'You already sent a friend request.';
      case FriendRelationshipState.incomingRequest:
        return 'This person already sent you a request. Check the Requests tab.';
      case FriendRelationshipState.eligible:
        if (!result.acceptsInvites) {
          return 'This person is not accepting new requests right now.';
        }
        return 'Ready to add. They are discoverable by exact email.';
    }
  }
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.dividerColor.withValues(alpha: 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}
