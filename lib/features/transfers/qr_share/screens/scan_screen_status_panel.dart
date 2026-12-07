part of 'scan_screen.dart';

class _ScanStatusPanel extends StatelessWidget {
  const _ScanStatusPanel({
    required this.success,
    required this.detectedName,
    required this.errorMessage,
    required this.clearError,
    required this.showManualEntrySheet,
  });

  final bool success;
  final String? detectedName;
  final String? errorMessage;
  final void Function() clearError;
  final void Function() showManualEntrySheet;

  @override
  Widget build(BuildContext context) {
    final detectedName = this.detectedName;
    final errorMessage = this.errorMessage;
    return Container(
      padding: const EdgeInsets.all(AppTokens.space16),
      decoration: BoxDecoration(
        color: AppTokens.elevatedSurfaceFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r20),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (success) ...[
            AppStatusBadge(
              status: AppStatus.success,
              label: AppCopy.text(
                  'ui69e2109a', [(detectedName ?? "Device").toString()]),
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              AppCopy.text('ui21350d43'),
              style: AppTokens.bodyMd
                  .copyWith(color: AppTokens.mutedTextFor(context)),
            ),
          ] else if (errorMessage != null) ...[
            AppStatusBadge(
              status: AppStatus.error,
              label: errorMessage,
            ),
            const SizedBox(height: AppTokens.space16),
            _ScanErrorActions(
              clearError: clearError,
              showManualEntrySheet: showManualEntrySheet,
            ),
          ] else ...[
            Row(
              children: [
                AppProgressIndicator(
                  size: 16,
                  strokeWidth: 2,
                  color: AppTokens.accentFor(context),
                ),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: Text(
                    AppCopy.text('uicba1427f'),
                    style: AppTokens.bodyMd.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTokens.textFor(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space12),
            AppButton(
              label: AppCopy.text('ui14f08730'),
              icon: LucideIcons.keyboard,
              variant: AppButtonVariant.secondary,
              fullWidth: true,
              onTap: showManualEntrySheet,
            ),
          ],
        ],
      ),
    );
  }
}

class _ScanErrorActions extends StatelessWidget {
  const _ScanErrorActions({
    required this.clearError,
    required this.showManualEntrySheet,
  });

  final void Function() clearError;
  final void Function() showManualEntrySheet;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: AppButton(
            label: AppCopy.text('ui213e90fa'),
            variant: AppButtonVariant.ghost,
            onTap: clearError,
          ),
        ),
        const SizedBox(width: AppTokens.space12),
        Expanded(
          child: AppButton(
            label: AppCopy.text('ui912a6556'),
            variant: AppButtonVariant.secondary,
            onTap: showManualEntrySheet,
          ),
        ),
      ],
    );
  }
}
