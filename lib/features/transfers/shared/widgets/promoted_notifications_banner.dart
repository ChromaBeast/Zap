import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/state/zap.dart';

class PromotedNotificationsBanner extends StatefulWidget {
  const PromotedNotificationsBanner({super.key});

  @override
  State<PromotedNotificationsBanner> createState() => _PromotedNotificationsBannerState();
}

class _PromotedNotificationsBannerState extends State<PromotedNotificationsBanner> {
  bool _shouldShow = false;
  final _storage = GetStorage();
  static const _storageKey = 'prefs.promoted_notif_prompted.v1';
  static const _liveChannel = MethodChannel('zap/live_updates');

  @override
  void initState() {
    super.initState();
    _checkEligibility();
  }

  Future<void> _checkEligibility() async {
    if (kIsWeb || !Platform.isAndroid) return;
    
    final prompted = _storage.read<bool>(_storageKey) ?? false;
    if (prompted) return;

    try {
      final supported = await _liveChannel.invokeMethod<bool>('canPostPromotedNotifications') ?? false;
      if (supported && mounted) {
        setState(() {
          _shouldShow = true;
        });
      }
    } catch (_) {
      // Ignored
    }
  }

  void _dismiss() {
    _storage.write(_storageKey, true);
    setState(() {
      _shouldShow = false;
    });
  }

  Future<void> _enable() async {
    if (Zap.isRegistered<NotificationService>()) {
      await Zap.find<NotificationService>().openPromotedNotificationSettings();
    }
    _dismiss();
  }

  @override
  Widget build(BuildContext context) {
    if (!_shouldShow) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16, vertical: AppTokens.space8),
      child: AppCard(
        glow: AppTokens.signalBlue,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  LucideIcons.zap,
                  color: AppTokens.signalBlue,
                  size: 20,
                ),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: Text(
                    'Enable status bar updates',
                    style: AppTokens.titleMd.copyWith(
                      color: AppTokens.textFor(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(LucideIcons.x, size: 16),
                  tooltip: 'Dismiss',
                  onPressed: _dismiss,
                  visualDensity: VisualDensity.compact,
                  style: IconButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              'See real-time file transfer progress directly in your status bar chip and ongoing notifications.',
              style: AppTokens.body.copyWith(
                color: AppTokens.mutedTextFor(context),
              ),
            ),
            const SizedBox(height: AppTokens.space12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppButton(
                  label: 'Later',
                  variant: AppButtonVariant.secondary,
                  onTap: _dismiss,
                  size: AppButtonSize.sm,
                ),
                const SizedBox(width: AppTokens.space8),
                AppButton(
                  label: 'Enable',
                  onTap: _enable,
                  size: AppButtonSize.sm,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
