import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/core/widgets/zap_app_bar.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_text_styles.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final QRModuleManager _qrManager = QRModuleManager.to;
  final RemoteShareWorkflow _remoteShare = Zap.find<RemoteShareWorkflow>();

  bool _isProcessing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _startScanning();
  }

  Future<void> _startScanning() async {
    if (_isProcessing) return;
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final rawCode = await _qrManager.scanQRCode();
      if (rawCode == null || rawCode.isEmpty) {
        if (mounted) Zap.back(result: false);
        return;
      }

      await _handleConnectionCode(rawCode);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _errorMessage = 'Scan failed: $error';
      });
    }
  }

  Future<void> _handleConnectionCode(String rawCode) async {
    final target = _qrManager.parseConnectionTarget(rawCode);
    if (target == null) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _errorMessage = 'Scan a valid Zap device QR code.';
      });
      return;
    }

    final success = await _remoteShare.sendSelectedFilesToQrTarget(target);
    if (success && mounted) {
      await Future.delayed(const Duration(seconds: 1));
      Zap.back(result: true);
      return;
    }

    if (!mounted) return;
    setState(() {
      _isProcessing = false;
      _errorMessage = 'No files were sent. Scan again or enter code manually.';
    });
  }

  Future<void> _enterManualConnectionCode() async {
    if (_isProcessing) return;
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final rawCode = await _qrManager.enterManualConnectionCode();
      if (rawCode == null || rawCode.isEmpty) {
        if (!mounted) return;
        setState(() => _isProcessing = false);
        return;
      }

      await _handleConnectionCode(rawCode);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _errorMessage = 'Manual entry failed: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ZapAppBar(titleText: 'Scan QR Code'),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: _isProcessing
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: AppSpacing.md),
                      Text('Scanning & preparing send...', style: AppTextStyles.titleMedium),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_errorMessage != null) ...[
                        ZapCard(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          color: AppColors.error.withValues(alpha: 0.1),
                          borderColor: AppColors.error.withValues(alpha: 0.3),
                          child: Row(
                            children: [
                              const Icon(LucideIcons.alertTriangle, color: AppColors.error),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                      ZapButton(
                        label: 'Scan Again',
                        icon: LucideIcons.scan,
                        onTap: _startScanning,
                        fullWidth: true,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ZapButton(
                        label: 'Enter Code Manually',
                        variant: ZapButtonVariant.secondary,
                        icon: LucideIcons.keyboard,
                        onTap: _enterManualConnectionCode,
                        fullWidth: true,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ZapButton(
                        label: 'Cancel',
                        variant: ZapButtonVariant.ghost,
                        onTap: () => Zap.back(result: false),
                        fullWidth: true,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
