import 'dart:async';
import 'dart:io';

import 'package:clipboard/clipboard.dart';
import 'package:ente_auth/yolo/yolo_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:logging/logging.dart';

/// Talks to the Android side: clipboard, wallpaper colour, face-down sensor.
class YoloDevice with WidgetsBindingObserver {
  YoloDevice._();

  static final YoloDevice instance = YoloDevice._();

  static const _channel = MethodChannel('yoloauth/device');
  final _logger = Logger('YoloDevice');
  bool _started = false;

  /// Called when the phone is laid face down and flip-to-lock is on.
  Future<void> Function()? onFaceDown;

  Future<void> start() async {
    if (_started || !Platform.isAndroid) return;
    _started = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method != 'faceDown') return;
      await onFaceDown?.call();
      await _invoke<void>('hideApp');
    });
    WidgetsBinding.instance.addObserver(this);
    await syncFlipToLock();
    await refreshWallpaperColor();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(refreshWallpaperColor());
    }
  }

  /// Copies a code, hides it from the clipboard preview and schedules a wipe.
  Future<void> copyCode(String text) async {
    if (Platform.isAndroid) {
      final done = await _invoke<bool>('copy', {
        'text': text,
        'clearAfter': YoloSettings.instance.clipboardClearSeconds,
      });
      if (done == true) return;
    }
    await FlutterClipboard.copy(text);
  }

  Future<void> syncFlipToLock() =>
      _invoke<void>('watchFaceDown', YoloSettings.instance.flipToLock);

  /// Returns null before Android 12, which has no wallpaper palette.
  Future<Color?> wallpaperColor() async {
    final value = await _invoke<int>('wallpaperColor');
    return value == null ? null : Color(value);
  }

  Future<void> refreshWallpaperColor() async {
    if (!YoloSettings.instance.useWallpaperColor) return;
    final color = await wallpaperColor();
    if (color != null) await YoloSettings.instance.setStyle(seed: color);
  }

  Future<T?> _invoke<T>(String method, [Object? argument]) async {
    if (!Platform.isAndroid) return null;
    try {
      return await _channel.invokeMethod<T>(method, argument);
    } on PlatformException catch (e) {
      // The arguments may hold a code, so only the error code is logged.
      _logger.warning('$method failed: ${e.code}');
    } on MissingPluginException {
      _logger.info('$method is not available here');
    }
    return null;
  }
}
