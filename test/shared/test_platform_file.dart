import 'dart:io';
import 'dart:typed_data';
import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';

final class TestPlatformFile extends PlatformFile {
  TestPlatformFile(
      {required this.name, required this.size, this.bytes, this.path});
  @override
  final String name;
  final int size;
  final Uint8List? bytes;
  @override
  final String? path;
  @override
  Uri get uri => path == null ? Uri.parse('memory:$name') : Uri.file(path!);
  @override
  XFile get xFile =>
      path == null ? XFile.fromData(bytes!, name: name) : XFile(path!);
  @override
  int? lengthSync() => size;
  @override
  Future<int?> length() async => size;
  @override
  Future<Uint8List> readAsBytes() async =>
      bytes ?? File(path!).readAsBytesSync();
  @override
  Stream<Uint8List> readAsByteStream() =>
      xFile.openRead().map(Uint8List.fromList);
}
