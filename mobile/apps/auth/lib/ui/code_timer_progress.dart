import 'dart:math';

import 'package:ente_auth/yolo/code_clock.dart';
import 'package:ente_auth/yolo/yolo_settings.dart';
import 'package:flutter/material.dart';

/// Time left for a code, repainted by the shared [CodeClock].
class CodeTimerProgress extends StatelessWidget {
  const CodeTimerProgress({
    super.key,
    required this.period,
    this.style = TimerStyle.ring,
    this.size = 44,
  });

  final int period;
  final TimerStyle style;

  /// Diameter of the ring or height of the bar.
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final painter = CodeTimerPainter(
      period: period,
      style: style,
      color: scheme.primary,
      urgentColor: scheme.error,
      trackColor: scheme.onSurface.withValues(alpha: 0.1),
      textColor: scheme.onSurface,
    );
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: switch (style) {
          TimerStyle.none => const SizedBox.shrink(),
          TimerStyle.ring => CustomPaint(
            size: Size.square(size),
            painter: painter,
          ),
          TimerStyle.bar => CustomPaint(
            size: Size(double.infinity, size),
            painter: painter,
          ),
          TimerStyle.fill => CustomPaint(size: Size.infinite, painter: painter),
        },
      ),
    );
  }
}

class CodeTimerPainter extends CustomPainter {
  CodeTimerPainter({
    required this.period,
    required this.style,
    required this.color,
    required this.urgentColor,
    required this.trackColor,
    required this.textColor,
  }) : super(repaint: CodeClock.instance);

  static const urgentMs = 5000;

  final int period;
  final TimerStyle style;
  final Color color;
  final Color urgentColor;
  final Color trackColor;
  final Color textColor;

  TextPainter? _label;
  int _labelSeconds = -1;
  bool _labelUrgent = false;

  @override
  void paint(Canvas canvas, Size size) {
    if (period <= 0) return;
    final remaining = CodeClock.remainingAt(CodeClock.instance.now, period);
    final progress = remaining / (period * 1000);
    final urgent = remaining <= urgentMs;
    final paint = Paint()..color = urgent ? urgentColor : color;
    switch (style) {
      case TimerStyle.none:
        return;
      case TimerStyle.ring:
        _paintRing(canvas, size, paint, progress, remaining, urgent);
      case TimerStyle.bar:
        final radius = Radius.circular(size.height / 2);
        canvas.drawRRect(
          RRect.fromRectAndRadius(Offset.zero & size, radius),
          Paint()..color = trackColor,
        );
        final width = max(size.height, size.width * progress);
        canvas.drawRRect(
          RRect.fromLTRBR(0, 0, width, size.height, radius),
          paint,
        );
      case TimerStyle.fill:
        paint.color = paint.color.withValues(alpha: 0.14);
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.width * progress, size.height),
          paint,
        );
    }
  }

  void _paintRing(
    Canvas canvas,
    Size size,
    Paint paint,
    double progress,
    int remaining,
    bool urgent,
  ) {
    final stroke = size.width * 0.1;
    final center = size.center(Offset.zero);
    final radius = (size.width - stroke) / 2;
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress,
      false,
      paint,
    );

    final seconds = (remaining / 1000).ceil();
    if (_label == null || seconds != _labelSeconds || urgent != _labelUrgent) {
      _label?.dispose();
      _label = TextPainter(
        text: TextSpan(
          text: '$seconds',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: size.width * 0.34,
            fontWeight: FontWeight.w700,
            color: urgent ? urgentColor : textColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      _labelSeconds = seconds;
      _labelUrgent = urgent;
    }
    final label = _label!;
    label.paint(canvas, center - Offset(label.width / 2, label.height / 2));
  }

  @override
  bool shouldRepaint(CodeTimerPainter old) =>
      old.period != period ||
      old.style != style ||
      old.color != color ||
      old.trackColor != trackColor ||
      old.textColor != textColor;
}
