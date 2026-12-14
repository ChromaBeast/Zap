import 'package:zap/core/theme/app_directional_icons.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/file_selection/models/file_selection_summary.dart';
import 'package:zap/shared/state/zap.dart';

/// Footer shown once files are picked: "3 files · 48 MB" on the left,
/// Choose recipient on the right, separated from content by a hairline.
class StickyBottomBar extends StatelessWidget {
  final RemoteShareWorkflow controller;

  const StickyBottomBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppTokens.elevatedSurfaceFor(context),
          border: Border(
            top: BorderSide(color: AppTokens.subtleBorderFor(context)),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.space16,
              AppTokens.space12,
              AppTokens.space16,
              AppTokens.space12,
            ),
            child: AppSignalBuilder(() => _content(context)),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final summary = summarizeSelectedFiles(controller.selectedFiles);
    final row = Row(
      children: [
        _SelectionTotal(summary: summary, controller: controller),
        const SizedBox(width: AppTokens.space12),
        // Bounded height: the button would otherwise fill the footer's
        // loose vertical constraint inside this Row.
        SizedBox(
          height: 52,
          child: AppButton(
            variant: AppButtonVariant.primary,
            icon: AppDirectionalIcons.arrowRight,
            label: AppCopy.text('uif2d8afbf'),
            onTap: () => controller.showSendTargetPicker(
              pickIfEmpty: false,
              allowChangeFiles: false,
            ),
          ),
        ),
      ],
    );
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: row,
      ),
    );
  }
}

/// "3 files · 48 MB" with Discard under it.
class _SelectionTotal extends StatelessWidget {
  const _SelectionTotal({required this.summary, required this.controller});

  final FileSelectionSummary summary;
  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            summary.totalLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTokens.titleMd.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppTokens.textFor(context),
              fontFeatures: AppTokens.tabularNums,
            ),
          ),
          TextButton(
            onPressed: controller.discardSelectionWithUndo,
            style: TextButton.styleFrom(
              foregroundColor: AppTokens.dangerFor(context),
              padding: EdgeInsets.zero,
              // Looks 36px tall but keeps the padded 48px tap area.
              minimumSize: const Size(48, 36),
              alignment: AlignmentDirectional.centerStart,
            ),
            child: Text(
              AppCopy.text('ui1e706c21'),
              style: AppTokens.bodyMd.copyWith(
                fontSize: 13,
                color: AppTokens.dangerFor(context),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
