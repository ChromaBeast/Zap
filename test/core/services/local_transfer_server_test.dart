import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/services/local_transfer_server.dart';
import 'package:dio/dio.dart';

void main() {
  late LocalTransferServer server;
  late File testFile;
  final String testFilePath = '${Directory.systemTemp.path}/test_file.txt';

  setUp(() async {
    server = LocalTransferServer();
    testFile = File(testFilePath);
    await testFile.writeAsString('Hello, UniShare!');
  });

  tearDown(() async {
    await server.stopServer();
    if (await testFile.exists()) {
      await testFile.delete();
    }
  });

  test('LocalTransferServer should serve file content correctly', () async {
    final port = await server.startServer(testFilePath);
    expect(port, greaterThan(0));

    final dio = Dio();
    final response = await dio.get('http://localhost:$port/download');

    expect(response.statusCode, 200);
    expect(response.headers.value('Content-Type'), 'application/octet-stream');
    expect(response.data, 'Hello, UniShare!');
  });

  test('LocalTransferServer should return 404 if file does not exist', () async {
    await testFile.delete();
    final port = await server.startServer(testFilePath);

    final dio = Dio();
    try {
      await dio.get('http://localhost:$port/download');
      fail('Should have thrown DioException');
    } on DioException catch (e) {
      expect(e.response?.statusCode, 404);
    }
  });
}
