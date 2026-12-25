import 'package:ente_components/ente_components.dart';
import 'package:flutter/material.dart';

class ChoiceChips<T> extends StatelessWidget {
  const ChoiceChips({
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
    super.key,
  });

  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final value in values)
          ChoiceChip(
            label: Text(label(value)),
            selected: value == selected,
            showCheckmark: false,
            onSelected: (_) => onSelected(value),
            labelStyle: TextStyles.body.copyWith(
              color: value == selected ? scheme.onPrimary : scheme.onSurface,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            backgroundColor: scheme.surfaceContainerHighest,
            selectedColor: scheme.primary,
            side: YoloStyle.line(scheme.brightness),
            shape: RoundedRectangleBorder(borderRadius: YoloStyle.radius(18)),
          ),
      ],
    );
  }
}
