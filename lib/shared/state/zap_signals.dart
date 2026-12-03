part of 'zap.dart';

class AppSubscription {
  AppSubscription(this._dispose);

  final VoidCallback _dispose;

  void dispose() => _dispose();
}

AppSubscription listenSignal<T>(
    Listenable rx, void Function(T value) callback) {
  T currentValue() {
    final dynamic dynamicReactive = rx;
    return dynamicReactive.value as T;
  }

  void listener() => callback(currentValue());
  rx.addListener(listener);
  return AppSubscription(() => rx.removeListener(listener));
}

class AppSignal<T> extends ChangeNotifier {
  AppSignal(this._value);

  T _value;
  final StreamController<T> _streamController = StreamController<T>.broadcast();
  final List<StreamSubscription<T>> _subscriptions = [];

  T get value {
    _ReactiveTracker.current?.add(this);
    return _value;
  }

  set value(T next) {
    if (identical(_value, next) || _value == next) return;
    _value = next;
    _streamController.add(next);
    notifyListeners();
  }

  Stream<T> get stream => _streamController.stream;

  void bindStream(Stream<T> stream) {
    final sub = stream.listen((next) => value = next);
    _subscriptions.add(sub);
  }

  @override
  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
    _streamController.close();
    super.dispose();
  }
}

class NullableAppSignal<T> extends AppSignal<T?> {
  NullableAppSignal([super.value]);
}

class AppSignalList<E> extends ListBase<E> with ChangeNotifier {
  AppSignalList([Iterable<E> values = const []]) : _items = List<E>.of(values);

  final List<E> _items;
  final StreamController<List<E>> _streamController =
      StreamController<List<E>>.broadcast();
  int _revision = 0;

  /// Bumped on every mutation. [value] returns one shared immutable snapshot
  /// per revision, so callers caching derived data can key on this cheaply.
  int get revision {
    _ReactiveTracker.current?.add(this);
    return _revision;
  }

  @override
  void dispose() {
    _streamController.close();
    super.dispose();
  }

  List<E>? _snapshot;
  int _snapshotRevision = -1;

  /// An immutable snapshot of the items. Rebuilt only after a mutation, so
  /// repeated reads between changes share one copy instead of copying O(n)
  /// each time; callers holding an earlier snapshot never see it change.
  List<E> get value {
    _ReactiveTracker.current?.add(this);
    final cached = _snapshot;
    if (cached != null && _snapshotRevision == _revision) return cached;
    final snapshot = List<E>.unmodifiable(_items);
    _snapshot = snapshot;
    _snapshotRevision = _revision;
    return snapshot;
  }

  set value(List<E> next) {
    _items
      ..clear()
      ..addAll(next);
    _changed();
  }

  Stream<List<E>> get stream => _streamController.stream;

  StreamSubscription<List<E>> listen(
    void Function(List<E> event) onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return stream.listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  int get length {
    _ReactiveTracker.current?.add(this);
    return _items.length;
  }

  @override
  set length(int newLength) {
    _items.length = newLength;
    _changed();
  }

  @override
  E operator [](int index) {
    _ReactiveTracker.current?.add(this);
    return _items[index];
  }

  @override
  void operator []=(int index, E value) {
    _items[index] = value;
    _changed();
  }

  @override
  void add(E element) {
    _items.add(element);
    _changed();
  }

  @override
  void addAll(Iterable<E> iterable) {
    _items.addAll(iterable);
    _changed();
  }

  @override
  void clear() {
    _items.clear();
    _changed();
  }

  void assignAll(Iterable<E> values) {
    _items
      ..clear()
      ..addAll(values);
    _changed();
  }

  void refresh() => _changed();

  void _changed() {
    _revision += 1;
    // Only build a snapshot copy when someone is listening to the stream.
    if (_streamController.hasListener) {
      _streamController.add(List<E>.unmodifiable(_items));
    }
    notifyListeners();
  }
}

class AppSignalMap<K, V> extends MapBase<K, V> with ChangeNotifier {
  AppSignalMap([Map<K, V> values = const {}]) : _items = Map<K, V>.of(values);

  final Map<K, V> _items;

  @override
  V? operator [](Object? key) {
    _ReactiveTracker.current?.add(this);
    return _items[key];
  }

  @override
  void operator []=(K key, V value) {
    _items[key] = value;
    notifyListeners();
  }

  @override
  void clear() {
    _items.clear();
    notifyListeners();
  }

  @override
  Iterable<K> get keys {
    _ReactiveTracker.current?.add(this);
    return _items.keys;
  }

  void assignAll(Map<K, V> values) {
    _items
      ..clear()
      ..addAll(values);
    notifyListeners();
  }

  @override
  V? remove(Object? key) {
    final removed = _items.remove(key);
    notifyListeners();
    return removed;
  }
}

class AppSignalSet<E> extends SetBase<E> with ChangeNotifier {
  AppSignalSet([Iterable<E> values = const {}]) : _items = Set<E>.of(values);

  final Set<E> _items;

  @override
  bool add(E value) {
    final changed = _items.add(value);
    if (changed) notifyListeners();
    return changed;
  }

  @override
  bool contains(Object? element) {
    _ReactiveTracker.current?.add(this);
    return _items.contains(element);
  }

  @override
  Iterator<E> get iterator {
    _ReactiveTracker.current?.add(this);
    return _items.iterator;
  }

  @override
  int get length {
    _ReactiveTracker.current?.add(this);
    return _items.length;
  }

  @override
  E? lookup(Object? element) => _items.lookup(element);

  @override
  bool remove(Object? value) {
    final changed = _items.remove(value);
    if (changed) notifyListeners();
    return changed;
  }

  @override
  Set<E> toSet() => Set<E>.of(_items);
}

typedef AppSignalBool = AppSignal<bool>;
typedef AppSignalInt = AppSignal<int>;
typedef AppSignalDouble = AppSignal<double>;
typedef AppSignalString = AppSignal<String>;

NullableAppSignal<String> nullableAppSignalString([String? value]) =>
    NullableAppSignal<String>(value);
