import 'package:flutter/foundation.dart';

import '../core/enums/motion_step_status.dart';

/// A [ChangeNotifier] that manages the active step and per-step statuses
/// of a [MotionStepper].
class MotionStepperController extends ChangeNotifier {
  /// Creates a [MotionStepperController].
  ///
  /// [totalSteps] must be greater than zero, and [initialStep] must be within
  /// `[0, totalSteps - 1]`.
  MotionStepperController({
    required int totalSteps,
    int initialStep = 0,
  })  : assert(totalSteps > 0, 'totalSteps must be greater than 0'),
        assert(
          initialStep >= 0 && initialStep < totalSteps,
          'initialStep must be within [0, totalSteps - 1]',
        ),
        _totalSteps = totalSteps,
        _currentStep = initialStep {
    if (totalSteps <= 0) {
      throw ArgumentError.value(
        totalSteps,
        'totalSteps',
        'Must be greater than 0.',
      );
    }
    if (initialStep < 0 || initialStep >= totalSteps) {
      throw RangeError.range(initialStep, 0, totalSteps - 1, 'initialStep');
    }
  }

  int _totalSteps;
  int _currentStep;
  final Map<int, MotionStepStatus> _statusOverrides = {};

  /// Total number of steps managed by this controller.
  int get totalSteps => _totalSteps;

  /// Index of the currently active step (`0`-based).
  int get currentStep => _currentStep;

  /// Whether advancing to the next step is possible.
  bool get canGoNext => _currentStep < _totalSteps - 1;

  /// Whether moving back to the previous step is possible.
  bool get canGoPrevious => _currentStep > 0;

  /// Whether the controller is on the final step and it is marked completed.
  bool get isCompleted =>
      _statusOverrides[_totalSteps - 1] == MotionStepStatus.completed;

  /// Normalized progress from `0.0` (first step) to `1.0` (last step).
  double get progress =>
      _totalSteps <= 1 ? 1.0 : _currentStep / (_totalSteps - 1);

  /// Returns the effective [MotionStepStatus] for [index].
  MotionStepStatus statusFor(int index) {
    RangeError.checkValidIndex(index, List<int>.filled(_totalSteps, 0), 'index');
    final override = _statusOverrides[index];
    if (override != null) return override;
    if (index < _currentStep) return MotionStepStatus.completed;
    if (index == _currentStep) return MotionStepStatus.active;
    return MotionStepStatus.upcoming;
  }

  /// Advances to the next step if [canGoNext] is `true`.
  ///
  /// Marks the current step as [MotionStepStatus.completed] unless it was
  /// explicitly marked [MotionStepStatus.skipped]. If already on the final
  /// step, marks the final step as [MotionStepStatus.completed].
  void next() {
    if (_statusOverrides[_currentStep] != MotionStepStatus.skipped) {
      _statusOverrides[_currentStep] = MotionStepStatus.completed;
    }
    if (canGoNext) {
      _currentStep++;
      _statusOverrides[_currentStep] = MotionStepStatus.active;
    }
    notifyListeners();
  }

  /// Moves back to the previous step if [canGoPrevious] is `true`.
  void previous() {
    if (!canGoPrevious) return;
    _statusOverrides.remove(_currentStep);
    _currentStep--;
    _statusOverrides[_currentStep] = MotionStepStatus.active;
    notifyListeners();
  }

  /// Jumps directly to [index] if it is within `[0, totalSteps - 1]`.
  void goTo(int index) {
    RangeError.checkValidIndex(index, List<int>.filled(_totalSteps, 0), 'index');
    if (index == _currentStep &&
        _statusOverrides[index] == MotionStepStatus.active) {
      return;
    }
    if (index > _currentStep) {
      for (var i = _currentStep; i < index; i++) {
        if (_statusOverrides[i] != MotionStepStatus.skipped) {
          _statusOverrides[i] = MotionStepStatus.completed;
        }
      }
    } else {
      for (var i = index + 1; i <= _currentStep; i++) {
        _statusOverrides.remove(i);
      }
    }
    _currentStep = index;
    _statusOverrides[_currentStep] = MotionStepStatus.active;
    notifyListeners();
  }

  /// Sets an explicit [status] override for step [index].
  void setStepStatus(int index, MotionStepStatus status) {
    RangeError.checkValidIndex(index, List<int>.filled(_totalSteps, 0), 'index');
    _statusOverrides[index] = status;
    notifyListeners();
  }

  /// Marks the current step as [MotionStepStatus.skipped] and advances if possible.
  void skip() {
    _statusOverrides[_currentStep] = MotionStepStatus.skipped;
    if (canGoNext) {
      _currentStep++;
      _statusOverrides[_currentStep] = MotionStepStatus.active;
    }
    notifyListeners();
  }

  /// Resets the controller to step `0` and clears all status overrides.
  void reset() {
    _currentStep = 0;
    _statusOverrides.clear();
    notifyListeners();
  }

  /// Updates [totalSteps], clamping [currentStep] if necessary.
  void updateTotalSteps(int newTotal) {
    if (newTotal <= 0) {
      throw ArgumentError.value(newTotal, 'newTotal', 'Must be greater than 0.');
    }
    _totalSteps = newTotal;
    if (_currentStep >= _totalSteps) {
      _currentStep = _totalSteps - 1;
    }
    _statusOverrides.removeWhere((key, _) => key >= _totalSteps);
    notifyListeners();
  }
}
