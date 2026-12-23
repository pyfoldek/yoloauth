import 'package:ente_auth/theme/ente_theme.dart';
import 'package:ente_components/theme/yolo_style.dart';
import 'package:flutter/material.dart';

enum RoundedButtonType { primary, secondary, primaryInverse, secondaryInverse }

class RoundedButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final double? width;
  final RoundedButtonType type;

  const RoundedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.width,
    this.type = RoundedButtonType.primary,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = getEnteTextTheme(context);
    final scheme = Theme.of(context).colorScheme;

    final (backgroundColor, textColor) = switch (type) {
      RoundedButtonType.primary ||
      RoundedButtonType.primaryInverse => (scheme.primary, scheme.onPrimary),
      RoundedButtonType.secondary || RoundedButtonType.secondaryInverse => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
    };

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: width,
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
        decoration: ShapeDecoration(
          color: backgroundColor,
          shape: RoundedRectangleBorder(borderRadius: YoloStyle.radius(28)),
        ),
        child: Center(
          child: Text(
            label,
            style: textTheme.small.copyWith(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
