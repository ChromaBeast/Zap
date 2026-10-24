import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/storage/secure_storage_service.dart';

class SendAuth extends Fake implements AuthService {
  @override
  User? get currentUser => null;
}

class SendDevice extends Fake implements DeviceService {
  @override
  String get currentDeviceId => 'sender';
}

class SendStorage extends SecureStorageService {
  final values = <String, String>{};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

class SendRecovery extends TransferRecoveryService {
  @override
  void onInit() {}
  @override
  void upsertJob(TransferRecoveryJob job) {}
  @override
  void removeTransferIds(Iterable<String> transferIds) {}
}

class SendHttp extends Fake implements HttpClient {
  SendHttp(this.acceptedIds);
  final List<String> Function() acceptedIds;
  bool reject = false;
  Object? requestError;
  Object? uploadError;
  int uploads = 0;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _Request(() {
        if (url.path.endsWith('capabilities')) {
          return '{}';
        }
        return '{"nextChunkIndex":0}';
      });

  @override
  Future<HttpClientRequest> postUrl(Uri url) async {
    if (url.path.endsWith('request') && requestError != null) {
      throw requestError!;
    }
    return _Request(() => url.path.endsWith('request')
        ? jsonEncode({'acceptedFileIds': reject ? [] : acceptedIds()})
        : '{}');
  }

  @override
  Future<HttpClientRequest> putUrl(Uri url) async => _Request(() {
        uploads++;
        if (uploadError != null) throw uploadError!;
        return '{}';
      });

  @override
  void close({bool force = false}) {}
}

class _Headers extends Fake implements HttpHeaders {
  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {}
}

class _Request extends Fake implements HttpClientRequest {
  _Request(this.body);
  final String Function() body;
  @override
  HttpHeaders get headers => _Headers();
  @override
  void write(Object? object) {}
  @override
  Future<HttpClientResponse> close() async => _Response(body());
}

class _Response extends Stream<List<int>> implements HttpClientResponse {
  _Response(this.body);
  final String body;
  @override
  int get statusCode => HttpStatus.ok;
  @override
  StreamSubscription<List<int>> listen(void Function(List<int>)? onData,
          {Function? onError, void Function()? onDone, bool? cancelOnError}) =>
      Stream.value(utf8.encode(body)).listen(onData,
          onError: onError, onDone: onDone, cancelOnError: cancelOnError);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
