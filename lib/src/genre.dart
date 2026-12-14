/// Підтримувані музичні жанри та їхні ваги для рекомендацій.
enum MusicGenre {
  /// Рок-музика.
  rock('Рок', 3),

  /// Джазова музика.
  jazz('Джаз', 2),

  /// Електронна музика.
  electronic('Електронна музика', 4);

  /// Створює жанр із назвою та вагою рекомендації.
  const MusicGenre(this.displayName, this.discoveryWeight);

  /// Назва жанру для відображення користувачеві.
  final String displayName;

  /// Умовна вага жанру для рекомендацій.
  final int discoveryWeight;

  /// Повертає назву жанру та його вагу у вигляді тексту.
  String get recommendation => '$displayName: вага $discoveryWeight';
}
