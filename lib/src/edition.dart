/// Базовий тип видання музичного альбому.
sealed class AlbumEdition {
  /// Створює базову частину конкретного видання.
  const AlbumEdition();

  /// Повертає текстовий опис видання.
  String describe();
}

/// Додає позначку відтворення до студійних і концертних видань.
mixin PlaylistBadge on AlbumEdition {
  /// Повертає опис видання з позначкою `[PLAY]`.
  String get playlistBadge => '[PLAY] ${describe()}';
}

/// Студійний запис альбому.
final class StudioEdition extends AlbumEdition with PlaylistBadge {
  /// Створює студійне видання.
  const StudioEdition();

  /// Повертає опис студійного запису.
  @override
  String describe() => 'Студійний запис';
}

/// Концертний запис альбому.
final class LiveEdition extends AlbumEdition with PlaylistBadge {
  /// Створює концертне видання із зазначеним місцем запису.
  const LiveEdition(this.venue);

  /// Місце проведення концерту.
  final String venue;

  /// Повертає опис концерту з місцем проведення.
  @override
  String describe() => 'Концертний запис: $venue';
}

/// Оновлене видання альбому.
final class RemasteredEdition extends AlbumEdition {
  /// Створює ремастер за роком його випуску.
  const RemasteredEdition(this.year);

  /// Рік випуску ремастера.
  final int year;

  /// Повертає опис ремастера з роком випуску.
  @override
  String describe() => 'Ремастер $year';
}

/// Збірка композицій із кількох альбомів.
final class CompilationEdition extends AlbumEdition {
  /// Створює збірку із заданою кількістю вихідних альбомів.
  const CompilationEdition(this.sourceAlbumCount);

  /// Кількість альбомів, використаних для збірки.
  final int sourceAlbumCount;

  /// Повертає опис збірки з кількістю альбомів.
  @override
  String describe() => 'Збірка з $sourceAlbumCount альбомів';
}

/// Визначає тип видання за допомогою вичерпного switch-виразу.
String editionKind(AlbumEdition edition) => switch (edition) {
  StudioEdition() => 'studio',
  LiveEdition(venue: final venue) => 'live ($venue)',
  RemasteredEdition(year: final year) => 'remaster ($year)',
  CompilationEdition(sourceAlbumCount: final count) => 'compilation ($count)',
  PlaylistBadge() => 'playlist',
};
