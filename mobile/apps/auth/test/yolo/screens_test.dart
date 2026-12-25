import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ente_accounts/services/user_service.dart';
import 'package:ente_auth/core/configuration.dart';
import 'package:ente_auth/ente_theme_data.dart';
import 'package:ente_auth/models/code.dart';
import 'package:ente_auth/onboarding/view/onboarding_page.dart';
import 'package:ente_auth/services/authenticator_service.dart';
import 'package:ente_auth/services/preference_service.dart';
import 'package:ente_auth/src/rust/third_party/ente_frb_lib/accounts.dart'
    as accounts;
import 'package:ente_auth/store/code_display_store.dart';
import 'package:ente_auth/store/code_store.dart';
import 'package:ente_auth/store/offline_authenticator_db.dart';
import 'package:ente_auth/ui/home_page.dart';
import 'package:ente_auth/ui/utils/icon_utils.dart';
import 'package:ente_auth/yolo/hidden_codes.dart';
import 'package:ente_auth/yolo/ui/privacy_settings_page.dart';
import 'package:ente_auth/yolo/ui/style_settings_page.dart';
import 'package:ente_auth/yolo/yolo_settings.dart';
import 'package:ente_components/ente_components.dart';
import 'package:ente_crypto_api/ente_crypto_api.dart';
import 'package:ente_crypto_dart_adapter/ente_crypto_dart_adapter.dart';
import 'package:ente_lock_screen/lock_screen_settings.dart';
import 'package:ente_lock_screen/ui/app_lock.dart';
import 'package:ente_network/network.dart';
import 'package:ente_strings/ente_strings.dart';
import 'package:ente_ui/theme/theme_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Opens every new screen at phone size and fails on overflow or exceptions.
///
/// When YOLO_SHOTS names a folder, it also saves a picture of each one.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final shots = Platform.environment['YOLO_SHOTS'];

  setUpAll(() async {
    await _loadFonts();
    final root = await Directory.systemTemp.createTemp('yolo_screens_');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final name in [
      'plugins.flutter.io/path_provider',
      'com.llfbandit.app_links/messages',
      'com.llfbandit.app_links/events',
    ]) {
      messenger.setMockMethodCallHandler(
        MethodChannel(name),
        (_) async => name.contains('path_provider') ? root.path : null,
      );
    }
    addTearDown(() async {
      await (await OfflineAuthenticatorDB.instance.database).close();
      await root.delete(recursive: true);
    });
    SharedPreferences.setMockInitialValues({
      Configuration.hasOptedForOfflineModeKey: true,
      LockScreenSettings.keyAppLockSet: true,
      LockScreenSettings.keyHasMigratedLockScreenChanges: true,
    });
    FlutterSecureStorage.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'YoloAuth',
      packageName: 'io.ente.auth',
      version: '4.4.27',
      buildNumber: '1158',
      buildSignature: '',
    );
    AppThemeConfig.initialize(EnteApp.auth);
    ComponentTheme.configure(app: ComponentApp.auth);
    registerCryptoApi(const _PlainCrypto());
    await Configuration.instance.init([]);
    databaseFactory = databaseFactoryFfi;
    await Network.instance.init(Configuration.instance);
    await UserService.instance.init(
      Configuration.instance,
      const HomePage(),
      createAccountsClient: accounts.createAccountsClient,
    );
    await PreferenceService.instance.init();
    await PreferenceService.instance.setHasShownCoachMark(true);
    await YoloSettings.instance.init();
    await HiddenCodes.instance.init();
    await IconUtils.instance.init();
    await AuthenticatorService.instance.init();
    await CodeStore.instance.init();
    await CodeDisplayStore.instance.init();
    await LockScreenSettings.instance.init(
      Configuration.instance,
      hasOptedForOfflineMode: true,
    );
    await Configuration.instance.optForOfflineMode();
    const accountsByIssuer = {
      'GitHub': 'octocat@example.com',
      'Google': 'me@example.com',
      'Discord': 'wumpus',
      'Proton': 'private@example.com',
      'Steam': 'gordon',
      'Nextcloud': 'home server',
    };
    var index = 0;
    for (final MapEntry(key: issuer, value: account)
        in accountsByIssuer.entries) {
      final letter = 'ABCDEFGH'[index++];
      await CodeStore.instance.addCode(
        Code.fromAccountAndSecret(
          Type.totp,
          account,
          issuer,
          '${letter}BSWY3DPEHPK3PXPJBSWY3DPEHPK3PXP',
          null,
          6,
        ),
        shouldSync: false,
      );
    }
  });

  Future<void> shoot(
    WidgetTester tester,
    String name,
    Widget page, {
    bool dark = true,
    Size size = const Size(400, 860),
    Future<void> Function()? act,
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final boundary = GlobalKey();
    await tester.runAsync(() async {
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: AppLock(
            builder: (_) => MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: dark ? darkThemeData : lightThemeData,
              locale: const Locale('ru'),
              localizationsDelegates:
                  StringsLocalizations.localizationsDelegates,
              supportedLocales: const [Locale('ru')],
              home: page,
            ),
            debugShowCheckedModeBanner: false,
            lockScreen: const SizedBox(),
            enabled: false,
            savedThemeMode: ThemeMode.dark,
            lightTheme: lightThemeData,
            darkTheme: darkThemeData,
            supportedLocales: const [Locale('ru')],
            localizationsDelegates: StringsLocalizations.localizationsDelegates,
            localeListResolutionCallback: (_, locales) => locales.first,
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 700));
    });
    await tester.pumpAndSettle();
    if (act != null) {
      await act();
      // The database answers in real time, one step per pump.
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
      }
      await tester.pumpAndSettle();
    }
    if (shots != null) {
      await tester.runAsync(() async {
        // SVG icons decode outside the fake clock.
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final render =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await render.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(
          '$shots/$name.png',
        ).writeAsBytes(bytes!.buffer.asUint8List());
      });
    }
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  }

  testWidgets('codes as cards', (tester) async {
    await shoot(tester, '1-cards-dark', const HomePage());
    await shoot(tester, '2-cards-light', const HomePage(), dark: false);
  });

  testWidgets('codes as tiles and rows', (tester) async {
    final settings = YoloSettings.instance;
    settings.layout = CodeLayout.tiles;
    await shoot(tester, '3-tiles', const HomePage());
    settings
      ..layout = CodeLayout.compact
      ..timerStyle = TimerStyle.bar;
    await shoot(tester, '4-rows', const HomePage());
    settings
      ..layout = CodeLayout.cards
      ..timerStyle = TimerStyle.ring;
  });

  testWidgets('protection and settings tabs', (tester) async {
    await shoot(
      tester,
      '5-guard',
      const HomePage(),
      act: () => tester.tap(find.text('Защита')),
    );
    await shoot(
      tester,
      '6-settings',
      const HomePage(),
      act: () => tester.tap(find.text('Настройки')),
    );
  });

  testWidgets('style and privacy pages', (tester) async {
    await shoot(tester, '7-style', const StyleSettingsPage());
    await shoot(tester, '8-privacy', const PrivacySettingsPage());
  });

  testWidgets('the previous Material look', (tester) async {
    await YoloSettings.instance.setStyle(material: true);
    await shoot(tester, '10-material-cards', const HomePage(), dark: false);
    await shoot(
      tester,
      '11-material-settings',
      const HomePage(),
      act: () => tester.tap(find.text('Настройки')),
    );
    await shoot(tester, '12-material-style', const StyleSettingsPage());
    await YoloSettings.instance.setStyle(material: false);
  });

  testWidgets('onboarding fits small and large phones', (tester) async {
    await shoot(tester, '9-onboarding', const OnboardingPage());
    await shoot(
      tester,
      '9-onboarding-small',
      const OnboardingPage(),
      size: const Size(320, 560),
    );
  });
}

/// Keeps the sample codes readable: libsodium is not available to tests.
class _PlainCrypto extends EnteCryptoDartAdapter {
  const _PlainCrypto();

  @override
  Uint8List generateKey() => Uint8List(32);

  @override
  Uint8List base642bin(String b64) => base64Decode(b64);

  @override
  String bin2base64(Uint8List bin, {bool urlSafe = false}) => base64Encode(bin);

  @override
  Future<EncryptionResult> encryptData(Uint8List source, Uint8List key) async =>
      EncryptionResult(encryptedData: source, header: Uint8List(1));

  @override
  Future<Uint8List> decryptData(
    Uint8List source,
    Uint8List key,
    Uint8List header,
  ) async => source;
}

Future<void> _loadFonts() async {
  const weights = ['Regular', 'Medium', 'SemiBold', 'Bold'];
  const folder = '../../packages/ente_components/fonts';
  for (final (family, prefix) in [
    ('Inter', 'Inter'),
    ('packages/ente_components/Inter', 'Inter'),
    ('packages/ente_components/Outfit', 'Outfit'),
  ]) {
    final loader = FontLoader(family);
    for (final weight in weights) {
      loader.addFont(
        File(
          '$folder/$prefix-$weight.ttf',
        ).readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
      );
    }
    await loader.load();
  }
  await (FontLoader('packages/ente_components/Unbounded')..addFont(
        File('$folder/Unbounded.ttf').readAsBytes().then(ByteData.sublistView),
      ))
      .load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
}
