sealed class PathEvent {
  const PathEvent();
}

final class PathSubscriptionRequested extends PathEvent {
  const PathSubscriptionRequested();
}

final class PathRetried extends PathEvent {
  const PathRetried();
}
