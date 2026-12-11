import 'package:flutter/widgets.dart';

import '../enums/motion_step_status.dart';

/// Immutable data model describing a single step in a [MotionStepper].
@immutable
class MotionStep {
  /// Creates a [MotionStep].
  const MotionStep({
    required this.title,
    this.subtitle,
    this.icon,
    this.content,
    this.status = MotionStepStatus.upcoming,
    this.isEnabled = true,
  });

  /// Primary label displayed for this step.
  final String title;

  /// Optional secondary label displayed beneath [title].
  final String? subtitle;

  /// Optional icon rendered inside the step indicator when active or upcoming.
  final IconData? icon;

  /// Optional body widget shown when this step is active in vertical mode.
  final Widget? content;

  /// Current status of the step.
  final MotionStepStatus status;

  /// Whether the user can tap this step when `onStepTapped` is provided.
  final bool isEnabled;

  /// Returns a copy of this step with the given fields replaced.
  MotionStep copyWith({
    String? title,
    String? subtitle,
    IconData? icon,
    Widget? content,
    MotionStepStatus? status,
    bool? isEnabled,
  }) {
    return MotionStep(
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      icon: icon ?? this.icon,
      content: content ?? this.content,
      status: status ?? this.status,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MotionStep &&
        other.title == title &&
        other.subtitle == subtitle &&
        other.icon == icon &&
        other.content == content &&
        other.status == status &&
        other.isEnabled == isEnabled;
  }

  @override
  int get hashCode => Object.hash(
        title,
        subtitle,
        icon,
        content,
        status,
        isEnabled,
      );
}
