/// Fixed-interval spawn clock.
///
/// The opening object is placed by the round itself. This clock then comes due
/// at [interval], [interval] * 2, and so on. [elapsed] and [nextDue] are the
/// whole schedule: nothing here changes speed or interval over time.
class SpawnSchedule {
  SpawnSchedule({required this.interval}) : nextDue = interval;

  final double interval;
  double elapsed = 0;
  double nextDue;

  void reset() {
    elapsed = 0;
    nextDue = interval;
  }

  /// How many spawns fall due after moving the clock forward by [dt] seconds.
  int advance(double dt) {
    if (dt <= 0 || interval <= 0) {
      return 0;
    }
    elapsed += dt;
    var count = 0;
    while (elapsed >= nextDue) {
      count += 1;
      nextDue += interval;
      if (count > 10000) {
        break;
      }
    }
    return count;
  }
}
