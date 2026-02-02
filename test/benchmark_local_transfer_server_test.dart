import 'dart:io';
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/services/local_transfer_server.dart';

void main() {
  test('Benchmark LocalTransferServer', () async {
    final server = LocalTransferServer();
    final testFilePath = '${Directory.systemTemp.path}/benchmark_test_file.bin';
    final testFile = File(testFilePath);

    // Create a 1MB file
    final data = List.generate(1024 * 1024, (index) => index % 256);
    await testFile.writeAsBytes(data);

    try {
      final port = await server.startServer(testFilePath);
      print('Server started on port $port');

      final dio = Dio();
      final stopwatch = Stopwatch()..start();

      // Number of concurrent requests
      const int requestCount = 50;

      final futures = <Future>[];
      for (int i = 0; i < requestCount; i++) {
        futures.add(dio.get(
          'http://localhost:$port/download',
          options: Options(responseType: ResponseType.bytes),
        ));
      }

      await Future.wait(futures);
      stopwatch.stop();

      print('BENCHMARK_RESULT: Processed $requestCount requests in ${stopwatch.elapsedMilliseconds} ms');

    } catch (e) {
      print('Error: $e');
      rethrow;
    } finally {
      await server.stopServer();
      if (await testFile.exists()) {
        await testFile.delete();
      }
    }
  });
}
