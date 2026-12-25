import 'dart:io';

import 'package:ente_auth/services/preference_service.dart';
import 'package:ente_auth/ui/settings/components/auth_settings_page_scaffold.dart';
import 'package:ente_auth/utils/toast_util.dart';
import 'package:ente_auth/yolo/ui/choice_chips.dart';
import 'package:ente_auth/yolo/yolo_device.dart';
import 'package:ente_auth/yolo/yolo_settings.dart';
import 'package:ente_auth/yolo/yolo_strings.dart';
import 'package:ente_components/ente_components.dart';
import 'package:ente_lock_screen/lock_screen_settings.dart';
import 'package:ente_pure_utils/ente_pure_utils.dart';
import 'package:ente_strings/ente_strings.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class PrivacySettingsPage extends StatefulWidget {
  const PrivacySettingsPage({super.key});

  @override
  State<PrivacySettingsPage> createState() => _PrivacySettingsPageState();
}

class _PrivacySettingsPageState extends State<PrivacySettingsPage> {
  final _settings = YoloSettings.instance;
  final _lock = LockScreenSettings.instance;

  String _t(String ru, String en) => yolo(context, ru, en);

  @override
  Widget build(BuildContext context) {
    final l10n = context.strings;
    final scheme = Theme.of(context).colorScheme;
    return AuthSettingsPageScaffold(
      title: _t('Приватность', 'Privacy'),
      children: [
        if (PlatformDetector.isMobile()) ...[
          _toggle(
            title: _t('Запрет снимков экрана', 'Block screenshots'),
            subtitle: _t(
              'И пустая карточка в списке недавних',
              'And a blank card in recent apps',
            ),
            icon: HugeIcons.strokeRoundedViewOffSlash,
            value: _lock.getShouldHideAppContent,
            onChanged: () =>
                _lock.setHideAppContent(!_lock.getShouldHideAppContent()),
          ),
          const SizedBox(height: 8),
        ],
        _toggle(
          title: l10n.shouldHideCode,
          subtitle: _t(
            'Двойное касание покажет цифры',
            'Double tap shows the digits',
          ),
          icon: HugeIcons.strokeRoundedMoreHorizontalCircle01,
          value: PreferenceService.instance.shouldHideCodes,
          onChanged: () => PreferenceService.instance.setHideCodes(
            !PreferenceService.instance.shouldHideCodes(),
          ),
        ),
        if (Platform.isAndroid) ...[
          const SizedBox(height: 8),
          _toggle(
            title: _t('Экраном вниз — заблокировать', 'Face down to lock'),
            subtitle: _t(
              'Положите телефон, и коды закроются',
              'Lay the phone down and the codes close',
            ),
            icon: HugeIcons.strokeRoundedSmartPhone01,
            value: () => _settings.flipToLock,
            onChanged: _toggleFlip,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: YoloStyle.radius(Radii.button),
              border: Border.fromBorderSide(
                YoloStyle.line(scheme.brightness),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _t('Очищать буфер обмена', 'Clear the clipboard'),
                  style: TextStyles.bodyBold.copyWith(color: scheme.onSurface),
                ),
                const SizedBox(height: 4),
                Text(
                  _t(
                    'Сотрётся то, что будет в буфере к этому времени, даже '
                        'если вы скопировали что-то ещё. Android может '
                        'немного задержать очистку.',
                    'Wipes whatever is there at that moment, even if you '
                        'copied something else. Android may delay it a bit.',
                  ),
                  style: TextStyles.mini.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                ChoiceChips<int>(
                  values: YoloSettings.clipboardOptions,
                  selected: _settings.clipboardClearSeconds,
                  label: (seconds) => seconds == 0
                      ? _t('Нет', 'Never')
                      : seconds < 60
                      ? _t('$seconds с', '$seconds s')
                      : _t('${seconds ~/ 60} мин', '${seconds ~/ 60} min'),
                  onSelected: (seconds) =>
                      setState(() => _settings.clipboardClearSeconds = seconds),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        _note(
          _t('Скрытые коды', 'Hidden codes'),
          _t(
            'Выберите код долгим нажатием и нажмите «Скрыть». Он пропадёт из '
                'списка, поиска и проверки. Чтобы увидеть скрытое, удерживайте '
                'заголовок «Коды». Экспорт и копии сохраняют все коды.',
            'Long-press a code and choose Hide. It leaves the list, search '
                'and the check. Hold the “Codes” title to see hidden ones. '
                'Exports and backups still contain every code.',
          ),
        ),
        const SizedBox(height: 8),
        _note(
          _t('Чего здесь нет', 'What is not here'),
          _t(
            'Отчётов о сбоях, статистики, рекламы и проверки обновлений.',
            'Crash reports, analytics, ads and update checks.',
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Future<void> _toggleFlip() async {
    if (!_settings.flipToLock && !await _lock.shouldShowLockScreen()) {
      if (!mounted) return;
      showToast(
        context,
        _t('Сначала включите блокировку', 'Turn on app lock first'),
      );
      return;
    }
    _settings.flipToLock = !_settings.flipToLock;
    await YoloDevice.instance.syncFlipToLock();
  }

  Widget _toggle({
    required String title,
    required String subtitle,
    required List<List<dynamic>> icon,
    required bool Function() value,
    required Future<void> Function() onChanged,
  }) => SettingsItem(
    title: title,
    subtitle: subtitle,
    subtitleMaxLines: 2,
    icon: icon,
    trailing: ToggleSwitchComponent.async(value: value, onChanged: onChanged),
  );

  Widget _note(String title, String text) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: YoloStyle.radius(Radii.button),
        border: Border.fromBorderSide(YoloStyle.line(scheme.brightness)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: TextStyles.bodyBold.copyWith(color: scheme.primary),
          ),
          const SizedBox(height: 4),
          Text(
            text,
            style: TextStyles.body.copyWith(
              fontSize: 15,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
