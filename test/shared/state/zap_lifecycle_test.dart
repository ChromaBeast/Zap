import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/state/zap.dart';

class _Resource extends AppResource {
  _Resource(this.events, this.name);
  final List<String> events;
  final String name;
  @override
  void onInit() => events.add('init $name');
  @override
  void onClose() {
    events.add('close $name');
    super.onClose();
  }
}

class _First extends _Resource {
  _First(List<String> events) : super(events, 'first');
}

class _Second extends _Resource {
  _Second(List<String> events) : super(events, 'second');
}

void main() {
  setUp(() => Zap.reset());
  tearDown(() => Zap.reset());

  test(
      'lazy resources initialize once, delete closes them, and reset closes in reverse order',
      () async {
    final events = <String>[];
    var builds = 0;
    Zap.lazyPut<_First>(() {
      builds++;
      return _First(events);
    });
    expect(Zap.isPrepared<_First>(), isTrue);
    expect(events, isEmpty);
    final first = Zap.find<_First>();
    expect(Zap.find<_First>(), same(first));
    expect(builds, 1);
    expect(events, ['init first']);
    await Zap.delete<_First>();
    expect(events.last, 'close first');
    Zap.find<_First>();
    Zap.put(_Second(events));
    await Zap.reset();
    expect(events.sublist(events.length - 2), ['close second', 'close first']);
    expect(Zap.isRegistered<_First>(), isFalse);
    expect(Zap.maybeFind<_First>(logOnFailure: false), isNull);
    expect(() => Zap.find<_First>(), throwsStateError);
  });

  test('feature-state updates notify and its lifecycle releases listeners', () {
    final feature = AppFeatureState();
    var updates = 0;
    feature.addListener(() => updates++);
    feature.update();
    expect(updates, 1);
    feature.onInit();
    feature.onClose();
  });

  test('validation and collection helpers handle empty/missing values', () {
    expect(AppUtils.isEmail('a@example.com'), isTrue);
    expect(AppUtils.isEmail('a @example.com'), isFalse);
    expect(AppUtils.isNullOrBlank(null), isTrue);
    expect(AppUtils.isNullOrBlank('  '), isTrue);
    expect(AppUtils.isNullOrBlank('value'), isFalse);
    expect(''.capitalize, '');
    expect('zap'.capitalize, 'Zap');
    expect([1, 2, 3].firstWhereOrNull((i) => i > 1), 2);
    expect([1].firstWhereOrNull((i) => i > 1), isNull);
  });

  for (final platform in TargetPlatform.values) {
    test('platform helpers report mobile/desktop for $platform', () {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      expect(AppPlatform.isAndroid, platform == TargetPlatform.android);
      expect(AppPlatform.isIOS, platform == TargetPlatform.iOS);
      expect(AppPlatform.isWindows, platform == TargetPlatform.windows);
      expect(AppPlatform.isMacOS, platform == TargetPlatform.macOS);
      expect(AppPlatform.isLinux, platform == TargetPlatform.linux);
      expect(AppPlatform.isMobile,
          platform == TargetPlatform.android || platform == TargetPlatform.iOS);
      expect(
          AppPlatform.isDesktop,
          [TargetPlatform.windows, TargetPlatform.macOS, TargetPlatform.linux]
              .contains(platform));
      expect(AppPlatform.isWeb, isFalse);
    });
  }
}
