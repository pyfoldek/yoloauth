import 'package:ente_components/theme/text_styles.dart';
import 'package:ente_components/theme/yolo_paints.dart';
import 'package:ente_components/theme/yolo_style.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class YoloNavItem {
  const YoloNavItem({
    required this.label,
    required this.identifier,
    required this.icon,
  });

  final String label;
  final String identifier;
  final List<List<dynamic>> icon;
}

/// Floating black bar: a white pill slides behind the active tab.
class YoloNavBar extends StatelessWidget {
  const YoloNavBar({
    required this.items,
    required this.selectedIndex,
    required this.onTap,
    super.key,
  });

  static const height = 72.0;
  static const _inset = 6.0;

  final List<YoloNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final material = YoloStyle.instance.material;
    final radius = YoloStyle.corner(height / 2);
    final count = items.length;
    final position = selectedIndex * 2 / (count - 1) - 1;
    return Container(
      height: height,
      constraints: const BoxConstraints(maxWidth: 420),
      padding: const EdgeInsets.all(_inset),
      decoration: BoxDecoration(
        color: material ? scheme.surfaceContainerHigh : YoloPaints.dock,
        borderRadius: BorderRadius.circular(radius),
        border: Border.fromBorderSide(
          YoloStyle.line(Theme.of(context).brightness),
        ),
        boxShadow: material
            ? const [
                BoxShadow(
                  color: Color(0x40000000),
                  offset: Offset(0, 6),
                  blurRadius: 18,
                ),
              ]
            : null,
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: Alignment(position, 0),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 1 / count,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: material ? scheme.primaryContainer : Colors.white,
                  borderRadius: BorderRadius.circular(
                    (radius - _inset).clamp(0, double.infinity),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < count; i++)
                Expanded(child: _button(context, items[i], i)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _button(BuildContext context, YoloNavItem item, int index) {
    final selected = index == selectedIndex;
    final scheme = Theme.of(context).colorScheme;
    final color = YoloStyle.instance.material
        ? (selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant)
        : (selected ? YoloPaints.ink : Colors.white);
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      identifier: item.identifier,
      excludeSemantics: true,
      onTap: () => onTap(index),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            HugeIcon(
              icon: item.icon,
              color: color,
              size: 25,
              strokeWidth: selected ? 2.4 : 1.8,
            ),
            const SizedBox(height: 3),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              textScaler: TextScaler.noScaling,
              style: TextStyles.tiny.copyWith(
                color: color,
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
