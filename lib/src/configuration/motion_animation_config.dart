import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

/// Configuration for transition durations and curves in `motion_flow` widgets.
@immutable
class MotionAnimationConfig {
  /// Creates a [MotionAnimationConfig].
  const MotionAnimationConfig({
    this.stepTransitionDuration = const Duration(milliseconds: 350),
    this.connectorSweepDuration = const Duration(milliseconds: 450),
    this.checkmarkDrawDuration = const Duration(milliseconds: 300),
    this.contentExpandDuration = const Duration(milliseconds: 300),
    this.curve = Curves.easeInOutCubic,
    this.checkmarkCurve = Curves.easeOutCubic,
    this.enableAnimations = true,
  });

  /// Duration for step indicator size, color, and icon transitions.
  final Duration stepTransitionDuration;

  /// Duration for sweeping connector progress between steps or events.
  final Duration connectorSweepDuration;

  /// Duration for drawing the animated checkmark path.
  final Duration checkmarkDrawDuration;

  /// Duration for expanding/collapsing vertical step content.
  final Duration contentExpandDuration;

  /// Primary easing curve for step and connector transitions.
  final Curve curve;

  /// Easing curve for drawing the checkmark stroke.
  final Curve checkmarkCurve;

  /// Whether animations are enabled; when `false`, transitions snap immediately.
  final bool enableAnimations;

  /// Effective duration respecting [enableAnimations].
  Duration effective(Duration duration) =>
      enableAnimations ? duration : Duration.zero;

  /// Returns a copy of this configuration with the given fields replaced.
  MotionAnimationConfig copyWith({
    Duration? stepTransitionDuration,
    Duration? connectorSweepDuration,
    Duration? checkmarkDrawDuration,
    Duration? contentExpandDuration,
    Curve? curve,
    Curve? checkmarkCurve,
    bool? enableAnimations,
  }) {
    return MotionAnimationConfig(
      stepTransitionDuration:
          stepTransitionDuration ?? this.stepTransitionDuration,
      connectorSweepDuration:
          connectorSweepDuration ?? this.connectorSweepDuration,
      checkmarkDrawDuration:
          checkmarkDrawDuration ?? this.checkmarkDrawDuration,
      contentExpandDuration:
          contentExpandDuration ?? this.contentExpandDuration,
      curve: curve ?? this.curve,
      checkmarkCurve: checkmarkCurve ?? this.checkmarkCurve,
      enableAnimations: enableAnimations ?? this.enableAnimations,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MotionAnimationConfig &&
        other.stepTransitionDuration == stepTransitionDuration &&
        other.connectorSweepDuration == connectorSweepDuration &&
        other.checkmarkDrawDuration == checkmarkDrawDuration &&
        other.contentExpandDuration == contentExpandDuration &&
        other.curve == curve &&
        other.checkmarkCurve == checkmarkCurve &&
        other.enableAnimations == enableAnimations;
  }

  @override
  int get hashCode => Object.hash(
        stepTransitionDuration,
        connectorSweepDuration,
        checkmarkDrawDuration,
        contentExpandDuration,
        curve,
        checkmarkCurve,
        enableAnimations,
      );
}
