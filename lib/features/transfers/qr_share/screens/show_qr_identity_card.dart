part of 'show_qr_screen.dart';

/// Header title with a muted one-line subtitle, as in the redesign.
class _TitleBlock extends StatelessWidget {
  const _TitleBlock({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: AppTokens.titleLg.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppTokens.textFor(context),
          ),
        ),
        Text(
          subtitle,
          style: AppTokens.bodyMd.copyWith(
            fontSize: 13,
            color: AppTokens.mutedTextFor(context),
          ),
        ),
      ],
    );
  }
}

/// Elevated card: identity row (avatar, name, short code) above the QR.
class _QrIdentityCard extends StatelessWidget {
  const _QrIdentityCard({required this.qrData, required this.qrSize});

  final _ConnectionQrData qrData;
  final double qrSize;

  @override
  Widget build(BuildContext context) {
    final deviceId = qrData.deviceId;
    final code = deviceId.length > 8
        ? deviceId.substring(0, 8).toUpperCase()
        : deviceId.toUpperCase();
    final name = qrData.displayName;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTokens.elevatedSurfaceFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r24),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space24),
        child: Column(
          children: [
            Row(
              children: [
                AppAvatar(
                  imageUrl: qrData.photoUrl,
                  initials: avatarInitials(name),
                  size: 40,
                  statusColor: AppTokens.successFor(context),
                ),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTokens.titleMd.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTokens.textFor(context),
                        ),
                      ),
                      Text(
                        code,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTokens.bodyMd.copyWith(
                          fontSize: 13,
                          letterSpacing: 1.2,
                          fontFeatures: AppTokens.tabularNums,
                          color: AppTokens.mutedTextFor(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space16),
            Semantics(
              label: AppCopy.text('uiQrConnectLabel'),
              image: true,
              child:
                  AppQRDisplay(data: qrData.data!, size: qrSize, branded: true),
            ),
          ],
        ),
      ),
    );
  }
}
