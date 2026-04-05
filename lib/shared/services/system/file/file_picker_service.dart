import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class FilePickerService extends GetxService {
  Future<FilePickerResult?> pickFile() async {
    return await FilePicker.pickFiles(
      withData: kIsWeb,
    );
  }
}
