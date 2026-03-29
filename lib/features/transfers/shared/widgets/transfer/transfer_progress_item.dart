import 'package:flutter/material.dart';
import 'package:unishare_app/shared/models/active_transfer.dart';
import 'package:unishare_app/shared/models/transfer_ui_phase.dart';
import 'package:unishare_app/app/theme/app_theme.dart';
import 'package:unishare_app/shared/utils/transfer_string_utils.dart';
import 'package:unishare_app/shared/widgets/surfaces/app_card.dart';

part 'transfer_progress_item_content.dart';
part 'transfer_progress_item_footer.dart';

class TransferProgressItem extends StatelessWidget {
  final ActiveTransfer transfer;
  const TransferProgressItem({super.key, required this.transfer});

  @override
  Widget build(BuildContext context) => _buildTransferProgressContent(
        context: context,
        transfer: transfer,
      );
}
