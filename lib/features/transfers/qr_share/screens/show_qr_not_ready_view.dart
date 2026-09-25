part of 'show_qr_screen.dart';

class _ShowQrNotReadyView extends StatelessWidget {
  final _ConnectionQrData qrData;
  final bool isRetrying;
  final VoidCallback? onRetry;

  const _ShowQrNotReadyView({
    required this.qrData,
    required this.isRetrying,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final canRetry = qrData.signedIn && !isRetrying;
    return AppCard(
      glow: AppTokens.signalAmber,
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              LucideIcons.triangle_alert,
              size: 48,
              color: AppTokens.signalAmber,
            ),
            const SizedBox(height: AppTokens.space16),
            Text(
              "Can't show your code yet",
              style: AppTokens.titleLg.copyWith(
                color: AppTokens.textFor(context),
              ),
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              qrData.signedIn
                  ? 'Finishing setup for this device. Try again in a moment.'
                  : "Sign in to Zap so nearby devices can verify it's really you.",
              textAlign: TextAlign.center,
              style: AppTokens.bodyMd.copyWith(
                color: AppTokens.mutedTextFor(context),
              ),
            ),
            const SizedBox(height: AppTokens.space20),
            Opacity(
              opacity: canRetry ? 1 : 0.5,
              child: AppButton(
                label: isRetrying ? 'Checking…' : 'Retry',
                variant: AppButtonVariant.secondary,
                onTap: canRetry ? onRetry : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
