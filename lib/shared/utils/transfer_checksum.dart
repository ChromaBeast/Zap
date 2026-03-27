import 'dart:async';
import 'dart:io' show File;
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:file_picker/file_picker.dart';

import 'package:unishare_app/shared/models/shareable_file.dart';

class TransferChecksum {
  const TransferChecksum._();

  static Future<String?> sha256ForShareableFile(ShareableFile item) {
    return sha256ForPlatformFile(item.file);
  }

  static Future<String?> sha256ForPlatformFile(PlatformFile file) async {
    if (file.path != null && file.path!.isNotEmpty) {
      return sha256ForFilePath(file.path!);
    }
    if (file.bytes != null) {
      return sha256ForBytes(file.bytes!);
    }
    return null;
  }

  static Future<String?> sha256ForFilePath(String path) async {
    final file = File(path);
    if (!await file.exists()) return null;
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString();
  }

  static Future<String> sha256ForBytes(Uint8List bytes) async {
    return sha256.convert(bytes).toString();
  }
}
