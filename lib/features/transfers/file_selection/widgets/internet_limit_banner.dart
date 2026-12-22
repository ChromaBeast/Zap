import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/file_selection/models/file_selection_summary.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/models/transfer_limits.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

/// Non-blocking notice shown while picking files: the selection is over what
/// a friend can receive on the internet route. Nothing is blocked; Wi-Fi and
/// nearby sends have no such limit. Renders nothing when under the limit.
class InternetLimitBanner extends StatelessWidget {
  const InternetLimitBanner({super.key, required this.summary});

  final FileSelectionSummary summary;

  /// The banner copy, with the limit formatted from the real constant.
  static String message() => AppCopy.text('uiInternetLimitBanner',
      [FileSizeFormatter.format(friendInternetSendLimitBytes)]);

  @override
  Widget build(BuildContext context) {
    if (!summary.exceedsFriendInternetLimit) return const SizedBox.shrink();
    final color = AppTokens.dangerFor(context);
    final text = message();
    return Semantics(
      container: true,
      liveRegion: true,
      label: text,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(AppTokens.space12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(AppTokens.r12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(LucideIcons.triangle_exclamation_point, size: 16, color: color),
            const SizedBox(width: AppTokens.space8),
            Expanded(
              child: Text(
                text,
                style: AppTokens.bodyMd.copyWith(fontSize: 13, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
