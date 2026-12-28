import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_saved_write.dart';

import '../../../../../../shared/get_storage_test_support.dart';

void main() {
  test('a value is in the storage file once the write returns', () async {
    final storage = await initTestStorage('saved_write');

    await writeAndWaitForStorage(storage, 'used', {'approval:r1:a': 1});

    final directory = await getApplicationDocumentsDirectory();
    final file = directory
        .listSync()
        .whereType<File>()
        .singleWhere((file) => file.path.endsWith('.gs'));
    expect(file.readAsStringSync(), contains('approval:r1:a'));
  });
}
