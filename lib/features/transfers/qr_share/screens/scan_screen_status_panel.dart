part of 'scan_screen.dart';

extension _ScanScreenStatusPanel on _ScanScreenState {
  Widget _buildStatusPanel() {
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
          if (_success) ...[
            AppStatusBadge(
              status: AppStatus.success,
              label: AppCopy.text(
                  'ui69e2109a', [(_detectedName ?? "Device").toString()]),
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              AppCopy.text('ui21350d43'),
              style: AppTokens.bodyMd
                  .copyWith(color: AppTokens.mutedTextFor(context)),
            ),
          ] else if (_errorMessage != null) ...[
            AppStatusBadge(
              status: AppStatus.error,
              label: _errorMessage!,
            ),
            const SizedBox(height: AppTokens.space16),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: AppCopy.text('ui213e90fa'),
                    variant: AppButtonVariant.ghost,
                    onTap: _clearError,
                  ),
                ),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: AppButton(
                    label: AppCopy.text('ui912a6556'),
                    variant: AppButtonVariant.secondary,
                    onTap: _showManualEntrySheet,
                  ),
                ),
              ],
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
              onTap: _showManualEntrySheet,
            ),
          ],
        ],
      ),
    );
  }
}
