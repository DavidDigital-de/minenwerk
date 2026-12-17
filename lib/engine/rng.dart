/// Eigener Zufallsgenerator (xorshift32), damit ein Seed auf jeder
/// Dart-Version dasselbe Spielfeld ergibt.
class Rng {
  Rng(int seed) : _state = (seed & 0xFFFFFFFF) == 0 ? 0x6D696E65 : seed & 0xFFFFFFFF;

  int _state;

  int next() {
    var x = _state;
    x ^= (x << 13) & 0xFFFFFFFF;
    x ^= x >> 17;
    x ^= (x << 5) & 0xFFFFFFFF;
    return _state = x & 0xFFFFFFFF;
  }

  /// Zahl von 0 bis [max] - 1.
  int nextInt(int max) => next() % max;
}
