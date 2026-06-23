import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/models/friend_discovery_models.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';

class AddFriendScreen extends ConsumerStatefulWidget {
  const AddFriendScreen({super.key});

  @override
  ConsumerState<AddFriendScreen> createState() => _AddFriendScreenState();
}

class _AddFriendScreenState extends ConsumerState<AddFriendScreen> {
  String _activeTab = 'search'; // 'search', 'qr', 'invite'

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(friendsStateProvider);

    return ZapScaffold(
      ambient: AmbientMode.breathe,
      ambientColor: ZapTokens.signalPurple,
      appBar: const ZapAppBar(titleText: 'Find People'),
      body: Column(
        children: [
          _buildModeChipsRow(),
          const SizedBox(height: ZapTokens.space16),
          Expanded(
            child: AnimatedSwitcher(
              duration: ZapMotion.normal,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.95, end: 1.0).animate(animation),
                    child: child,
                  ),
                );
              },
              child: _buildActiveView(controller),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeChipsRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space20),
      child: Row(
        children: [
          ZapChip(
            label: 'Search',
            isSelected: _activeTab == 'search',
            onTap: () => setState(() => _activeTab = 'search'),
          ),
          const SizedBox(width: ZapTokens.space8),
          ZapChip(
            label: 'QR Code',
            isSelected: _activeTab == 'qr',
            onTap: () => setState(() => _activeTab = 'qr'),
          ),
          const SizedBox(width: ZapTokens.space8),
          ZapChip(
            label: 'Invite Link',
            isSelected: _activeTab == 'invite',
            onTap: () => setState(() => _activeTab = 'invite'),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveView(FriendsFeatureState controller) {
    switch (_activeTab) {
      case 'qr':
        return _buildQrView(controller);
      case 'invite':
        return _buildInviteView(controller);
      case 'search':
      default:
        return _buildSearchView(controller);
    }
  }

  Widget _buildSearchView(FriendsFeatureState controller) {
    return AppSignalBuilder(() {
      final results = controller.searchResults;
      return Column(
        key: const ValueKey('searchView'),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space20, vertical: ZapTokens.space8),
            child: ZapSearchBar(
              controller: controller.emailController,
              hint: 'friend@example.com or @username',
              onChanged: (_) {},
            ),
          ),
          const SizedBox(height: ZapTokens.space8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space20),
            child: ZapButton(
              label: 'Search',
              icon: LucideIcons.search,
              isLoading: controller.isSearching.value,
              fullWidth: true,
              onTap: controller.searchForPerson,
            ),
          ),
          const SizedBox(height: ZapTokens.space16),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space20),
              itemCount: results.length,
              itemBuilder: (context, index) {
                final result = results[index];
                final name = result.primaryLabel;
                final eligible = result.relationship == FriendRelationshipState.eligible;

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
                                style: ZapTokens.titleMd.copyWith(color: ZapTokens.textFor(context)),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                result.email,
                                style: ZapTokens.bodyMd.copyWith(color: ZapTokens.tertiaryTextFor(context)),
                              ),
                            ],
                          ),
                        ),
                        ZapButton(
                          label: eligible ? 'Add' : 'Pending',
                          variant: eligible ? ZapButtonVariant.primary : ZapButtonVariant.secondary,
                          compact: true,
                          onTap: result.canSendRequest ? () => controller.sendSearchResultRequest(result) : null,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildQrView(FriendsFeatureState controller) {
    final payload = controller.contactQrPayload ?? 'Zap://person?uid=unknown';
    return Center(
      key: const ValueKey('qrView'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(ZapTokens.space24),
        child: Column(
          children: [
            ZapQRDisplay(data: payload, size: 220),
            const SizedBox(height: ZapTokens.space24),
            ZapButton(
              label: 'Scan Their QR',
              variant: ZapButtonVariant.secondary,
              icon: LucideIcons.scan,
              onTap: controller.scanPersonQr,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInviteView(FriendsFeatureState controller) {
    final payload = controller.contactQrPayload ?? 'unknown';
    final inviteLink = 'Zap://person?uid=$payload';

    return Center(
      key: const ValueKey('inviteView'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(ZapTokens.space24),
        child: ZapCard(
          glow: ZapTokens.signalPurple,
          child: Column(
            children: [
              Text(
                'Share Invite Link',
                style: ZapTokens.titleLg.copyWith(color: ZapTokens.textFor(context)),
              ),
              const SizedBox(height: ZapTokens.space12),
              ZapTextField(
                label: 'Your Invite Link',
                controller: TextEditingController(text: inviteLink),
                readOnly: true,
                suffixIcon: IconButton(
                  icon: const Icon(LucideIcons.copy),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: inviteLink));
                    AppToast.success('Invite link copied');
                  },
                ),
              ),
              const SizedBox(height: ZapTokens.space20),
              ZapButton(
                label: 'Share Link',
                variant: ZapButtonVariant.primary,
                fullWidth: true,
                onTap: () {
                  Clipboard.setData(ClipboardData(text: inviteLink));
                  AppToast.success('Invite link copied');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
