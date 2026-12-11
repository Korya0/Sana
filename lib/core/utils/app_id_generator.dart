class AppIdGenerator {
  AppIdGenerator({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  int _lastMicros = 0;

  // The single place the monotonic bump and its recording happen, so the
  // two id shapes can never drift apart in ordering.
  int _monotonicMicros() {
    var micros = _clock().microsecondsSinceEpoch;
    if (micros <= _lastMicros) micros = _lastMicros + 1;
    _lastMicros = micros;
    return micros;
  }

  // Monotonic micros free of [existingIds], recorded as the new floor. The
  // string shape cannot reuse this: a collision there is resolved with a
  // suffix on fixed micros, not by advancing them.
  int _uniqueMicros(Set<int> existingIds) {
    var micros = _monotonicMicros();
    while (existingIds.contains(micros)) {
      micros++;
    }
    _lastMicros = micros;
    return micros;
  }

  String next({required String prefix, Set<String> existingIds = const {}}) {
    final micros = _monotonicMicros();

    var id = '$prefix$micros';
    var suffix = 0;
    while (existingIds.contains(id)) {
      suffix++;
      id = '$prefix${micros}_$suffix';
    }
    return id;
  }

  // Integer ids keep the same guarantees as [next] for zikr items stored as
  // numbers: increasing values and no collision with an id already in the list.
  int nextInt({Set<int> existingIds = const {}}) =>
      _uniqueMicros(existingIds);
}
