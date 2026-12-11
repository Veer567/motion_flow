import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import '../configuration/motion_animation_config.dart';
import '../controllers/motion_timeline_controller.dart';
import '../core/enums/motion_event_status.dart';
import '../core/enums/motion_orientation.dart';
import '../core/models/motion_event.dart';
import '../theme/motion_stepper_theme.dart';

/// Width of each event column in a horizontal [MotionTimeline] when
/// [MotionTimeline.scrollable] is `true` or the width is unbounded.
const double _kScrollableEventWidth = 140;

/// Narrowest event column a fit-to-width horizontal [MotionTimeline] uses
/// before it falls back to scrolling instead of overflowing.
const double _kMinEventWidth = 72;

/// An animated event timeline widget displaying [MotionEvent] items in a
/// vertical (default) or horizontal layout.
class MotionTimeline extends StatefulWidget {
  /// Creates a [MotionTimeline].
  ///
  /// Provide either [controller] or [events].
  const MotionTimeline({
    super.key,
    this.controller,
    this.events = const [],
    this.orientation = MotionOrientation.vertical,
    this.scrollable = false,
    this.animationConfig = const MotionAnimationConfig(),
    this.theme,
    this.onEventTapped,
  });

  /// Optional controller driving event list and status updates.
  final MotionTimelineController? controller;

  /// Static list of events used when [controller] is `null`.
  final List<MotionEvent> events;

  /// Layout direction of the timeline.
  ///
  /// [MotionOrientation.horizontal] lays events out from the leading edge,
  /// so right-to-left [Directionality] places the first event on the right.
  final MotionOrientation orientation;

  /// Whether the horizontal layout scrolls with fixed-width event columns
  /// instead of sharing the available width.
  ///
  /// When `false`, a horizontal timeline still scrolls if the available width
  /// is too narrow to fit every event, rather than overflowing. Has no effect
  /// on the vertical layout.
  final bool scrollable;

  /// Animation durations and curves.
  final MotionAnimationConfig animationConfig;

  /// Optional theme override; falls back to [MotionStepperTheme.of].
  final MotionStepperTheme? theme;

  /// Called when a user taps a timeline event.
  final ValueChanged<int>? onEventTapped;

  @override
  State<MotionTimeline> createState() => _MotionTimelineState();
}

class _MotionTimelineState extends State<MotionTimeline>
    with SingleTickerProviderStateMixin {
  /// Drives connector fill in the horizontal layout. Each connector `i`
  /// (between events `i` and `i + 1`) animates from `_from[i]` to `_to[i]`
  /// within its own `_windows[i]` slice of the sweep, so multi-connector
  /// changes such as `goTo` fill one connector after another.
  late final AnimationController _sweep;
  List<double> _from = const [];
  List<double> _to = const [];
  List<(double, double)> _windows = const [];

  List<MotionEvent> get _events => widget.controller?.events ?? widget.events;

  bool get _animatesConnectors =>
      widget.orientation == MotionOrientation.horizontal &&
      widget.animationConfig.enableAnimations;

  @override
  void initState() {
    super.initState();
    _sweep = AnimationController(vsync: this, value: 1);
    _syncConnectors(animate: false);
    widget.controller?.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant MotionTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onControllerChanged);
      widget.controller?.addListener(_onControllerChanged);
    }
    _syncConnectors(
      animate:
          _animatesConnectors && oldWidget.orientation == widget.orientation,
    );
  }

  void _onControllerChanged() {
    if (!mounted) return;
    _syncConnectors(animate: _animatesConnectors);
    setState(() {});
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onControllerChanged);
    _sweep.dispose();
    super.dispose();
  }

  /// Current fill (`0.0`–`1.0`) of the connector after event [index].
  double _connectorProgress(int index) {
    if (index >= _to.length) return 0;
    final (start, end) = _windows[index];
    final t = widget.animationConfig.curve.transform(_sweep.value);
    final local = end > start ? ((t - start) / (end - start)) : 1.0;
    return lerpDouble(_from[index], _to[index], local.clamp(0.0, 1.0))!;
  }

  /// Retargets connector fills to match the events' statuses.
  void _syncConnectors({required bool animate}) {
    final events = _events;
    final targets = [
      for (var i = 0; i < events.length - 1; i++)
        events[i].status == MotionEventStatus.completed ? 1.0 : 0.0,
    ];
    // Same targets (e.g. a parent rebuild): let any running sweep finish.
    if (animate && listEquals(targets, _to)) return;

    final current = [
      for (var i = 0; i < targets.length; i++)
        // Connectors added since the last sync (e.g. via `addEvent`) start
        // empty so they sweep in.
        i < _to.length ? _connectorProgress(i) : (animate ? 0.0 : targets[i]),
    ];
    final changed = [
      for (var i = 0; i < targets.length; i++)
        if (current[i] != targets[i]) i,
    ];

    if (!animate || changed.isEmpty) {
      _sweep.stop();
      _sweep.value = 1;
      _from = targets;
      _to = targets;
      _windows = List.filled(targets.length, (0.0, 1.0));
      return;
    }

    // Sweep in the direction of travel: forwards when filling, backwards
    // when emptying (e.g. `rewind` or `reset`).
    final filling = changed.where((i) => targets[i] > current[i]).length;
    final ordered = filling * 2 >= changed.length ? changed : changed.reversed;
    final windows = List.filled(targets.length, (0.0, 1.0));
    var slot = 0;
    for (final i in ordered) {
      windows[i] = (slot / changed.length, (slot + 1) / changed.length);
      slot++;
    }

    _from = current;
    _to = targets;
    _windows = windows;
    _sweep
      ..duration = widget.animationConfig.connectorSweepDuration
      ..forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final events = _events;
    if (events.isEmpty) {
      return const SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;
    final theme = widget.theme ?? MotionStepperTheme.of(context);

    if (widget.orientation == MotionOrientation.horizontal) {
      return _buildHorizontal(
        context: context,
        events: events,
        colorScheme: colorScheme,
        theme: theme,
      );
    }
    return _buildVertical(
      context: context,
      events: events,
      colorScheme: colorScheme,
      theme: theme,
    );
  }

  Widget _buildVertical({
    required BuildContext context,
    required List<MotionEvent> events,
    required ColorScheme colorScheme,
    required MotionStepperTheme theme,
  }) {
    final duration = widget.animationConfig.effective(
      widget.animationConfig.stepTransitionDuration,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(events.length, (index) {
        final event = events[index];
        final isLast = index == events.length - 1;
        final isConnectorFilled = event.status == MotionEventStatus.completed;

        return Semantics(
          label: _semanticLabel(index, events),
          button: widget.onEventTapped != null,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: theme.activeIndicatorSize,
                  child: Column(
                    children: [
                      _buildNode(
                        event: event,
                        colorScheme: colorScheme,
                        theme: theme,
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
                                color:
                                    isConnectorFilled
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
                    onTap: _tapHandler(index),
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
                                // Already announced by the event's label.
                                child: ExcludeSemantics(
                                  child: Text(
                                    event.title,
                                    style: _titleStyle(context, event),
                                  ),
                                ),
                              ),
                              if (event.timestamp != null)
                                Text(
                                  event.timestamp!,
                                  style: _timestampStyle(context, colorScheme),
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
                              style: _descriptionStyle(context, colorScheme),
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

  Widget _buildHorizontal({
    required BuildContext context,
    required List<MotionEvent> events,
    required ColorScheme colorScheme,
    required MotionStepperTheme theme,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = events.length;
        final fitsWidth =
            !widget.scrollable &&
            constraints.hasBoundedWidth &&
            constraints.maxWidth / count >= _kMinEventWidth;
        final double? columnWidth =
            fitsWidth
                ? null
                : widget.scrollable || !constraints.hasBoundedWidth
                ? _kScrollableEventWidth
                : _kMinEventWidth;

        final row = AnimatedBuilder(
          animation: _sweep,
          builder:
              (context, _) => Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: fitsWidth ? MainAxisSize.max : MainAxisSize.min,
                children: List.generate(count, (index) {
                  final column = _buildHorizontalEvent(
                    context: context,
                    index: index,
                    events: events,
                    colorScheme: colorScheme,
                    theme: theme,
                  );
                  return fitsWidth
                      ? Expanded(child: column)
                      : SizedBox(width: columnWidth, child: column);
                }),
              ),
        );

        if (fitsWidth || !constraints.hasBoundedWidth) return row;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: row,
        );
      },
    );
  }

  Widget _buildHorizontalEvent({
    required BuildContext context,
    required int index,
    required List<MotionEvent> events,
    required ColorScheme colorScheme,
    required MotionStepperTheme theme,
  }) {
    final event = events[index];
    final activeColor = theme.connectorActiveColor ?? colorScheme.primary;
    final inactiveColor =
        theme.connectorInactiveColor ?? colorScheme.outlineVariant;

    // The connector between events `i` and `i + 1` is split across both
    // columns: the trailing half of `i` fills first, then the leading half
    // of `i + 1`.
    Widget half(double fill) => Center(
      child: SizedBox(
        height: theme.connectorThickness,
        width: double.infinity,
        child: ColoredBox(
          color: inactiveColor,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: fill.clamp(0.0, 1.0),
              heightFactor: 1,
              child: ColoredBox(color: activeColor),
            ),
          ),
        ),
      ),
    );

    final leading =
        index == 0
            ? const SizedBox.shrink()
            : Padding(
              padding: const EdgeInsetsDirectional.only(end: 4),
              child: half(_connectorProgress(index - 1) * 2 - 1),
            );
    final trailing =
        index == events.length - 1
            ? const SizedBox.shrink()
            : Padding(
              padding: const EdgeInsetsDirectional.only(start: 4),
              child: half(_connectorProgress(index) * 2),
            );

    return Semantics(
      label: _semanticLabel(index, events),
      button: widget.onEventTapped != null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(child: leading),
              _buildNode(event: event, colorScheme: colorScheme, theme: theme),
              Expanded(child: trailing),
            ],
          ),
          const SizedBox(height: 4),
          InkWell(
            onTap: _tapHandler(index),
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Already announced by the event's label.
                  ExcludeSemantics(
                    child: Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: _titleStyle(context, event),
                    ),
                  ),
                  if (event.timestamp != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      event.timestamp!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: _timestampStyle(context, colorScheme),
                    ),
                  ],
                  if (event.description != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      event.description!,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: _descriptionStyle(context, colorScheme),
                    ),
                  ],
                  if (event.trailing != null) ...[
                    const SizedBox(height: 6),
                    event.trailing!,
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The status indicator shared by both layouts.
  Widget _buildNode({
    required MotionEvent event,
    required ColorScheme colorScheme,
    required MotionStepperTheme theme,
  }) {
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

    final nodeSize =
        event.status == MotionEventStatus.inProgress
            ? theme.activeIndicatorSize * 0.85
            : theme.indicatorSize * 0.85;

    return SizedBox(
      width: theme.activeIndicatorSize,
      height: theme.activeIndicatorSize * 0.9,
      child: Center(
        child: AnimatedContainer(
          duration: widget.animationConfig.effective(
            widget.animationConfig.stepTransitionDuration,
          ),
          curve: widget.animationConfig.curve,
          width: nodeSize,
          height: nodeSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: nodeColor,
            border:
                event.status == MotionEventStatus.pending
                    ? Border.all(
                      color: theme.upcomingColor ?? colorScheme.outlineVariant,
                      width: 1.5,
                    )
                    : event.status == MotionEventStatus.inProgress
                    ? Border.all(
                      color: theme.activeColor ?? colorScheme.primary,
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
    );
  }

  String _semanticLabel(int index, List<MotionEvent> events) {
    final event = events[index];
    return 'Event ${index + 1} of ${events.length}, '
        '${event.status.name}, ${event.title}';
  }

  VoidCallback? _tapHandler(int index) {
    final onEventTapped = widget.onEventTapped;
    return onEventTapped == null ? null : () => onEventTapped(index);
  }

  TextStyle? _titleStyle(BuildContext context, MotionEvent event) {
    return Theme.of(context).textTheme.titleSmall?.copyWith(
      fontWeight:
          event.status == MotionEventStatus.inProgress
              ? FontWeight.bold
              : FontWeight.w600,
    );
  }

  TextStyle? _timestampStyle(BuildContext context, ColorScheme colorScheme) {
    return Theme.of(
      context,
    ).textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant);
  }

  TextStyle? _descriptionStyle(BuildContext context, ColorScheme colorScheme) {
    return Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant);
  }
}
