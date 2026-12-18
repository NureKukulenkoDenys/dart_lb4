import 'dart:io';

import 'package:args/args.dart';

import 'album.dart';
import 'album_isolate.dart';
import 'async_experiments.dart';
import 'file_repository.dart';

/// Будує CLI з командами та іменованими опціями.
ArgParser buildCliParser() => ArgParser()
  ..addFlag('help', abbr: 'h', negatable: false, help: 'Show usage')
  ..addOption('data-dir', defaultsTo: 'data', help: 'Catalog directory')
  ..addCommand('list', ArgParser()..addOption('artist')..addOption('year'))
  ..addCommand('add', ArgParser()..addOption('csv', mandatory: true))
  ..addCommand('import', ArgParser()..addOption('file', mandatory: true))
  ..addCommand('benchmark');

/// Запускає консольну команду; повертає код завершення, не викликаючи exit.
Future<int> runCli(List<String> arguments, {void Function(String)? output, void Function(String)? errorOutput}) async {
  final write = output ?? (String value) => stdout.writeln(value);
  final fail = errorOutput ?? (String value) => stderr.writeln(value);
  final parser = buildCliParser();
  try {
    final parsed = parser.parse(arguments);
    final command = parsed.command;
    if (parsed.flag('help') || command == null) {
      write('Usage: dart run bin/main.dart [--data-dir DIR] <list|add|import|benchmark> [options]');
      write(parser.usage);
      for (final entry in parser.commands.entries) { write('${entry.key}:\n${entry.value.usage}'); }
      return 0;
    }
    if (command.rest.isNotEmpty) throw const FormatException('Unexpected arguments');
    final repo = FileAlbumRepository(parsed.option('data-dir') ?? 'data');
    switch (command.name) {
      case 'list':
        final artist = command.option('artist')?.toLowerCase();
        final yearText = command.option('year');
        final year = yearText == null ? null : int.parse(yearText);
        for (final album in await repo.loadAll()) {
          if ((artist == null || album.artist.toLowerCase().contains(artist)) && (year == null || album.year == year)) write(album.toString());
        }
      case 'add':
        final album = Album.fromCsv(command.option('csv') ?? '');
        await repo.save(album);
        write('Saved: ${album.id}');
      case 'import':
        final batch = <Album>[];
        var count = 0;
        await for (final album in readAlbumsCsv(command.option('file') ?? '')) {
          batch.add(album);
          count++;
          if (batch.length >= 100) { await repo.saveAll(batch); batch.clear(); }
        }
        await repo.saveAll(batch);
        write('Imported: $count');
      case 'benchmark':
        final waits = await benchmarkWaits();
        final cpu = await benchmarkIsolate();
        final state = await demonstrateIsolateGlobals();
        write('BENCHMARK sequential=${waits.sequentialMs} concurrent=${waits.concurrentMs} main=${cpu.mainMs} worker=${cpu.isolateMs} items=${cpu.itemCount} passes=${cpu.passes} mainTicks=${cpu.mainTicks} workerTicks=${cpu.workerTicks} firstTick=${cpu.mainFirstTickMs} workerGap=${cpu.workerMaxGapMs} equal=${cpu.mainResult == cpu.isolateResult}');
        write('GLOBALS workerBefore=${state.before} workerAfter=${state.inIsolate} main=${state.inMain}');
      default:
        throw const FormatException('Unknown command');
    }
    return 0;
  } on Exception catch (error) {
    fail('Error: $error');
    return 1;
  } on ArgumentError catch (error) {
    fail('Error: $error');
    return 1;
  }
}
