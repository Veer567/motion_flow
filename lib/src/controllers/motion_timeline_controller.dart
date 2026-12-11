import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../core/enums/motion_event_status.dart';
import '../core/models/motion_event.dart';

/// A [ChangeNotifier] that manages the events and active progression of a
/// [MotionTimeline].
class MotionTimelineController extends ChangeNotifier {
  /// Creates a [MotionTimelineController] with an initial list of [events].
  MotionTimelineController({
    List<MotionEvent> events = const [],
    int initialIndex = 0,
  })  : _events = List<MotionEvent>.from(events),
        _activeIndex = events.isEmpty
            ? 0
            : initialIndex.clamp(0, events.length - 1);

  final List<MotionEvent> _events;
  int _activeIndex;

  /// Unmodifiable view of the timeline's events.
  UnmodifiableListView<MotionEvent> get events => UnmodifiableListView(_events);

  /// Total number of events in the timeline.
  int get eventCount => _events.length;

  /// Currently highlighted event index (`0`-based).
  int get activeIndex => _activeIndex;

  /// Whether advancing to the next event is possible.
  bool get canAdvance => _events.isNotEmpty && _activeIndex < _events.length - 1;

  /// Whether rewinding to the previous event is possible.
  bool get canRewind => _events.isNotEmpty && _activeIndex > 0;

  /// Normalized progress from `0.0` to `1.0` across all events.
  double get progress {
    if (_events.length <= 1) return _events.isEmpty ? 0.0 : 1.0;
    return _activeIndex / (_events.length - 1);
  }

  /// Marks the current event as [MotionEventStatus.completed] and advances
  /// to the next event if available.
  void advance() {
    if (_events.isEmpty) return;
    _events[_activeIndex] = _events[_activeIndex].copyWith(
      status: MotionEventStatus.completed,
    );
    if (canAdvance) {
      _activeIndex++;
      _events[_activeIndex] = _events[_activeIndex].copyWith(
        status: MotionEventStatus.inProgress,
      );
    }
    notifyListeners();
  }

  /// Rewinds to the previous event if [canRewind] is `true`.
  void rewind() {
    if (!canRewind) return;
    _events[_activeIndex] = _events[_activeIndex].copyWith(
      status: MotionEventStatus.pending,
    );
    _activeIndex--;
    _events[_activeIndex] = _events[_activeIndex].copyWith(
      status: MotionEventStatus.inProgress,
    );
    notifyListeners();
  }

  /// Jumps to event [index], updating intermediate event statuses.
  void goTo(int index) {
    RangeError.checkValidIndex(index, _events, 'index');
    if (index == _activeIndex) return;

    if (index > _activeIndex) {
      for (var i = _activeIndex; i < index; i++) {
        if (_events[i].status != MotionEventStatus.failed) {
          _events[i] = _events[i].copyWith(status: MotionEventStatus.completed);
        }
      }
    } else {
      for (var i = index + 1; i <= _activeIndex; i++) {
        _events[i] = _events[i].copyWith(status: MotionEventStatus.pending);
      }
    }

    _activeIndex = index;
    _events[_activeIndex] = _events[_activeIndex].copyWith(
      status: MotionEventStatus.inProgress,
    );
    notifyListeners();
  }

  /// Updates the [status] of the event at [index].
  void setEventStatus(int index, MotionEventStatus status) {
    RangeError.checkValidIndex(index, _events, 'index');
    _events[index] = _events[index].copyWith(status: status);
    notifyListeners();
  }

  /// Appends a new [event] to the timeline.
  void addEvent(MotionEvent event) {
    _events.add(event);
    notifyListeners();
  }

  /// Replaces all events with [events] and resets [activeIndex] to `0`
  /// (or [initialIndex] if provided).
  void replaceEvents(List<MotionEvent> events, {int initialIndex = 0}) {
    _events
      ..clear()
      ..addAll(events);
    _activeIndex =
        _events.isEmpty ? 0 : initialIndex.clamp(0, _events.length - 1);
    notifyListeners();
  }

  /// Resets all events to [MotionEventStatus.pending] (with index `0` set to
  /// [MotionEventStatus.inProgress] if non-empty).
  void reset() {
    _activeIndex = 0;
    for (var i = 0; i < _events.length; i++) {
      _events[i] = _events[i].copyWith(
        status: i == 0
            ? MotionEventStatus.inProgress
            : MotionEventStatus.pending,
      );
    }
    notifyListeners();
  }
}
