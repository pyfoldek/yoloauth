import 'dart:math';

import 'package:ente_components/theme/yolo_style.dart';
import 'package:flutter/material.dart';

/// The app mark: a keyhole inside a countdown ring.
///
/// Mirrors android/app/src/yolo/res/drawable/yolo_icon_*.xml.
class YoloLogo extends StatelessWidget {
  const YoloLogo({
    this.size = 96,
    this.background,
    this.ring,
    this.keyhole,
    super.key,
  });

  final double size;
  final Color? background;
  final Color? ring;
  final Color? keyhole;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: background ?? scheme.primaryContainer,
          borderRadius: YoloStyle.radius(size * 0.3),
          border: Border.fromBorderSide(YoloStyle.line(scheme.brightness)),
        ),
        child: CustomPaint(
          painter: _LogoPainter(
            ring ?? scheme.primary,
            keyhole ?? scheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter(this.ring, this.keyhole);

  final Color ring;
  final Color keyhole;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 72-unit grid, the visible part of an adaptive icon.
    final unit = size.width / 72;
    canvas.scale(unit);
    const center = Offset(36, 36);
    final circle = Rect.fromCircle(center: center, radius: 21);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 7;
    canvas.drawCircle(center, 21, stroke..color = ring.withValues(alpha: 0.28));
    canvas.drawArc(circle, -pi / 2, 1.5 * pi, false, stroke..color = ring);
    final fill = Paint()..color = keyhole;
    canvas.drawCircle(const Offset(36, 32.5), 5.5, fill);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(33, 33, 39, 46),
        const Radius.circular(3),
      ),
      fill,
    );
  }

  @override
  bool shouldRepaint(_LogoPainter old) =>
      old.ring != ring || old.keyhole != keyhole;
}
