import 'package:ente_auth/models/code.dart';
import 'package:ente_auth/yolo/hidden_codes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _secret = 'JBSWY3DPEHPK3PXPJBSWY3DPEHPK3PXP';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('hidden codes stay hidden until revealed and after a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final hidden = HiddenCodes.instance;
    await hidden.init();
    final secret = Code.fromAccountAndSecret(
      Type.totp,
      'me',
      'Bank',
      _secret,
      null,
      6,
    );
    final plain = Code.fromAccountAndSecret(
      Type.totp,
      'me',
      'Mail',
      'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
      null,
      6,
    );
    final all = [secret, plain];

    await hidden.setHidden([secret], true);
    expect(hidden.visible(all), [plain]);
    hidden.reveal();
    expect(hidden.visible(all), all);
    hidden.conceal();

    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList('yolo.hidden')!;
    expect(stored, hasLength(1));
    expect(stored.single, isNot(contains(_secret)));

    await hidden.init();
    expect(hidden.visible(all), [plain]);
    await hidden.setHidden([secret], false);
    expect(hidden.visible(all), all);
  });
}
