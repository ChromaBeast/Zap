import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/features/transfers/shared/services/share/share_content_service.dart';
import 'package:zap/shared/models/share_content_kind.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class ShareContentPreview extends StatefulWidget {
  const ShareContentPreview(
      {super.key, required this.path, required this.kind});
  final String path;
  final ShareContentKind kind;
  @override
  State<ShareContentPreview> createState() => _ShareContentPreviewState();
}

class _ShareContentPreviewState extends State<ShareContentPreview> {
  late final Future<String> _content = ShareContentService.read(widget.path);
  @override
  Widget build(BuildContext context) => FutureBuilder<String>(
      future: _content,
      builder: (context, snapshot) {
        if (snapshot.hasError) return Text(AppCopy.text('uib46dd872'));
        if (!snapshot.hasData) return const LinearProgressIndicator();
        final text = snapshot.data!;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 300),
              child: SingleChildScrollView(child: SelectableText(text))),
          const SizedBox(height: 12),
          Wrap(spacing: 12, children: [
            FilledButton.icon(
                icon: const Icon(LucideIcons.copy),
                label: Text(AppCopy.text('ui658f3664')),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: text));
                  AppToast.success(AppCopy.text('uibd385078'));
                }),
            if (widget.kind == ShareContentKind.link &&
                ShareContentService.isWebLink(text))
              OutlinedButton.icon(
                  icon: const Icon(LucideIcons.external_link),
                  label: Text(AppCopy.text('ui173a8def')),
                  onPressed: () async {
                    try {
                      if (!await launchUrl(Uri.parse(text.trim()),
                          mode: LaunchMode.externalApplication)) {
                        AppToast.error(AppCopy.text('ui1ecc4ef9'));
                      }
                    } catch (_) {
                      AppToast.error(AppCopy.text('ui1ecc4ef9'));
                    }
                  }),
          ]),
        ]);
      });
}
