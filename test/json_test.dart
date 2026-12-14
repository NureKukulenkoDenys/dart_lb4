import 'dart:convert';

import 'package:music_album_catalog/music_album_catalog.dart';
import 'package:test/test.dart';

/// Перевіряє ручну серіалізацію та валідацію JSON.
void main() {
  final album = Album('A', 'B', 2000, 'C', 2, const Duration(seconds: 123, microseconds: 45));
  test('JSON round trip retains every field and duration precision', () {
    final Object? decoded = jsonDecode(jsonEncode(album.toJson()));
    expect(Album.fromJson(decoded as Map<String, Object?>), album);
  });
  test('missing fields fail', () {
    expect(() => Album.fromJson({}), throwsFormatException);
  });
  test('wrong field type fails', () {
    expect(() => Album.fromJson({...album.toJson(), 'year': '2000'}), throwsFormatException);
  });
  test('invalid year fails', () {
    expect(() => Album.fromJson({...album.toJson(), 'year': 1800}), throwsFormatException);
  });
}
