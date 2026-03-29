import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

int _testStorageCounter = 0;

Future<GetStorage> initTestStorage(String container) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final rootDir = await Directory.systemTemp.createTemp('unishare_test_storage_');
  final uniqueContainer =
      '${container}_${DateTime.now().microsecondsSinceEpoch}_${_testStorageCounter++}';
  PathProviderPlatform.instance = _FakePathProviderPlatform(rootDir.path);
  await GetStorage.init(uniqueContainer);
  final storage = GetStorage(uniqueContainer);
  await storage.erase();
  await storage.save();
  return storage;
}

class _FakePathProviderPlatform extends PathProviderPlatform {
  _FakePathProviderPlatform(this.rootPath);

  final String rootPath;

  @override
  Future<String?> getTemporaryPath() async => rootPath;

  @override
  Future<String?> getApplicationSupportPath() async => rootPath;

  @override
  Future<String?> getLibraryPath() async => rootPath;

  @override
  Future<String?> getApplicationDocumentsPath() async => rootPath;

  @override
  Future<String?> getApplicationCachePath() async => rootPath;

  @override
  Future<String?> getExternalStoragePath() async => rootPath;

  @override
  Future<List<String>?> getExternalCachePaths() async =>
      <String>[rootPath];

  @override
  Future<List<String>?> getExternalStoragePaths({StorageDirectory? type}) async =>
      <String>[rootPath];

  @override
  Future<String?> getDownloadsPath() async => rootPath;
}
