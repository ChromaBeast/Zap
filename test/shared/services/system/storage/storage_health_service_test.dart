import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';

void main() {
  late Directory directory;
  setUp(() async =>
      directory = await Directory.systemTemp.createTemp('zap_storage_health'));
  tearDown(() async => directory.delete(recursive: true));

  test('creates a writable folder and applies ten percent capacity headroom',
      () async {
    final service = StorageHealthService();
    final path = '${directory.path}/incoming';
    final result = await service.checkIncomingCapacity(
        directoryPath: path, bytesNeeded: 10);
    expect(result.writable, isTrue);
    expect(result.enoughSpace, isTrue);
    expect(result.requiredBytesWithHeadroom, 11);
    expect(result.availableBytes, greaterThan(100));
    expect(await File('$path/.zap_probe').exists(), isFalse);
  });

  test('unwritable destination is returned as a failure with context',
      () async {
    final path = '${directory.path}/file';
    await File(path).writeAsString('occupied');
    final result = await StorageHealthService()
        .checkIncomingCapacity(directoryPath: path, bytesNeeded: 1);
    expect(result.writable, isFalse);
    expect(result.enoughSpace, isFalse);
    expect(result.errorMessage, isNotEmpty);
  });

  test(
      'insufficient capacity blocks receive and zero-byte transfer is supported',
      () async {
    final service = StorageHealthService();
    final impossible = await service.checkIncomingCapacity(
        directoryPath: directory.path, bytesNeeded: 1 << 60);
    expect(impossible.enoughSpace, isFalse);
    expect(impossible.errorMessage, contains('Not enough free space'));
    final empty = await service.checkIncomingCapacity(
        directoryPath: directory.path, bytesNeeded: 0);
    expect(empty.enoughSpace, isTrue);
    expect(empty.headroomRatio, double.infinity);
  });
}
