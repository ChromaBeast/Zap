import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_dialog_gate.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_presence_limits.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_request_limiter.dart';

void main() {
  group('presence limits', () {
    final now = DateTime(2030, 1, 1, 12);
    int ms(Duration d) => now.add(d).millisecondsSinceEpoch;

    test('caps far-future expiry to two minutes', () {
      final capped = OfflineNearbyPresenceLimits.clampExpiry(
          ms(const Duration(days: 3650)),
          now: now);
      expect(capped, now.add(const Duration(minutes: 2)));
    });

    test('keeps sane expiry and rejects past/invalid', () {
      final soon = ms(const Duration(seconds: 30));
      expect(OfflineNearbyPresenceLimits.clampExpiry(soon, now: now),
          DateTime.fromMillisecondsSinceEpoch(soon));
      expect(
          OfflineNearbyPresenceLimits.clampExpiry(
              ms(-const Duration(seconds: 1)),
              now: now),
          isNull);
      expect(OfflineNearbyPresenceLimits.clampExpiry('9', now: now), isNull);
      expect(OfflineNearbyPresenceLimits.clampExpiry(double.nan, now: now),
          isNull);
      expect(OfflineNearbyPresenceLimits.clampExpiry(double.infinity, now: now),
          isNull);
    });

    test('validates string and port fields', () {
      expect(OfflineNearbyPresenceLimits.boundedString('a', 3), 'a');
      expect(OfflineNearbyPresenceLimits.boundedString('', 3), isNull);
      expect(OfflineNearbyPresenceLimits.boundedString('abcd', 3), isNull);
      expect(OfflineNearbyPresenceLimits.boundedString(5, 3), isNull);
      expect(OfflineNearbyPresenceLimits.port(8080), 8080);
      expect(OfflineNearbyPresenceLimits.port(0), isNull);
      expect(OfflineNearbyPresenceLimits.port(70000), isNull);
      expect(OfflineNearbyPresenceLimits.port('80'), isNull);
    });

    test('peer cache evicts oldest beyond 64', () {
      final cache = <String, int>{};
      for (var i = 0; i < 100; i++) {
        OfflineNearbyPresenceLimits.insertCapped(cache, 'k$i', i);
      }
      expect(cache.length, 64);
      expect(cache.containsKey('k0'), isFalse);
      expect(cache.containsKey('k99'), isTrue);
      // Refreshing a key makes it the newest.
      OfflineNearbyPresenceLimits.insertCapped(cache, 'k36', 1);
      OfflineNearbyPresenceLimits.insertCapped(cache, 'new', 1);
      expect(cache.containsKey('k36'), isTrue);
      expect(cache.containsKey('k37'), isFalse);
    });
  });

  group('request limiter', () {
    final t0 = DateTime(2030, 1, 1);

    test('allows at most 3 pending prompts', () {
      final l = OfflineNearbyRequestLimiter();
      expect(l.tryAcquire('a', now: t0), isTrue);
      expect(l.tryAcquire('b', now: t0), isTrue);
      expect(l.tryAcquire('c', now: t0), isTrue);
      expect(l.tryAcquire('d', now: t0), isFalse);
      l.release('a');
      expect(l.tryAcquire('d', now: t0), isTrue);
    });

    test('one source cannot hold every slot', () {
      final l = OfflineNearbyRequestLimiter();
      expect(l.tryAcquire('a', now: t0), isTrue);
      expect(l.tryAcquire('a', now: t0), isTrue);
      expect(l.tryAcquire('a', now: t0), isFalse);
      expect(l.tryAcquire('b', now: t0), isTrue);
      l.release('b');
      l.release('b'); // a stray release frees nobody else's slot
      expect(l.pending, 2);
    });

    test('limits one source to 10 per minute, then recovers', () {
      final l = OfflineNearbyRequestLimiter();
      for (var i = 0; i < 10; i++) {
        expect(l.tryAcquire('ip', now: t0), isTrue);
        l.release('ip');
      }
      expect(l.tryAcquire('ip', now: t0), isFalse);
      expect(l.pending, 0);
      expect(l.tryAcquire('other', now: t0), isTrue);
      l.release('other');
      expect(
          l.tryAcquire('ip', now: t0.add(const Duration(seconds: 61))), isTrue);
    });

    test('global limit applies across sources', () {
      final l = OfflineNearbyRequestLimiter();
      for (var i = 0; i < 30; i++) {
        expect(l.tryAcquire('ip${i % 5}x$i', now: t0), isTrue);
        l.release('ip${i % 5}x$i');
      }
      expect(l.tryAcquire('fresh', now: t0), isFalse);
    });

    test('rejected attempts reserve nothing', () {
      final l = OfflineNearbyRequestLimiter(maxPending: 1);
      expect(l.tryAcquire('a', now: t0), isTrue);
      expect(l.tryAcquire('a', now: t0), isFalse);
      expect(l.pending, 1);
      l.release('a');
      l.release('a');
      expect(l.pending, 0);
    });
  });

  group('dialog gate', () {
    test('returns immediately when no dialog is open', () async {
      var polls = 0;
      await waitForDialogSlot(isDialogOpen: () {
        polls++;
        return false;
      });
      expect(polls, 1);
    });

    test('waits until the open dialog closes', () async {
      var open = true;
      Future<void>.delayed(
          const Duration(milliseconds: 60), () => open = false);
      await waitForDialogSlot(
        isDialogOpen: () => open,
        poll: const Duration(milliseconds: 10),
      );
      expect(open, isFalse);
    });

    test('is bounded when the dialog never closes', () async {
      final sw = Stopwatch()..start();
      await waitForDialogSlot(
        isDialogOpen: () => true,
        timeout: const Duration(milliseconds: 80),
        poll: const Duration(milliseconds: 10),
      );
      expect(sw.elapsedMilliseconds, lessThan(1000));
    });
  });
}
