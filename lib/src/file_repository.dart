import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'album.dart';

/// JSON-сховище каталогу; операції запису послідовні в межах одного екземпляра.
final class FileAlbumRepository {
  /// Використовує каталог даних і стандартну назву файлу.
  FileAlbumRepository(String directory) : _file = File(p.join(directory, 'catalog.json'));

  final File _file;
  Future<void> _tail = Future<void>.value();

  /// Повертає шлях до JSON-файлу.
  String get filePath => _file.path;

  Future<T> _serial<T>(Future<T> Function() action) {
    final task = _tail.then((_) => action());
    _tail = task.then<void>((_) {}, onError: (Object error, StackTrace stack) {});
    return task;
  }

  Future<List<Album>> _read() async {
    if (!await _file.exists()) return [];
    final Object? decoded = jsonDecode(await _file.readAsString());
    if (decoded is! List<Object?>) {
      throw const FormatException('Catalog must be a JSON array');
    }
    final result = <Album>[];
    for (final row in decoded) {
      if (row is! Map<String, Object?>) {
        throw const FormatException('Album must be a JSON object');
      }
      result.add(Album.fromJson(row));
    }
    return result;
  }

  /// Читає всі записи; відсутній файл означає порожній каталог.
  Future<List<Album>> loadAll() => _serial(() async => List<Album>.unmodifiable(await _read()));

  /// Повертає альбом за id або null.
  Future<Album?> load(String id) async {
    for (final album in await loadAll()) {
      if (album.id == id) return album;
    }
    return null;
  }

  /// Додає або оновлює альбом за id та зберігає JSON на диск.
  Future<void> save(Album album) => saveAll([album]);

  /// Зберігає набір альбомів одним записом файлу.
  Future<void> saveAll(Iterable<Album> albums) => _serial(() async {
    final current = <String, Album>{for (final album in await _read()) album.id: album};
    for (final album in albums) {
      current[album.id] = album;
    }
    await _file.parent.create(recursive: true);
    await _file.writeAsString(const JsonEncoder.withIndent('  ').convert(current.values.map((album) => album.toJson()).toList()), flush: true);
  });
}

/// Ліниво читає CSV-файл рядок за рядком через UTF-8 та LineSplitter.
Stream<Album> readAlbumsCsv(String filePath) async* {
  var lineNumber = 0;
  await for (final line in File(filePath).openRead().transform(utf8.decoder).transform(const LineSplitter())) {
    lineNumber++;
    if (line.trim().isEmpty) continue;
    try {
      yield Album.fromCsv(line);
    } on FormatException catch (error) {
      throw FormatException('Line $lineNumber: $error');
    } on ArgumentError catch (error) {
      throw FormatException('Line $lineNumber: $error');
    }
  }
}
