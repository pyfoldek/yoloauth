import 'package:ente_components/theme/motion.dart';
import 'package:ente_components/theme/theme.dart';
import 'package:ente_components/theme/yolo_style.dart';
import 'package:flutter/material.dart';

// Figma: https://www.figma.com/design/BuBNPPytxlVnqfmCUW0mgz/Ente-Visual-Design?node-id=2513-47857&m=dev
class CheckboxComponent extends StatelessWidget {
  const CheckboxComponent({
    super.key,
    required this.selected,
    required this.onChanged,
    this.selectedColor,
  });

  final bool selected;
  final ValueChanged<bool>? onChanged;

  final Color? selectedColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.componentColors;
    final enabled = onChanged != null;
    final fill = selected
        ? (enabled ? (selectedColor ?? colors.primary) : colors.fillDarkest)
        : Colors.transparent;
    final stroke = enabled ? colors.textLight : colors.strokeFaint;

    return Semantics(
      checked: selected,
      enabled: enabled,
      child: InkWell(
        onTap: enabled ? () => onChanged!(!selected) : null,
        borderRadius: BorderRadius.circular(7),
        child: AnimatedContainer(
          duration: Motion.quick,
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: selected ? fill : stroke),
          ),
          child: selected
              ? Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: YoloStyle.onColor(fill),
                )
              : null,
        ),
      ),
    );
  }
}
