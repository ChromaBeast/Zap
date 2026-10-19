import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/transfers/file_selection/widgets/add_files_zone.dart';
import 'package:zap/features/transfers/file_selection/widgets/category_chips_row.dart';
import 'package:zap/features/transfers/file_selection/widgets/file_selection_composer_summary.dart';
import 'package:zap/features/transfers/file_selection/widgets/selected_files_list.dart';
import 'package:zap/features/transfers/file_selection/widgets/sticky_bottom_bar.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/core/theme/app_tokens.dart';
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
          bottomNavigationBar: StickyBottomBar(controller: controller),
          appBar: AppAppBar(
            titleText: AppCopy.text('ui4dce18e'),
            leading: AppIconButton(
              icon: Icons.arrow_back,
              onTap: () => _closeSelectionScreen(context, controller),
            ),
          ),
          body: ResponsiveContent(
            padding: EdgeInsets.zero,
            child: NestedScrollView(
              headerSliverBuilder: (context, innerScrolled) => [
                SliverToBoxAdapter(
                    child: Column(children: [
                  CategoryChipsRow(controller: controller),
                  AddFilesZone(controller: controller),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.space20,
                    ),
                    child: FileSelectionComposerSummary(controller: controller),
                  ),
                  const SizedBox(height: AppTokens.space8),
                ])),
              ],
              body: SelectedFilesList(controller: controller, expand: false),
            ),
          ),
        ),
      ),
    );
  }
}
