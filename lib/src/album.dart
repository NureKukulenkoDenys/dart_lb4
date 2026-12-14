import 'identifiable.dart';

/// Найраніший допустимий рік випуску альбому.
const int minReleaseYear = 1900;

/// Найпізніший допустимий рік випуску альбому.
const int maxReleaseYear = 2100;

/// Незмінний музичний альбом із перевіркою даних під час створення.
final class Album(
  /// Назва виконавця.
  final String artist,
  /// Назва альбому.
  final String title,
  /// Рік випуску.
  final int year,
  /// Назва звукозаписувального лейблу.
  final String label,
  /// Кількість композицій.
  final int trackCount,
  /// Загальна тривалість альбому.
  final Duration duration,
) implements Identifiable {
  /// Створює альбом і перевіряє допустимість усіх його полів.
  this {
    if (artist.trim().isEmpty || title.trim().isEmpty || label.trim().isEmpty) {
      throw ArgumentError('Artist, title and label must not be empty.');
    }
    if (year < minReleaseYear || year > maxReleaseYear) {
      throw RangeError.range(year, minReleaseYear, maxReleaseYear, 'year');
    }
    if (trackCount <= 0 || duration.inSeconds <= 0) {
      throw ArgumentError('Tracks and duration must be positive.');
    }
  }

  static final Album _unknown = Album(
    'Unknown',
    'Unknown album',
    2000,
    'Unknown label',
    1,
    const Duration(minutes: 1),
  );

  /// Створює альбом із шести полів рядка CSV, розділених крапкою з комою.
  factory Album.fromCsv(String line) {
    final fields = line.split(';').map((value) => value.trim()).toList();
    if (fields.length != 6) {
      throw const FormatException('Expected six fields separated by ;');
    }
    final year = int.tryParse(fields[2]);
    final tracks = int.tryParse(fields[4]);
    final minutes = int.tryParse(fields[5]);
    if (year == null || tracks == null || minutes == null) {
      throw const FormatException(
        'Year, track count and minutes must be integers.',
      );
    }
    return Album(
      fields[0],
      fields[1],
      year,
      fields[3],
      tracks,
      Duration(minutes: minutes),
    );
  }

  /// Відновлює альбом із JSON; некоректні поля дають FormatException.
  factory Album.fromJson(Map<String, Object?> json) {
    try {
      return Album(
        json['artist'] as String,
        json['title'] as String,
        json['year'] as int,
        json['label'] as String,
        json['trackCount'] as int,
        Duration(microseconds: json['durationMicroseconds'] as int),
      );
    } on TypeError {
      throw const FormatException('Invalid album field type or missing field');
    } on ArgumentError catch (error) {
      throw FormatException('Invalid album: $error');
    }
  }

  /// Повертає JSON-сумісні поля, зберігаючи точність Duration.
  Map<String, Object?> toJson() => {
    'artist': artist,
    'title': title,
    'year': year,
    'label': label,
    'trackCount': trackCount,
    'durationMicroseconds': duration.inMicroseconds,
  };

  /// Повертає кешований альбом зі значеннями за замовчуванням.
  factory Album.unknown() => _unknown;

  /// Ідентифікатор із виконавця, назви та року випуску.
  @override
  String get id => '${artist.toLowerCase()}::${title.toLowerCase()}::$year';

  /// Середня тривалість композиції в цілих секундах.
  Duration get averageTrackDuration =>
      Duration(seconds: duration.inSeconds ~/ trackCount);

  /// Порівнює альбоми за всіма шістьма полями.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Album &&
          artist == other.artist &&
          title == other.title &&
          year == other.year &&
          label == other.label &&
          trackCount == other.trackCount &&
          duration == other.duration;

  /// Формує хеш-код на основі тих самих полів, що й оператор рівності.
  @override
  int get hashCode =>
      Object.hash(artist, title, year, label, trackCount, duration);

  /// Повертає короткий текстовий опис альбому для консолі.
  @override
  String toString() =>
      '$artist — $title ($year), $trackCount tracks, ${duration.inMinutes} min';
}
