import 'dart:io';
import 'package:get/get.dart' as get_x;
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';

class LocalTransferServer {
  HttpServer? _server;
  final int _port = 0; // 0 lets OS choose an available port

  Future<int> startServer(String filePath) async {
    final app = Router();

    app.options('/download', (Request request) {
      return Response.ok(null, headers: {
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Methods': 'GET, OPTIONS',
        'Access-Control-Allow-Headers': '*',
      });
    });

    app.get('/download', (Request request) async {
      final file = File(filePath);
      if (!await file.exists()) {
        return Response.notFound('File not found');
      }

      final stream = file.openRead();
      final length = await file.length();

      return Response.ok(
        stream,
        headers: {
          'Content-Type': 'application/octet-stream',
          'Content-Length': length.toString(),
          'Content-Disposition':
              'attachment; filename="${file.uri.pathSegments.last}"',
          'Access-Control-Allow-Origin': '*',
        },
      );
    });

    final handler =
        Pipeline().addMiddleware(logRequests()).addHandler(app.call);

    _server = await shelf_io.serve(handler, InternetAddress.anyIPv4, _port);
    get_x.Get.log(
        'Serving at http://${_server!.address.host}:${_server!.port}');
    return _server!.port;
  }

  Future<void> stopServer() async {
    await _server?.close(force: true);
    _server = null;
  }
}
