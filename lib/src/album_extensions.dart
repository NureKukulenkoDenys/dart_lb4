/// Допоміжні операції для підготовки назв у каталозі.
extension AlbumTitleTools on String {
  /// Прибирає крайні пробіли та замінює повторні пробіли одним.
  String get asCatalogTitle => trim().replaceAll(RegExp(r'\s+'), ' ');
}
