import 'package:file_picker/file_picker.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class FilePickerService extends AppResource {
  Future<FilePickerResult?> pickFile() async {
    return await FilePicker.pickFiles(
      withData: kIsWeb,
    );
  }
}
