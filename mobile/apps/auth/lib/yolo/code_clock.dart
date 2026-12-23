import 'dart:async';
import 'dart:io';

import 'package:ente_auth/utils/totp_util.dart';
import 'package:flutter/widgets.dart';

/// One timer shared by every code on screen.
///
/// It runs only while something listens and the app is visible. Timers repaint
/// from it directly, so a tick never rebuilds a widget.
class CodeClock extends ChangeNotifier with WidgetsBindingObserver {
  CodeClock._();

  static final CodeClock instance = CodeClock._();

  static final Duration _interval = Platform.isAndroid || Platform.isIOS
      ? const Duration(milliseconds: 100)
      : const Duration(milliseconds: 500);

  Timer? _timer;
  bool _visible = true;

  int get now => millisecondsSinceEpoch();

  static int stepAt(int now, int period) => now ~/ (period * 1000);

  static int remainingAt(int now, int period) {
    final length = period * 1000;
    return length - now % length;
  }

  @override
  void addListener(VoidCallback listener) {
    if (!hasListeners) {
      _visible = true;
      WidgetsBinding.instance.addObserver(this);
    }
    super.addListener(listener);
    _sync();
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (!hasListeners) WidgetsBinding.instance.removeObserver(this);
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _visible =
        state == AppLifecycleState.resumed ||
        state == AppLifecycleState.inactive;
    _sync();
    if (_visible) notifyListeners();
  }

  void _sync() {
    if (hasListeners && _visible) {
      _timer ??= Timer.periodic(_interval, (_) => notifyListeners());
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }
}
