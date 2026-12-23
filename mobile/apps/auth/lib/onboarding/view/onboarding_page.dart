import 'dart:async';

import 'package:ente_accounts/pages/developer_settings_page.dart';
import 'package:ente_accounts/pages/email_entry_page.dart';
import 'package:ente_accounts/pages/login_page.dart';
import 'package:ente_accounts/pages/password_entry_page.dart';
import 'package:ente_accounts/pages/password_reentry_page.dart';
import 'package:ente_auth/core/configuration.dart';
import 'package:ente_auth/events/trigger_logout_event.dart';
import 'package:ente_auth/ui/account/logout_dialog.dart';
import 'package:ente_auth/ui/components/dialog_widget.dart';
import 'package:ente_auth/ui/home/widgets/rounded_action_buttons.dart';
import 'package:ente_auth/ui/home_page.dart';
import 'package:ente_auth/ui/settings/developer_settings_widget.dart';
import 'package:ente_auth/utils/debug_build_flags.dart';
import 'package:ente_auth/utils/dialog_util.dart';
import 'package:ente_auth/utils/platform_util.dart';
import 'package:ente_auth/yolo/ui/yolo_logo.dart';
import 'package:ente_auth/yolo/yolo_build.dart';
import 'package:ente_auth/yolo/yolo_strings.dart';
import 'package:ente_components/ente_components.dart';
import 'package:ente_events/event_bus.dart';
import 'package:ente_strings/ente_strings.dart';
import 'package:ente_ui/components/alert_bottom_sheet.dart';
import 'package:ente_ui/components/buttons/button_widget.dart';
import 'package:ente_ui/components/buttons/models/button_result.dart';
import 'package:ente_ui/components/buttons/models/button_type.dart';
import 'package:flutter/material.dart';

class OnboardingPage extends StatefulWidget {
  final bool showOfflineKeyUnavailableDialog;

  const OnboardingPage({
    super.key,
    this.showOfflineKeyUnavailableDialog = false,
  });

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const kDeveloperModeTapCountThreshold = 7;

  late StreamSubscription<TriggerLogoutEvent> _triggerLogoutEvent;
  int _developerModeTapCount = 0;

  @override
  void initState() {
    _triggerLogoutEvent = Bus.instance.on<TriggerLogoutEvent>().listen((
      event,
    ) async {
      if (!mounted) return;
      await autoLogoutAlert(context);
    });
    if (widget.showOfflineKeyUnavailableDialog) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_showOfflineKeyUnavailableDialog());
      });
    }
    super.initState();
  }

  @override
  void dispose() {
    _triggerLogoutEvent.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.strings;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Spacer(),
                        Center(
                          child: GestureDetector(
                            onTap: isOfflineBuild
                                ? null
                                : () => _handleDeveloperTap(context),
                            child: const YoloLogo(size: 132),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'YoloAuth',
                          textAlign: TextAlign.center,
                          style: TextStyles.h1.copyWith(
                            fontSize: 38,
                            height: 1.15,
                            letterSpacing: -0.8,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          yolo(
                            context,
                            'Коды для входа, только у вас',
                            'Your login codes, only yours',
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyles.body.copyWith(
                            fontSize: 17,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 28),
                        ..._features(context),
                        const Spacer(),
                        const SizedBox(height: 24),
                        RoundedButton(
                          label: isOfflineBuild
                              ? yolo(context, 'Начать', 'Get started')
                              : yolo(context, 'Без аккаунта', 'No account'),
                          onPressed: _optForOfflineMode,
                          type: RoundedButtonType.primary,
                        ),
                        if (!isOfflineBuild) ...[
                          const SizedBox(height: 8),
                          RoundedButton(
                            label: l10n.logInLabel,
                            onPressed: _navigateToSignInPage,
                            type: RoundedButtonType.secondary,
                          ),
                          TextButton(
                            onPressed: _navigateToSignUpPage,
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(l10n.signUp),
                            ),
                          ),
                          const Center(child: DeveloperSettingsWidget()),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _features(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return [
      for (final (icon, ru, en) in [
        (
          Icons.lock_rounded,
          'Без статистики и отчётов о сбоях',
          'No analytics or crash reports',
        ),
        (
          Icons.shield_rounded,
          'Проверка защиты прямо на телефоне',
          'Protection check right on the phone',
        ),
        (
          Icons.palette_rounded,
          'Любой цвет, форма и вид кодов',
          'Any colour, shape and code layout',
        ),
      ])
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: YoloStyle.radius(26),
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: YoloStyle.radius(16),
                  ),
                  child: Icon(icon, color: scheme.onSecondaryContainer),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    yolo(context, ru, en),
                    style: TextStyles.bodyBold.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
    ];
  }

  Future<void> _handleDeveloperTap(BuildContext context) async {
    _developerModeTapCount++;
    if (_developerModeTapCount >= kDeveloperModeTapCountThreshold) {
      _developerModeTapCount = 0;
      await showAlertBottomSheet(
        context,
        title: context.strings.developerSettings,
        message: context.strings.developerSettingsWarning,
        assetPath: 'assets/warning-grey.png',
        isDismissible: false,
        showCloseButton: false,
        buttons: [
          ButtonComponent(
            label: context.strings.yes,
            onTap: () async {
              Navigator.of(context).pop();
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (BuildContext context) {
                    return DeveloperSettingsPage(
                      getCurrentEndpoint: () =>
                          Configuration.instance.getHttpEndpoint(),
                      setEndpoint: (url) async =>
                          Configuration.instance.setHttpEndpoint(url),
                    );
                  },
                ),
              );
              if (mounted) {
                setState(() {});
              }
            },
          ),
        ],
      );
    }
  }

  Future<void> _optForOfflineMode() async {
    final bool hasOptedBefore = Configuration.instance.hasOptedForOfflineMode();
    if (!Configuration.instance.hasConfiguredAccount() &&
        hasOptedBefore &&
        Configuration.instance.getOfflineSecretKey() == null) {
      await _showOfflineKeyUnavailableDialog();
      return;
    }
    ButtonResult? result;
    if (!hasOptedBefore && !shouldSkipAuthGuidance) {
      if (!mounted) return;
      result = await showChoiceActionSheet(
        context,
        title: context.strings.warning,
        body: context.strings.offlineModeWarning,
        secondButtonLabel: context.strings.cancel,
        firstButtonLabel: context.strings.ok,
      );
    }
    if (hasOptedBefore ||
        shouldSkipAuthGuidance ||
        result?.action == ButtonAction.first) {
      if (!context.mounted) return;
      await Configuration.instance.optForOfflineMode();
      if (!mounted) return;
      unawaited(
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (BuildContext context) {
              return const HomePage();
            },
          ),
        ),
      );
    }
  }

  Future<void> _showOfflineKeyUnavailableDialog() async {
    if (!mounted) return;
    final l10n = context.strings;
    await showDialogWidget(
      context: context,
      title: l10n.unableToAccessYourCodes,
      body: l10n.offlineKeyUnavailableMessage,
      buttons: [
        ButtonWidget(
          buttonType: ButtonType.neutral,
          labelText: l10n.troubleshooting,
          onTap: () => PlatformUtil.openUrlInBrowser(
            "https://ente.com/help/auth/troubleshooting/offline-codes-unavailable",
          ),
        ),
      ],
      isDismissible: false,
    );
  }

  void _navigateToSignUpPage() {
    Widget page;
    if (Configuration.instance.getEncryptedToken() == null) {
      page = EmailEntryPage(Configuration.instance);
    } else {
      if (Configuration.instance.getKeyAttributes() == null) {
        page = PasswordEntryPage(
          Configuration.instance,
          PasswordEntryMode.set,
          const HomePage(),
        );
      } else if (Configuration.instance.getKey() == null) {
        page = PasswordReentryPage(Configuration.instance, const HomePage());
      } else {
        page = const HomePage();
      }
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (BuildContext context) {
          return page;
        },
      ),
    );
  }

  void _navigateToSignInPage() {
    Widget page;
    if (Configuration.instance.getEncryptedToken() == null) {
      page = LoginPage(Configuration.instance);
    } else {
      if (Configuration.instance.getKeyAttributes() == null) {
        page = PasswordEntryPage(
          Configuration.instance,
          PasswordEntryMode.set,
          const HomePage(),
        );
      } else if (Configuration.instance.getKey() == null) {
        page = PasswordReentryPage(Configuration.instance, const HomePage());
      } else {
        page = const HomePage();
      }
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (BuildContext context) {
          return page;
        },
      ),
    );
  }
}
