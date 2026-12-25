import 'dart:async';
import 'dart:math';

import 'package:ente_auth/core/configuration.dart';
import 'package:ente_auth/events/codes_updated_event.dart';
import 'package:ente_auth/models/code.dart';
import 'package:ente_auth/services/preference_service.dart';
import 'package:ente_auth/store/code_store.dart';
import 'package:ente_auth/ui/settings/components/auth_settings_navigation.dart';
import 'package:ente_auth/ui/settings/data/data_settings_page.dart';
import 'package:ente_auth/ui/settings/data/local_backup_settings_page.dart';
import 'package:ente_auth/ui/settings/security_settings_page.dart';
import 'package:ente_auth/utils/totp_util.dart';
import 'package:ente_auth/yolo/guard_report.dart';
import 'package:ente_auth/yolo/hidden_codes.dart';
import 'package:ente_auth/yolo/ui/privacy_settings_page.dart';
import 'package:ente_auth/yolo/ui/tab_page.dart';
import 'package:ente_auth/yolo/yolo_settings.dart';
import 'package:ente_auth/yolo/yolo_strings.dart';
import 'package:ente_components/ente_components.dart';
import 'package:ente_events/event_bus.dart';
import 'package:ente_lock_screen/lock_screen_settings.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:logging/logging.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shows how well the codes are protected and what to fix. Works offline.
class GuardPage extends StatefulWidget {
  const GuardPage({required this.isActive, super.key});

  /// Rechecks each time the tab is opened.
  final ValueNotifier<bool> isActive;

  @override
  State<GuardPage> createState() => _GuardPageState();
}

class _GuardPageState extends State<GuardPage> {
  final _logger = Logger('GuardPage');
  StreamSubscription<CodesUpdatedEvent>? _codesUpdated;
  GuardReport? _report;
  bool _syncs = false;
  int _codeCount = 0;

  String _t(String ru, String en) => yolo(context, ru, en);

  @override
  void initState() {
    super.initState();
    widget.isActive.addListener(_check);
    YoloSettings.instance.addListener(_check);
    HiddenCodes.instance.addListener(_check);
    _codesUpdated = Bus.instance.on<CodesUpdatedEvent>().listen(
      (_) => _check(),
    );
    unawaited(_check());
  }

  @override
  void dispose() {
    widget.isActive.removeListener(_check);
    YoloSettings.instance.removeListener(_check);
    HiddenCodes.instance.removeListener(_check);
    _codesUpdated?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    try {
      final codes = HiddenCodes.instance.visible(
        await CodeStore.instance.getAllCodes(),
      );
      final prefs = await SharedPreferences.getInstance();
      final syncs = Configuration.instance.hasConfiguredAccount();
      final lock = LockScreenSettings.instance;
      final report = GuardReport.from(
        GuardInput(
          codes: codes,
          hasAppLock: await lock.shouldShowLockScreen(),
          hasBackup: syncs || (prefs.getBool('isAutoBackupEnabled') ?? false),
          hidesScreen: lock.getShouldHideAppContent(),
          clearsClipboard: YoloSettings.instance.clipboardClearSeconds > 0,
          syncs: syncs,
          clockOffsetMs: PreferenceService.instance.timeOffsetInMilliSeconds(),
        ),
      );
      if (!mounted) return;
      setState(() {
        _syncs = syncs;
        _codeCount = codes
            .where((code) => !code.hasError && !code.isTrashed)
            .length;
        _report = report;
      });
    } catch (e, s) {
      _logger.severe('Protection check failed', e, s);
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = _report;
    return TabPage(
      title: _t('Защита', 'Safety'),
      children: [
        if (report == null)
          const Padding(
            padding: EdgeInsets.all(48),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          _Score(score: report.score, subtitle: _summary(report)),
          const SizedBox(height: 12),
          // Problems first, so nothing to fix hides below the fold.
          for (final check in [
            ...GuardCheck.values.where(report.problems.contains),
            ...GuardCheck.values.where((c) => !report.problems.contains(c)),
          ])
            if (_isRelevant(check))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _row(check, report),
              ),
          const SizedBox(height: 4),
          Text(
            _t(
              'Проверка идёт на устройстве, ничего не отправляется.',
              'The check runs on this device; nothing is sent.',
            ),
            textAlign: TextAlign.center,
            style: TextStyles.mini.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  bool _isRelevant(GuardCheck check) => switch (check) {
    GuardCheck.unsynced || GuardCheck.clock => _syncs,
    _ => true,
  };

  String _summary(GuardReport report) {
    final count = report.problems.length;
    if (count == 0) {
      return _t(
        'Всё в порядке. Проверено: ${yoloCodes(context, _codeCount)}',
        'All good. Checked ${yoloCodes(context, _codeCount)}',
      );
    }
    return _t('Можно улучшить: $count', 'Things to improve: $count');
  }

  Widget _row(GuardCheck check, GuardReport report) {
    final bad = report.problems.contains(check);
    final (title, detail, icon, fix) = switch (check) {
      GuardCheck.appLock => (
        _t('Блокировка приложения', 'App lock'),
        bad
            ? _t('Коды откроет любой с телефоном', 'Anyone holding it can look')
            : _t('Включена', 'On'),
        HugeIcons.strokeRoundedSquareLock02,
        () => _open(const SecuritySettingsPage()),
      ),
      GuardCheck.backup => (
        _t('Резервная копия', 'Backup'),
        bad
            ? _t(
                'Потеряете телефон — потеряете коды',
                'Lose the phone and the codes are gone',
              )
            : _syncs
            ? _t('Синхронизация включена', 'Sync is on')
            : _t('Копируется в файл', 'Saved to a file'),
        HugeIcons.strokeRoundedHardDrive,
        () => _open(const LocalBackupSettingsPage()),
      ),
      GuardCheck.screen => (
        _t('Снимки экрана', 'Screenshots'),
        bad
            ? _t('Экран видят другие приложения', 'Other apps can capture it')
            : _t('Запрещены', 'Blocked'),
        HugeIcons.strokeRoundedViewOffSlash,
        () => _open(const PrivacySettingsPage()),
      ),
      GuardCheck.clipboard => (
        _t('Буфер обмена', 'Clipboard'),
        bad
            ? _t('Коды остаются в буфере', 'Copied codes stay there')
            : _t('Очищается сам', 'Wiped automatically'),
        HugeIcons.strokeRoundedCopy01,
        () => _open(const PrivacySettingsPage()),
      ),
      GuardCheck.weakSecrets => (
        _t('Короткие ключи', 'Short secrets'),
        bad ? yoloCodes(context, report.weak.length) : _t('Нет', 'None'),
        HugeIcons.strokeRoundedKey01,
        () => _showCodes(
          _t('Короткие ключи', 'Short secrets'),
          _t(
            'Ключ короче 80 бит легче подобрать. Отключите и снова включите '
                'двухфакторный вход на сайте: он выдаст новый ключ.',
            'A secret under 80 bits is easier to guess. Turn two-factor login '
                'off and on again on the site to get a new one.',
          ),
          report.weak,
        ),
      ),
      GuardCheck.duplicates => (
        _t('Повторы', 'Duplicates'),
        bad ? yoloCodes(context, report.duplicates.length) : _t('Нет', 'None'),
        HugeIcons.strokeRoundedLayers01,
        () => _showCodes(
          _t('Повторы', 'Duplicates'),
          _t(
            'У этих записей тот же ключ, что и у других. Лишние можно '
                'удалить из списка кодов.',
            'These entries share a secret with another one. Extra copies can '
                'be deleted from the list.',
          ),
          report.duplicates,
        ),
      ),
      GuardCheck.unsynced => (
        _t('Синхронизация', 'Sync'),
        bad
            ? _t(
                'Не отправлено: ${yoloCodes(context, report.unsynced.length)}',
                'Not sent: ${yoloCodes(context, report.unsynced.length)}',
              )
            : _t('Всё отправлено', 'Everything is sent'),
        HugeIcons.strokeRoundedCloudUpload,
        () => _open(const DataSettingsPage()),
      ),
      GuardCheck.clock => (
        _t('Часы телефона', 'Phone clock'),
        bad
            ? _t(
                'Расходятся на ${_offsetSeconds()} с, коды уже с поправкой',
                'Off by ${_offsetSeconds()} s; codes are corrected',
              )
            : _t('Идут точно', 'Accurate'),
        HugeIcons.strokeRoundedClock01,
        null,
      ),
    };
    final scheme = Theme.of(context).colorScheme;
    return SettingsItem(
      title: title,
      subtitle: detail,
      subtitleMaxLines: 2,
      icon: icon,
      trailing: Icon(
        bad ? Icons.error_rounded : Icons.check_circle_rounded,
        color: bad ? scheme.error : scheme.primary,
        size: 26,
      ),
      onTap: bad || fix == null
          ? fix
          : check == GuardCheck.weakSecrets || check == GuardCheck.duplicates
          ? null
          : fix,
    );
  }

  int _offsetSeconds() =>
      (PreferenceService.instance.timeOffsetInMilliSeconds().abs() / 1000)
          .round();

  Future<void> _open(Widget page) async {
    await pushAuthSettingsPage<void>(context, page);
    if (mounted) await _check();
  }

  void _showCodes(String title, String message, List<Code> codes) {
    showBottomSheetComponent<void>(
      context: context,
      builder: (_) => BottomSheetComponent(
        title: title,
        message: message,
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.45,
          ),
          child: SingleChildScrollView(
            child: MenuGroupComponent(
              showDividers: true,
              items: [
                for (final code in codes)
                  MenuComponent(
                    title: safeDecode(code.issuer).trim(),
                    subtitle: safeDecode(code.account).trim(),
                  ),
              ],
            ),
          ),
        ),
      ),
    ).ignore();
  }
}

class _Score extends StatelessWidget {
  const _Score({required this.score, required this.subtitle});

  final int score;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final word = score >= 90
        ? yolo(context, 'Отлично', 'Excellent')
        : score >= 60
        ? yolo(context, 'Неплохо', 'Fair')
        : yolo(context, 'Слабо', 'Weak');
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: YoloStyle.radius(36),
        border: Border.fromBorderSide(YoloStyle.line(scheme.brightness)),
      ),
      child: Row(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: score / 100),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => CustomPaint(
              size: const Size.square(108),
              painter: _ScorePainter(
                value,
                scheme.primary,
                scheme.onPrimaryContainer.withValues(alpha: 0.12),
              ),
              child: SizedBox.square(
                dimension: 108,
                child: Center(
                  child: Text(
                    '${(value * 100).round()}',
                    textScaler: TextScaler.noScaling,
                    style: TextStyles.h1.copyWith(
                      fontSize: YoloStyle.instance.material ? 38 : 28,
                      height: 1,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  word,
                  style: TextStyles.h1.copyWith(
                    fontSize: YoloStyle.instance.material ? 26 : 22,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyles.body.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScorePainter extends CustomPainter {
  const _ScorePainter(this.value, this.color, this.track);

  final double value;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 13.0;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    canvas.drawArc(rect, 0, 2 * pi, false, paint..color = track);
    canvas.drawArc(rect, -pi / 2, 2 * pi * value, false, paint..color = color);
  }

  @override
  bool shouldRepaint(_ScorePainter old) =>
      old.value != value || old.color != color || old.track != track;
}
