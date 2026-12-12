sealed class CounterIncrementResult {
  // Creates result
  const CounterIncrementResult();
}

final class CounterIncremented extends CounterIncrementResult {
  // Creates result
  const CounterIncremented();
}

final class CounterCompleted extends CounterIncrementResult {
  // Creates result
  const CounterCompleted();
}

final class CounterIgnored extends CounterIncrementResult {
  // Creates result
  const CounterIgnored();
}
