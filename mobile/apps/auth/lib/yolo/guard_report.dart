import 'package:base32/base32.dart';
import 'package:ente_auth/models/code.dart';
import 'package:ente_auth/utils/totp_util.dart';

enum GuardCheck {
  appLock,
  backup,
  screen,
  clipboard,
  weakSecrets,
  duplicates,
  unsynced,
  clock,
}

class GuardInput {
  const GuardInput({
    required this.codes,
    required this.hasAppLock,
    required this.hasBackup,
    required this.hidesScreen,
    required this.clearsClipboard,
    required this.syncs,
    required this.clockOffsetMs,
  });

  final List<Code> codes;
  final bool hasAppLock;
  final bool hasBackup;
  final bool hidesScreen;
  final bool clearsClipboard;
  final bool syncs;
  final int clockOffsetMs;
}

/// What could go wrong with the codes, worked out on the device.
class GuardReport {
  GuardReport._(this.problems, this.weak, this.duplicates, this.unsynced);

  factory GuardReport.from(GuardInput input) {
    final codes = input.codes
        .where((code) => !code.hasError && !code.isTrashed)
        .toList();
    final weak = codes.where(hasWeakSecret).toList();
    final seen = <String, List<Code>>{};
    for (final code in codes) {
      seen.putIfAbsent(getSanitizedSecret(code.secret), () => []).add(code);
    }
    final duplicates = seen.values
        .where((group) => group.length > 1)
        .expand((group) => group.skip(1))
        .toList();
    final unsynced = input.syncs
        ? codes.where((code) => code.hasSynced != true).toList()
        : <Code>[];
    return GuardReport._(
      {
        if (!input.hasAppLock) GuardCheck.appLock,
        if (!input.hasBackup) GuardCheck.backup,
        if (!input.hidesScreen) GuardCheck.screen,
        if (!input.clearsClipboard) GuardCheck.clipboard,
        if (weak.isNotEmpty) GuardCheck.weakSecrets,
        if (duplicates.isNotEmpty) GuardCheck.duplicates,
        if (unsynced.isNotEmpty) GuardCheck.unsynced,
        if (input.clockOffsetMs.abs() > maxClockOffsetMs) GuardCheck.clock,
      },
      weak,
      duplicates,
      unsynced,
    );
  }

  /// RFC 4226 asks for 128 bits; many services still issue 80, so only
  /// anything below that is reported.
  static const minSecretBits = 80;
  static const maxClockOffsetMs = 5000;

  static const _weights = {
    GuardCheck.appLock: 30,
    GuardCheck.backup: 30,
    GuardCheck.screen: 10,
    GuardCheck.clipboard: 10,
    GuardCheck.weakSecrets: 5,
    GuardCheck.duplicates: 5,
    GuardCheck.unsynced: 5,
    GuardCheck.clock: 5,
  };

  final Set<GuardCheck> problems;
  final List<Code> weak;
  final List<Code> duplicates;
  final List<Code> unsynced;

  /// 0 to 100.
  int get score =>
      100 - problems.fold(0, (sum, check) => sum + _weights[check]!);

  static bool hasWeakSecret(Code code) {
    final bits = secretBits(code);
    return bits != null && bits < minSecretBits;
  }

  static int? secretBits(Code code) {
    var secret = getSanitizedSecret(code.secret).replaceAll('=', '');
    if (secret.isEmpty) return null;
    secret = secret.padRight((secret.length + 7) ~/ 8 * 8, '=');
    try {
      return base32.decode(secret).length * 8;
    } on FormatException {
      return null;
    }
  }
}
