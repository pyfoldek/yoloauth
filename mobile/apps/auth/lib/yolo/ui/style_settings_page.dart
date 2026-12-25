import 'dart:io';

import 'package:ente_auth/app/view/app.dart';
import 'package:ente_auth/models/code.dart';
import 'package:ente_auth/ui/code_widget.dart';
import 'package:ente_auth/ui/settings/components/auth_settings_page_scaffold.dart';
import 'package:ente_auth/utils/toast_util.dart';
import 'package:ente_auth/yolo/ui/choice_chips.dart';
import 'package:ente_auth/yolo/yolo_device.dart';
import 'package:ente_auth/yolo/yolo_settings.dart';
import 'package:ente_auth/yolo/yolo_strings.dart';
import 'package:ente_components/ente_components.dart';
import 'package:ente_lock_screen/ui/app_lock.dart';
import 'package:ente_strings/ente_strings.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

/// Colours, shapes and code cards, all applied on the spot.
class StyleSettingsPage extends StatefulWidget {
  const StyleSettingsPage({super.key});

  @override
  State<StyleSettingsPage> createState() => _StyleSettingsPageState();
}

class _StyleSettingsPageState extends State<StyleSettingsPage> {
  final _settings = YoloSettings.instance;
  final _style = YoloStyle.instance;

  late double _hue = HSVColor.fromColor(_style.seed).hue;
  late double _corner = _style.cornerScale;
  late double _digits = _settings.digitScale;

  String _t(String ru, String en) => yolo(context, ru, en);

  @override
  Widget build(BuildContext context) {
    return AuthSettingsPageScaffold(
      title: _t('Стиль', 'Style'),
      children: [
        _Preview(key: ValueKey(_settings.layout)),
        _title(_t('Дизайн', 'Design')),
        _card([
          ChoiceChips(
            values: const [false, true],
            selected: _style.material,
            label: (material) => material ? 'Material' : _t('Новый', 'New'),
            onSelected: (material) =>
                setState(() => _settings.setStyle(material: material)),
          ),
        ]),
        _title(_t('Тема', 'Theme')),
        _card([
          ChoiceChips<ThemeMode>(
            values: ThemeMode.values,
            selected: App.themeModeOf(context),
            label: (mode) => switch (mode) {
              ThemeMode.system => context.strings.systemTheme,
              ThemeMode.light => context.strings.lightTheme,
              ThemeMode.dark => context.strings.darkTheme,
            },
            onSelected: _setThemeMode,
          ),
        ]),
        _title(_t('Цвет', 'Colour')),
        _card([
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [for (final seed in YoloStyle.presets) _swatch(seed)],
          ),
          const SizedBox(height: 16),
          _HueSlider(
            hue: _hue,
            label: _t('Свой оттенок', 'Custom hue'),
            onChanged: (value) => setState(() => _hue = value),
            onChangeEnd: (value) =>
                _pickSeed(HSVColor.fromAHSV(1, value, 0.65, 0.75).toColor()),
          ),
        ]),
        if (Platform.isAndroid) ...[
          const SizedBox(height: 8),
          _toggle(
            title: _t('Цвет обоев', 'Wallpaper colour'),
            subtitle: _t('Палитра следует за обоями', 'Follow the wallpaper'),
            icon: HugeIcons.strokeRoundedImage02,
            value: () => _settings.useWallpaperColor,
            onChanged: _toggleWallpaper,
          ),
        ],
        const SizedBox(height: 8),
        _toggle(
          title: _t('Чёрный фон', 'Pure black'),
          subtitle: _t('Для OLED в тёмной теме', 'For OLED in dark theme'),
          icon: HugeIcons.strokeRoundedMoon02,
          value: () => _style.amoled,
          onChanged: () => _settings.setStyle(amoled: !_style.amoled),
        ),
        _title(_t('Характер палитры', 'Palette mood')),
        _card([
          ChoiceChips(
            values: YoloVariant.values,
            selected: _style.variant,
            label: _variantName,
            onSelected: (variant) =>
                setState(() => _settings.setStyle(variant: variant)),
          ),
        ]),
        _title(_t('Форма', 'Shape')),
        _card([
          _slider(
            label: _t('Скругление', 'Corners'),
            value: _corner,
            min: YoloStyle.minCornerScale,
            max: YoloStyle.maxCornerScale,
            text: '${(_corner * 100).round()}%',
            onChanged: (value) => _corner = value,
            onChangeEnd: (value) => _settings.setStyle(cornerScale: value),
          ),
          const SizedBox(height: 8),
          _label(_t('Размер строк', 'Row size')),
          const SizedBox(height: 12),
          ChoiceChips(
            values: const [0, 1, 2],
            selected: _style.density,
            label: _densityName,
            onSelected: (density) =>
                setState(() => _settings.setStyle(density: density)),
          ),
        ]),
        _title(_t('Коды', 'Codes')),
        _card([
          _label(_t('Вид списка', 'List layout')),
          const SizedBox(height: 12),
          ChoiceChips<CodeLayout>(
            values: CodeLayout.values,
            selected: _settings.layout,
            label: (layout) => switch (layout) {
              CodeLayout.cards => _t('Карточки', 'Cards'),
              CodeLayout.compact => _t('Строки', 'Rows'),
              CodeLayout.tiles => _t('Плитка', 'Tiles'),
            },
            onSelected: (layout) => setState(() => _settings.layout = layout),
          ),
          const SizedBox(height: 18),
          _label(_t('Таймер', 'Timer')),
          const SizedBox(height: 12),
          ChoiceChips<TimerStyle>(
            values: TimerStyle.values,
            selected: _settings.timerStyle,
            label: (style) => switch (style) {
              TimerStyle.ring => _t('Кольцо', 'Ring'),
              TimerStyle.bar => _t('Полоса', 'Bar'),
              TimerStyle.fill => _t('Заливка', 'Fill'),
              TimerStyle.none => _t('Нет', 'None'),
            },
            onSelected: (style) => setState(() => _settings.timerStyle = style),
          ),
          const SizedBox(height: 18),
          _slider(
            label: _t('Размер цифр', 'Digit size'),
            value: _digits,
            min: YoloSettings.minDigitScale,
            max: YoloSettings.maxDigitScale,
            text: '${(_digits * 100).round()}%',
            onChanged: (value) => _digits = value,
            onChangeEnd: (value) =>
                setState(() => _settings.digitScale = value),
          ),
        ]),
        const SizedBox(height: 8),
        _toggle(
          title: _t('Цвет сервиса', 'Service colours'),
          subtitle: _t('Оттенок карточки по логотипу', 'Tint cards by logo'),
          icon: HugeIcons.strokeRoundedPaintBoard,
          value: () => _settings.brandCards,
          onChanged: () async => _settings.brandCards = !_settings.brandCards,
        ),
        const SizedBox(height: 8),
        _toggle(
          title: _t('Следующий код', 'Next code'),
          subtitle: _t('Рядом с текущим', 'Beside the current one'),
          icon: HugeIcons.strokeRoundedArrowRight02,
          value: () => _settings.showNextCode,
          onChanged: () async =>
              _settings.showNextCode = !_settings.showNextCode,
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Future<void> _pickSeed(Color seed) async {
    _settings.useWallpaperColor = false;
    await _settings.setStyle(seed: seed);
    if (mounted) {
      setState(() => _hue = HSVColor.fromColor(seed).hue);
    }
  }

  Future<void> _toggleWallpaper() async {
    if (_settings.useWallpaperColor) {
      _settings.useWallpaperColor = false;
      return;
    }
    final color = await YoloDevice.instance.wallpaperColor();
    if (!mounted) return;
    if (color == null) {
      showShortToast(context, _t('Нужен Android 12', 'Needs Android 12'));
      return;
    }
    _settings.useWallpaperColor = true;
    await _settings.setStyle(seed: color);
    if (mounted) setState(() => _hue = HSVColor.fromColor(color).hue);
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    final appLock = AppLock.of(context);
    await App.setThemeMode(context, mode);
    appLock?.setThemeMode(mode);
    if (mounted) setState(() {});
  }

  String _variantName(YoloVariant variant) => switch (variant) {
    YoloVariant.soft => _t('Мягкая', 'Soft'),
    YoloVariant.vivid => _t('Сочная', 'Vivid'),
    YoloVariant.playful => _t('Игривая', 'Playful'),
    YoloVariant.exact => _t('Точная', 'Exact'),
    YoloVariant.calm => _t('Спокойная', 'Calm'),
    YoloVariant.mono => _t('Без цвета', 'Mono'),
  };

  String _densityName(int density) => switch (density) {
    0 => _t('Плотно', 'Compact'),
    1 => _t('Обычно', 'Regular'),
    _ => _t('Крупно', 'Large'),
  };

  Widget _title(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 20, 8, 10),
    child: Text(
      text,
      style: TextStyles.large.copyWith(
        color: Theme.of(context).colorScheme.primary,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  Widget _label(String text) => Text(
    text,
    style: TextStyles.body.copyWith(color: context.componentColors.textBase),
  );

  Widget _card(List<Widget> children) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: context.componentColors.fillLight,
      borderRadius: YoloStyle.radius(Radii.button),
      border: Border.fromBorderSide(
        YoloStyle.line(Theme.of(context).brightness),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );

  Widget _toggle({
    required String title,
    String? subtitle,
    required List<List<dynamic>> icon,
    required bool Function() value,
    required Future<void> Function() onChanged,
  }) {
    return SettingsItem(
      title: title,
      subtitle: subtitle,
      icon: icon,
      trailing: ToggleSwitchComponent.async(
        value: value,
        onChanged: () async {
          await onChanged();
          if (mounted) setState(() {});
        },
      ),
    );
  }

  Widget _swatch(Color seed) {
    final selected = !_settings.useWallpaperColor && _style.seed == seed;
    return Semantics(
      button: true,
      selected: selected,
      label: _t('Цвет', 'Colour'),
      child: GestureDetector(
        onTap: () => _pickSeed(seed),
        child: AnimatedContainer(
          duration: Motion.standard,
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: seed,
            borderRadius: BorderRadius.circular(selected ? 16 : 24),
            border: Border.fromBorderSide(
              YoloStyle.line(Theme.of(context).brightness),
            ),
          ),
          child: selected
              ? const Icon(Icons.check_rounded, color: Colors.white)
              : null,
        ),
      ),
    );
  }

  Widget _slider({
    required String label,
    required double value,
    required double min,
    required double max,
    required String text,
    required ValueChanged<double> onChanged,
    required ValueChanged<double> onChangeEnd,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: _label(label)),
            Text(
              text,
              style: TextStyles.bodyBold.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          label: label,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          onChanged: (value) => setState(() => onChanged(value)),
          onChangeEnd: onChangeEnd,
        ),
      ],
    );
  }
}

class _HueSlider extends StatelessWidget {
  const _HueSlider({
    required this.hue,
    required this.label,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final double hue;
  final String label;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: 28,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              colors: [
                for (var hue = 0.0; hue <= 360; hue += 30)
                  HSVColor.fromAHSV(1, hue % 360, 0.65, 0.85).toColor(),
              ],
            ),
          ),
        ),
        SliderTheme(
          data: const SliderThemeData(
            trackHeight: 28,
            activeTrackColor: Colors.transparent,
            inactiveTrackColor: Colors.transparent,
            thumbColor: Colors.white,
            overlayColor: Colors.transparent,
            thumbShape: RoundSliderThumbShape(enabledThumbRadius: 12),
            trackShape: RoundedRectSliderTrackShape(),
          ),
          child: Slider(
            value: hue.clamp(0, 359),
            max: 359,
            label: label,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            semanticFormatterCallback: (value) => '$label ${value.round()}',
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
          ),
        ),
      ],
    );
  }
}

/// Sample codes that react while the settings change.
class _Preview extends StatelessWidget {
  const _Preview({super.key});

  // Public test secret, never a real account.
  static final _samples = [
    for (final (issuer, account) in [
      ('GitHub', 'octocat'),
      ('Discord', 'wumpus'),
    ])
      Code.fromAccountAndSecret(
        Type.totp,
        account,
        issuer,
        'JBSWY3DPEHPK3PXPJBSWY3DPEHPK3PXP',
        null,
        6,
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final layout = YoloSettings.instance.layout;
    Widget card(Code code) =>
        CodeWidget(code, isCompactMode: layout == CodeLayout.compact);
    return ExcludeSemantics(
      child: ExcludeFocus(
        child: IgnorePointer(
          child: layout == CodeLayout.tiles
              ? Row(
                  children: [
                    for (final code in _samples) Expanded(child: card(code)),
                  ],
                )
              : Column(children: _samples.map(card).toList()),
        ),
      ),
    );
  }
}
