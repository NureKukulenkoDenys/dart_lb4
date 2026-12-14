import 'identifiable.dart';

/// Узагальнене сховище сутностей із доступом за ідентифікатором.
final class Repository<T extends Identifiable> {
  /// Створює порожнє сховище.
  Repository();

  final Map<String, T> _items = <String, T>{};

  /// Додає сутність або замінює запис із таким самим ідентифікатором.
  void add(T item) => _items[item.id] = item;

  /// Повертає сутність за ідентифікатором або null, якщо її немає.
  T? findById(String id) => _items[id];

  /// Повертає сутності, які відповідають переданій умові.
  Iterable<T> where(bool Function(T) predicate) =>
      _items.values.where(predicate);

  /// Повертає незмінний список усіх сутностей.
  List<T> get all => List<T>.unmodifiable(_items.values);

  /// Кількість сутностей у сховищі.
  int get length => _items.length;
}
