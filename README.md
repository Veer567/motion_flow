# motion_flow

[![CI](https://github.com/Veer567/motion_flow/actions/workflows/ci.yml/badge.svg)](https://github.com/Veer567/motion_flow/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Platform](https://img.shields.io/badge/platform-android%20%7C%20ios%20%7C%20web%20%7C%20macos%20%7C%20windows%20%7C%20linux-lightgrey)

A zero-dependency Flutter package for animated steppers and timelines with smooth state transitions, `CustomPainter` checkmarks, `ChangeNotifier` controllers, and Material 3 theming.

## Demos

| Horizontal stepper | Error & skipped states |
| :---: | :---: |
| <img src="https://raw.githubusercontent.com/Veer567/motion_flow/main/doc/demos/horizontal.gif" width="400" alt="Horizontal MotionStepper advancing step by step, then sweeping from the first step to the last with goTo(3)"> | <img src="https://raw.githubusercontent.com/Veer567/motion_flow/main/doc/demos/states.gif" width="400" alt="MotionStepper showing a step marked as error, cleared, then skipped before finishing"> |
| **Vertical stepper** | **Timeline** |
| <img src="https://raw.githubusercontent.com/Veer567/motion_flow/main/doc/demos/vertical.gif" width="400" alt="Vertical MotionStepper expanding and collapsing each step's content as it advances and goes back"> | <img src="https://raw.githubusercontent.com/Veer567/motion_flow/main/doc/demos/timeline.gif" width="400" alt="MotionTimeline advancing through order events, rewinding, and jumping to the last event"> |

The caption under each demo shows the controller call that triggered the animation. Try it yourself with the interactive app in [`example/`](example/lib/main.dart).

## The Problem

Flutter's built-in `Stepper` is rigid to style, snaps between states instead of animating connector progress, and doesn't include a timeline widget or dedicated `ChangeNotifier` controllers. Building custom animated steppers from scratch means juggling `AnimationController`s, `didUpdateWidget`, `CustomPainter` path metrics, `Semantics`, and RTL layout edge cases.

## Why `motion_flow`?

- **Both Stepper & Timeline** in one cohesive API (`MotionStepper` + `MotionTimeline`).
- **True Sweeping Progress:** Jumping from step 1 to step 4 smoothly sweeps connectors through intermediate steps rather than snapping.
- **Drawn Checkmarks:** Uses `CustomPainter` + `PathMetric` to draw completed checkmarks smoothly.
- **Full Customization:** Override styling with `MotionStepperTheme` (`ThemeExtension`), tune timing with `MotionAnimationConfig` (including `enableAnimations: false` for reduced-motion/tests), or replace nodes/connectors via `stepBuilder` and `connectorBuilder`.
- **Accessible & Adaptive:** Built-in `Semantics` announcements, RTL support via `Directionality`, horizontal `scrollable` mode, and zero third-party dependencies.

## Platform Support

Pure Flutter with zero native/platform-channel dependencies: **Android**, **iOS**, **Web**, **macOS**, **Windows**, and **Linux**.

## Installation

```yaml
dependencies:
  motion_flow: ^0.1.0
```

## Quick Start (`MotionStepper`)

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

## Timeline Example (`MotionTimeline`)

```dart
final timelineController = MotionTimelineController(
  events: const [
    MotionEvent(
      title: 'Order Placed',
      description: 'Confirmed #MF-1042',
      timestamp: '09:15 AM',
      status: MotionEventStatus.inProgress,
    ),
    MotionEvent(
      title: 'Shipped',
      description: 'Handed over to courier',
      timestamp: '02:10 PM',
    ),
  ],
);

MotionTimeline(
  controller: timelineController,
  onEventTapped: timelineController.goTo,
);
```

## Customization

Use `MotionStepperTheme` (either directly via `theme:` or registered as a Material `ThemeExtension`), `MotionAnimationConfig`, and optional builders:

```dart
MotionStepper(
  controller: controller,
  steps: steps,
  theme: const MotionStepperTheme(
    completedColor: Colors.teal,
    activeColor: Colors.teal,
    indicatorSize: 34,
    activeIndicatorSize: 40,
    connectorThickness: 3,
  ),
  animationConfig: const MotionAnimationConfig(
    connectorSweepDuration: Duration(milliseconds: 400),
    curve: Curves.easeOutCubic,
  ),
  stepBuilder: (context, index, step, status) {
    // Return any custom widget for a step node.
    return Chip(label: Text('${index + 1}. ${step.title}'));
  },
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

## Roadmap

- Horizontal `MotionTimeline` layout mode
- Keyboard focus/shortcut navigation polish for desktop/web
- Additional `example/` themes and hosted web demo

See [example/lib/main.dart](example/lib/main.dart) for a full interactive demo of both `MotionStepper` and `MotionTimeline`.
