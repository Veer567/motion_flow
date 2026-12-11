/// Represents the state of an event in a [MotionTimeline].
enum MotionEventStatus {
  /// The event has already occurred.
  completed,

  /// The event is currently happening or highlighted.
  inProgress,

  /// The event is scheduled for the future.
  pending,

  /// The event failed or was cancelled.
  failed,
}
