part of 'scan_screen.dart';

extension _ScanScreenStatusPanel on _ScanScreenState {
  Widget _buildStatusPanel() {
    return AppGlassCard(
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
              style: AppTokens.bodyMd.copyWith(color: AppTokens.inkPrimaryDk),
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
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const AppProgressIndicator(
                  size: 14,
                  strokeWidth: 2,
                  color: AppTokens.signalBlue,
                ),
                const SizedBox(width: AppTokens.space12),
                Text(
                  AppCopy.text('uicba1427f'),
                  style:
                      AppTokens.bodyMd.copyWith(color: AppTokens.inkPrimaryDk),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space16),
            AppButton(
              label: AppCopy.text('ui14f08730'),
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
