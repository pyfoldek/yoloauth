import 'dart:convert';
import 'dart:math';

import 'package:ente_auth/models/code.dart';
import 'package:ente_auth/utils/totp_util.dart';
import 'package:flutter/foundation.dart';
import 'package:pointycastle/digests/sha256.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Codes kept out of the list, search and the protection check.
///
/// Only salted hashes are stored, on this device alone, so neither the server
/// nor a backup knows which codes are hidden.
class HiddenCodes extends ChangeNotifier {
  HiddenCodes._();

  static final HiddenCodes instance = HiddenCodes._();

  static const _hashesKey = 'yolo.hidden';
  static const _saltKey = 'yolo.hiddenSalt';

  SharedPreferences? _prefs;
  Set<String> _hashes = {};
  String _salt = '';
  bool _revealed = false;

  bool get revealed => _revealed;
  bool get isEmpty => _hashes.isEmpty;

  Future<void> init() async {
    final prefs = _prefs = await SharedPreferences.getInstance();
    _hashes = {...?prefs.getStringList(_hashesKey)};
    _revealed = false;
    final salt = prefs.getString(_saltKey);
    if (salt != null) {
      _salt = salt;
      return;
    }
    final random = Random.secure();
    _salt = base64Encode(List.generate(16, (_) => random.nextInt(256)));
    await prefs.setString(_saltKey, _salt);
  }

  bool isHidden(Code code) =>
      _hashes.isNotEmpty && !code.hasError && _hashes.contains(_hash(code));

  /// Drops hidden codes unless the user has revealed them.
  List<Code> visible(List<Code> codes) => _revealed || _hashes.isEmpty
      ? codes
      : codes.where((code) => !isHidden(code)).toList();

  Future<void> setHidden(Iterable<Code> codes, bool hidden) async {
    final hashes = codes.where((code) => !code.hasError).map(_hash);
    hidden ? _hashes.addAll(hashes) : _hashes.removeAll(hashes);
    notifyListeners();
    await _prefs?.setStringList(_hashesKey, _hashes.toList());
  }

  void reveal() => _setRevealed(true);

  void conceal() => _setRevealed(false);

  void _setRevealed(bool value) {
    if (_revealed == value) return;
    _revealed = value;
    notifyListeners();
  }

  String _hash(Code code) {
    final input = utf8.encode('$_salt|${getSanitizedSecret(code.secret)}');
    return base64Encode(SHA256Digest().process(input));
  }
}
