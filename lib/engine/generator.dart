import 'board_config.dart';
import 'rng.dart';

/// Verteilt die Minen erst nach dem ersten Tippen. Das Startfeld und seine
/// Nachbarn bleiben frei, sofern genug Platz ist, sonst nur das Startfeld.
Set<int> generateMines(BoardConfig config, int seed, int firstTap) {
  RangeError.checkValidIndex(firstTap, null, 'firstTap', config.cellCount);
  var safe = {firstTap, ...config.neighbors(firstTap)};
  if (config.cellCount - safe.length < config.mineCount) safe = {firstTap};

  final candidates = [
    for (var i = 0; i < config.cellCount; i++)
      if (!safe.contains(i)) i,
  ];
  final rng = Rng(seed);
  // Teilweises Fisher-Yates-Mischen: nur so viele Züge wie Minen.
  for (var i = 0; i < config.mineCount; i++) {
    final j = i + rng.nextInt(candidates.length - i);
    final tmp = candidates[i];
    candidates[i] = candidates[j];
    candidates[j] = tmp;
  }
  return candidates.take(config.mineCount).toSet();
}
