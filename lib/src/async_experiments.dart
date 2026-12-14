import 'dart:async';

import 'album.dart';
import 'async_repository.dart';

/// Час трьох послідовних та одночасних операцій у мілісекундах.
typedef WaitBenchmark = ({int sequentialMs, int concurrentMs});

/// Підсумок порівняння Future.wait та розширення .wait при помилці.
typedef FailureComparison = ({
  String futureWaitError,
  int partialSuccesses,
  int failedOperations,
  List<String> errors,
});

/// Вимірює час трьох незалежних операцій із затримкою 500 мс.
Future<WaitBenchmark> benchmarkWaits() async {
  Future<int> operation(int number) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return number;
  }
  final watch = Stopwatch()..start();
  await operation(1);
  await operation(2);
  await operation(3);
  final sequentialMs = watch.elapsedMilliseconds;
  watch
    ..reset()
    ..start();
  await Future.wait(<Future<int>>[operation(1), operation(2), operation(3)]);
  final concurrentMs = watch.elapsedMilliseconds;
  watch.stop();
  return (sequentialMs: sequentialMs, concurrentMs: concurrentMs);
}

/// Порівнює загальну помилку Future.wait з частковими результатами .wait.
Future<FailureComparison> compareWaitErrors() async {
  Future<int> operation(int number) async {
    await Future<void>.delayed(const Duration(milliseconds: 5));
    if (number == 2) {
      throw StateError('Не вдалося завантажити альбом №2');
    }
    return number;
  }
  var futureWaitError = 'Не виникла';
  try {
    await Future.wait(<Future<int>>[operation(1), operation(2), operation(3)]);
  } on StateError catch (error) {
    futureWaitError = error.toString();
  }
  var partialSuccesses = 0;
  var failedOperations = 0;
  final errors = <String>[];
  try {
    await <Future<int>>[operation(1), operation(2), operation(3)].wait;
  } on ParallelWaitError<List<int?>, List<AsyncError?>> catch (error) {
    partialSuccesses = error.values.whereType<int>().length;
    final failures = error.errors.whereType<AsyncError>().toList();
    failedOperations = failures.length;
    errors.addAll(failures.map((failure) => failure.error.toString()));
  }
  return (
    futureWaitError: futureWaitError,
    partialSuccesses: partialSuccesses,
    failedOperations: failedOperations,
    errors: errors,
  );
}

/// Показує, що запис без await не з’являється у сховищі одразу.
Future<({int immediately, int afterAwait})> demonstrateMissingAwait(
  Album album,
) async {
  final repository = AsyncRepository<Album>(
    latency: const Duration(milliseconds: 15),
  );
  unawaited(repository.save(album));
  final immediately = repository.length;
  await Future<void>.delayed(const Duration(milliseconds: 40));
  return (immediately: immediately, afterAwait: repository.length);
}

/// Демонструє перехоплення асинхронної помилки захисною зоною.
Future<String> demonstrateUnawaitedError() {
  final result = Completer<String>();
  runZonedGuarded(
    () {
      try {
        unawaited(
          Future<void>.delayed(
            const Duration(milliseconds: 1),
            () => throw StateError('Помилка після повернення Future'),
          ),
        );
      } on StateError {
        result.complete('Синхронний try/catch');
      }
    },
    (error, stack) {
      if (!result.isCompleted) {
        result.complete('Помилку перехопила зона: $error');
      }
    },
  );
  return result.future;
}
