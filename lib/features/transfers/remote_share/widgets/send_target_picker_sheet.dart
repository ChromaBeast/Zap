import 'package:zap/l10n/app_copy.dart';
import 'package:zap/features/transfers/file_selection/models/file_selection_summary.dart';
import 'package:zap/shared/models/transfer_limits.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_card.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/transfers/shared/widgets/sections/saved_device_removal.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_targets.dart';
import 'package:zap/shared/widgets/surfaces/bottom_sheet_drag_handle.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/features/transfers/shared/widgets/sections/transfer_mode_selector.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_empty_card.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_section.dart';
import 'package:zap/features/transfers/shared/widgets/sections/offline_devices_fold.dart';

part 'send_target_picker_sheet_tiles.dart';
part 'send_target_picker_sheet_target_tiles.dart';
part 'send_target_picker_sheet_sections.dart';

/// Width at which the recipient sheet becomes a centered dialog.
const double _dialogBreakpoint = 840;

Future<void> showSendTargetPickerSheet(
  RemoteShareWorkflow controller, {
  required bool allowChangeFiles,
}) {
  final context = Zap.context;
  final wide =
      context != null && MediaQuery.sizeOf(context).width >= _dialogBreakpoint;
  final body = _SendTargetPickerBody(
    controller: controller,
    allowChangeFiles: allowChangeFiles,
    dialog: wide,
  );
  if (wide) {
    return Zap.dialog<void>(
      Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.all(AppTokens.space24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: body,
        ),
      ),
    );
  }
  return Zap.bottomSheet(body, isScrollControlled: true);
}

class _SendTargetPickerBody extends StatelessWidget {
  const _SendTargetPickerBody({
    required this.controller,
    required this.allowChangeFiles,
    required this.dialog,
  });

  final RemoteShareWorkflow controller;
  final bool allowChangeFiles;
  final bool dialog;

  @override
  Widget build(BuildContext context) {
    final discovery = Zap.find<OfflineNearbyService>();
    final radius = dialog
        ? BorderRadius.circular(AppTokens.r28)
        : const BorderRadius.vertical(top: Radius.circular(AppTokens.r28));
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Container(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.85),
          decoration: BoxDecoration(
            color: AppTokens.elevatedSurfaceFor(context),
            borderRadius: radius,
          ),
          padding: EdgeInsets.fromLTRB(
              AppTokens.space16,
              dialog ? AppTokens.space20 : 10,
              AppTokens.space16,
              AppTokens.space16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: CustomScrollView(
                  shrinkWrap: true,
                  slivers: [
                    SliverToBoxAdapter(
                      child: _PickerHeader(
                        controller: controller,
                        showHandle: !dialog,
                        onRetryDiscovery: discovery.startWatchingNearby,
                      ),
                    ),
                    _PickerTargets(
                        controller: controller, discovery: discovery),
                  ],
                ),
              ),
              if (allowChangeFiles) ...[
                const SizedBox(height: AppTokens.space12),
                _PickerFooter(controller: controller),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

List<T> _filterByQuery<T>(
  List<T> source, {
  required String query,
  required String Function(T item) titleFor,
}) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return source;
  return source
      .where((item) => titleFor(item).toLowerCase().contains(q))
      .toList(growable: false);
}

Future<void> _sendToPickedTarget(
  RemoteShareWorkflow controller,
  Future<void> Function() send,
) async {
  Zap.back();
  if (controller.selectedFiles.isEmpty) {
    final picked = await controller.pickFilesForSend(
      replaceSelection: true,
      allowRecentSuggestions: false,
    );
    if (!picked || controller.selectedFiles.isEmpty) return;
  }
  await send();
}
