import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/surfaces/bottom_sheet_drag_handle.dart';

/// Steps for sharing with no Wi-Fi: one device's hotspot is the network.
Future<void> showHotspotHelpSheet() => Zap.bottomSheet(
      const HotspotHelpSheet(),
      isScrollControlled: true,
    );

class HotspotHelpSheet extends StatelessWidget {
  const HotspotHelpSheet({super.key});

  static const _stepKeys = [
    'uiHotspotStepTurnOn',
    'uiHotspotStepJoin',
    'uiHotspotStepOpen',
  ];

  @override
  Widget build(BuildContext context) {
    final muted = AppTokens.mutedTextFor(context);
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: AppTokens.elevatedSurfaceFor(context),
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(AppTokens.r28)),
        ),
        padding: const EdgeInsets.fromLTRB(
            AppTokens.space20, 10, AppTokens.space20, AppTokens.space20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BottomSheetDragHandle(),
            Semantics(
              header: true,
              child: Text(AppCopy.text('uiHotspotHelpTitle'),
                  style: AppTokens.titleLg
                      .copyWith(color: AppTokens.textFor(context))),
            ),
            const SizedBox(height: AppTokens.space8),
            Text(AppCopy.text('uiHotspotHelpIntro'),
                style: AppTokens.bodyMd.copyWith(color: muted, height: 1.5)),
            const SizedBox(height: AppTokens.space16),
            for (var i = 0; i < _stepKeys.length; i++)
              _Step(number: i + 1, text: AppCopy.text(_stepKeys[i])),
            const SizedBox(height: AppTokens.space8),
            Row(children: [
              Icon(LucideIcons.info, size: 16, color: muted),
              const SizedBox(width: AppTokens.space8),
              Expanded(
                child: Text(AppCopy.text('uiHotspotHelpNoData'),
                    style: AppTokens.bodyMd.copyWith(color: muted)),
              ),
            ]),
            const SizedBox(height: AppTokens.space20),
            AppButton(
              fullWidth: true,
              label: AppCopy.text('uiHotspotHelpDone'),
              onTap: Zap.back,
            ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final accent = AppTokens.accentFor(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.space12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Text('$number',
              style: AppTokens.bodyMd
                  .copyWith(color: accent, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(width: AppTokens.space12),
        Expanded(
          child: Text(text,
              style: AppTokens.bodyMd
                  .copyWith(color: AppTokens.textFor(context), height: 1.5)),
        ),
      ]),
    );
  }
}
