import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/widgets/find_people/find_people_panel.dart';
import 'package:zap/features/friends/widgets/tiles/friend_tile_components.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

/// Find people (Figma "Find people — start" / "results").
class AddFriendScreen extends ConsumerWidget {
  const AddFriendScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(friendsStateProvider);
    return AppScaffold(
      ambient: AmbientMode.none,
      appBar: AppAppBar(titleText: AppCopy.text('uif955511d')),
      body: ResponsiveContent(
        maxWidth: 840,
        padding: EdgeInsets.zero,
        child: FindPeoplePanel(controller: controller),
      ),
    );
  }
}

/// Desktop (≥840): Find people as a centered dialog over the Friends split.
Future<void> showFindPeopleDialog(
  BuildContext context,
  FriendsFeatureState controller,
) {
  return showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: AppTokens.elevatedSurfaceFor(context),
      insetPadding: const EdgeInsets.all(AppTokens.space24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.r28),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 640),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 20, 0, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 0, 20, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppCopy.text('uif955511d'),
                        style: AppTokens.titleLg.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTokens.textFor(context),
                        ),
                      ),
                    ),
                    FriendIconButton(
                      icon: LucideIcons.x,
                      tooltip:
                          MaterialLocalizations.of(context).closeButtonTooltip,
                      filled: true,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: FindPeoplePanel(
                  controller: controller,
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  shrinkWrap: true,
                  autoFocus: true,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
