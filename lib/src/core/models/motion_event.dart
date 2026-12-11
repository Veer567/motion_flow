import 'package:flutter/widgets.dart';

import '../enums/motion_event_status.dart';

/// Immutable data model describing a single event in a [MotionTimeline].
@immutable
class MotionEvent {
  /// Creates a [MotionEvent].
  const MotionEvent({
    required this.title,
    this.description,
    this.timestamp,
    this.icon,
    this.trailing,
    this.status = MotionEventStatus.pending,
  });

  /// Title of the timeline event.
  final String title;

  /// Optional detailed description for the event.
  final String? description;

  /// Optional formatted timestamp or date label (e.g., `"10:30 AM"`).
  final String? timestamp;

  /// Optional icon rendered inside the timeline node.
  final IconData? icon;

  /// Optional trailing widget displayed beside the event header.
  final Widget? trailing;

  /// Current status of the event.
  final MotionEventStatus status;

  /// Returns a copy of this event with the given fields replaced.
  MotionEvent copyWith({
    String? title,
    String? description,
    String? timestamp,
    IconData? icon,
    Widget? trailing,
    MotionEventStatus? status,
  }) {
    return MotionEvent(
      title: title ?? this.title,
      description: description ?? this.description,
      timestamp: timestamp ?? this.timestamp,
      icon: icon ?? this.icon,
      trailing: trailing ?? this.trailing,
      status: status ?? this.status,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MotionEvent &&
        other.title == title &&
        other.description == description &&
        other.timestamp == timestamp &&
        other.icon == icon &&
        other.trailing == trailing &&
        other.status == status;
  }

  @override
  int get hashCode => Object.hash(
        title,
        description,
        timestamp,
        icon,
        trailing,
        status,
      );
}
