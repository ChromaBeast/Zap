import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/history/widgets/file_details_body.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class FileDetailsScreen extends StatelessWidget {
  const FileDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final item = Zap.arguments as TransferHistoryTableData?;
    if (item == null) {
      return Scaffold(body: Center(child: Text(AppCopy.text('ui3bef723f'))));
    }

    return Scaffold(
      backgroundColor: AppTokens.backgroundFor(context),
      appBar: AppBar(
        title: Text(AppCopy.text('uia2a24532')),
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: ResponsiveContent(
        maxWidth: 840,
        padding: EdgeInsets.zero,
        child: FileDetailsBody(item: item),
      ),
    );
  }
}
