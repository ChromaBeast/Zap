import 'package:zap/l10n/app_copy.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/shared/widgets/common/home_icon_tile.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/state/zap.dart';

class PromotedNotificationsBanner extends StatefulWidget {
  const PromotedNotificationsBanner({super.key});

  @override
  State<PromotedNotificationsBanner> createState() =>
      _PromotedNotificationsBannerState();
}

class _PromotedNotificationsBannerState
    extends State<PromotedNotificationsBanner> {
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
      final supported = await _liveChannel
              .invokeMethod<bool>('canPostPromotedNotifications') ??
          false;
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

    final accent = AppTokens.accentFor(context);
    final muted = AppTokens.mutedTextFor(context);
    final actionStyle = AppTokens.bodyMd.copyWith(
      color: accent,
      fontWeight: FontWeight.w500,
      height: 1.5,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.space20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: HomeToneColors.tint(context, HomeTone.blue),
          borderRadius: BorderRadius.circular(AppTokens.r16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(LucideIcons.bell, color: accent, size: 20),
            const SizedBox(width: AppTokens.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppCopy.text('uif174705b'),
                    style: AppTokens.titleMd.copyWith(
                      color: AppTokens.textFor(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppCopy.text('ui1d350ed9'),
                    style: AppTokens.bodyMd.copyWith(color: muted),
                  ),
                  const SizedBox(height: AppTokens.space4),
                  Wrap(
                    spacing: AppTokens.space16,
                    children: [
                      _BannerAction(
                        label: AppCopy.text('ui8614a9ee'),
                        style: actionStyle,
                        onTap: _enable,
                      ),
                      _BannerAction(
                        label: AppCopy.text('uif7f62b49'),
                        style: actionStyle.copyWith(color: muted),
                        onTap: _dismiss,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTokens.space8),
            Semantics(
              button: true,
              label: AppCopy.text('uif7f62b49'),
              child: InkResponse(
                onTap: _dismiss,
                radius: 18,
                child: Icon(LucideIcons.x, size: 18, color: muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerAction extends StatelessWidget {
  const _BannerAction({
    required this.label,
    required this.style,
    required this.onTap,
  });

  final String label;
  final TextStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTokens.r8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppTokens.space4),
        child: Text(label, style: style),
      ),
    );
  }
}
