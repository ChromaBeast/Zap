import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/core/widgets/app_toast.dart';

class ShowQrScreen extends StatefulWidget {
  const ShowQrScreen({super.key});

  @override
  State<ShowQrScreen> createState() => _ShowQrScreenState();
}

class _ShowQrScreenState extends State<ShowQrScreen> {
  bool _showDetails = false;
  bool _copied = false;
  bool _isRetrying = false;

  @override
  Widget build(BuildContext context) {
    final qrData = _connectionData();

    return AppScaffold(
      ambient: AmbientMode.pulse,
      ambientColor: AppTokens.signalBlue,
      padding: EdgeInsets.zero,
      safeArea: false,
      appBar: AppAppBar(
        titleText: 'My code',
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
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Budget for code row + details toggle + gaps so the scannable
            // code always fits on screen, including short landscape phones.
            const reservedHeight = 236.0;
            final qrSize = math.min(
              (constraints.maxHeight - reservedHeight).clamp(180.0, 320.0),
              constraints.maxWidth - 48,
            ).toDouble();
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.space24, vertical: AppTokens.space12),
                child: qrData.data == null
                    ? _buildNotReadyState(qrData)
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppEntranceStagger(
                            delay: Duration.zero,
                            child:
                                AppQRDisplay(data: qrData.data!, size: qrSize, branded: true),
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
            );
          },
        ),
      ),
    );
  }

  Widget _buildConnectionCodeRow(String deviceId) {
    final code = deviceId.length > 8 ? deviceId.substring(0, 8).toUpperCase() : deviceId.toUpperCase();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            code,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTokens.titleMd.copyWith(
              fontFamily: 'monospace',
              letterSpacing: AppTokens.trackingCode,
              fontWeight: FontWeight.w700,
              color: AppTokens.textFor(context),
            ),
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
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: AppCard(
                        child: SelectableText(
                          data,
                          style: AppTokens.bodyMd.copyWith(
                            color: AppTokens.textFor(context),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildNotReadyState(_ConnectionQrData qrData) {
    final canRetry = qrData.signedIn && !_isRetrying;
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
              "Can't show your code yet",
              style: AppTokens.titleLg.copyWith(color: AppTokens.textFor(context)),
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              qrData.signedIn
                  ? 'Finishing setup for this device. Try again in a moment.'
                  : "Sign in to Zap so nearby devices can verify it's really you.",
              textAlign: TextAlign.center,
              style: AppTokens.bodyMd.copyWith(color: AppTokens.mutedTextFor(context)),
            ),
            const SizedBox(height: AppTokens.space20),
            Opacity(
              opacity: canRetry ? 1 : 0.5,
              child: AppButton(
                label: _isRetrying ? 'Checkingâ¦' : 'Retry',
                variant: AppButtonVariant.secondary,
                onTap: canRetry ? _retryConnectionData : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _retryConnectionData() async {
    if (_isRetrying) return;
    setState(() => _isRetrying = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _isRetrying = false);
  }

  _ConnectionQrData _connectionData() {
    final devService = Zap.find<DeviceService>();
    final authService = Zap.find<AuthService>();
    final deviceId = devService.currentDeviceId ?? 'unknown';
    final uid = authService.currentUser?.uid;
    final user = authService.currentUser;
    final displayName = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!.trim()
        : user?.email?.split('@').first ?? 'My device';
    final data = uid == null || deviceId == 'unknown'
        ? null
        : 'Zap://connect?id=$deviceId&name=${Uri.encodeComponent(displayName)}&uid=$uid';
    return _ConnectionQrData(
      data: data,
      deviceId: deviceId,
      displayName: displayName,
      signedIn: uid != null,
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
  final bool signedIn;
  const _ConnectionQrData({
    required this.data,
    required this.deviceId,
    required this.displayName,
    required this.signedIn,
  });
}
