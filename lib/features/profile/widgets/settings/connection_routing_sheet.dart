import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_bottom_sheet.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/core/widgets/zap_text_field.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';

class ConnectionRoutingSheet extends StatefulWidget {
  const ConnectionRoutingSheet({super.key});

  static Future<void> show(BuildContext context) {
    return ZapBottomSheet.show<void>(
      context: context,
      title: 'Connection Routing',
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
    AppToast.success('Routing settings updated');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Choose how Zap routes your connection and configure custom STUN/TURN servers.',
          style: ZapTokens.bodyMd.copyWith(
            color: ZapTokens.mutedTextFor(context),
          ),
        ),
        const SizedBox(height: ZapTokens.space16),
        _buildOption(
          mode: 'automatic',
          title: 'Automatic (Recommended)',
          subtitle: 'Automatically picks the fastest available route.',
          icon: LucideIcons.zap,
        ),
        const SizedBox(height: ZapTokens.space8),
        _buildOption(
          mode: 'local_lan',
          title: 'Force Local Network (LAN)',
          subtitle: 'Direct connections only. Internet relays are disabled.',
          icon: LucideIcons.wifi,
        ),
        const SizedBox(height: ZapTokens.space8),
        _buildOption(
          mode: 'privacy_relay',
          title: 'Privacy Relay (TURN Only)',
          subtitle: 'Force all traffic through relay servers. Masks your IP.',
          icon: LucideIcons.shield_check,
        ),
        const SizedBox(height: ZapTokens.space24),
        const Divider(),
        const SizedBox(height: ZapTokens.space16),
        ZapTextField(
          label: 'Custom STUN/TURN Servers',
          hint: 'stun:my-server.com:3478\n(one per line, optional)',
          controller: _iceController,
        ),
        const SizedBox(height: ZapTokens.space24),
        ZapButton(
          label: 'Save Changes',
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
      borderRadius: BorderRadius.circular(ZapTokens.r16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(ZapTokens.space16),
        decoration: BoxDecoration(
          color: isSelected
              ? ZapTokens.signalPurple.withValues(alpha: 0.08)
              : ZapTokens.elevatedFor(context),
          borderRadius: BorderRadius.circular(ZapTokens.r16),
          border: Border.all(
            color: isSelected
                ? ZapTokens.signalPurple
                : ZapTokens.borderFor(context),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? ZapTokens.signalPurple : ZapTokens.mutedTextFor(context),
              size: 24,
            ),
            const SizedBox(width: ZapTokens.space16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: ZapTokens.titleMd.copyWith(
                      fontWeight: FontWeight.bold,
                      color: ZapTokens.textFor(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: ZapTokens.bodyMd.copyWith(
                      color: ZapTokens.mutedTextFor(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: ZapTokens.space8),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? ZapTokens.signalPurple : ZapTokens.borderFor(context),
                  width: 2,
                ),
                color: isSelected ? ZapTokens.signalPurple : Colors.transparent,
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
