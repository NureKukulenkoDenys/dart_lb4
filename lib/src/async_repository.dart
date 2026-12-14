import 'identifiable.dart';

/// Асинхронне сховище сутностей з імітацією затримки I/O.
final class AsyncRepository<T extends Identifiable> {
  /// Створює порожнє сховище з указаною затримкою операцій.
  AsyncRepository({this.latency = const Duration(milliseconds: 20)});

  /// Тривалість імітованої затримки.
  final Duration latency;

  final Map<String, T> _items = <String, T>{};

  /// Зберігає сутність або оновлює наявний запис із таким id.
  Future<void> save(T item) async {
    await Future<void>.delayed(latency);
    _items[item.id] = item;
  }

  /// Повертає сутність за id або null, якщо її немає.
  Future<T?> load(String id) async {
    await Future<void>.delayed(latency);
    return _items[id];
  }

  /// Видаляє сутність; повертає true, якщо запис існував.
  Future<bool> delete(String id) async {
    await Future<void>.delayed(latency);
    return _items.remove(id) != null;
  }

  /// Завантажує незмінний список усіх наявних сутностей.
  Future<List<T>> loadAll() async {
    await Future<void>.delayed(latency);
    return List<T>.unmodifiable(_items.values);
  }

  /// Поточна кількість записів у пам’яті.
  int get length => _items.length;

  /// Ліниво передає знімок записів потоком після початку підписки.
  Stream<T> watchAll({
    Duration interval = const Duration(milliseconds: 10),
    void Function()? onStart,
  }) async* {
    onStart?.call();
    for (final item in List<T>.of(_items.values)) {
      await Future<void>.delayed(interval);
      yield item;
    }
  }
}
