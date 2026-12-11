import 'package:material_ui/material_ui.dart';

import '../configuration/motion_animation_config.dart';
import '../controllers/motion_stepper_controller.dart';
import '../core/enums/motion_orientation.dart';
import '../core/enums/motion_step_status.dart';
import '../core/models/motion_step.dart';
import '../painters/motion_step_painter.dart';
import '../theme/motion_stepper_theme.dart';

/// Builder for customizing the appearance of an individual step in [MotionStepper].
typedef MotionStepBuilder = Widget Function(
  BuildContext context,
  int index,
  MotionStep step,
  MotionStepStatus status,
);

/// Builder for customizing the connector segment after step [index] in [MotionStepper].
typedef MotionConnectorBuilder = Widget Function(
  BuildContext context,
  int index,
  double progress,
  MotionStepStatus leftStatus,
);

/// An animated stepper widget supporting horizontal and vertical layouts,
/// custom step statuses, sweeping connector progress, and expandable content.
class MotionStepper extends StatefulWidget {
  /// Creates a [MotionStepper].
  ///
  /// Provide either [controller] or [currentStep]. When [controller] is
  /// supplied, step progression and statuses are read from it automatically.
  const MotionStepper({
    super.key,
    required this.steps,
    this.controller,
    this.currentStep = 0,
    this.orientation = MotionOrientation.horizontal,
    this.animationConfig = const MotionAnimationConfig(),
    this.theme,
    this.onStepTapped,
    this.showStepNumbers = true,
    this.scrollable = false,
    this.disabledOpacity = 0.45,
    this.stepBuilder,
    this.connectorBuilder,
  });

  /// Steps rendered by the stepper.
  final List<MotionStep> steps;

  /// Optional controller driving the active step and per-step statuses.
  final MotionStepperController? controller;

  /// Active step index used when [controller] is `null`.
  final int currentStep;

  /// Layout direction of the stepper.
  final MotionOrientation orientation;

  /// Animation durations and curves.
  final MotionAnimationConfig animationConfig;

  /// Optional theme override; falls back to [MotionStepperTheme.of].
  final MotionStepperTheme? theme;

  /// Called when a user taps an enabled step.
  final ValueChanged<int>? onStepTapped;

  /// Whether to show `1`-based step numbers when a step has no [MotionStep.icon].
  final bool showStepNumbers;

  /// Whether horizontal layout scrolls horizontally instead of shrinking to fit.
  final bool scrollable;

  /// Opacity applied to steps with [MotionStep.isEnabled] set to `false`.
  final double disabledOpacity;

  /// Optional custom builder overriding the default step node & label.
  final MotionStepBuilder? stepBuilder;

  /// Optional custom builder overriding the default connector line.
  final MotionConnectorBuilder? connectorBuilder;

  @override
  State<MotionStepper> createState() => _MotionStepperState();
}

class _MotionStepperState extends State<MotionStepper>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweepController;
  late Animation<double> _sweepAnimation;
  double _displayedStep = 0;

  int get _activeStep {
    if (widget.steps.isEmpty) return 0;
    final raw = widget.controller?.currentStep ?? widget.currentStep;
    return raw.clamp(0, widget.steps.length - 1);
  }

  @override
  void initState() {
    super.initState();
    _displayedStep = _activeStep.toDouble();
    _sweepController = AnimationController(
      vsync: this,
      duration: widget.animationConfig.effective(
        widget.animationConfig.connectorSweepDuration,
      ),
    );
    _sweepAnimation = AlwaysStoppedAnimation<double>(_displayedStep);
    widget.controller?.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant MotionStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onControllerChanged);
      widget.controller?.addListener(_onControllerChanged);
    }
    _sweepController.duration = widget.animationConfig.effective(
      widget.animationConfig.connectorSweepDuration,
    );
    if (oldWidget.currentStep != widget.currentStep ||
        oldWidget.controller != widget.controller) {
      _animateSweepTo(_activeStep.toDouble());
    }
  }

  void _onControllerChanged() {
    if (!mounted) return;
    _animateSweepTo(_activeStep.toDouble());
    setState(() {});
  }

  void _animateSweepTo(double target) {
    final start = _sweepAnimation.value;
    if (start == target) return;

    if (!widget.animationConfig.enableAnimations) {
      _displayedStep = target;
      _sweepAnimation = AlwaysStoppedAnimation<double>(target);
      setState(() {});
      return;
    }

    _sweepAnimation = Tween<double>(begin: start, end: target).animate(
      CurvedAnimation(
        parent: _sweepController,
        curve: widget.animationConfig.curve,
      ),
    );
    _sweepController
      ..reset()
      ..forward();
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onControllerChanged);
    _sweepController.dispose();
    super.dispose();
  }

  MotionStepStatus _resolveStatus(int index) {
    if (widget.controller != null) {
      return widget.controller!.statusFor(index);
    }
    final explicit = widget.steps[index].status;
    if (explicit != MotionStepStatus.upcoming) return explicit;
    if (index < _activeStep) return MotionStepStatus.completed;
    if (index == _activeStep) return MotionStepStatus.active;
    return MotionStepStatus.upcoming;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.steps.isEmpty) {
      return const SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;
    final theme = widget.theme ?? MotionStepperTheme.of(context);
    final textDirection = Directionality.of(context);

    return AnimatedBuilder(
      animation: _sweepController,
      builder: (context, _) {
        final sweepValue = _sweepAnimation.value;
        if (widget.orientation == MotionOrientation.horizontal) {
          return _buildHorizontal(
            context: context,
            colorScheme: colorScheme,
            theme: theme,
            sweepValue: sweepValue,
            textDirection: textDirection,
          );
        }
        return _buildVertical(
          context: context,
          colorScheme: colorScheme,
          theme: theme,
          sweepValue: sweepValue,
        );
      },
    );
  }

  Widget _buildHorizontal({
    required BuildContext context,
    required ColorScheme colorScheme,
    required MotionStepperTheme theme,
    required double sweepValue,
    required TextDirection textDirection,
  }) {
    final count = widget.steps.length;
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: widget.scrollable ? MainAxisSize.min : MainAxisSize.max,
      children: List.generate(count * 2 - 1, (index) {
        if (index.isOdd) {
          final leftIndex = index ~/ 2;
          final segmentProgress = (sweepValue - leftIndex).clamp(0.0, 1.0);
          final leftStatus = _resolveStatus(leftIndex);
          final activeLineColor = leftStatus == MotionStepStatus.skipped
              ? (theme.skippedColor ?? colorScheme.outline)
              : (theme.connectorActiveColor ?? colorScheme.primary);
          final inactiveLineColor =
              theme.connectorInactiveColor ?? colorScheme.outlineVariant;

          final connector = widget.connectorBuilder != null
              ? widget.connectorBuilder!(
                  context,
                  leftIndex,
                  segmentProgress,
                  leftStatus,
                )
              : ClipRRect(
                  borderRadius:
                      BorderRadius.circular(theme.connectorThickness / 2),
                  child: SizedBox(
                    height: theme.connectorThickness,
                    width: widget.scrollable ? 40 : null,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: inactiveLineColor),
                      child: Align(
                        alignment: textDirection == TextDirection.rtl
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: segmentProgress,
                          heightFactor: 1.0,
                          child: ColoredBox(color: activeLineColor),
                        ),
                      ),
                    ),
                  ),
                );

          final paddedConnector = Padding(
            padding: EdgeInsets.only(
              top: (theme.activeIndicatorSize - theme.connectorThickness) / 2,
              left: 4,
              right: 4,
            ),
            child: connector,
          );

          return widget.scrollable
              ? paddedConnector
              : Expanded(child: paddedConnector);
        }

        final stepIndex = index ~/ 2;
        final step = widget.steps[stepIndex];
        final status = _resolveStatus(stepIndex);

        final header = _buildStepHeader(
          context: context,
          stepIndex: stepIndex,
          step: step,
          status: status,
          colorScheme: colorScheme,
          theme: theme,
          horizontal: true,
        );

        return widget.scrollable
            ? header
            : Flexible(flex: 0, child: header);
      }),
    );

    if (widget.scrollable) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: row,
      );
    }
    return row;
  }

  Widget _buildVertical({
    required BuildContext context,
    required ColorScheme colorScheme,
    required MotionStepperTheme theme,
    required double sweepValue,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(widget.steps.length, (stepIndex) {
        final step = widget.steps[stepIndex];
        final status = _resolveStatus(stepIndex);
        final isLast = stepIndex == widget.steps.length - 1;
        final segmentProgress = (sweepValue - stepIndex).clamp(0.0, 1.0);
        final activeLineColor = status == MotionStepStatus.skipped
            ? (theme.skippedColor ?? colorScheme.outline)
            : (theme.connectorActiveColor ?? colorScheme.primary);
        final inactiveLineColor =
            theme.connectorInactiveColor ?? colorScheme.outlineVariant;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: theme.activeIndicatorSize,
                child: Column(
                  children: [
                    _buildIndicator(
                      stepIndex: stepIndex,
                      step: step,
                      status: status,
                      colorScheme: colorScheme,
                      theme: theme,
                    ),
                    if (!isLast)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: widget.connectorBuilder != null
                              ? widget.connectorBuilder!(
                                  context,
                                  stepIndex,
                                  segmentProgress,
                                  status,
                                )
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    theme.connectorThickness / 2,
                                  ),
                                  child: SizedBox(
                                    width: theme.connectorThickness,
                                    child: CustomPaint(
                                      painter: _VerticalConnectorPainter(
                                        progress: segmentProgress,
                                        activeColor: activeLineColor,
                                        inactiveColor: inactiveLineColor,
                                        radius: theme.connectorThickness / 2,
                                      ),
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
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStepHeader(
                        context: context,
                        stepIndex: stepIndex,
                        step: step,
                        status: status,
                        colorScheme: colorScheme,
                        theme: theme,
                        horizontal: false,
                      ),
                      if (step.content != null)
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(
                            end: status == MotionStepStatus.active ? 1.0 : 0.0,
                          ),
                          duration: widget.animationConfig.effective(
                            widget.animationConfig.contentExpandDuration,
                          ),
                          curve: widget.animationConfig.curve,
                          builder: (context, factor, child) {
                            if (factor <= 0.0) return const SizedBox.shrink();
                            return ClipRect(
                              child: Align(
                                alignment: Alignment.topCenter,
                                heightFactor: factor,
                                child: Opacity(
                                  opacity: factor.clamp(0.0, 1.0),
                                  child: child,
                                ),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: step.content!,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildStepHeader({
    required BuildContext context,
    required int stepIndex,
    required MotionStep step,
    required MotionStepStatus status,
    required ColorScheme colorScheme,
    required MotionStepperTheme theme,
    required bool horizontal,
  }) {
    final canTap = widget.onStepTapped != null && step.isEnabled;
    final semanticLabel =
        'Step ${stepIndex + 1} of ${widget.steps.length}, ${status.name}, ${step.title}';

    final labelColumn = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          horizontal ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(
          step.title,
          maxLines: horizontal ? 1 : 2,
          overflow: TextOverflow.ellipsis,
          textAlign: horizontal ? TextAlign.center : TextAlign.start,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: status == MotionStepStatus.active
                    ? FontWeight.bold
                    : FontWeight.w500,
                color: status == MotionStepStatus.error
                    ? (theme.errorColor ?? colorScheme.error)
                    : (status == MotionStepStatus.upcoming ||
                            status == MotionStepStatus.skipped)
                        ? colorScheme.onSurfaceVariant
                        : colorScheme.onSurface,
              ),
        ),
        if (step.subtitle != null)
          Text(
            step.subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: horizontal ? TextAlign.center : TextAlign.start,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
      ],
    );

    final content = widget.stepBuilder != null
        ? widget.stepBuilder!(context, stepIndex, step, status)
        : horizontal
            ? ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 88),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildIndicator(
                      stepIndex: stepIndex,
                      step: step,
                      status: status,
                      colorScheme: colorScheme,
                      theme: theme,
                    ),
                    const SizedBox(height: 8),
                    labelColumn,
                  ],
                ),
              )
            : Padding(
                padding: const EdgeInsets.only(top: 6),
                child: labelColumn,
              );

    return Semantics(
      label: semanticLabel,
      button: canTap,
      selected: status == MotionStepStatus.active,
      enabled: step.isEnabled,
      excludeSemantics: true,
      child: Opacity(
        opacity: step.isEnabled ? 1.0 : widget.disabledOpacity,
        child: InkWell(
          onTap: canTap ? () => widget.onStepTapped!(stepIndex) : null,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: content,
          ),
        ),
      ),
    );
  }

  Widget _buildIndicator({
    required int stepIndex,
    required MotionStep step,
    required MotionStepStatus status,
    required ColorScheme colorScheme,
    required MotionStepperTheme theme,
  }) {
    final completedColor = theme.completedColor ?? colorScheme.primary;
    final activeColor = theme.activeColor ?? colorScheme.primary;
    final upcomingColor = theme.upcomingColor ?? colorScheme.outlineVariant;
    final errorColor = theme.errorColor ?? colorScheme.error;
    final skippedColor =
        theme.skippedColor ?? colorScheme.surfaceContainerHighest;

    final Color bgColor;
    final Color fgColor;
    final BoxBorder? border;

    switch (status) {
      case MotionStepStatus.completed:
        bgColor = completedColor;
        fgColor = colorScheme.onPrimary;
        border = null;
      case MotionStepStatus.active:
        bgColor = colorScheme.primaryContainer;
        fgColor = colorScheme.onPrimaryContainer;
        border = Border.all(color: activeColor, width: 2);
      case MotionStepStatus.upcoming:
        bgColor = colorScheme.surface;
        fgColor = colorScheme.onSurfaceVariant;
        border = Border.all(color: upcomingColor, width: 1.5);
      case MotionStepStatus.error:
        bgColor = errorColor;
        fgColor = colorScheme.onError;
        border = null;
      case MotionStepStatus.skipped:
        bgColor = skippedColor;
        fgColor = colorScheme.onSurfaceVariant;
        border = Border.all(color: upcomingColor, width: 1.5);
    }

    final size = status == MotionStepStatus.active
        ? theme.activeIndicatorSize
        : theme.indicatorSize;
    final duration = widget.animationConfig.effective(
      widget.animationConfig.stepTransitionDuration,
    );

    return SizedBox(
      width: theme.activeIndicatorSize,
      height: theme.activeIndicatorSize,
      child: Center(
        child: AnimatedContainer(
          duration: duration,
          curve: widget.animationConfig.curve,
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: bgColor,
            border: border,
          ),
          alignment: Alignment.center,
          child: AnimatedSwitcher(
            duration: duration,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: animation, child: child),
            ),
            child: _buildIndicatorChild(
              stepIndex: stepIndex,
              step: step,
              status: status,
              fgColor: fgColor,
              size: size,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIndicatorChild({
    required int stepIndex,
    required MotionStep step,
    required MotionStepStatus status,
    required Color fgColor,
    required double size,
  }) {
    switch (status) {
      case MotionStepStatus.completed:
        return TweenAnimationBuilder<double>(
          key: ValueKey('completed_$stepIndex'),
          tween: Tween<double>(begin: 0.0, end: 1.0),
          duration: widget.animationConfig.effective(
            widget.animationConfig.checkmarkDrawDuration,
          ),
          curve: widget.animationConfig.checkmarkCurve,
          builder: (context, progress, _) => CustomPaint(
            size: Size.square(size * 0.55),
            painter: MotionCheckmarkPainter(
              progress: progress,
              color: fgColor,
            ),
          ),
        );
      case MotionStepStatus.error:
        return Icon(
          Icons.close,
          key: ValueKey('error_$stepIndex'),
          size: size * 0.5,
          color: fgColor,
        );
      case MotionStepStatus.skipped:
        return Icon(
          Icons.remove,
          key: ValueKey('skipped_$stepIndex'),
          size: size * 0.5,
          color: fgColor,
        );
      case MotionStepStatus.active:
      case MotionStepStatus.upcoming:
        if (step.icon != null) {
          return Icon(
            step.icon,
            key: ValueKey('icon_${status.name}_$stepIndex'),
            size: size * 0.48,
            color: fgColor,
          );
        }
        return Text(
          widget.showStepNumbers ? '${stepIndex + 1}' : '',
          key: ValueKey('num_${status.name}_$stepIndex'),
          style: TextStyle(
            color: fgColor,
            fontWeight: FontWeight.w600,
          ),
        );
    }
  }
}

class _VerticalConnectorPainter extends CustomPainter {
  const _VerticalConnectorPainter({
    required this.progress,
    required this.activeColor,
    required this.inactiveColor,
    required this.radius,
  });

  final double progress;
  final Color activeColor;
  final Color inactiveColor;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final trackRect = Offset.zero & size;
    final trackPaint = Paint()..color = inactiveColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(trackRect, Radius.circular(radius)),
      trackPaint,
    );

    final clamped = progress.clamp(0.0, 1.0);
    if (clamped <= 0.0) return;

    final fillRect = Rect.fromLTWH(0, 0, size.width, size.height * clamped);
    final fillPaint = Paint()..color = activeColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(fillRect, Radius.circular(radius)),
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _VerticalConnectorPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.inactiveColor != inactiveColor ||
        oldDelegate.radius != radius;
  }
}
