import 'package:material_ui/material_ui.dart';

/// Paints an animated checkmark stroke from `0.0` to `1.0` using [PathMetric].
class MotionCheckmarkPainter extends CustomPainter {
  /// Creates a [MotionCheckmarkPainter].
  const MotionCheckmarkPainter({
    required this.progress,
    required this.color,
    this.strokeWidth = 2.2,
  });

  /// Normalized draw progress in `[0.0, 1.0]`.
  final double progress;

  /// Stroke color of the checkmark.
  final Color color;

  /// Stroke width of the checkmark.
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final clamped = progress.clamp(0.0, 1.0);
    if (clamped <= 0.0) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(size.width * 0.22, size.height * 0.52)
      ..lineTo(size.width * 0.42, size.height * 0.72)
      ..lineTo(size.width * 0.78, size.height * 0.30);

    if (clamped >= 1.0) {
      canvas.drawPath(path, paint);
      return;
    }

    for (final metric in path.computeMetrics()) {
      final extracted = metric.extractPath(0.0, metric.length * clamped);
      canvas.drawPath(extracted, paint);
    }
  }

  @override
  bool shouldRepaint(covariant MotionCheckmarkPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
