import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/widgets/tiles/friend_list_tile.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';

/// Sent / Received / Shared totals for one friend, from the local history.
///
/// History rows name the other side by label, so a friend is matched by the
/// same name the list shows; two friends with one name share a total.
class FriendDetailStats extends ConsumerWidget {
  const FriendDetailStats({super.key, required this.friend});

  final Friend friend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyStateProvider);
    return AppSignalBuilder(() {
      final label = friendLabel(friend);
      final rows =
          history.history.where((e) => e.userOrDeviceName == label).toList();
      final sent = rows.where((e) => e.isSender).length;
      final bytes = rows.fold<int>(0, (sum, e) => sum + e.fileSize);
      return Row(
        children: [
          _Stat(value: '$sent', label: AppCopy.text('uie28dfb9f')),
          const SizedBox(width: AppTokens.space8),
          _Stat(
              value: '${rows.length - sent}',
              label: AppCopy.text('ui5cf817d2')),
          const SizedBox(width: AppTokens.space8),
          _Stat(
              value: FileSizeFormatter.format(bytes),
              label: AppCopy.text('uiSharedStat')),
        ],
      );
    });
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppTokens.space12),
        decoration: BoxDecoration(
          color: AppTokens.cardFor(context),
          borderRadius: BorderRadius.circular(AppTokens.r16),
          border: Border.all(color: AppTokens.subtleBorderFor(context)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: AppTokens.titleMd.copyWith(
                fontWeight: FontWeight.w700,
                color: AppTokens.textFor(context),
              ),
            ),
            Text(
              label,
              style: AppTokens.bodyMd.copyWith(
                fontSize: 13,
                color: AppTokens.mutedTextFor(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
