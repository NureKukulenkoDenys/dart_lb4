import 'package:music_album_catalog/music_album_catalog.dart';
import 'package:test/test.dart';

/// Перевіряє виправлені асинхронні сценарії попередньої роботи.
void main() {
  test('Future.wait hides partial successes, .wait reports them', () async {
    final result = await compareWaitErrors();
    expect(result.futureWaitError, contains('Bad state'));
    expect(result.partialSuccesses, 2);
    expect(result.failedOperations, 1);
    expect(result.errors, hasLength(1));
  });
  test('worker reads its initial state before writing', () async {
    final result = await demonstrateIsolateGlobals();
    expect(result.before, 0);
    expect(result.inIsolate, 99);
    expect(result.inMain, 8);
  });
  test('isolate returns the same metric without capturing Completer', () async {
    final result = await benchmarkIsolate(itemCount: 100);
    expect(result.mainResult, result.isolateResult);
    expect(result.mainTicks, 0);
  });
  test('stream receives later events after error', () async {
    final result = await demonstrateStreamErrors();
    expect(result.listen, ['album-1', 'album-3']);
    expect(result.errors, 1);
  });
  test('async repository retains saved album', () async {
    final repo = AsyncRepository<Album>(latency: Duration.zero);
    final album = Album.unknown();
    await repo.save(album);
    expect(await repo.load(album.id), album);
    expect(await repo.delete(album.id), isTrue);
    expect(await repo.loadAll(), isEmpty);
  });
}
