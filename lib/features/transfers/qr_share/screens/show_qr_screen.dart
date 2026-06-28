import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';

class ShowQrScreen extends StatefulWidget {
  const ShowQrScreen({super.key});

  @override
  State<ShowQrScreen> createState() => _ShowQrScreenState();
}

class _ShowQrScreenState extends State<ShowQrScreen> {
  bool _showDetails = false;
  bool _copied = false;

  @override
  Widget build(BuildContext context) {
    final qrData = _connectionData();

    return AppScaffold(
      ambient: AmbientMode.pulse,
      ambientColor: AppTokens.signalBlue,
      padding: EdgeInsets.zero,
      safeArea: false,
      appBar: AppAppBar(
        titleText: 'My Code',
        actions: [
          AppIconButton(
            icon: LucideIcons.share_2,
            onTap: () {
              if (qrData.data != null) {
                Clipboard.setData(ClipboardData(text: qrData.data!));
                AppToast.success('Link copied to clipboard');
              }
            },
          ),
          const SizedBox(width: AppTokens.space12),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.space24, vertical: AppTokens.space12),
            child: qrData.data == null
                ? _buildNotReadyState()
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppEntranceStagger(
                        delay: Duration.zero,
                        child: AppQRDisplay(data: qrData.data!, branded: true),
                      ),
                      const SizedBox(height: AppTokens.space32),
                      AppEntranceStagger(
                        delay: const Duration(milliseconds: 100),
                        child: _buildConnectionCodeRow(qrData.deviceId),
                      ),
                      const SizedBox(height: AppTokens.space24),
                      AppEntranceStagger(
                        delay: const Duration(milliseconds: 200),
                        child: _buildDetailsExpandable(qrData.data!),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildConnectionCodeRow(String deviceId) {
    final code = deviceId.length > 8 ? deviceId.substring(0, 8).toUpperCase() : deviceId.toUpperCase();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          code,
          style: AppTokens.titleMd.copyWith(
            fontFamily: 'monospace',
            letterSpacing: 4,
            fontWeight: FontWeight.w800,
            color: AppTokens.textFor(context),
          ),
        ),
        const SizedBox(width: AppTokens.space12),
        AnimatedSwitcher(
          duration: AppMotion.quick,
          child: AppIconButton(
            key: ValueKey(_copied),
            icon: _copied ? LucideIcons.check : LucideIcons.copy,
            onTap: () => _copy(deviceId),
            glow: false,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailsExpandable(String data) {
    return Column(
      children: [
        AppButton(
          variant: AppButtonVariant.ghost,
          label: _showDetails ? 'Hide details' : 'Show details',
          onTap: () => setState(() => _showDetails = !_showDetails),
        ),
        AnimatedSize(
          duration: AppMotion.quick,
          curve: AppMotion.ease,
          child: _showDetails
              ? Padding(
                  padding: const EdgeInsets.only(top: AppTokens.space16),
                  child: AppCard(
                    child: SelectableText(
                      data,
                      style: AppTokens.bodyMd.copyWith(
                        color: AppTokens.textFor(context),
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildNotReadyState() {
    return AppCard(
      glow: AppTokens.signalAmber,
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.triangle_alert, size: 48, color: AppTokens.signalAmber),
            const SizedBox(height: AppTokens.space16),
            Text(
              'Connection Not Ready',
              style: AppTokens.titleLg.copyWith(color: AppTokens.textFor(context)),
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              'Sign in to build your broadcast credentials.',
              textAlign: TextAlign.center,
              style: AppTokens.bodyMd.copyWith(color: AppTokens.mutedTextFor(context)),
            ),
            const SizedBox(height: AppTokens.space20),
            AppButton(
              label: 'Retry',
              variant: AppButtonVariant.secondary,
              onTap: () => setState(() {}),
            ),
          ],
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
    HapticFeedback.lightImpact();
    setState(() => _copied = true);
    AppToast.success('Connection code copied');
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _copied = false);
    }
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
