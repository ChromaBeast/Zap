import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/models/friend_discovery_models.dart';
import 'package:zap/features/friends/models/friend_request_model.dart';
import 'package:zap/features/friends/widgets/tiles/outgoing_request_tile.dart';
import 'package:zap/features/friends/widgets/tiles/friend_tile_components.dart';
import 'package:zap/shared/state/zap.dart';

/// Search field + results used by the Find people screen and dialog. Before
/// a search returns results it lists the requests already sent.
class FindPeoplePanel extends StatelessWidget {
  const FindPeoplePanel({
    super.key,
    required this.controller,
    this.padding = const EdgeInsets.symmetric(horizontal: AppTokens.space16),
    this.shrinkWrap = false,
    this.autoFocus = false,
    this.confirmSend,
  });

  final FriendsFeatureState controller;
  final EdgeInsets padding;

  /// Dialog mode: size to content instead of filling the screen.
  final bool shrinkWrap;
  final bool autoFocus;

  /// When set, a request is only sent after this returns true.
  final Future<bool> Function(FriendSearchResult result)? confirmSend;

  @override
  Widget build(BuildContext context) {
    final results = AppSignalBuilder(() {
      final results = controller.searchResults;
      if (controller.isSearching.value && results.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(AppTokens.space32),
          child: Center(child: AppProgressIndicator()),
        );
      }
      if (results.isEmpty) {
        final message = controller.searchMessage.value;
        final sent = controller.outgoingRequests;
        if (sent.isEmpty) return _StartState(message: message);
        return _SentRequests(
          controller: controller,
          requests: sent,
          message: message,
          padding: padding,
          shrinkWrap: shrinkWrap,
        );
      }
      return ListView.separated(
        shrinkWrap: shrinkWrap,
        padding: padding.copyWith(top: 0, bottom: AppTokens.space16),
        itemCount: results.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppTokens.space8),
        itemBuilder: (context, index) {
          final result = results[index];
          return FindPeopleResultTile(
            result: result,
            onSend: () async {
              final confirm = confirmSend;
              if (confirm != null && !await confirm(result)) return;
              await controller.sendSearchResultRequest(result);
            },
          );
        },
      );
    });

    return Column(
      mainAxisSize: shrinkWrap ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: padding.copyWith(top: AppTokens.space8, bottom: 12),
          child: AppSearchBar(
            controller: controller.emailController,
            hint: AppCopy.text('ui6e1e19e9'),
            onChanged: controller.onSearchQueryChanged,
            autoFocus: autoFocus,
          ),
        ),
        if (shrinkWrap) Flexible(child: results) else Expanded(child: results),
      ],
    );
  }
}

/// Requests this person sent and nobody answered yet, with cancel, shown
/// where they were made until a search returns results.
class _SentRequests extends StatelessWidget {
  const _SentRequests({
    required this.controller,
    required this.requests,
    required this.message,
    required this.padding,
    required this.shrinkWrap,
  });

  final FriendsFeatureState controller;
  final List<FriendRequest> requests;
  final String message;
  final EdgeInsets padding;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: shrinkWrap,
      padding: padding.copyWith(top: 0, bottom: AppTokens.space16),
      children: [
        FriendSectionLabel(
          text: '${AppCopy.text('uie28dfb9f')} · ${requests.length}',
        ),
        FriendGroupCard(
          children: [
            for (final request in requests)
              OutgoingRequestTile(
                request: request,
                onCancel: () => controller.cancelOutgoingRequest(request),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppTokens.space24),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: AppTokens.body.copyWith(
              fontSize: 15,
              color: AppTokens.mutedTextFor(context),
            ),
          ),
        ),
      ],
    );
  }
}

class _StartState extends StatelessWidget {
  const _StartState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FriendEmptyIcon(icon: LucideIcons.search),
            const SizedBox(height: AppTokens.space16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTokens.body.copyWith(
                fontSize: 15,
                color: AppTokens.mutedTextFor(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Result row: Add (primary) when eligible, otherwise a relationship pill.
class FindPeopleResultTile extends StatelessWidget {
  const FindPeopleResultTile({
    super.key,
    required this.result,
    required this.onSend,
  });

  final FriendSearchResult result;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final name = result.primaryLabel.trim().isEmpty
        ? AppCopy.text('uiZapUser')
        : result.primaryLabel.trim();
    final title = result.displayName.trim().isEmpty ? name : result.displayName;
    final (String label, FriendPillTone tone) = switch (result.relationship) {
      FriendRelationshipState.friend => (
          AppCopy.text('ui63cc7b7a'),
          FriendPillTone.friend
        ),
      FriendRelationshipState.outgoingRequest => (
          AppCopy.text('uiFriendRequestSent'),
          FriendPillTone.neutral
        ),
      FriendRelationshipState.incomingRequest => (
          AppCopy.text('uiFriendRequestReceived'),
          FriendPillTone.accent
        ),
      FriendRelationshipState.self => (
          AppCopy.text('uiYou'),
          FriendPillTone.neutral
        ),
      FriendRelationshipState.eligible => (
          AppCopy.text('uiAdd'),
          FriendPillTone.accent
        ),
    };

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r20),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      child: Row(
        children: [
          FriendAvatar(label: name),
          const SizedBox(width: 12),
          Expanded(
            child: FriendTileText(
              title: title,
              subtitle: result.matchingIdentifier,
            ),
          ),
          const SizedBox(width: AppTokens.space8),
          if (result.canSendRequest)
            AppButton(
              label: label,
              icon: LucideIcons.user_plus,
              compact: true,
              onTap: onSend,
            )
          else
            FriendStatusPill(label: label, tone: tone),
        ],
      ),
    );
  }
}
