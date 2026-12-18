import 'dart:io';

import 'package:music_album_catalog/music_album_catalog.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// Перевіряє файлове сховище та CLI з ізольованими тимчасовими файлами.
void main() {
  final album = Album.fromCsv('Nirvana;Nevermind;1991;DGC;12;49');
  group('file storage', () {
    test('missing file gives empty catalog', () async {
      final dir = await Directory.systemTemp.createTemp('album_test');
      addTearDown(() async { await dir.delete(recursive: true); });
      expect(await FileAlbumRepository(dir.path).loadAll(), isEmpty);
    });
    test('save then reopen and read', () async {
      final dir = await Directory.systemTemp.createTemp('album_test');
      addTearDown(() async { await dir.delete(recursive: true); });
      await FileAlbumRepository(dir.path).save(album);
      expect(await FileAlbumRepository(dir.path).load(album.id), album);
    });
    test('concurrent writes preserve both albums', () async {
      final dir = await Directory.systemTemp.createTemp('album_test');
      addTearDown(() async { await dir.delete(recursive: true); });
      final repo = FileAlbumRepository(dir.path);
      await Future.wait([repo.save(album), repo.save(Album.unknown())]);
      expect(await repo.loadAll(), hasLength(2));
    });
    test('bad JSON is rejected', () async {
      final dir = await Directory.systemTemp.createTemp('album_test');
      addTearDown(() async { await dir.delete(recursive: true); });
      final repo = FileAlbumRepository(dir.path);
      await File(repo.filePath).writeAsString('{bad');
      await expectLater(repo.loadAll(), throwsFormatException);
    });
    test('CSV stream emits records in order', () async {
      final dir = await Directory.systemTemp.createTemp('album_test');
      addTearDown(() async { await dir.delete(recursive: true); });
      final f = File(p.join(dir.path, 'items.csv'));
      await f.writeAsString('A;B;2000;C;2;10\nD;E;2001;F;3;20\n');
      await expectLater(readAlbumsCsv(f.path).map((a) => a.title), emitsInOrder(['B', 'E', emitsDone]));
    });
  });
  test('parser recognizes options', () {
    final parsed = buildCliParser().parse(['--data-dir', 'tmp', 'list', '--artist', 'Nirvana', '--year', '1991']);
    expect(parsed.option('data-dir'), 'tmp');
    expect(parsed.command?.option('artist'), 'Nirvana');
    expect(parsed.command?.option('year'), '1991');
  });
  test('CLI returns nonzero on invalid input', () async {
    final errors = <String>[];
    expect(await runCli(['add', '--csv', 'bad'], errorOutput: errors.add), 1);
    expect(errors, isNotEmpty);
  });
  test('CLI help works', () async {
    final output = <String>[];
    expect(await runCli(['--help'], output: output.add), 0);
    expect(output.join(' '), contains('Usage'));
  });
}
