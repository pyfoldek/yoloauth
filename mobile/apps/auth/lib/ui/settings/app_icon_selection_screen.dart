import 'package:ente_auth/ui/settings/components/auth_settings_page_scaffold.dart';
import 'package:ente_auth/yolo/ui/yolo_logo.dart';
import 'package:ente_auth/yolo/yolo_strings.dart';
import 'package:ente_components/ente_components.dart';
import 'package:ente_strings/ente_strings.dart';
import 'package:flutter/material.dart';
import 'package:launcher_icon_switcher/launcher_icon_switcher.dart';
import 'package:logging/logging.dart';

// Colours mirror android/app/src/yolo/res/drawable/yolo_icon_*.xml.
enum AppIcon {
  iconDefault(
    "IconDefault",
    Color(0xFF6750A4),
    Color(0xFFD0BCFF),
    Color(0xFFFFFFFF),
  ),
  iconLight(
    "IconLight",
    Color(0xFFF6EDFF),
    Color(0xFF6750A4),
    Color(0xFF21005D),
  ),
  iconDark("IconDark", Color(0xFF141218), Color(0xFFD0BCFF), Color(0xFFEADDFF)),
  iconOG("IconOG", Color(0xFFFF8A65), Color(0xFFFFF3E0), Color(0xFF4E1500));

  final String id;
  final Color background;
  final Color ring;
  final Color keyhole;
  const AppIcon(this.id, this.background, this.ring, this.keyhole);

  String label(BuildContext context) => switch (this) {
    iconDefault => yolo(context, 'Фиолетовая', 'Violet'),
    iconLight => yolo(context, 'Светлая', 'Light'),
    iconDark => yolo(context, 'Тёмная', 'Dark'),
    iconOG => yolo(context, 'Коралловая', 'Coral'),
  };
}

class AppIconSelectionScreen extends StatefulWidget {
  const AppIconSelectionScreen({super.key});

  @override
  State<AppIconSelectionScreen> createState() => _AppIconSelectionScreenState();
}

class _AppIconSelectionScreenState extends State<AppIconSelectionScreen> {
  final _logger = Logger("_AppIconSelectionScreenState");
  final _iconSwitcher = LauncherIconSwitcher();
  String? _currentIcon;
  // ignore: prefer_final_fields
  bool _isChangingIcon = false;

  @override
  void initState() {
    super.initState();
    _iconSwitcher.initialize(
      AppIcon.values.map((e) => e.id).toList(),
      AppIcon.iconDefault.id,
    );
    _iconSwitcher
        .getCurrentIcon()
        .then((icon) {
          _logger.info("Current icon is $icon");
          if (!mounted) return;
          setState(() {
            _currentIcon = icon;
          });
        })
        .onError((error, stackTrace) {
          _logger.severe("Error getting current icon", error, stackTrace);
        });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.strings;
    return AuthSettingsPageScaffold(
      title: l10n.appIcon,
      children: [
        if (_currentIcon == null)
          const Padding(
            padding: EdgeInsets.all(Spacing.xxl),
            child: Center(child: CircularProgressIndicator()),
          )
        else
          Semantics(
            identifier: 'auth_app_icon_list',
            child: MenuGroupComponent(
              showDividers: true,
              dividerPadding: const EdgeInsets.only(left: 64),
              items: [
                for (final icon in AppIcon.values)
                  _AppIconTile(
                    icon,
                    icon.id == _currentIcon,
                    () => icon.id == _currentIcon
                        ? Future<void>.value()
                        : _changeIcon(icon.id),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _changeIcon(String icon) async {
    if (_isChangingIcon) return;
    setState(() {
      _isChangingIcon = true;
    });
    try {
      _logger.info("Changing icon to $icon");
      await _iconSwitcher.setIcon(icon);
      _logger.info("Icon changed to $icon");
      if (!mounted) return;
      setState(() {
        _currentIcon = icon;
      });
    } catch (error, stackTrace) {
      _logger.severe("Error changing icon", error, stackTrace);
    } finally {
      if (mounted) setState(() => _isChangingIcon = false);
    }
  }
}

class _AppIconTile extends StatelessWidget {
  final AppIcon appIcon;
  final bool isSelected;
  final Future<void> Function() onSelect;
  const _AppIconTile(this.appIcon, this.isSelected, this.onSelect);

  @override
  Widget build(BuildContext context) {
    return MenuComponent(
      title: appIcon.label(context),
      selected: isSelected,
      leading: YoloLogo(
        size: 48,
        background: appIcon.background,
        ring: appIcon.ring,
        keyhole: appIcon.keyhole,
      ),
      trailing: RadioComponent(
        selected: isSelected,
        onChanged: (_) => onSelect(),
      ),
      onTap: onSelect,
    );
  }
}
