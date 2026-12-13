import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/l10n/app_copy.dart';

/// Line under a recipient list that shows or hides the user's own devices
/// that are offline. Those can't receive until Zap is opened on them, so
/// they stay folded until asked for. Offline friends are never folded:
/// sending to one delivers a request.
class OfflineDevicesFold extends StatelessWidget {
  const OfflineDevicesFold({
    super.key,
    required this.count,
    required this.expanded,
    required this.onToggle,
  });

  final int count;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final color = AppTokens.mutedTextFor(context);
    final label = expanded
        ? AppCopy.text('uiHideOfflineDevices')
        : AppCopy.count(
            count, 'uiShowOfflineDevicesOne', 'uiShowOfflineDevicesMany');
    return Semantics(
      button: true,
      expanded: expanded,
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(AppTokens.r8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space4, vertical: AppTokens.space8),
            child: Row(children: [
              Icon(
                expanded ? LucideIcons.chevron_up : LucideIcons.chevron_down,
                size: 18,
                color: color,
              ),
              const SizedBox(width: AppTokens.space8),
              Expanded(
                child: Text(
                  label,
                  style: AppTokens.bodyMd
                      .copyWith(color: color, fontWeight: FontWeight.w500),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
