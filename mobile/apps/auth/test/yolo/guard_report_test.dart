import 'package:ente_auth/models/code.dart';
import 'package:ente_auth/yolo/guard_report.dart';
import 'package:flutter_test/flutter_test.dart';

const _strong = 'JBSWY3DPEHPK3PXPJBSWY3DPEHPK3PXP';

Code _code(String secret, {String issuer = 'A', bool synced = true}) =>
    Code.fromAccountAndSecret(Type.totp, 'me', issuer, secret, null, 6)
      ..hasSynced = synced;

GuardReport _report(
  List<Code> codes, {
  bool good = true,
  bool syncs = false,
  int offset = 0,
}) => GuardReport.from(
  GuardInput(
    codes: codes,
    hasAppLock: good,
    hasBackup: good,
    hidesScreen: good,
    clearsClipboard: good,
    syncs: syncs,
    clockOffsetMs: offset,
  ),
);

void main() {
  test('a protected set of codes scores 100', () {
    final report = _report([_code(_strong)]);
    expect(report.problems, isEmpty);
    expect(report.score, 100);
  });

  test('everything wrong scores 0', () {
    final report = _report(
      [_code('GEZDGNBV', synced: false), _code('gezd gnbv', synced: false)],
      good: false,
      syncs: true,
      offset: -6000,
    );
    expect(report.problems, GuardCheck.values.toSet());
    expect(report.score, 0);
  });

  test('80-bit secrets are accepted, shorter ones are not', () {
    expect(GuardReport.secretBits(_code('JBSWY3DPEHPK3PXP')), 80);
    expect(GuardReport.hasWeakSecret(_code('JBSWY3DPEHPK3PXP')), isFalse);
    expect(GuardReport.secretBits(_code('GEZDGNBVGY')), 48);
    expect(GuardReport.hasWeakSecret(_code('GEZDGNBVGY')), isTrue);
  });

  test('duplicates leave out the first copy', () {
    final report = _report([
      _code(_strong, issuer: 'first'),
      _code(_strong.toLowerCase(), issuer: 'second'),
    ]);
    expect(report.duplicates.map((code) => code.issuer), ['second']);
  });

  test('unsynced codes matter only with an account', () {
    expect(_report([_code(_strong, synced: false)]).unsynced, isEmpty);
    expect(
      _report([_code(_strong, synced: false)], syncs: true).unsynced,
      hasLength(1),
    );
  });
}
