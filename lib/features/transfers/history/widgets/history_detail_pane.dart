import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/theme/desktop_platform.dart';
import 'package:zap/features/transfers/history/widgets/file_details_body.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/database/database.dart';

/// Width at which History switches to the list + detail split.
const double historySplitBreakpoint = 840;

/// Desktop History: a fixed list pane (header, chips, grouped list) beside a
/// detail pane separated by a hairline.
class HistorySplitView extends StatelessWidget {
  const HistorySplitView({
    super.key,
    required this.header,
    required this.chips,
    required this.list,
    required this.selected,
    this.detailOverride,
  });

  final Widget header;
  final Widget chips;
  final Widget list;
  final TransferHistoryTableData? selected;

  /// Replaces the file details (select mode shows a bulk summary).
  final Widget? detailOverride;

  @override
  Widget build(BuildContext context) {
    final item = selected;
    final Widget detail = detailOverride ??
        (item == null
            ? const SizedBox.shrink()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(32, 28, 32, 0),
                    child: Text(
                      AppCopy.text('uia2a24532'),
                      style: AppTokens.titleLg.copyWith(
                        color: AppTokens.textFor(context),
                      ),
                    ),
                  ),
                  Expanded(
                    child: FileDetailsBody(
                      key: ValueKey(item.id),
                      item: item,
                      padding: const EdgeInsets.fromLTRB(32, 16, 32, 28),
                    ),
                  ),
                ],
              ));

    // On desktop an empty (or fully filtered) history has nothing to select,
    // so its empty state takes the whole page instead of a blank pane.
    if (isDesktopTarget && item == null && detailOverride == null) {
      return Column(children: [header, chips, Expanded(child: list)]);
    }
    return LayoutBuilder(builder: (context, constraints) {
      final listWidth = (constraints.maxWidth * 0.42).clamp(360.0, 520.0);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: listWidth,
            child: Column(
              children: [
                header,
                chips,
                Expanded(child: list),
              ],
            ),
          ),
          VerticalDivider(
            width: 1,
            thickness: 1,
            color: AppTokens.subtleBorderFor(context),
          ),
          Expanded(child: detail),
        ],
      );
    });
  }
}
