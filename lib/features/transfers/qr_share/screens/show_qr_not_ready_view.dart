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
              AppCopy.text('uid781bc61'),
              style: AppTokens.titleLg.copyWith(
                color: AppTokens.textFor(context),
              ),
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              qrData.signedIn
                  ? AppCopy.text('ui9391d555')
                  : AppCopy.text('ui90a7e9cd'),
              textAlign: TextAlign.center,
              style: AppTokens.bodyMd.copyWith(
                color: AppTokens.mutedTextFor(context),
              ),
            ),
            const SizedBox(height: AppTokens.space20),
            Opacity(
              opacity: canRetry ? 1 : 0.5,
              child: AppButton(
                label: isRetrying
                    ? AppCopy.text('ui87f62cb7')
                    : AppCopy.text('ui8036af59'),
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
