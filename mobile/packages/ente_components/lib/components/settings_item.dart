import 'dart:async';

import 'package:ente_components/components/menu_component.dart';
import 'package:ente_components/theme/colors.dart';
import 'package:ente_components/theme/icon_sizes.dart';
import 'package:ente_components/theme/theme.dart';
import 'package:ente_components/theme/yolo_paints.dart';
import 'package:ente_components/theme/yolo_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';

class SettingsItem extends StatelessWidget {
  const SettingsItem({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.svgIconPath,
    this.trailing,
    this.onTap,
    this.onDoubleTap,
    this.showChevron = true,
    this.isDestructive = false,
    this.showOnlyLoadingState = false,
    this.titleMaxLines = 2,
    this.subtitleMaxLines = 1,
    this.semanticsIdentifier,
  });

  final String title;
  final String? subtitle;
  final List<List<dynamic>>? icon;
  final String? svgIconPath;
  final Widget? trailing;
  final FutureOr<void> Function()? onTap;
  final FutureOr<void> Function()? onDoubleTap;
  final bool showChevron;
  final bool isDestructive;
  final bool showOnlyLoadingState;
  final int titleMaxLines;
  final int subtitleMaxLines;
  final String? semanticsIdentifier;

  @override
  Widget build(BuildContext context) {
    final colors = context.componentColors;
    final textColor = isDestructive ? colors.warning : colors.textBase;
    final iconColor = isDestructive ? colors.warning : colors.textLight;

    final item = MenuComponent(
      title: title,
      subtitle: subtitle,
      titleColor: textColor,
      iconColor: iconColor,
      leading: _buildLeading(colors),
      trailing: trailing ?? (showChevron ? _chevron(colors) : null),
      showOnlyLoadingState: showOnlyLoadingState,
      titleMaxLines: titleMaxLines,
      subtitleMaxLines: subtitleMaxLines,
      onTap: onTap,
      onDoubleTap: onDoubleTap,
    );
    final identifier = semanticsIdentifier;
    return identifier == null
        ? item
        : Semantics(identifier: identifier, child: item);
  }

  Widget? _buildLeading(ColorTokens colors) {
    if (icon == null && svgIconPath == null) return null;
    final material = YoloStyle.instance.material;
    final background = isDestructive
        ? colors.warningLight
        : material
        ? colors.primaryLight
        : YoloPaints.of(title.codeUnits.fold(0, (sum, unit) => sum + unit));
    final foreground = !material
        ? YoloPaints.ink
        : isDestructive
        ? colors.warning
        : YoloStyle.onColor(background);
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: YoloStyle.radius(15),
        border: material
            ? null
            : Border.all(color: YoloPaints.ink, width: 2),
      ),
      child: icon != null
          ? HugeIcon(icon: icon!, color: foreground, size: 23, strokeWidth: 2)
          : SvgPicture.asset(
              svgIconPath!,
              colorFilter: ColorFilter.mode(foreground, BlendMode.srcIn),
              width: 23,
              height: 23,
            ),
    );
  }

  Widget _chevron(ColorTokens colors) {
    return Icon(
      Icons.chevron_right_outlined,
      color: colors.textLight,
      size: IconSizes.medium,
    );
  }
}
