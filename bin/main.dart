import 'package:music_album_catalog/music_album_catalog.dart';

/// Демонструє модель альбому.
void main() {
  final album = Album.fromCsv('Nirvana;Nevermind;1991;DGC;12;49');
  print(album.toJson());
}
