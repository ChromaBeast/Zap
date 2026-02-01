import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';

class FilePickerService extends GetxService {
  Future<FilePickerResult?> pickFile() async {
    return await FilePicker.platform.pickFiles();
  }
}
