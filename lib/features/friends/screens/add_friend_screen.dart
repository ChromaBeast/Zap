import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/models/friend_discovery_models.dart';
import 'package:zap/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:zap/shared/widgets/surfaces/custom_app_bar.dart';

part 'add_friend_screen_content.dart';

class AddFriendScreen extends ConsumerWidget {
  const AddFriendScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(friendsStateProvider);
    final theme = Theme.of(context);
    final qrManager = ref.watch(qrModuleManagerProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const CustomAppBar(
              title: 'Find People',
              implyLeading: true,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Find People',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Use exact email, username-format handle, or a AppResources invite link.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.62),
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 16),
                          AppSignalBuilder(
                            () => Wrap(
                              spacing: 8,
                              children: [
                                ChoiceChip(
                                  label: const Text('Email'),
                                  selected:
                                      controller.discoveryMode.value == 'email',
                                  onSelected: (_) =>
                                      controller.discoveryMode.value = 'email',
                                ),
                                ChoiceChip(
                                  label: const Text('Username'),
                                  selected: controller.discoveryMode.value ==
                                      'username',
                                  onSelected: (_) => controller
                                      .discoveryMode.value = 'username',
                                ),
                                ChoiceChip(
                                  label: const Text('Invite Link'),
                                  selected:
                                      controller.discoveryMode.value == 'link',
                                  onSelected: (_) =>
                                      controller.discoveryMode.value = 'link',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          AppSignalBuilder(
                            () => TextField(
                              controller: controller.emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.search,
                              onSubmitted: (_) => controller.searchForPerson(),
                              decoration: InputDecoration(
                                hintText: controller.discoveryMode.value ==
                                        'email'
                                    ? 'friend@example.com'
                                    : controller.discoveryMode.value ==
                                            'username'
                                        ? '@username or username@domain.com'
                                        : 'AppResources://person?uid=...&email=...',
                                prefixIcon:
                                    const Icon(Icons.alternate_email_rounded),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          AppSignalBuilder(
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
                    AppSignalBuilder(() {
                      final results = controller.searchResults;
                      if (results.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return Column(
                        children: results
                            .map(
                              (result) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _SearchResultCard(
                                  result: result,
                                  onSendRequest: () => controller
                                      .sendSearchResultRequest(result),
                                  onInvite: controller.sendInvite,
                                  onBlock: result.kind ==
                                              FriendSearchKind.found &&
                                          !result.isSelf &&
                                          (result.userId?.isNotEmpty ?? false)
                                      ? controller.blockSearchResult
                                      : null,
                                  isProcessing: controller.isProcessing.value ||
                                      controller.isInviting.value,
                                ),
                              ),
                            )
                            .toList(growable: false),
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
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.62),
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 16),
                          AppSignalBuilder(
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
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.62),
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
            ),
          ],
        ),
      ),
    );
  }
}
