import 'package:ente_accounts/services/user_service.dart';
import 'package:ente_auth/core/configuration.dart';
import 'package:ente_auth/onboarding/view/onboarding_page.dart';
import 'package:ente_auth/store/code_store.dart';
import 'package:ente_auth/ui/settings/about_settings_page.dart';
import 'package:ente_auth/ui/settings/account_settings_page.dart';
import 'package:ente_auth/ui/settings/components/auth_settings_navigation.dart';
import 'package:ente_auth/ui/settings/components/auth_settings_page_scaffold.dart';
import 'package:ente_auth/ui/settings/data/data_settings_page.dart';
import 'package:ente_auth/ui/settings/data/export_widget.dart';
import 'package:ente_auth/ui/settings/developer_settings_widget.dart';
import 'package:ente_auth/ui/settings/general_settings_page.dart';
import 'package:ente_auth/ui/settings/search/settings_search_registry.dart';
import 'package:ente_auth/ui/settings/security_settings_page.dart';
import 'package:ente_auth/utils/dialog_util.dart';
import 'package:ente_auth/yolo/ui/privacy_settings_page.dart';
import 'package:ente_auth/yolo/ui/style_settings_page.dart';
import 'package:ente_auth/yolo/ui/tab_page.dart';
import 'package:ente_auth/yolo/ui/yolo_logo.dart';
import 'package:ente_auth/yolo/yolo_build.dart';
import 'package:ente_auth/yolo/yolo_strings.dart';
import 'package:ente_components/ente_components.dart';
import 'package:ente_lock_screen/local_authentication_service.dart';
import 'package:ente_strings/ente_strings.dart';
import 'package:ente_ui/components/buttons/button_widget.dart';
import 'package:ente_ui/pages/settings_search_page.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.emailNotifier,
    required this.onDone,
  });

  final ValueNotifier<String?> emailNotifier;

  /// Returns to the list of codes, for example after an import.
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final hasLoggedIn = Configuration.instance.hasConfiguredAccount();
    if (hasLoggedIn) {
      UserService.instance.getUserDetailsV2().ignore();
    }
    return ValueListenableBuilder<String?>(
      valueListenable: emailNotifier,
      builder: (context, email, _) => _buildSettings(
        context,
        hasLoggedIn: hasLoggedIn,
        email: hasLoggedIn ? email : null,
      ),
    );
  }

  Widget _buildSettings(
    BuildContext context, {
    required bool hasLoggedIn,
    required String? email,
  }) {
    final l10n = context.strings;
    Widget item(
      String title,
      List<List<dynamic>> icon,
      String identifier,
      Widget page, {
      String? subtitle,
    }) => SettingsItem(
      title: title,
      subtitle: subtitle,
      icon: icon,
      semanticsIdentifier: identifier,
      onTap: () => pushAuthSettingsPage<void>(context, page),
    );

    return TabPage(
      title: l10n.settings,
      action: IconButtonComponent(
        tooltip: l10n.searchSettings,
        variant: IconButtonComponentVariant.primary,
        shouldSurfaceExecutionStates: false,
        icon: const HugeIcon(
          icon: HugeIcons.strokeRoundedSearch01,
          size: IconSizes.small,
        ),
        onTap: () => _openSearch(context),
      ),
      children: [
        _hero(context),
        const SizedBox(height: Spacing.lg),
        if (hasLoggedIn)
          item(
            l10n.account,
            HugeIcons.strokeRoundedUser,
            'auth_settings_account',
            const AccountSettingsPage(),
            subtitle: email,
          )
        else if (!isOfflineBuild)
          SettingsItem(
            title: yolo(context, 'Войти в аккаунт', 'Sign in'),
            subtitle: yolo(
              context,
              'Синхронизация с шифрованием',
              'Encrypted sync',
            ),
            icon: HugeIcons.strokeRoundedCloudUpload,
            onTap: () => _showBackupReminder(context),
          ),
        if (hasLoggedIn || !isOfflineBuild) const SizedBox(height: Spacing.sm),
        item(
          yolo(context, 'Стиль', 'Style'),
          HugeIcons.strokeRoundedPaintBoard,
          'auth_settings_theme',
          const StyleSettingsPage(),
          subtitle: yolo(
            context,
            'Цвет, форма, вид кодов',
            'Colour, shape, code cards',
          ),
        ),
        const SizedBox(height: Spacing.sm),
        item(
          yolo(context, 'Приватность', 'Privacy'),
          HugeIcons.strokeRoundedViewOffSlash,
          'auth_settings_privacy',
          const PrivacySettingsPage(),
          subtitle: yolo(
            context,
            'Снимки экрана, буфер, скрытые коды',
            'Screenshots, clipboard, hidden codes',
          ),
        ),
        const SizedBox(height: Spacing.sm),
        item(
          l10n.security,
          HugeIcons.strokeRoundedSquareLock02,
          'auth_settings_security',
          const SecuritySettingsPage(),
          subtitle: l10n.appLock,
        ),
        const SizedBox(height: Spacing.sm),
        SettingsItem(
          title: l10n.data,
          subtitle: yolo(
            context,
            'Импорт, экспорт, копии',
            'Import, export, backups',
          ),
          icon: HugeIcons.strokeRoundedDatabase01,
          semanticsIdentifier: 'auth_settings_data',
          onTap: () => _openDataSettings(context),
        ),
        const SizedBox(height: Spacing.sm),
        item(
          l10n.general,
          HugeIcons.strokeRoundedSettings01,
          'auth_settings_general',
          const GeneralSettingsPage(),
        ),
        const SizedBox(height: Spacing.sm),
        item(
          l10n.about,
          HugeIcons.strokeRoundedInformationCircle,
          'auth_settings_about',
          const AboutSettingsPage(),
        ),
        if (hasLoggedIn) ...[
          const SizedBox(height: Spacing.sm),
          SettingsItem(
            title: l10n.logout,
            icon: HugeIcons.strokeRoundedLogout05,
            semanticsIdentifier: 'auth_settings_logout',
            isDestructive: true,
            onTap: () => _logout(context),
          ),
        ],
        const SizedBox(height: Spacing.lg),
        const Center(child: DeveloperSettingsWidget()),
      ],
    );
  }

  Widget _hero(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        const YoloLogo(size: 92),
        const SizedBox(height: 12),
        Text(
          'YoloAuth',
          style: TextStyles.h1.copyWith(fontSize: 26, color: scheme.onSurface),
        ),
        const SizedBox(height: 2),
        Text(
          isOfflineBuild
              ? yolo(
                  context,
                  '$yoloVersion · без доступа в интернет',
                  '$yoloVersion · no internet access',
                )
              : yoloVersion,
          style: TextStyles.body.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Future<void> _openSearch(BuildContext context) async {
    final completed = await pushAuthSettingsPage<bool>(
      context,
      Builder(
        builder: (context) {
          final items = SettingsSearchRegistry.getSearchableItems(
            context,
            onSignIn: _showBackupReminder,
            onLogout: _logout,
          );
          return ColoredBox(
            color: context.componentColors.backgroundBase,
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width:
                    AuthSettingsPageScaffold.maxContentWidth + 2 * Spacing.lg,
                child: SettingsSearchPage(
                  key: ValueKey(Localizations.localeOf(context)),
                  items: items,
                  suggestions: SettingsSearchRegistry.getSuggestions(
                    context,
                    items,
                  ),
                  onNavigate: (context, routeBuilder) async {
                    final completed = await pushAuthSettingsPage<bool>(
                      context,
                      routeBuilder(context),
                    );
                    if (completed == true && context.mounted) {
                      Navigator.of(context).pop(true);
                    }
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
    if (completed == true) {
      onDone();
    }
  }

  Future<void> _openDataSettings(BuildContext context) async {
    final completed = await pushAuthSettingsPage<bool>(
      context,
      const DataSettingsPage(),
    );
    if (completed == true) {
      onDone();
    }
  }

  Future<void> _showBackupReminder(BuildContext context) async {
    final l10n = context.strings;
    final result = await showChoiceActionSheet(
      context,
      title: l10n.note,
      body: l10n.sigInBackupReminder,
      secondButtonLabel: l10n.singIn,
      secondButtonAction: ButtonAction.second,
      firstButtonLabel: l10n.exportCodes,
    );
    if (result == null || !context.mounted) return;
    if (result.action == ButtonAction.first) {
      await handleExportClick(context);
      return;
    }
    if (result.action != ButtonAction.second) return;
    final hasCodes = (await CodeStore.instance.getAllCodes()).any(
      (code) => !code.hasError,
    );
    if (!context.mounted) return;
    if (hasCodes) {
      final authenticated = await LocalAuthenticationService.instance
          .requestLocalAuthentication(context, l10n.authToInitiateSignIn);
      if (!authenticated) return;
    }
    if (context.mounted) {
      await pushAuthSettingsPage(context, const OnboardingPage());
    }
  }

  Future<void> _logout(BuildContext context) {
    final l10n = context.strings;
    return showChoiceActionSheet(
      context,
      title: l10n.logout,
      body: l10n.areYouSureYouWantToLogout,
      firstButtonLabel: l10n.yesLogout,
      secondButtonLabel: l10n.cancel,
      isCritical: true,
      firstButtonOnTap: () => UserService.instance.logout(context),
    );
  }
}
