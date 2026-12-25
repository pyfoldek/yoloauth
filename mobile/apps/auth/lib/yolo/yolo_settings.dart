import 'package:ente_components/theme/yolo_style.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum TimerStyle { ring, bar, fill, none }

enum CodeLayout { cards, compact, tiles }

/// Settings that exist only in YoloAuth.
///
/// Colours and shapes are mirrored into [YoloStyle]; the rest is read directly
/// by the screens that need it.
class YoloSettings extends ChangeNotifier {
  YoloSettings._();

  static final YoloSettings instance = YoloSettings._();

  static const _prefix = 'yolo.';
  static const minDigitScale = 0.8;
  static const maxDigitScale = 1.3;

  /// Seconds before a copied code is wiped; 0 keeps it.
  static const clipboardOptions = [0, 30, 60, 120];

  SharedPreferences? _prefs;

  Future<void> init() async {
    if (_prefs != null) return;
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
    final seed = prefs.getInt('${_prefix}seed');
    YoloStyle.instance.update(
      seed: seed == null ? null : Color(seed),
      variant: _byName(YoloVariant.values, 'variant', YoloVariant.soft),
      amoled: prefs.getBool('${_prefix}amoled'),
      cornerScale: prefs.getDouble('${_prefix}cornerScale'),
      density: prefs.getInt('${_prefix}density'),
      material: prefs.getBool('${_prefix}material'),
    );
  }

  Future<void> setStyle({
    Color? seed,
    YoloVariant? variant,
    bool? amoled,
    double? cornerScale,
    int? density,
    bool? material,
  }) async {
    final style = YoloStyle.instance;
    style.update(
      seed: seed,
      variant: variant,
      amoled: amoled,
      cornerScale: cornerScale,
      density: density,
      material: material,
    );
    final prefs = _prefs;
    if (prefs == null) return;
    await Future.wait([
      prefs.setInt('${_prefix}seed', style.seed.toARGB32()),
      prefs.setString('${_prefix}variant', style.variant.name),
      prefs.setBool('${_prefix}amoled', style.amoled),
      prefs.setDouble('${_prefix}cornerScale', style.cornerScale),
      prefs.setInt('${_prefix}density', style.density),
      prefs.setBool('${_prefix}material', style.material),
    ]);
  }

  /// Whether the seed colour follows the system wallpaper.
  bool get useWallpaperColor => _bool('wallpaperColor', false);
  set useWallpaperColor(bool value) => _set('wallpaperColor', value);

  TimerStyle get timerStyle =>
      _byName(TimerStyle.values, 'timerStyle', TimerStyle.ring);
  set timerStyle(TimerStyle value) => _set('timerStyle', value.name);

  CodeLayout get layout =>
      _byName(CodeLayout.values, 'layout', CodeLayout.cards);
  set layout(CodeLayout value) => _set('layout', value.name);

  double get digitScale => (_prefs?.getDouble('${_prefix}digitScale') ?? 1)
      .clamp(minDigitScale, maxDigitScale);
  set digitScale(double value) => _set('digitScale', value);

  bool get showNextCode => _bool('showNextCode', true);
  set showNextCode(bool value) => _set('showNextCode', value);

  /// Tints every card with the colour of its service.
  bool get brandCards => _bool('brandCards', true);
  set brandCards(bool value) => _set('brandCards', value);

  /// Copies the next code when the current one is about to expire.
  bool get smartCopy => _bool('smartCopy', true);
  set smartCopy(bool value) => _set('smartCopy', value);

  int get clipboardClearSeconds =>
      _prefs?.getInt('${_prefix}clipboardClear') ?? 60;
  set clipboardClearSeconds(int value) => _set('clipboardClear', value);

  /// Locks the app as soon as the phone is laid face down.
  bool get flipToLock => _bool('flipToLock', false);
  set flipToLock(bool value) => _set('flipToLock', value);

  bool _bool(String key, bool fallback) =>
      _prefs?.getBool('$_prefix$key') ?? fallback;

  T _byName<T extends Enum>(List<T> values, String key, T fallback) {
    final name = _prefs?.getString('$_prefix$key');
    return values.where((value) => value.name == name).firstOrNull ?? fallback;
  }

  void _set(String key, Object value) {
    final name = '$_prefix$key';
    switch (value) {
      case final bool v:
        _prefs?.setBool(name, v);
      case final int v:
        _prefs?.setInt(name, v);
      case final double v:
        _prefs?.setDouble(name, v);
      case final String v:
        _prefs?.setString(name, v);
    }
    notifyListeners();
  }
}
