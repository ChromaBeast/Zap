import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/core/widgets/zap_app_bar.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/core/widgets/zap_qr_card.dart';
import 'package:zap/core/widgets/zap_scaffold.dart';
import 'package:zap/core/widgets/zap_snackbar.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class ShowQrScreen extends StatefulWidget {
  const ShowQrScreen({super.key});

  @override
  State<ShowQrScreen> createState() => _ShowQrScreenState();
}

class _ShowQrScreenState extends State<ShowQrScreen> {
  bool _showDetails = false;

  @override
  Widget build(BuildContext context) {
    final qrData = _connectionData();

    return ZapScaffold(
      ambient: AmbientMode.breathe,
      padding: EdgeInsets.zero,
      appBar: const ZapAppBar(titleText: 'My QR Code'),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(ZapTokens.space24),
          child: qrData.data == null
              ? const _QrNotReady()
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ZapQRCard(
                      data: qrData.data!,
                      onCopy: () => _copy(qrData.data!),
                    ),
                    const SizedBox(height: ZapTokens.space24),
                    Text(
                      qrData.displayName,
                      style: ZapTokens.titleMd.copyWith(
                        color: ZapTokens.textFor(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: ZapTokens.space4),
                    Text(
                      'Device ID: ${qrData.deviceId}',
                      style: ZapTokens.bodyMd.copyWith(
                        color: ZapTokens.mutedTextFor(context),
                      ),
                    ),
                    const SizedBox(height: ZapTokens.space24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: ZapButton(
                            label: 'Copy Code',
                            variant: ZapButtonVariant.secondary,
                            icon: LucideIcons.copy,
                            onTap: () => _copy(qrData.data!),
                          ),
                        ),
                        const SizedBox(width: ZapTokens.space8),
                        Expanded(
                          child: ZapButton(
                            label:
                                _showDetails ? 'Hide Details' : 'Show Details',
                            variant: ZapButtonVariant.ghost,
                            icon: _showDetails
                                ? LucideIcons.eyeOff
                                : LucideIcons.eye,
                            onTap: () =>
                                setState(() => _showDetails = !_showDetails),
                          ),
                        ),
                      ],
                    ),
                    if (_showDetails) ...[
                      const SizedBox(height: ZapTokens.space16),
                      ZapCard(
                        padding: const EdgeInsets.all(ZapTokens.space16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Raw Connection Data',
                              style: ZapTokens.label.copyWith(
                                color: ZapTokens.mutedTextFor(context),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: ZapTokens.space4),
                            SelectableText(
                              qrData.data!,
                              style: ZapTokens.bodyMd.copyWith(
                                color: ZapTokens.textFor(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }

  _ConnectionQrData _connectionData() {
    final devService = Zap.find<DeviceService>();
    final authService = Zap.find<AuthService>();
    final deviceId = devService.currentDeviceId ?? 'unknown';
    final uid = authService.currentUser?.uid;
    final user = authService.currentUser;
    final displayName = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!.trim()
        : user?.email?.split('@').first ?? 'My Device';
    final data = uid == null || deviceId == 'unknown'
        ? null
        : 'Zap://connect?id=$deviceId&name=${Uri.encodeComponent(displayName)}&uid=$uid';
    return _ConnectionQrData(
      data: data,
      deviceId: deviceId,
      displayName: displayName,
    );
  }

  Future<void> _copy(String data) async {
    await Clipboard.setData(ClipboardData(text: data));
    if (mounted) {
      ZapSnackbar.show(
        context,
        'Connection code copied!',
        type: ZapSnackbarType.success,
      );
    }
  }
}

class _QrNotReady extends StatelessWidget {
  const _QrNotReady();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: ZapTokens.space16),
        Text(
          'Generating QR Code...',
          style: ZapTokens.titleMd.copyWith(color: ZapTokens.textFor(context)),
        ),
      ],
    );
  }
}

class _ConnectionQrData {
  final String? data;
  final String deviceId;
  final String displayName;
  const _ConnectionQrData({
    required this.data,
    required this.deviceId,
    required this.displayName,
  });
}
