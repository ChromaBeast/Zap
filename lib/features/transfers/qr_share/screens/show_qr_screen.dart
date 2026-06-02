import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/core/widgets/zap_app_bar.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/core/widgets/zap_snackbar.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';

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

    return Scaffold(
      appBar: const ZapAppBar(titleText: 'Connect via QR'),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: qrData.data == null
                ? const _QrNotReady()
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // White QR Card
                      ZapCard(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        color: Colors.white,
                        borderColor: Colors.white,
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 240, minHeight: 240),
                          child: QRModuleManager.to.generateQRCode(qrData.data!, size: 240.0),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        qrData.displayName,
                        style: AppTextStyles.titleMedium.copyWith(
                          color: AppColors.getTextPrimary(context),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Device ID: ${qrData.deviceId}',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.getTextSecondary(context),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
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
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: ZapButton(
                              label: _showDetails ? 'Hide Details' : 'Show Details',
                              variant: ZapButtonVariant.ghost,
                              icon: _showDetails ? LucideIcons.eyeOff : LucideIcons.eye,
                              onTap: () => setState(() => _showDetails = !_showDetails),
                            ),
                          ),
                        ],
                      ),
                      if (_showDetails) ...[
                        const SizedBox(height: AppSpacing.md),
                        ZapCard(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Raw Connection Data',
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: AppColors.getTextSecondary(context),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              SelectableText(
                                qrData.data!,
                                style: AppTextStyles.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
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
    return _ConnectionQrData(data: data, deviceId: deviceId, displayName: displayName);
  }

  Future<void> _copy(String data) async {
    await Clipboard.setData(ClipboardData(text: data));
    if (mounted) {
      ZapSnackbar.show(context, 'Connection code copied!', type: ZapSnackbarType.success);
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
        const SizedBox(height: AppSpacing.md),
        Text(
          'Generating QR Code...',
          style: AppTextStyles.titleMedium,
        ),
      ],
    );
  }
}

class _ConnectionQrData {
  final String? data;
  final String deviceId;
  final String displayName;
  const _ConnectionQrData({required this.data, required this.deviceId, required this.displayName});
}
