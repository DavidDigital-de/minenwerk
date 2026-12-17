import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:minenwerk/engine/board_config.dart';
import 'package:minenwerk/engine/daily.dart';
import 'package:minenwerk/engine/game.dart';
import 'package:minenwerk/engine/generator.dart';
import 'package:minenwerk/engine/rng.dart';

const small = BoardConfig(3, 3, 1);

void main() {
  test('Zufallsgenerator liefert feste Werte', () {
    final rng = Rng(1);
    expect([rng.next(), rng.next(), rng.next()], [270369, 67634689, 2647435461]);
  });

  test('Nachbarn an Ecke, Rand und Mitte', () {
    expect(small.neighbors(0), unorderedEquals([1, 3, 4]));
    expect(small.neighbors(1), hasLength(5));
    expect(small.neighbors(4), hasLength(8));
  });

  test('erster Tipp ist samt Nachbarn sicher', () {
    for (final config in [
      BoardConfig.beginner,
      BoardConfig.intermediate,
      BoardConfig.expert,
    ]) {
      for (var seed = 1; seed <= 200; seed++) {
        final tap = seed % config.cellCount;
        final mines = generateMines(config, seed, tap);
        expect(mines, hasLength(config.mineCount));
        expect(mines.intersection({tap, ...config.neighbors(tap)}), isEmpty);
      }
    }
  });

  test('sehr volles Feld: nur der erste Tipp ist sicher', () {
    final game = Game(const BoardConfig(3, 3, 8), seed: 5)..reveal(4);
    expect(game.status, GameStatus.won);
  });

  test('gleicher Seed ergibt gleiches Feld', () {
    expect(
      generateMines(BoardConfig.expert, 42, 100),
      generateMines(BoardConfig.expert, 42, 100),
    );
  });

  test('Leerflächen öffnen sich bis zum Sieg', () {
    final game = Game.withMines(small, {8})..reveal(0);
    expect(game.openCount, 8);
    expect(game.status, GameStatus.won);
    expect(game.isFlagged(8), isTrue);
    expect(game.minesLeft, 0);
  });

  test('Flagge schützt vor Aufdecken', () {
    final game = Game.withMines(small, {8})..toggleFlag(2);
    expect(game.reveal(2), isFalse);
    game.reveal(0);
    expect(game.isOpen(2), isFalse);
    expect(game.status, GameStatus.playing);
  });

  test('Mine beendet die Partie', () {
    final game = Game.withMines(small, {0})..reveal(0);
    expect(game.status, GameStatus.lost);
    expect(game.explodedAt, 0);
    expect(game.reveal(1), isFalse);
    expect(game.toggleFlag(1), isFalse);
  });

  test('Zahl antippen öffnet die Nachbarn', () {
    final game = Game.withMines(small, {0})..reveal(4);
    expect(game.chord(4), isFalse);
    game.toggleFlag(0);
    expect(game.chord(4), isTrue);
    expect(game.status, GameStatus.won);
  });

  test('falsche Flagge beim Nachbarn-Öffnen verliert', () {
    final game = Game.withMines(small, {0})
      ..reveal(4)
      ..toggleFlag(1)
      ..chord(4);
    expect(game.status, GameStatus.lost);
    expect(game.explodedAt, 0);
  });

  test('Spielstand übersteht Speichern und Laden', () {
    final game = Game(BoardConfig.expert, seed: 7)..reveal(200);
    final flag = [for (var i = 0; i < 480; i++) i].firstWhere(game.isMine);
    game.toggleFlag(flag);

    final json = jsonDecode(jsonEncode(game.toJson())) as Map<String, Object?>;
    final copy = Game.fromJson(json);

    expect(copy.status, game.status);
    expect(copy.openCount, game.openCount);
    expect(copy.isFlagged(flag), isTrue);
    for (var i = 0; i < 480; i++) {
      expect(copy.isMine(i), game.isMine(i));
      expect(copy.isOpen(i), game.isOpen(i));
    }
  });

  test('Tagesfeld ist pro Datum gleich', () {
    final morning = dailyGame(DateTime(2026, 12, 17, 6));
    final evening = dailyGame(DateTime(2026, 12, 17, 23));
    expect(morning.toJson(), evening.toJson());
    expect(morning.openCount, greaterThan(1));
    expect(dailySeed(DateTime(2026, 12, 18)), isNot(morning.seed));
  });
}
