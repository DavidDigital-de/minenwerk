class BoardConfig {
  const BoardConfig(this.width, this.height, this.mineCount)
      : assert(width > 0 && height > 0),
        assert(mineCount >= 0 && mineCount < width * height);

  static const beginner = BoardConfig(9, 9, 10);
  static const intermediate = BoardConfig(16, 16, 40);

  /// Hochkant für Smartphones.
  static const expert = BoardConfig(16, 30, 99);

  final int width;
  final int height;
  final int mineCount;

  int get cellCount => width * height;

  /// Indizes der bis zu acht Nachbarfelder.
  List<int> neighbors(int index) {
    final x = index % width;
    final y = index ~/ width;
    return [
      for (var dy = -1; dy <= 1; dy++)
        for (var dx = -1; dx <= 1; dx++)
          if ((dx != 0 || dy != 0) &&
              x + dx >= 0 &&
              x + dx < width &&
              y + dy >= 0 &&
              y + dy < height)
            (y + dy) * width + x + dx,
    ];
  }
}
