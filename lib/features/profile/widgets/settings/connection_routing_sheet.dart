import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_bottom_sheet.dart';
import 'package:zap/core/widgets/app_button.dart';
import 'package:zap/core/widgets/app_text_field.dart';
import 'package:zap/core/widgets/app_toast.dart';

class ConnectionRoutingSheet extends StatefulWidget {
  const ConnectionRoutingSheet({super.key});

  static Future<void> show(BuildContext context) {
    return AppBottomSheet.show<void>(
      context: context,
      title: AppCopy.text('uid1d5de63'),
      isScrollControlled: true,
      child: const ConnectionRoutingSheet(),
    );
  }

  @override
  State<ConnectionRoutingSheet> createState() => _ConnectionRoutingSheetState();
}

class _ConnectionRoutingSheetState extends State<ConnectionRoutingSheet> {
  final _box = GetStorage();
  late String _routingMode;
  late final TextEditingController _iceController;

  @override
  void initState() {
    super.initState();
    _routingMode = _box.read<String>('connection_routing_mode') ?? 'automatic';
    if (_routingMode == 'local_lan' &&
        !CapabilityDetector.hasLanTransportSupport()) {
      _routingMode = 'automatic';
    }
    _iceController = TextEditingController(
      text: _box.read<String>('custom_ice_servers') ?? '',
    );
  }

  @override
  void dispose() {
    _iceController.dispose();
    super.dispose();
  }

  void _save() {
    _box.write('connection_routing_mode', _routingMode);
    _box.write('custom_ice_servers', _iceController.text.trim());
    AppToast.success(AppCopy.text('ui70ef668d'));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppCopy.text('ui7da450dc'),
          style: AppTokens.bodyMd.copyWith(
            color: AppTokens.mutedTextFor(context),
          ),
        ),
        const SizedBox(height: AppTokens.space16),
        _buildOption(
          mode: 'automatic',
          title: AppCopy.text('uifc85b24a'),
          subtitle: AppCopy.text('uicfe7e163'),
          icon: LucideIcons.zap,
        ),
        if (CapabilityDetector.hasLanTransportSupport()) ...[
          const SizedBox(height: AppTokens.space8),
          _buildOption(
            mode: 'local_lan',
            title: AppCopy.text('ui22fab1fb'),
            subtitle: AppCopy.text('ui1569be44'),
            icon: LucideIcons.wifi,
          ),
        ],
        const SizedBox(height: AppTokens.space8),
        _buildOption(
          mode: 'privacy_relay',
          title: AppCopy.text('ui98651be4'),
          subtitle: AppCopy.text('ui71aeb879'),
          icon: LucideIcons.shield_check,
        ),
        const SizedBox(height: AppTokens.space24),
        const Divider(),
        const SizedBox(height: AppTokens.space16),
        AppTextField(
          label: AppCopy.text('uieaa9a274'),
          hint: AppCopy.text('ui71c0f1f0'),
          controller: _iceController,
        ),
        const SizedBox(height: AppTokens.space24),
        AppButton(
          label: AppCopy.text('ui61efb279'),
          onTap: _save,
          fullWidth: true,
        ),
      ],
    );
  }

  Widget _buildOption({
    required String mode,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final isSelected = _routingMode == mode;

    return InkWell(
      onTap: () => setState(() => _routingMode = mode),
      borderRadius: BorderRadius.circular(AppTokens.r16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(AppTokens.space16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTokens.signalPurple.withValues(alpha: 0.08)
              : AppTokens.elevatedFor(context),
          borderRadius: BorderRadius.circular(AppTokens.r16),
          border: Border.all(
            color: isSelected
                ? AppTokens.signalPurple
                : AppTokens.borderFor(context),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? AppTokens.signalPurple
                  : AppTokens.mutedTextFor(context),
              size: 24,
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
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTokens.space8),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppTokens.signalPurple
                      : AppTokens.borderFor(context),
                  width: 2,
                ),
                color: isSelected ? AppTokens.signalPurple : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      size: 12,
                      color: Colors.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
