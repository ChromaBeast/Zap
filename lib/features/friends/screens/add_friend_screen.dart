import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/theme/app_theme.dart';
import 'package:unishare_app/features/friends/controllers/friends_controller.dart';
import 'package:unishare_app/features/friends/models/friend_discovery_models.dart';
import 'package:unishare_app/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:unishare_app/shared/widgets/surfaces/custom_app_bar.dart';

part 'add_friend_screen_content.dart';

class AddFriendScreen extends GetView<FriendsController> {
  const AddFriendScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qrManager = QRModuleManager.to;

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
