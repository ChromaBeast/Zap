import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/transfers/file_selection/widgets/add_files_zone.dart';
import 'package:zap/features/transfers/file_selection/widgets/category_chips_row.dart';
import 'package:zap/features/transfers/file_selection/widgets/file_selection_composer_summary.dart';
import 'package:zap/features/transfers/file_selection/widgets/folder_scan_indicator.dart';
import 'package:zap/features/transfers/file_selection/widgets/selected_files_list.dart';
import 'package:zap/features/transfers/file_selection/widgets/sticky_bottom_bar.dart';
import 'package:zap/features/transfers/file_selection/widgets/file_selection_side_panel.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/app_shell/widgets/desktop_drop_target.dart';
import 'package:zap/shared/services/system/desktop/desktop_launch_selection.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class FileSelectionScreen extends ConsumerWidget {
  const FileSelectionScreen({super.key});

  Future<void> _closeSelectionScreen(
    BuildContext context,
    RemoteShareWorkflow controller,
  ) async {
    if (controller.selectedFiles.isEmpty) {
      Zap.back();
      return;
    }

    final discard = await Zap.dialog<bool>(
      AppConfirmDialog(
        titleText: AppCopy.text('ui277ef7e2'),
        contentText: AppCopy.text('uifbcf46f0'),
        primaryLabel: AppCopy.text('ui1e706c21'),
        onPrimary: () => Zap.back<bool>(result: true),
        primaryDestructive: true,
        secondaryLabel: AppCopy.text('uid233d38c'),
        onSecondary: () => Zap.back<bool>(result: false),
      ),
    );

    if (discard == true) {
      controller.clearSelectedFiles();
      if (context.mounted) {
        Zap.back();
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(remoteShareWorkflowProvider);
    final wide =
        MediaQuery.sizeOf(context).width >= fileSelectionWideBreakpoint;
    return AppSignalBuilder(
      () => PopScope(
        canPop: controller.selectedFiles.isEmpty,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          _closeSelectionScreen(context, controller);
        },
        child: AppScaffold(
          ambient: AmbientMode.none,
          padding: EdgeInsets.zero,
          // Empty, the drop zone already offers Add files; the footer waits
          // until there is a selection to send.
          bottomNavigationBar: wide || controller.selectedFiles.isEmpty
              ? null
              : StickyBottomBar(controller: controller),
          appBar: AppAppBar(
            title: _HeaderTitle(controller: controller),
            leading: AppIconButton(
              icon: Icons.arrow_back,
              tooltip: AppCopy.text('uic2954bc2'),
              onTap: () => _closeSelectionScreen(context, controller),
            ),
            actions: [
              if (controller.selectedFiles.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: AppTokens.space12),
                  child: AppIconButton(
                    icon: Icons.add,
                    tooltip: AppCopy.text('uidd45c7bb'),
                    onTap: () => controller.pickFiles(),
                  ),
                ),
            ],
          ),
          // The empty zone reads "drop files here" on desktop, so the whole
          // screen accepts OS drops and adds them to the selection.
          body: DesktopDropTarget(
            onPaths: (paths) => _addDroppedPaths(controller, paths),
            label: AppCopy.text('uiDropToAddFiles'),
            child: _layout(
              wide: wide,
              controller: controller,
              list: NestedScrollView(
                headerSliverBuilder: (context, innerScrolled) => [
                  SliverToBoxAdapter(
                      child: Column(children: [
                    if (controller.selectedFiles.isEmpty)
                      AddFilesZone(controller: controller)
                    else if (!wide)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppTokens.space16,
                          AppTokens.space8,
                          AppTokens.space16,
                          0,
                        ),
                        child: FileSelectionComposerSummary(
                            controller: controller),
                      ),
                    FolderScanIndicator(controller: controller),
                    CategoryChipsRow(controller: controller),
                  ])),
                ],
                body: SelectedFilesList(controller: controller, expand: false),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _addDroppedPaths(
    RemoteShareWorkflow controller, List<String> paths) async {
  final selection = await DesktopLaunchSelection.fromPaths(paths);
  if (selection.unreadable.isNotEmpty) {
    AppToast.info(AppCopy.text('ui71ab25f5'));
  }
  if (selection.files.isNotEmpty) controller.addSelectedFiles(selection.files);
}

Widget _layout({
  required bool wide,
  required RemoteShareWorkflow controller,
  required Widget list,
}) {
  if (!wide) return ResponsiveContent(padding: EdgeInsets.zero, child: list);
  return Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(left: AppTokens.space24),
          child: list,
        ),
      ),
      const SizedBox(width: AppTokens.space16),
      FileSelectionSidePanel(controller: controller),
    ],
  );
}

class _HeaderTitle extends StatelessWidget {
  const _HeaderTitle({required this.controller});

  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    final summary = summarizeSelectedFiles(controller.selectedFiles);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppCopy.text('ui4dce18e'),
          style: AppTokens.titleLg.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppTokens.textFor(context),
          ),
        ),
        Text(
          fileSelectionStageLabel(summary),
          style: AppTokens.bodyMd.copyWith(
            fontSize: 13,
            color: AppTokens.mutedTextFor(context),
          ),
        ),
      ],
    );
  }
}
