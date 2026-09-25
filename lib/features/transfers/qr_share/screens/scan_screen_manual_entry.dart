part of 'scan_screen.dart';

extension _ScanScreenManualEntry on _ScanScreenState {
  void _showManualEntrySheet() {
    final textController = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return AppBottomSheet(
          title: 'Enter code',
          child: Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom +
                    AppTokens.space24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(
                  label: 'Connection code or link',
                  controller: textController,
                  prefixIcon: const Icon(LucideIcons.keyboard),
                ),
                const SizedBox(height: AppTokens.space20),
                AppButton(
                  label: 'Connect',
                  fullWidth: true,
                  onTap: () {
                    Navigator.of(context).pop();
                    final code = textController.text.trim();
                    if (code.isNotEmpty) {
                      final rawCode = code.toLowerCase().startsWith('zap://')
                          ? code
                          : 'Zap://connect?id=$code';
                      _handleConnectionCode(rawCode);
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Desktop/no-camera surface: manual entry is the primary action instead of
  /// a dead camera view.
  Widget _buildManualEntryBody() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: AppCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.keyboard,
                    size: 32, color: AppTokens.signalBlue),
                const SizedBox(height: AppTokens.space16),
                Text('Camera scanning unavailable',
                    style: AppTokens.titleMd
                        .copyWith(color: AppTokens.textFor(context))),
                const SizedBox(height: AppTokens.space8),
                Text(
                  'Enter the connection code shown on the other device to pair and send your files.',
                  textAlign: TextAlign.center,
                  style: AppTokens.bodyMd
                      .copyWith(color: AppTokens.mutedTextFor(context)),
                ),
                const SizedBox(height: AppTokens.space20),
                AppButton(
                  label: 'Enter code',
                  fullWidth: true,
                  onTap: _showManualEntrySheet,
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: AppTokens.space12),
                  AppStatusBadge(
                    status: AppStatus.error,
                    label: _errorMessage!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
