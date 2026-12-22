import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/controllers/profile_feature_state.dart';
import 'package:zap/features/profile/widgets/sheets/profile_sheet_scaffold.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

/// Bottom sheet for clearing transfer history. Transfer totals live on the
/// Profile screen only, so this sheet holds just the cleanup control.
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
      child: _ClearHistoryButton(controller: controller),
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
      icon: LucideIcons.trash,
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
