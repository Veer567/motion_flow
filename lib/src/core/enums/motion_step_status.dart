/// Represents the visual and logical state of a step in a [MotionStepper].
enum MotionStepStatus {
  /// The step has been finished successfully.
  completed,

  /// The step is currently selected / in progress.
  active,

  /// The step has not been reached yet.
  upcoming,

  /// The step has a validation or processing error.
  error,

  /// The step was bypassed.
  skipped,
}
