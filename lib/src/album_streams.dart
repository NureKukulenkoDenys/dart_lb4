import 'dart:async';

import 'album.dart';

/// Базова подія зміни каталогу з ідентифікатором альбому.
sealed class AlbumEvent {
  /// Створює подію для заданого id.
  const AlbumEvent(this.id);

  /// Ідентифікатор альбому, якого стосується подія.
  final String id;
}

/// Подія збереження альбому.
final class AlbumSaved extends AlbumEvent {
  /// Створює подію збереження.
  const AlbumSaved(super.id);
}

/// Подія видалення альбому.
final class AlbumRemoved extends AlbumEvent {
  /// Створює подію видалення.
  const AlbumRemoved(super.id);
}

/// Контролер потоку подій каталогу з одним слухачем.
final class AlbumEventController {
  /// Створює контролер із буферизацією до підписки.
  AlbumEventController();

  final StreamController<AlbumEvent> _controller =
      StreamController<AlbumEvent>();

  /// Потік подій для підписки споживача.
  Stream<AlbumEvent> get stream => _controller.stream;

  /// Додає подію до потоку.
  void add(AlbumEvent event) => _controller.add(event);

  /// Передає помилку слухачеві потоку.
  void addError(Object error) => _controller.addError(error);

  /// Закриває контролер після доставки подій.
  Future<void> close() => _controller.close();
}

/// Ліниво видає альбоми по одному з указаним інтервалом.
Stream<Album> albumGenerator(
  Iterable<Album> albums, {
  Duration interval = const Duration(milliseconds: 10),
  void Function()? onStart,
}) async* {
  onStart?.call();
  for (final album in albums) {
    await Future<void>.delayed(interval);
    yield album;
  }
}

/// Показує, що події до підписки зберігаються в буфері.
Future<List<String>> demonstrateBufferedEvents() async {
  final controller = AlbumEventController();
  controller.add(const AlbumSaved('album-1'));
  controller.add(const AlbumRemoved('album-2'));
  controller.add(const AlbumSaved('album-3'));
  final events = <String>[];
  final reading = () async {
    await for (final event in controller.stream) {
      events.add(event.id);
    }
  }();
  await controller.close();
  await reading;
  return events;
}

/// Збирає назви через listen і гарантовано скасовує підписку.
Future<List<String>> demonstrateListenCancellation() async {
  final received = <String>[];
  final done = Completer<void>();
  final subscription = albumGenerator(
    <Album>[
      Album.fromCsv('Pink Floyd;The Wall;1979;Harvest;26;81'),
      Album.fromCsv('Nirvana;Nevermind;1991;DGC;12;49'),
    ],
    interval: Duration.zero,
  ).listen((album) => received.add(album.title), onDone: done.complete);
  try {
    await done.future;
  } finally {
    await subscription.cancel();
  }
  return received;
}

/// Генерує подію, помилку та ще одну подію.
Stream<String> eventsWithError() async* {
  yield 'album-1';
  yield* Stream<String>.error(StateError('Джерело даних недоступне'));
  yield 'album-3';
}

/// Порівнює поведінку await for та listen при помилці потоку.
Future<({List<String> awaitFor, List<String> listen, int errors})>
demonstrateStreamErrors() async {
  final fromAwaitFor = <String>[];
  try {
    await for (final event in eventsWithError()) {
      fromAwaitFor.add(event);
    }
  } on StateError {
    fromAwaitFor.add('Зупинено на помилці');
  }
  final fromListen = <String>[];
  var errors = 0;
  final done = Completer<void>();
  final subscription = eventsWithError().listen(
    fromListen.add,
    onError: (Object error, StackTrace stack) {
      errors++;
    },
    onDone: done.complete,
    cancelOnError: false,
  );
  try {
    await done.future;
  } finally {
    await subscription.cancel();
  }
  return (awaitFor: fromAwaitFor, listen: fromListen, errors: errors);
}

/// Демонструє відмову при другій підписці на single-subscription потік.
Future<String> demonstrateSingleSubscription() async {
  final controller = StreamController<int>();
  final first = controller.stream.listen((_) {});
  var message = 'Друга підписка дозволена';
  try {
    final second = controller.stream.listen((_) {});
    await second.cancel();
  } on StateError catch (error) {
    message = error.toString();
  }
  await first.cancel();
  await controller.close();
  return message;
}

/// Передає дві події двом одночасним слухачам broadcast-потоку.
Future<({List<int> first, List<int> second})> demonstrateBroadcast() async {
  final controller = StreamController<int>.broadcast();
  final first = <int>[];
  final second = <int>[];
  final one = controller.stream.listen(first.add);
  final two = controller.stream.listen(second.add);
  controller.add(10);
  controller.add(20);
  await controller.close();
  await one.cancel();
  await two.cancel();
  return (first: first, second: second);
}

/// Відбирає дві події збереження та повертає id у верхньому регістрі.
Future<List<String>> demonstrateEventPipeline() async {
  final events = Stream<AlbumEvent>.fromIterable(<AlbumEvent>[
    const AlbumSaved('pink-floyd'),
    const AlbumRemoved('nirvana'),
    const AlbumSaved('daft-punk'),
    const AlbumSaved('radiohead'),
  ]);
  return events
      .where((event) => event is AlbumSaved)
      .map((event) => event.id.toUpperCase())
      .take(2)
      .toList();
}
