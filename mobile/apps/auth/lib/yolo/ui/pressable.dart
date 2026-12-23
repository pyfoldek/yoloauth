import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// Shrinks its child under the finger and springs back.
///
/// The spring keeps its velocity, so a quick second touch never jumps.
class Pressable extends StatefulWidget {
  const Pressable({required this.child, this.scale = 0.975, super.key});

  final Widget child;
  final double scale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable>
    with SingleTickerProviderStateMixin {
  static final _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 900,
    ratio: 0.62,
  );

  AnimationController? _controller;

  AnimationController get _ready =>
      _controller ??= AnimationController.unbounded(vsync: this, value: 1)
        ..addListener(() => setState(() {}));

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _springTo(double target) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    final controller = _ready;
    controller.animateWith(
      SpringSimulation(
        _spring,
        controller.value,
        target,
        controller.velocity,
        snapToEnd: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _springTo(widget.scale),
      onPointerUp: (_) => _springTo(1),
      onPointerCancel: (_) => _springTo(1),
      child: Transform.scale(
        scale: _controller?.value ?? 1,
        child: widget.child,
      ),
    );
  }
}
