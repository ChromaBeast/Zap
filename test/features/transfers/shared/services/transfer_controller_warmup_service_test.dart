import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:zap/features/transfers/shared/services/transfer_controller_warmup_service.dart';
import 'package:zap/shared/services/device/device_service.dart';

void main() {
  group('TransferControllerWarmupService', () {
    test('warming controllers does not trigger connectivity prewarm', () async {
      var prewarmCalls = 0;
      final refreshCalls = <bool>[];

      final service = TransferControllerWarmupService(
        deviceService: _FakeDeviceService(
          onRefresh: ({required bool syncToDatabase}) async {
            refreshCalls.add(syncToDatabase);
          },
        ),
        prewarmConnectionResources: () async {
          prewarmCalls += 1;
        },
      );

      await service.warmControllers();

      expect(prewarmCalls, 0);
      expect(refreshCalls, isEmpty);
    });

    test('dedupes in-flight connectivity warmup and reruns after completion',
        () async {
      final refreshCalls = <bool>[];
      final prewarmCompleter = Completer<void>();
      var prewarmCalls = 0;

      final service = TransferControllerWarmupService(
        deviceService: _FakeDeviceService(
          onRefresh: ({required bool syncToDatabase}) async {
            refreshCalls.add(syncToDatabase);
          },
        ),
        prewarmConnectionResources: () {
          prewarmCalls += 1;
          return prewarmCompleter.future;
        },
      );

      final first = service.warmConnectivity();
      final second = service.warmConnectivity();

      expect(identical(first, second), isTrue);
      expect(prewarmCalls, 1);
      expect(refreshCalls, [false]);

      prewarmCompleter.complete();
      await first;
      await second;

      final third = service.warmConnectivity();
      expect(prewarmCalls, 2);
      await third;
      expect(refreshCalls, [false, false]);
    });
  });
}

class _FakeDeviceService extends DeviceService {
  _FakeDeviceService({required this.onRefresh})
      : super(
          db: _MockFirebaseDatabase(),
          auth: _MockFirebaseAuth(),
        );

  final Future<void> Function({required bool syncToDatabase}) onRefresh;

  @override
  Future<void> refreshNetworkContext({bool syncToDatabase = true}) {
    return onRefresh(syncToDatabase: syncToDatabase);
  }
}

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}

class _MockFirebaseDatabase extends Mock implements FirebaseDatabase {}
