import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/controllers/profile_feature_state.dart';
import 'package:zap/features/profile/widgets/sheets/profile_sheet_scaffold.dart';

/// Bottom sheet showing data & storage statistics with a clear-history option.
class DataStorageSheet extends StatelessWidget {
  const DataStorageSheet({super.key});

  static void show() {
    Zap.bottomSheet(
      const DataStorageSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Zap.find<ProfileFeatureState>();

    return ProfileSheetScaffold(
      title: AppCopy.text('ui87c520ea'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSignalBuilder(() {
            final totalFiles = controller.totalFiles.value;
            final totalBytesSent = controller.totalBytesSent.value;
            final totalBytesReceived = controller.totalBytesReceived.value;
            final totalBytes = totalBytesSent + totalBytesReceived;

            return _StatsGrid(
              totalFiles: totalFiles,
              totalBytesSent: totalBytesSent,
              totalBytesReceived: totalBytesReceived,
              totalBytes: totalBytes,
            );
          }),
          const SizedBox(height: 28),
          _ClearHistoryButton(controller: controller),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({
    required this.totalFiles,
    required this.totalBytesSent,
    required this.totalBytesReceived,
    required this.totalBytes,
  });

  final int totalFiles;
  final int totalBytesSent;
  final int totalBytesReceived;
  final int totalBytes;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _StatRow(
          icon: Icons.swap_horiz,
          label: AppCopy.text('ui2f9e56fd'),
          value: '$totalFiles files',
        ),
        const SizedBox(height: 8),
        _StatRow(
          icon: Icons.upload_outlined,
          label: AppCopy.text('ui8ff341c9'),
          value: FileSizeFormatter.format(totalBytesSent),
        ),
        const SizedBox(height: 8),
        _StatRow(
          icon: Icons.download_outlined,
          label: AppCopy.text('ui1ebf690'),
          value: FileSizeFormatter.format(totalBytesReceived),
        ),
        const SizedBox(height: 8),
        _StatRow(
          icon: Icons.storage_outlined,
          label: AppCopy.text('uife7aeb98'),
          value: FileSizeFormatter.format(totalBytes),
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _StatRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r16),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      child: Row(
        children: [
          AppSettingsIconTile(icon: icon),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: AppTokens.titleMd.copyWith(
                fontWeight: FontWeight.w400,
                color: AppTokens.mutedTextFor(context),
              ),
            ),
          ),
          Text(
            value,
            style: AppTokens.titleMd.copyWith(
              color: AppTokens.textFor(context),
              fontFeatures: AppTokens.tabularNums,
            ),
          ),
        ],
      ),
    );
  }
}

class _ClearHistoryButton extends StatelessWidget {
  final ProfileFeatureState controller;
  const _ClearHistoryButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AppButton(
      key: const ValueKey('clearTransferHistoryButton'),
      onTap: () => _confirm(context, controller),
      icon: Icons.delete_sweep_outlined,
      label: AppCopy.text('uie54b24e9'),
      variant: AppButtonVariant.destructive,
      fullWidth: true,
    );
  }

  void _confirm(BuildContext context, ProfileFeatureState controller) {
    Zap.dialog(
      AppConfirmDialog(
        titleText: AppCopy.text('ui10a76e23'),
        contentText: AppCopy.text('ui6cd71667'),
        secondaryLabel: AppCopy.text('ui35afca3b'),
        onSecondary: () => Zap.back(),
        primaryLabel: AppCopy.text('ui4a57fc2'),
        primaryDestructive: true,
        onPrimary: () async {
          Zap.back();
          Zap.back();
          await controller.clearHistory();
          AppToast.success(AppCopy.text('uif77ba266'));
        },
      ),
    );
  }
}
