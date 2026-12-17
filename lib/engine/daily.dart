import 'board_config.dart';
import 'game.dart';

/// Tagesfeld: für alle Spieler gleich, ohne Server.
const dailyConfig = BoardConfig.intermediate;

int dailySeed(DateTime date) =>
    date.year * 10000 + date.month * 100 + date.day;

/// Das Startfeld ist vorgegeben und schon geöffnet.
Game dailyGame(DateTime date) {
  final start =
      (dailyConfig.height ~/ 2) * dailyConfig.width + dailyConfig.width ~/ 2;
  return Game(dailyConfig, seed: dailySeed(date))..reveal(start);
}
