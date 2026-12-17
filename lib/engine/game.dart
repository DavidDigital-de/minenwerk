import 'board_config.dart';
import 'generator.dart';

enum GameStatus { ready, playing, won, lost }

/// Eine Partie. Reines Dart, ohne Flutter.
class Game {
  Game(this.config, {required this.seed});

  /// Für Tests und feste Felder: Minen direkt vorgeben.
  Game.withMines(this.config, Set<int> mines, {this.seed = 0})
      : assert(mines.length == config.mineCount),
        _mines = {...mines},
        _status = GameStatus.playing;

  static const schemaVersion = 1;

  final BoardConfig config;
  final int seed;

  Set<int>? _mines;
  int? _firstTap;
  int? _explodedAt;
  GameStatus _status = GameStatus.ready;
  final Set<int> _open = {};
  final Set<int> _flags = {};

  GameStatus get status => _status;
  bool get isOver => _status == GameStatus.won || _status == GameStatus.lost;
  int? get explodedAt => _explodedAt;
  int get openCount => _open.length;

  /// Kann negativ werden, wenn zu viele Flaggen gesetzt sind.
  int get minesLeft => config.mineCount - _flags.length;

  bool isOpen(int i) => _open.contains(i);
  bool isFlagged(int i) => _flags.contains(i);
  bool isMine(int i) => _mines?.contains(i) ?? false;

  int adjacentMines(int i) => config.neighbors(i).where(isMine).length;

  /// Deckt ein Feld auf. Gibt false zurück, wenn nichts passiert ist.
  bool reveal(int i) {
    RangeError.checkValidIndex(i, null, 'i', config.cellCount);
    if (isOver || _open.contains(i) || _flags.contains(i)) return false;
    if (_mines == null) {
      _firstTap = i;
      _mines = generateMines(config, seed, i);
      _status = GameStatus.playing;
    }
    _openFrom([i]);
    return true;
  }

  bool toggleFlag(int i) {
    RangeError.checkValidIndex(i, null, 'i', config.cellCount);
    if (isOver || _open.contains(i)) return false;
    if (!_flags.remove(i)) _flags.add(i);
    return true;
  }

  /// Tippen auf eine offene Zahl: Stimmt die Anzahl der Flaggen ringsum,
  /// werden die übrigen Nachbarn geöffnet.
  bool chord(int i) {
    if (isOver || !_open.contains(i)) return false;
    final around = config.neighbors(i);
    if (around.where(_flags.contains).length != adjacentMines(i)) return false;
    final targets = [
      for (final n in around)
        if (!_open.contains(n) && !_flags.contains(n)) n,
    ];
    if (targets.isEmpty) return false;
    _openFrom(targets);
    return true;
  }

  void _openFrom(List<int> start) {
    final stack = [...start];
    while (stack.isNotEmpty) {
      final i = stack.removeLast();
      if (_flags.contains(i) || !_open.add(i)) continue;
      if (isMine(i)) {
        _explodedAt ??= i;
        _status = GameStatus.lost;
      } else if (adjacentMines(i) == 0) {
        stack.addAll(config.neighbors(i));
      }
    }
    if (_status != GameStatus.lost &&
        _open.length == config.cellCount - config.mineCount) {
      _status = GameStatus.won;
      _flags.addAll(_mines!);
    }
  }

  /// Spielstand zum Fortsetzen. Die Minen entstehen aus Seed und erstem Tipp
  /// neu und werden nicht gespeichert.
  Map<String, Object?> toJson() => {
        'schemaVersion': schemaVersion,
        'width': config.width,
        'height': config.height,
        'mineCount': config.mineCount,
        'seed': seed,
        'firstTap': _firstTap,
        'open': _open.toList(),
        'flags': _flags.toList(),
      };

  /// Stellt eine laufende (nicht beendete) Partie wieder her.
  factory Game.fromJson(Map<String, Object?> json) {
    if (json['schemaVersion'] != schemaVersion) {
      throw const FormatException('Unbekannte Spielstand-Version');
    }
    final game = Game(
      BoardConfig(
        json['width']! as int,
        json['height']! as int,
        json['mineCount']! as int,
      ),
      seed: json['seed']! as int,
    );
    final firstTap = json['firstTap'] as int?;
    if (firstTap != null) {
      game._firstTap = firstTap;
      game._mines = generateMines(game.config, game.seed, firstTap);
      game._status = GameStatus.playing;
    }
    game._open.addAll((json['open']! as List).cast<int>());
    game._flags.addAll((json['flags']! as List).cast<int>());
    return game;
  }
}
