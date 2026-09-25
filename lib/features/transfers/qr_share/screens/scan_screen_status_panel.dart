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
              label: 'Sending to ${_detectedName ?? "Device"}',
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              'Connection established',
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
                    label: 'Try again',
                    variant: AppButtonVariant.ghost,
                    onTap: _clearError,
                  ),
                ),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: AppButton(
                    label: 'Enter code',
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
                  'Scanning connection QR…',
                  style:
                      AppTokens.bodyMd.copyWith(color: AppTokens.inkPrimaryDk),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space16),
            AppButton(
              label: 'Manual code',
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
