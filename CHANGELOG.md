## Unreleased

- Added a horizontal layout to `MotionTimeline` via `orientation: MotionOrientation.horizontal` (vertical stays the default). Connectors after completed events sweep in using `MotionAnimationConfig.connectorSweepDuration`, multi-event jumps fill connectors in order, and `enableAnimations: false` snaps immediately.
- Added `MotionTimeline.scrollable` for fixed-width, horizontally scrolling event columns. Without it, a horizontal timeline that is too narrow to fit its events scrolls instead of overflowing.
- Fixed `MotionTimeline` announcing each event's title twice to screen readers.
- Example app: the Timeline tab can switch between vertical and horizontal layouts and toggle a failed event.

## 0.1.0

- Implemented `MotionStepper` (horizontal and vertical layouts, sweeping connector progress, `CustomPainter` checkmark animation, expandable vertical content, `stepBuilder` & `connectorBuilder`, `scrollable` mode, `Semantics`, and RTL support).
- Implemented `MotionTimeline` and `MotionTimelineController` for animated event timelines.
- Added `MotionStepperController`, `MotionStepperTheme` (`ThemeExtension`), `MotionAnimationConfig`, `MotionStep`, `MotionEvent`, and status/orientation enums.
- Added unit and widget tests plus an interactive example app.

## 0.0.1

- Initial package setup (`pubspec.yaml`, `analysis_options.yaml`, `lib/`, `test/`, and `example/` structure).
