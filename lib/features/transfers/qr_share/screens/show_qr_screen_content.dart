part of 'show_qr_screen.dart';

class _QrReadyState extends StatelessWidget {
  const _QrReadyState({
    required this.data,
    required this.deviceId,
    required this.displayName,
    required this.showDetails,
    required this.onCopy,
    required this.onToggleDetails,
    required this.l10n,
  });

  final String data;
  final String deviceId;
  final String displayName;
  final bool showDetails;
  final VoidCallback onCopy;
  final VoidCallback onToggleDetails;
  final AppLocalizations? l10n;

  @override
  Widget build(BuildContext context) {
    final qrManager = QRModuleManager.to;
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Semantics(
            label: l10n?.qrScanToConnect ?? 'Scan to Connect',
            image: true,
            child: qrManager.generateQRCode(data, size: 250.0),
          ),
          const SizedBox(height: 20),
          Text(
            l10n?.qrScanToConnect ?? 'Scan to Connect',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text('$displayName - $deviceId', textAlign: TextAlign.center),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onCopy,
            icon: const Icon(Icons.copy_rounded),
            label: Text(l10n?.qrCopyConnectionCode ?? 'Copy code'),
          ),
          TextButton.icon(
            onPressed: onToggleDetails,
            icon: Icon(
              showDetails
                  ? Icons.visibility_off_rounded
                  : Icons.visibility_rounded,
            ),
            label: Text(
              showDetails
                  ? l10n?.qrHideConnectionDetails ?? 'Hide connection details'
                  : l10n?.qrShowConnectionDetails ?? 'Show connection details',
            ),
          ),
          if (showDetails) _ConnectionDetails(data: data, l10n: l10n),
        ],
      ),
    );
  }
}

class _ConnectionDetails extends StatelessWidget {
  const _ConnectionDetails({required this.data, required this.l10n});

  final String data;
  final AppLocalizations? l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n?.qrConnectionDetailsWarning ??
                'Only share this code with someone you want to connect with.',
            style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
          ),
          const SizedBox(height: 10),
          SelectableText(
            data,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotReadyState extends StatelessWidget {
  const _NotReadyState({required this.l10n});

  final AppLocalizations? l10n;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.qr_code_rounded, size: 72, color: Colors.grey),
          const SizedBox(height: 20),
          Text(
            l10n?.qrSetupNotReadyTitle ?? 'QR setup is not ready yet',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            l10n?.qrSetupNotReadyMessage ??
                'Please wait for device registration to finish, then open this screen again.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ConnectionQrData {
  const _ConnectionQrData({
    required this.data,
    required this.deviceId,
    required this.displayName,
  });

  final String? data;
  final String deviceId;
  final String displayName;
}
