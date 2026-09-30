import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/shared/services/device/device_service.dart';

class _User extends Fake implements User {}

class _Auth extends Fake implements AuthService {
  @override
  User? get currentUser => _User();
}

class _FirebaseAuth extends Fake implements FirebaseAuth {
  @override
  User? get currentUser => null;
}

class _Database extends Fake implements FirebaseDatabase {}

class _Device extends DeviceService {
  _Device() : super(auth: _FirebaseAuth(), db: _Database());
  @override
  Future<void> refreshNetworkContext({bool syncToDatabase = true}) async {}
}

class _Server extends Fake implements ServerSocket {
  int closes = 0;
  @override
  int get port => 12345;
  @override
  StreamSubscription<Socket> listen(void Function(Socket)? onData,
          {Function? onError, void Function()? onDone, bool? cancelOnError}) =>
      const Stream<Socket>.empty().listen(onData);
  @override
  Future<ServerSocket> close() async {
    closes++;
    return this;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('concurrent LAN hosting starts share one bind and one listener',
      () async {
    final pending = Completer<ServerSocket>();
    var binds = 0;
    final server = _Server();
    final service = LanDirectTransportService(
      authService: _Auth(),
      deviceService: _Device(),
      bindServer: () {
        binds++;
        return pending.future;
      },
    );
    final first = service.startHosting();
    final second = service.startHosting();
    expect(binds, 1);
    pending.complete(server);
    await Future.wait([first, second]);
    expect(service.hostingPort, 12345);
    await service.stopHosting();
    expect(server.closes, 1);
  });

  test('stop during LAN binding closes the late server', () async {
    final pending = Completer<ServerSocket>();
    final server = _Server();
    final service = LanDirectTransportService(
      authService: _Auth(),
      deviceService: _Device(),
      bindServer: () => pending.future,
    );
    final start = service.startHosting();
    await service.stopHosting();
    pending.complete(server);
    await start;
    expect(service.hostingPort, isNull);
    expect(server.closes, 1);
  });

  test('restart after stop waits for stale binding before binding again',
      () async {
    final pending = Completer<ServerSocket>();
    final stale = _Server();
    final fresh = _Server();
    var binds = 0;
    final service = LanDirectTransportService(
      authService: _Auth(),
      deviceService: _Device(),
      bindServer: () => ++binds == 1 ? pending.future : Future.value(fresh),
    );
    final start = service.startHosting();
    await service.stopHosting();
    final restart = service.startHosting();
    pending.complete(stale);
    await Future.wait([start, restart]);
    expect(binds, 2);
    expect(stale.closes, 1);
    expect(service.hostingPort, 12345);
    await service.stopHosting();
    expect(fresh.closes, 1);
  });
}
