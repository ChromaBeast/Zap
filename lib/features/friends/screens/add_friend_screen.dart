import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_app_bar.dart';
import 'package:zap/core/widgets/zap_avatar.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_chip.dart';
import 'package:zap/core/widgets/zap_list_tile.dart';
import 'package:zap/core/widgets/zap_qr_display.dart';
import 'package:zap/core/widgets/zap_scaffold.dart';
import 'package:zap/core/widgets/zap_search_bar.dart';
import 'package:zap/core/widgets/zap_snackbar.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/models/friend_discovery_models.dart';
import 'package:zap/shared/state/app_runtime.dart';

class AddFriendScreen extends ConsumerStatefulWidget {
  const AddFriendScreen({super.key});

  @override
  ConsumerState<AddFriendScreen> createState() => _AddFriendScreenState();
}

class _AddFriendScreenState extends ConsumerState<AddFriendScreen> {
  String _mode = 'email';

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(friendsStateProvider);

    return ZapScaffold(
      ambient: AmbientMode.breathe,
      padding: EdgeInsets.zero,
      appBar: const ZapAppBar(titleText: 'Find People'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(ZapTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ZapChip(
                    label: 'By Email',
                    isSelected: _mode == 'email',
                    onTap: () => _setMode(controller, 'email'),
                  ),
                  const SizedBox(width: ZapTokens.space8),
                  ZapChip(
                    label: 'By Username',
                    isSelected: _mode == 'username',
                    onTap: () => _setMode(controller, 'username'),
                  ),
                  const SizedBox(width: ZapTokens.space8),
                  ZapChip(
                    label: 'Invite Link',
                    isSelected: _mode == 'link',
                    onTap: () => _setMode(controller, 'link'),
                  ),
                  const SizedBox(width: ZapTokens.space8),
                  ZapChip(
                    label: 'QR Code',
                    isSelected: _mode == 'qr',
                    onTap: () => _setMode(controller, 'qr'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: ZapTokens.space24),
            if (_mode == 'qr')
              ZapCard(
                padding: const EdgeInsets.all(ZapTokens.space24),
                child: Column(
                  children: [
                    if (controller.contactQrPayload != null) ...[
                      ZapQRDisplay(
                        data: controller.contactQrPayload!,
                        size: 200,
                      ),
                      const SizedBox(height: ZapTokens.space16),
                      Text(
                        controller.contactQrLabel,
                        style: ZapTokens.titleMd.copyWith(
                          color: ZapTokens.textFor(context),
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ] else
                      Text(
                        'No QR payload found',
                        style: ZapTokens.bodyMd.copyWith(
                          color: ZapTokens.mutedTextFor(context),
                        ),
                      ),
                    const SizedBox(height: ZapTokens.space24),
                    ZapButton(
                      label: 'Scan Friend\'s QR',
                      icon: LucideIcons.scan,
                      onTap: controller.scanPersonQr,
                      fullWidth: true,
                    ),
                  ],
                ),
              )
            else ...[
              ZapSearchBar(
                controller: controller.emailController,
                hint: _mode == 'email'
                    ? 'friend@example.com'
                    : _mode == 'username'
                        ? '@username'
                        : 'Zap://person?uid=...',
                onChanged: (_) {},
              ),
              const SizedBox(height: ZapTokens.space16),
              ZapButton(
                label: _mode == 'link' ? 'Copy Invite Link' : 'Search',
                icon: _mode == 'link' ? LucideIcons.copy : LucideIcons.search,
                isLoading: controller.isSearching.value,
                onTap: () {
                  if (_mode == 'link') {
                    Clipboard.setData(
                      ClipboardData(text: controller.emailController.text),
                    );
                    ZapSnackbar.show(
                      context,
                      'Link copied!',
                      type: ZapSnackbarType.success,
                    );
                  } else {
                    controller.searchForPerson();
                  }
                },
                fullWidth: true,
              ),
              const SizedBox(height: ZapTokens.space24),
              AppSignalBuilder(() {
                final results = controller.searchResults;
                if (results.isEmpty) return const SizedBox.shrink();
                return Column(
                  children: results.map((result) {
                    final name = result.primaryLabel;
                    return ZapListTile(
                      leading: ZapAvatar(
                        initials: name.substring(0, 1),
                        size: 40,
                      ),
                      title: name,
                      subtitle: result.email,
                      trailing: ZapButton(
                        label: result.relationship ==
                                FriendRelationshipState.eligible
                            ? 'Add'
                            : 'Requested',
                        variant: ZapButtonVariant.primary,
                        compact: true,
                        onTap: result.canSendRequest
                            ? () => controller.sendSearchResultRequest(result)
                            : null,
                      ),
                    );
                  }).toList(),
                );
              }),
            ],
          ],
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
