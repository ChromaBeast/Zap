import 'dart:io';

import 'package:material_ui/material_ui.dart';

/// Resolves whether [path] exists on disk asynchronously, so `build` never
/// touches the file system. [builder] gets `null` until the first check
/// completes; the result is cached per path and re-checked only when the path
/// changes.
class FileExistsBuilder extends StatefulWidget {
  const FileExistsBuilder({
    super.key,
    required this.path,
    required this.builder,
  });

  final String? path;
  final Widget Function(BuildContext context, bool? exists) builder;

  @override
  State<FileExistsBuilder> createState() => _FileExistsBuilderState();
}

class _FileExistsBuilderState extends State<FileExistsBuilder> {
  bool? _exists;

  @override
  void initState() {
    super.initState();
    _check();
  }

  @override
  void didUpdateWidget(covariant FileExistsBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) _check();
  }

  void _check() {
    final path = widget.path;
    if (path == null || path.isEmpty) {
      _exists = false;
      return;
    }
    _exists = null;
    File(path).exists().then((exists) {
      if (mounted && widget.path == path) setState(() => _exists = exists);
    }).catchError((Object _) {
      if (mounted && widget.path == path) setState(() => _exists = false);
    });
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _exists);
}
