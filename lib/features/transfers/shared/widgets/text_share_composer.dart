import 'package:zap/l10n/app_copy.dart';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/core/theme/desktop_platform.dart';
import 'package:zap/core/widgets/adaptive_sheet.dart';
import 'package:zap/core/widgets/app_sheet_header.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/share/share_content_service.dart';
import 'package:zap/shared/models/share_content_kind.dart';
import 'package:zap/shared/state/zap.dart';

class TextShareComposer extends StatefulWidget {
  const TextShareComposer({super.key, this.initialText = ''});
  final String initialText;
  static Future<void> show(BuildContext context, {String initialText = ''}) =>
      showAdaptiveSheet<void>(
          context: context,
          isScrollControlled: true,
          builder: (_) => TextShareComposer(initialText: initialText));
  @override
  State<TextShareComposer> createState() => _TextShareComposerState();
}

class _TextShareComposerState extends State<TextShareComposer> {
  late final _text = TextEditingController(text: widget.initialText);
  late ShareContentKind _kind =
      ShareContentService.isWebLink(widget.initialText)
          ? ShareContentKind.link
          : ShareContentKind.text;
  String? _error;
  bool _sending = false;
  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    try {
      final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
      if (text == null || text.trim().isEmpty) {
        AppToast.info(AppCopy.text('ui545ead3e'));
        return;
      }
      if (!mounted) return;
      setState(() {
        _text.text = text;
        _error = null;
        if (ShareContentService.isWebLink(text)) _kind = ShareContentKind.link;
      });
    } catch (e) {
      Zap.log('Clipboard paste in composer failed: $e');
      AppToast.error(AppCopy.text('uicdff6b87'));
    }
  }

  Future<void> _send() async {
    final error = ShareContentService.validate(_text.text, _kind);
    setState(() => _error = error);
    if (error != null) return;
    final workflow = Zap.maybeFind<RemoteShareWorkflow>();
    if (workflow == null) {
      AppToast.error(AppCopy.text('uid36a45c0'));
      return;
    }
    if (workflow.selectedFiles.isNotEmpty) {
      final replace = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
                  title: Text(AppCopy.text('ui521fb838')),
                  content: Text(AppCopy.text('ui6d2a6275')),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: Text(AppCopy.text('ui35afca3b'))),
                    FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(AppCopy.text('uie4d54f63')))
                  ]));
      if (replace != true || !mounted) return;
    }
    setState(() => _sending = true);
    try {
      final file = await ShareContentService().prepare(_text.text, _kind);
      if (!mounted) {
        await File(file.path!).delete();
        return;
      }
      workflow.selectedFiles
        ..clear()
        ..add(file);
      Navigator.pop(context);
      await workflow.showSendTargetPicker(
          pickIfEmpty: false, allowChangeFiles: false);
    } catch (_) {
      AppToast.error(AppCopy.text('uiff76963e'));
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
          child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(
                    child: Text(AppCopy.text('ui8f185e21'),
                        style: Theme.of(context).textTheme.titleLarge)),
                if (isDesktopTarget)
                  AppSheetCloseButton(onPressed: () => Navigator.pop(context)),
              ]),
              const SizedBox(height: 16),
              SegmentedButton<ShareContentKind>(
                  segments: [
                    ButtonSegment(
                        value: ShareContentKind.text,
                        label: Text(AppCopy.text('ui3e142d5e'))),
                    ButtonSegment(
                        value: ShareContentKind.link,
                        label: Text(AppCopy.text('ui8e08e589')))
                  ],
                  selected: {
                    _kind
                  },
                  onSelectionChanged: _sending
                      ? null
                      : (value) => setState(() => _kind = value.single)),
              const SizedBox(height: 16),
              TextField(
                  controller: _text,
                  minLines: 3,
                  maxLines: 8,
                  enabled: !_sending,
                  decoration: InputDecoration(
                      labelText: AppCopy.text('ui8cffd9d1'),
                      errorText: _error,
                      suffixIcon: IconButton(
                          tooltip: AppCopy.text('ui27ad7c16'),
                          onPressed: _sending ? null : _paste,
                          icon: const Icon(LucideIcons.clipboard_paste)))),
              const SizedBox(height: 16),
              FilledButton(
                  onPressed: _sending ? null : _send,
                  child: Text(AppCopy.text('uif2d8afbf'))),
            ]),
      ));
}
