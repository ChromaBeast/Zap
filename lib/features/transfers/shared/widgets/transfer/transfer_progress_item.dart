import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_helpers.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/utils/transfer_string_utils.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_progress_bar.dart';

part 'transfer_progress_item_content.dart';
part 'transfer_progress_item_footer.dart';
part 'transfer_progress_item_recovery.dart';

class TransferProgressItem extends StatelessWidget {
  final ActiveTransfer transfer;
  const TransferProgressItem({super.key, required this.transfer});

  @override
  Widget build(BuildContext context) => _buildTransferProgressContent(
        context: context,
        transfer: transfer,
      );
}
