import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/models/friend_discovery_models.dart';
import 'package:zap/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:zap/core/widgets/zap_app_bar.dart';
import 'package:zap/core/widgets/zap_chip.dart';
import 'package:zap/core/widgets/zap_search_bar.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/core/widgets/zap_list_tile.dart';
import 'package:zap/core/widgets/zap_avatar.dart';
import 'package:zap/core/widgets/zap_snackbar.dart';
import 'package:zap/core/theme/app_spacing.dart';

class AddFriendScreen extends ConsumerStatefulWidget {
  const AddFriendScreen({super.key});

  @override
  ConsumerState<AddFriendScreen> createState() => _AddFriendScreenState();
}

class _AddFriendScreenState extends ConsumerState<AddFriendScreen> {
  String _mode = 'email'; // 'email', 'username', 'link', 'qr'

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(friendsStateProvider);
    final qrManager = ref.watch(qrModuleManagerProvider);

    return Scaffold(
      appBar: const ZapAppBar(titleText: 'Find People'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Discovery Mode Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ZapChip(label: 'By Email', isSelected: _mode == 'email', onTap: () => _setMode(controller, 'email')),
                    const SizedBox(width: AppSpacing.sm),
                    ZapChip(label: 'By Username', isSelected: _mode == 'username', onTap: () => _setMode(controller, 'username')),
                    const SizedBox(width: AppSpacing.sm),
                    ZapChip(label: 'Invite Link', isSelected: _mode == 'link', onTap: () => _setMode(controller, 'link')),
                    const SizedBox(width: AppSpacing.sm),
                    ZapChip(label: 'QR Code', isSelected: _mode == 'qr', onTap: () => _setMode(controller, 'qr')),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              if (_mode == 'qr') ...[
                // QR Code Mode Layout
                ZapCard(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    children: [
                      if (controller.contactQrPayload != null) ...[
                        Center(
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                            ),
                            child: qrManager.generateQRCode(controller.contactQrPayload!, size: 200),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(controller.contactQrLabel, style: const TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                      ] else
                        const Text('No QR payload found'),
                      const SizedBox(height: AppSpacing.lg),
                      ZapButton(
                        label: 'Scan Friend\'s QR',
                        icon: LucideIcons.scan,
                        onTap: () => controller.scanPersonQr(),
                        fullWidth: true,
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // Search Layout
                ZapSearchBar(
                  controller: controller.emailController,
                  hint: _mode == 'email'
                      ? 'friend@example.com'
                      : _mode == 'username'
                          ? '@username'
                          : 'Zap://person?uid=...',
                  onChanged: (val) {
                    // Trigger search debounce or validation
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                ZapButton(
                  label: _mode == 'link' ? 'Copy Invite Link' : 'Search',
                  icon: _mode == 'link' ? LucideIcons.copy : LucideIcons.search,
                  isLoading: controller.isSearching.value,
                  onTap: () {
                    if (_mode == 'link') {
                      Clipboard.setData(ClipboardData(text: controller.emailController.text));
                      ZapSnackbar.show(context, 'Link copied!', type: ZapSnackbarType.success);
                    } else {
                      controller.searchForPerson();
                    }
                  },
                  fullWidth: true,
                ),
                const SizedBox(height: AppSpacing.lg),
                // Search Results
                AppSignalBuilder(() {
                  final results = controller.searchResults;
                  if (results.isEmpty) return const SizedBox.shrink();
                  return Column(
                    children: results.map((result) {
                      final name = result.primaryLabel;
                      return ZapListTile(
                        leading: ZapAvatar(initials: name.substring(0, 1), size: 40),
                        title: name,
                        subtitle: result.email,
                        trailing: ZapButton(
                          label: result.relationship == FriendRelationshipState.eligible ? 'Add' : 'Requested',
                          variant: ZapButtonVariant.primary,
                          compact: true,
                          onTap: result.canSendRequest ? () => controller.sendSearchResultRequest(result) : null,
                        ),
                      );
                    }).toList(),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _setMode(FriendsFeatureState controller, String mode) {
    setState(() {
      _mode = mode;
    });
    if (mode != 'qr') {
      controller.discoveryMode.value = mode;
    }
  }
}
