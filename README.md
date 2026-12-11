# motion_flow

A Flutter package for animated steppers and timelines with clean, customizable state transitions.

## Features

- **`MotionStepper`**: Animated horizontal and vertical stepper with sweeping connector progress, `CustomPainter` checkmark drawing, expandable vertical step content, custom `stepBuilder` / `connectorBuilder`, `scrollable` mode, `Semantics`, and RTL support.
- **`MotionTimeline`**: Animated vertical timeline for `MotionEvent` items with status-aware indicators (`completed`, `inProgress`, `pending`, `failed`).
- **Controllers**: `MotionStepperController` and `MotionTimelineController` (`ChangeNotifier`) for programmatic navigation, skipping, error states, and resetting.
- **Theming & Config**: `MotionStepperTheme` (`ThemeExtension`) and `MotionAnimationConfig` for customizing colors, sizes, curves, and durations.

## Installation

```yaml
dependencies:
  motion_flow: ^0.1.0
```

## Usage

```dart
final controller = MotionStepperController(totalSteps: 3);

MotionStepper(
  controller: controller,
  steps: const [
    MotionStep(title: 'Account', subtitle: 'Profile'),
    MotionStep(title: 'Address', subtitle: 'Delivery'),
    MotionStep(title: 'Confirm', subtitle: 'Review'),
  ],
  onStepTapped: controller.goTo,
);
```

## API Overview

| Symbol | Purpose |
| --- | --- |
| `MotionStepper` | Animated horizontal/vertical stepper widget |
| `MotionTimeline` | Animated vertical event timeline widget |
| `MotionStep` | Immutable step model (`title`, `subtitle`, `icon`, `content`, `status`, `isEnabled`) |
| `MotionEvent` | Immutable timeline event model (`title`, `description`, `timestamp`, `icon`, `status`) |
| `MotionStepperController` | `ChangeNotifier` for `next()`, `previous()`, `goTo()`, `skip()`, `setStepStatus()`, `reset()` |
| `MotionTimelineController` | `ChangeNotifier` for `advance()`, `rewind()`, `goTo()`, `setEventStatus()`, `addEvent()`, `reset()` |
| `MotionStepperTheme` | `ThemeExtension` for colors, indicator sizes, and connector thickness |
| `MotionAnimationConfig` | Animation durations, curves, and `enableAnimations` toggle |

See `example/lib/main.dart` for a full interactive demo of both `MotionStepper` and `MotionTimeline`.
