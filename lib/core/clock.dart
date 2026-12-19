/// Injectable time source so cache freshness is testable.
typedef Clock = DateTime Function();

/// The wall clock, in UTC.
DateTime systemNow() => DateTime.now().toUtc();
