import 'dart:async';
import 'dart:isolate';

/// Час обчислень, результати та показники таймера головного ізоляту.
typedef IsolateBenchmark = ({
  int itemCount,
  int passes,
  int mainMs,
  int isolateMs,
  int mainResult,
  int isolateResult,
  int mainTicks,
  int workerTicks,
  int mainFirstTickMs,
  int workerMaxGapMs,
});

/// Навчальна глобальна змінна для перевірки незалежності пам’яті.
int globalAlbumRevision = 0;

/// Обчислює контрольну метрику за задану кількість проходів.
int computeCatalogMetric(List<int> values, {int passes = 8}) {
  const modulus = 1000000007;
  var total = 0;
  for (var repetition = 0; repetition < passes; repetition++) {
    for (final value in values) {
      total = (total + (value * value + repetition) % 997) % modulus;
    }
  }
  return total;
}

// Окрема функція не захоплює таймери та Completer із benchmarkIsolate.
Future<int> _runCatalogMetric(List<int> values, int passes) =>
    Isolate.run<int>(() => computeCatalogMetric(values, passes: passes));

/// Порівнює однакове CPU-навантаження у головному та робочому ізолятах.
/// Для повної демонстрації підбирає число проходів до 450 мс або більше.
/// Малі набори в тестах використовують вісім проходів без калібрування.
Future<IsolateBenchmark> benchmarkIsolate({int itemCount = 1000000}) async {
  final values = List<int>.generate(itemCount, (i) => (i * 37) % 1000);
  var passes = itemCount < 100000 ? 8 : 128;
  if (itemCount >= 100000) {
    while (true) {
      final calibration = Stopwatch()..start();
      computeCatalogMetric(values, passes: passes);
      calibration.stop();
      if (calibration.elapsedMilliseconds >= 450 || passes >= 4096) break;
      passes *= 2;
    }
  }
  final workPasses = passes;
  const interval = Duration(milliseconds: 20);
  final firstTick = Completer<int>();
  var mainTicks = 0;
  final mainWatch = Stopwatch()..start();
  final mainTimer = Timer.periodic(interval, (_) {
    mainTicks++;
    if (!firstTick.isCompleted) {
      firstTick.complete(mainWatch.elapsedMilliseconds);
    }
  });
  final int mainResult;
  final int mainMs;
  final int ticksDuringMain;
  final int firstTickMs;
  try {
    mainResult = computeCatalogMetric(values, passes: workPasses);
    mainMs = mainWatch.elapsedMilliseconds;
    ticksDuringMain = mainTicks;
    // Чекаємо першої події після синхронного блокування.
    firstTickMs = await firstTick.future;
  } finally {
    mainTimer.cancel();
    mainWatch.stop();
  }

  var workerTicks = 0;
  var lastTick = 0;
  var maxGap = 0;
  final workerWatch = Stopwatch()..start();
  final workerTimer = Timer.periodic(interval, (_) {
    final now = workerWatch.elapsedMilliseconds;
    final gap = now - lastTick;
    if (gap > maxGap) maxGap = gap;
    lastTick = now;
    workerTicks++;
  });
  final int isolateResult;
  final int isolateMs;
  try {
    isolateResult = await _runCatalogMetric(values, workPasses);
    isolateMs = workerWatch.elapsedMilliseconds;
    final finalGap = isolateMs - lastTick;
    if (finalGap > maxGap) maxGap = finalGap;
  } finally {
    workerTimer.cancel();
    workerWatch.stop();
  }
  return (
    itemCount: itemCount,
    passes: workPasses,
    mainMs: mainMs,
    isolateMs: isolateMs,
    mainResult: mainResult,
    isolateResult: isolateResult,
    mainTicks: ticksDuringMain,
    workerTicks: workerTicks,
    mainFirstTickMs: firstTickMs,
    workerMaxGapMs: maxGap,
  );
}

/// Показує незалежність пам’яті: робочий ізолят читає 0, записує 99.
Future<({int before, int inIsolate, int inMain})> demonstrateIsolateGlobals() async {
  globalAlbumRevision = 8;
  final worker = await Isolate.run(_readAndChangeRevision);
  return (before: worker.before, inIsolate: worker.after, inMain: globalAlbumRevision);
}

({int before, int after}) _readAndChangeRevision() {
  final before = globalAlbumRevision;
  globalAlbumRevision = 99;
  return (before: before, after: globalAlbumRevision);
}
