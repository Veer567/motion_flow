import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// Theme extension for customizing [MotionStepper] and [MotionTimeline]
/// colors and dimensions.
@immutable
class MotionStepperTheme extends ThemeExtension<MotionStepperTheme> {
  /// Creates a [MotionStepperTheme].
  const MotionStepperTheme({
    this.completedColor,
    this.activeColor,
    this.upcomingColor,
    this.errorColor,
    this.skippedColor,
    this.connectorActiveColor,
    this.connectorInactiveColor,
    this.indicatorSize = 36.0,
    this.activeIndicatorSize = 40.0,
    this.connectorThickness = 3.0,
  });

  /// Fill color for completed steps or events.
  final Color? completedColor;

  /// Accent color for the active step or in-progress event.
  final Color? activeColor;

  /// Border/foreground color for upcoming or pending items.
  final Color? upcomingColor;

  /// Color for error or failed items.
  final Color? errorColor;

  /// Color for skipped items.
  final Color? skippedColor;

  /// Color of filled connector segments.
  final Color? connectorActiveColor;

  /// Color of unfilled connector tracks.
  final Color? connectorInactiveColor;

  /// Diameter of inactive step/event indicators.
  final double indicatorSize;

  /// Diameter of the active step/event indicator.
  final double activeIndicatorSize;

  /// Thickness of connector lines.
  final double connectorThickness;

  /// Resolves the effective [MotionStepperTheme] from [BuildContext],
  /// falling back to defaults when no extension is registered.
  static MotionStepperTheme of(BuildContext context) {
    return Theme.of(context).extension<MotionStepperTheme>() ??
        const MotionStepperTheme();
  }

  @override
  MotionStepperTheme copyWith({
    Color? completedColor,
    Color? activeColor,
    Color? upcomingColor,
    Color? errorColor,
    Color? skippedColor,
    Color? connectorActiveColor,
    Color? connectorInactiveColor,
    double? indicatorSize,
    double? activeIndicatorSize,
    double? connectorThickness,
  }) {
    return MotionStepperTheme(
      completedColor: completedColor ?? this.completedColor,
      activeColor: activeColor ?? this.activeColor,
      upcomingColor: upcomingColor ?? this.upcomingColor,
      errorColor: errorColor ?? this.errorColor,
      skippedColor: skippedColor ?? this.skippedColor,
      connectorActiveColor: connectorActiveColor ?? this.connectorActiveColor,
      connectorInactiveColor:
          connectorInactiveColor ?? this.connectorInactiveColor,
      indicatorSize: indicatorSize ?? this.indicatorSize,
      activeIndicatorSize: activeIndicatorSize ?? this.activeIndicatorSize,
      connectorThickness: connectorThickness ?? this.connectorThickness,
    );
  }

  @override
  MotionStepperTheme lerp(ThemeExtension<MotionStepperTheme>? other, double t) {
    if (other is! MotionStepperTheme) return this;
    return MotionStepperTheme(
      completedColor: Color.lerp(completedColor, other.completedColor, t),
      activeColor: Color.lerp(activeColor, other.activeColor, t),
      upcomingColor: Color.lerp(upcomingColor, other.upcomingColor, t),
      errorColor: Color.lerp(errorColor, other.errorColor, t),
      skippedColor: Color.lerp(skippedColor, other.skippedColor, t),
      connectorActiveColor:
          Color.lerp(connectorActiveColor, other.connectorActiveColor, t),
      connectorInactiveColor:
          Color.lerp(connectorInactiveColor, other.connectorInactiveColor, t),
      indicatorSize: lerpDouble(indicatorSize, other.indicatorSize, t) ??
          indicatorSize,
      activeIndicatorSize:
          lerpDouble(activeIndicatorSize, other.activeIndicatorSize, t) ??
              activeIndicatorSize,
      connectorThickness:
          lerpDouble(connectorThickness, other.connectorThickness, t) ??
              connectorThickness,
    );
  }
}
