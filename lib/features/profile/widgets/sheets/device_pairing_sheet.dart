import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_bottom_sheet.dart';
import 'package:zap/core/widgets/app_button.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';
import 'package:zap/core/widgets/app_qr_display.dart'; // import AppQRDisplay

class DevicePairingSheet extends StatefulWidget {
  const DevicePairingSheet({super.key});

  static Future<void> show(BuildContext context) {
    return AppBottomSheet.show<void>(
      context: context,
      title: 'Link a Device',
      child: const DevicePairingSheet(),
    );
  }

  @override
  State<DevicePairingSheet> createState() => _DevicePairingSheetState();
}

class _DevicePairingSheetState extends State<DevicePairingSheet> {
  bool _showQr = false;
  String? _pairingPayload;

  @override
  void initState() {
    super.initState();
    _generatePayload();
  }

  void _generatePayload() {
    final deviceService = Zap.maybeFind<DeviceService>();
    final authService = Zap.maybeFind<AuthService>();
    if (deviceService == null || authService == null) return;

    final deviceId = deviceService.currentDeviceId;
    final user = authService.currentUser;
    if (deviceId == null || user == null) return;

    final uid = user.uid;
    final email = user.email ?? '';
    final name = user.displayName?.trim().isNotEmpty == true
        ? user.displayName!.trim()
        : email.split('@').first;

    _pairingPayload = 'Zap://connect?id=$deviceId&name=${Uri.encodeComponent(name)}&uid=$uid';
  }

  Future<void> _scanQr() async {
    Navigator.pop(context);
    try {
      final scanned = await QRModuleManager.to.scanQRCode();
      if (scanned == null || scanned.isEmpty) return;

      final success = await QRModuleManager.to.processConnectionUri(scanned);
      if (success) {
        AppToast.success('Connection pairing initiated');
      }
    } catch (e) {
      AppToast.error('Pairing failed', detail: e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showQr) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Scan this QR code on your other device to link them and share files.',
            textAlign: TextAlign.center,
            style: AppTokens.bodyMd.copyWith(
              color: AppTokens.mutedTextFor(context),
            ),
          ),
          const SizedBox(height: AppTokens.space20),
          if (_pairingPayload != null)
            Center(
              child: AppQRDisplay(data: _pairingPayload!, size: 200),
            )
          else
            const Center(child: Text('Failed to generate pairing payload')),
          const SizedBox(height: AppTokens.space24),
          AppButton(
            label: 'Back',
            variant: AppButtonVariant.secondary,
            fullWidth: true,
            onTap: () => setState(() => _showQr = false),
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Link multiple devices to share files seamlessly without manual approvals.',
          style: AppTokens.bodyMd.copyWith(
            color: AppTokens.mutedTextFor(context),
          ),
        ),
        const SizedBox(height: AppTokens.space20),
        _buildOption(
          icon: LucideIcons.qr_code,
          title: 'Show Pairing Code',
          subtitle: 'Display a QR code for your other device to scan.',
          onTap: () => setState(() => _showQr = true),
        ),
        const SizedBox(height: AppTokens.space12),
        _buildOption(
          icon: LucideIcons.scan,
          title: 'Scan Pairing Code',
          subtitle: 'Use this camera to scan your other device\'s QR.',
          onTap: _scanQr,
        ),
      ],
    );
  }

  Widget _buildOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTokens.r16),
      child: Container(
        padding: const EdgeInsets.all(AppTokens.space16),
        decoration: BoxDecoration(
          color: AppTokens.elevatedFor(context),
          borderRadius: BorderRadius.circular(AppTokens.r16),
          border: Border.all(color: AppTokens.borderFor(context)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppTokens.signalPurple.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppTokens.signalPurple, size: 20),
            ),
            const SizedBox(width: AppTokens.space16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTokens.titleMd.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTokens.textFor(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTokens.bodyMd.copyWith(
                      color: AppTokens.mutedTextFor(context),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTokens.space8),
            Icon(
              Icons.chevron_right_rounded,
              color: AppTokens.mutedTextFor(context),
            ),
          ],
        ),
      ),
    );
  }
}
