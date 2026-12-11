import 'package:flutter/material.dart';

import '../configuration/motion_animation_config.dart';
import '../controllers/motion_timeline_controller.dart';
import '../core/enums/motion_event_status.dart';
import '../core/models/motion_event.dart';
import '../theme/motion_stepper_theme.dart';

/// An animated vertical timeline widget displaying [MotionEvent] items.
class MotionTimeline extends StatefulWidget {
  /// Creates a [MotionTimeline].
  ///
  /// Provide either [controller] or [events].
  const MotionTimeline({
    super.key,
    this.controller,
    this.events = const [],
    this.animationConfig = const MotionAnimationConfig(),
    this.theme,
    this.onEventTapped,
  });

  /// Optional controller driving event list and status updates.
  final MotionTimelineController? controller;

  /// Static list of events used when [controller] is `null`.
  final List<MotionEvent> events;

  /// Animation durations and curves.
  final MotionAnimationConfig animationConfig;

  /// Optional theme override; falls back to [MotionStepperTheme.of].
  final MotionStepperTheme? theme;

  /// Called when a user taps a timeline event.
  final ValueChanged<int>? onEventTapped;

  @override
  State<MotionTimeline> createState() => _MotionTimelineState();
}

class _MotionTimelineState extends State<MotionTimeline> {
  List<MotionEvent> get _events =>
      widget.controller?.events ?? widget.events;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant MotionTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onControllerChanged);
      widget.controller?.addListener(_onControllerChanged);
    }
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onControllerChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final events = _events;
    if (events.isEmpty) {
      return const SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;
    final theme = widget.theme ?? MotionStepperTheme.of(context);
    final duration = widget.animationConfig.effective(
      widget.animationConfig.stepTransitionDuration,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(events.length, (index) {
        final event = events[index];
        final isLast = index == events.length - 1;
        final isConnectorFilled = event.status == MotionEventStatus.completed;

        final Color nodeColor;
        final Color iconColor;
        final IconData defaultIcon;

        switch (event.status) {
          case MotionEventStatus.completed:
            nodeColor = theme.completedColor ?? colorScheme.primary;
            iconColor = colorScheme.onPrimary;
            defaultIcon = Icons.check;
          case MotionEventStatus.inProgress:
            nodeColor = theme.activeColor ?? colorScheme.primaryContainer;
            iconColor = colorScheme.onPrimaryContainer;
            defaultIcon = Icons.bolt;
          case MotionEventStatus.pending:
            nodeColor = colorScheme.surface;
            iconColor = colorScheme.onSurfaceVariant;
            defaultIcon = Icons.schedule;
          case MotionEventStatus.failed:
            nodeColor = theme.errorColor ?? colorScheme.error;
            iconColor = colorScheme.onError;
            defaultIcon = Icons.close;
        }

        final nodeSize = event.status == MotionEventStatus.inProgress
            ? theme.activeIndicatorSize * 0.85
            : theme.indicatorSize * 0.85;

        return Semantics(
          label: 'Event ${index + 1} of ${events.length}, '
              '${event.status.name}, ${event.title}',
          button: widget.onEventTapped != null,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: theme.activeIndicatorSize,
                  child: Column(
                    children: [
                      SizedBox(
                        width: theme.activeIndicatorSize,
                        height: theme.activeIndicatorSize * 0.9,
                        child: Center(
                          child: AnimatedContainer(
                            duration: duration,
                            curve: widget.animationConfig.curve,
                            width: nodeSize,
                            height: nodeSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: nodeColor,
                              border: event.status == MotionEventStatus.pending
                                  ? Border.all(
                                      color: theme.upcomingColor ??
                                          colorScheme.outlineVariant,
                                      width: 1.5,
                                    )
                                  : event.status ==
                                          MotionEventStatus.inProgress
                                      ? Border.all(
                                          color: theme.activeColor ??
                                              colorScheme.primary,
                                          width: 2,
                                        )
                                      : null,
                            ),
                            child: Icon(
                              event.icon ?? defaultIcon,
                              size: nodeSize * 0.52,
                              color: iconColor,
                            ),
                          ),
                        ),
                      ),
                      if (!isLast)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: AnimatedContainer(
                              duration: duration,
                              curve: widget.animationConfig.curve,
                              width: theme.connectorThickness,
                              decoration: BoxDecoration(
                                color: isConnectorFilled
                                    ? (theme.connectorActiveColor ??
                                        colorScheme.primary)
                                    : (theme.connectorInactiveColor ??
                                        colorScheme.outlineVariant),
                                borderRadius: BorderRadius.circular(
                                  theme.connectorThickness / 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: widget.onEventTapped != null
                        ? () => widget.onEventTapped!(index)
                        : null,
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: 4,
                        bottom: isLast ? 4 : 20,
                        left: 4,
                        right: 4,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  event.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(
                                        fontWeight: event.status ==
                                                MotionEventStatus.inProgress
                                            ? FontWeight.bold
                                            : FontWeight.w600,
                                      ),
                                ),
                              ),
                              if (event.timestamp != null)
                                Text(
                                  event.timestamp!,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                ),
                              if (event.trailing != null) ...[
                                const SizedBox(width: 8),
                                event.trailing!,
                              ],
                            ],
                          ),
                          if (event.description != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              event.description!,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
