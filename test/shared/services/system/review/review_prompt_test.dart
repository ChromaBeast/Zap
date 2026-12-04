import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:zap/shared/services/system/review/review_prompt.dart';

class _MapStorage extends Fake implements GetStorage {
  final values = <String, dynamic>{};

  @override
  T? read<T>(String key) => values[key] as T?;

  @override
  Future<void> write(String key, dynamic value) async => values[key] = value;
}

class _FakeReview extends Fake implements InAppReview {
  _FakeReview({this.available = true});
  final bool available;
  int requests = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<void> requestReview() async => requests++;
}

void main() {
  late _MapStorage storage;
  late _FakeReview review;
  var now = DateTime(2026, 12, 4);

  ReviewPrompt prompt() =>
      ReviewPrompt(storage: storage, review: review, now: () => now);

  setUp(() {
    storage = _MapStorage();
    review = _FakeReview();
    now = DateTime(2026, 12, 4);
  });

  test('asks once the third distinct transfer succeeds', () async {
    expect(await prompt().recordSuccess('a'), isFalse);
    expect(await prompt().recordSuccess('a'), isFalse, reason: 'same row');
    expect(await prompt().recordSuccess('b'), isFalse);
    expect(await prompt().recordSuccess('c'), isTrue);
    expect(review.requests, 1);
  });

  test('waits 90 days before asking again', () async {
    for (final id in ['a', 'b', 'c']) {
      await prompt().recordSuccess(id);
    }
    now = now.add(const Duration(days: 30));
    expect(await prompt().recordSuccess('d'), isFalse);
    now = now.add(const Duration(days: 61));
    expect(await prompt().recordSuccess('e'), isTrue);
    expect(review.requests, 2);
  });

  test('does nothing where the store prompt is unavailable', () async {
    review = _FakeReview(available: false);
    for (final id in ['a', 'b', 'c']) {
      expect(await prompt().recordSuccess(id), isFalse);
    }
    expect(review.requests, 0);
  });
}
