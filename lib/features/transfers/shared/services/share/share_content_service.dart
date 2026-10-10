import 'package:zap/l10n/app_copy.dart';
import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:zap/shared/models/shareable_file.dart';

class ShareContentService {
  static const maxBytes = 64 * 1024;
  static bool isWebLink(String text) {
    final uri = Uri.tryParse(text.trim());
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty &&
        !text.trim().contains(RegExp(r'\s'));
  }

  static String? validate(String text, ShareContentKind kind) {
    if (text.trim().isEmpty) return AppCopy.text('ui6749c5ea');
    if (utf8.encode(text).length > maxBytes) return AppCopy.text('ui403528f5');
    if (kind == ShareContentKind.link && !isWebLink(text)) {
      return AppCopy.text('uibafcdd26');
    }
    return null;
  }

  Future<ShareableFile> prepare(String text, ShareContentKind kind,
      {Directory? directory}) async {
    final error = validate(text, kind);
    if (error != null) throw FormatException(error);
    final root = directory ?? await getApplicationSupportDirectory();
    final folder = Directory(p.join(root.path, '.zap-temp'));
    await folder.create(recursive: true);
    final name = '${kind.name}_${const Uuid().v4()}.txt';
    final file = File(p.join(folder.path, name));
    await file.writeAsString(kind == ShareContentKind.link ? text.trim() : text,
        flush: true);
    return ShareableFile(
        name: name,
        size: await file.length(),
        path: file.path,
        contentKind: kind);
  }

  static Future<String> read(String path) async {
    final file = File(path);
    if (await file.length() > maxBytes) {
      throw const FormatException('Content is too large to preview.');
    }
    final bytes = await file
        .openRead(0, maxBytes + 1)
        .fold<List<int>>([], (all, chunk) => all..addAll(chunk));
    if (bytes.length > maxBytes) {
      throw const FormatException('Content is too large to preview.');
    }
    return utf8.decode(bytes);
  }

  static Future<void> cleanupSource(String? path) async {
    if (path == null) return;
    final root = await getApplicationSupportDirectory();
    final managed = p.normalize(p.join(root.path, '.zap-temp'));
    if (!p.equals(p.normalize(p.dirname(path)), managed)) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
