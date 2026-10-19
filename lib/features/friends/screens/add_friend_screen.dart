import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/models/friend_discovery_models.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class AddFriendScreen extends ConsumerWidget {
  const AddFriendScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(friendsStateProvider);
    return AppScaffold(
      ambient: AmbientMode.breathe,
      ambientColor: AppTokens.signalPurple,
      appBar: AppAppBar(titleText: AppCopy.text('uif955511d')),
      body: ResponsiveContent(
          maxWidth: 840,
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.space20,
                  AppTokens.space12,
                  AppTokens.space20,
                  AppTokens.space8,
                ),
                child: AppSearchBar(
                  controller: controller.emailController,
                  hint: AppCopy.text('ui6e1e19e9'),
                  onChanged: controller.onSearchQueryChanged,
                ),
              ),
              Expanded(
                child: AppSignalBuilder(() {
                  final results = controller.searchResults;
                  if (controller.isSearching.value && results.isEmpty) {
                    return const Center(child: AppProgressIndicator());
                  }
                  if (results.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppTokens.space24),
                        child: Text(
                          controller.searchMessage.value,
                          textAlign: TextAlign.center,
                          style: AppTokens.bodyMd.copyWith(
                            color: AppTokens.tertiaryTextFor(context),
                          ),
                        ),
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.space20,
                      vertical: AppTokens.space8,
                    ),
                    itemCount: results.length,
                    itemBuilder: (context, index) => _SearchResultTile(
                      result: results[index],
                      onSend: () =>
                          controller.sendSearchResultRequest(results[index]),
                    ),
                  );
                }),
              ),
            ],
          )),
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  const _SearchResultTile({required this.result, required this.onSend});

  final FriendSearchResult result;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final name = result.primaryLabel.trim().isEmpty
        ? 'Zap user'
        : result.primaryLabel.trim();
    final identifier = result.matchingIdentifier;
    final relationshipLabel = switch (result.relationship) {
      FriendRelationshipState.friend => 'Friends',
      FriendRelationshipState.outgoingRequest => 'Request sent',
      FriendRelationshipState.incomingRequest => 'Request received',
      FriendRelationshipState.self => 'You',
      FriendRelationshipState.eligible => 'Add',
    };
    final canSend = result.canSendRequest;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.space8),
      child: AppCard(
        child: Row(
          children: [
            AppAvatar(
              initials: name.characters.first.toUpperCase(),
              size: 40,
            ),
            const SizedBox(width: AppTokens.space16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result.displayName.trim().isEmpty
                        ? name
                        : result.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTokens.titleMd.copyWith(
                      color: AppTokens.textFor(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    identifier,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTokens.bodyMd.copyWith(
                      color: AppTokens.tertiaryTextFor(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTokens.space8),
            AppButton(
              label: relationshipLabel,
              icon: canSend ? LucideIcons.user_plus : null,
              variant: canSend
                  ? AppButtonVariant.primary
                  : AppButtonVariant.secondary,
              compact: true,
              onTap: canSend ? onSend : null,
            ),
          ],
        ),
      ),
    );
  }
}
