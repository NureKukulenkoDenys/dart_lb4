/// Контракт для сутностей, які мають ідентифікатор.
abstract interface class Identifiable {
  /// Ідентифікатор сутності для пошуку у сховищі.
  String get id;
}
