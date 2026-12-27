import 'dart:math';

/// A seeded source of randomness: the same seed always gives the same
/// shuffle, which keeps tests and replays reproducible.
class RandomSource {
  new(int seed) : _random = Random(seed);

  final Random _random;

  /// A value in [min]..[max] (both included) on a grid of [step].
  int intStep(int min, int max, {int step = 1}) {
    final count = (max - min) ~/ step + 1;
    return min + _random.nextInt(count) * step;
  }
}
