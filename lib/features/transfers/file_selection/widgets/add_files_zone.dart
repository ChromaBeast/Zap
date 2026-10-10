import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';

/// Opens the native picker; this surface does not accept OS file drops.
class AddFilesZone extends StatelessWidget {
  const AddFilesZone({super.key, required this.controller});
  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space20,
          vertical: AppTokens.space12,
        ),
        child: Material(
          color: AppTokens.cardFor(context),
          borderRadius: BorderRadius.circular(AppTokens.r16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => controller.pickFiles(type: FileType.any),
            focusColor: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.space24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.create_new_folder_outlined,
                      size: 32, color: AppTokens.textFor(context)),
                  const SizedBox(height: AppTokens.space12),
                  Text(AppCopy.text('ui138f40b0'),
                      style: AppTokens.titleLg.copyWith(
                        color: AppTokens.textFor(context),
                      )),
                  const SizedBox(height: AppTokens.space4),
                  Text(
                    AppCopy.text('ui43efba47'),
                    textAlign: TextAlign.center,
                    style: AppTokens.bodyMd.copyWith(
                      color: AppTokens.mutedTextFor(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
