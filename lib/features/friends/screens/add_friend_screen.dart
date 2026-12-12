import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/models/friend_discovery_models.dart';
import 'package:zap/features/friends/models/person_link.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/features/friends/widgets/find_people/find_people_panel.dart';
import 'package:zap/features/friends/widgets/tiles/friend_tile_components.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

/// Find people (Figma "Find people — start" / "results").
///
/// Opened from a scanned person code, it searches for that person and asks
/// "Add {name}?" before any request is sent.
class AddFriendScreen extends ConsumerStatefulWidget {
  const AddFriendScreen({super.key});

  @override
  ConsumerState<AddFriendScreen> createState() => _AddFriendScreenState();
}

class _AddFriendScreenState extends ConsumerState<AddFriendScreen> {
  PersonLink? _link;

  @override
  void initState() {
    super.initState();
    final args = Zap.arguments;
    if (args is PersonLink && args.take()) {
      _link = args;
      WidgetsBinding.instance.addPostFrameCallback((_) => _resolveLink(args));
    }
  }

  void _resolveLink(PersonLink link) {
    if (!mounted) return;
    final controller = ref.read(friendsStateProvider);
    final query = link.searchQuery;
    if (query == null) {
      controller.searchMessage.value = AppCopy.text('uiAddFriendCodeOnlyId');
      return;
    }
    controller.emailController.text = query;
    controller.searchForPerson(query: query);
  }

  Future<bool> _confirm(FriendSearchResult result) =>
      confirmAddPerson(context, result, expectedUid: _link?.uid);

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(friendsStateProvider);
    return AppScaffold(
      ambient: AmbientMode.none,
      appBar: AppAppBar(
          contentMaxWidth: 840, titleText: AppCopy.text('uif955511d')),
      body: ResponsiveContent(
        maxWidth: 840,
        padding: EdgeInsets.zero,
        child: FindPeoplePanel(
          controller: controller,
          confirmSend: _link == null ? null : _confirm,
        ),
      ),
    );
  }
}

/// Asks "Add {name}?" for a person found through a scanned code. Refuses when
/// the match's uid differs from the uid the code claimed.
Future<bool> confirmAddPerson(
  BuildContext context,
  FriendSearchResult result, {
  String? expectedUid,
}) async {
  final matched = result.userId;
  if (expectedUid != null && matched != null && matched != expectedUid) {
    AppToast.error(AppCopy.text('uiAddFriendScanMismatch'));
    return false;
  }
  final name = result.primaryLabel.trim().isEmpty
      ? AppCopy.text('uiZapUser')
      : result.primaryLabel.trim();
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AppConfirmDialog(
      titleText: AppCopy.text('uiAddPersonTitle', [name]),
      contentText: AppCopy.text('uiAddPersonBody'),
      primaryLabel: AppCopy.text('uiSendRequest'),
      onPrimary: () => Navigator.of(dialogContext).pop(true),
      secondaryLabel: MaterialLocalizations.of(dialogContext).cancelButtonLabel,
      onSecondary: () => Navigator.of(dialogContext).pop(false),
    ),
  );
  return ok ?? false;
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
