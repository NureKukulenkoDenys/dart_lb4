import 'dart:io';

import 'package:music_album_catalog/music_album_catalog.dart';

/// Передає аргументи бібліотеці та встановлює код завершення процесу.
Future<void> main(List<String> args) async {
  exitCode = await runCli(args);
}
