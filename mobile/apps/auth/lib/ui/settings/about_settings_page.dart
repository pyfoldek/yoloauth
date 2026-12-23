import 'package:ente_auth/ui/settings/components/auth_settings_page_scaffold.dart';
import 'package:ente_auth/utils/email_util.dart';
import 'package:ente_auth/utils/platform_util.dart';
import 'package:ente_auth/yolo/ui/yolo_logo.dart';
import 'package:ente_auth/yolo/yolo_build.dart';
import 'package:ente_auth/yolo/yolo_strings.dart';
import 'package:ente_components/ente_components.dart';
import 'package:ente_strings/ente_strings.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class AboutSettingsPage extends StatelessWidget {
  const AboutSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.strings;
    return AuthSettingsPageScaffold(
      title: l10n.about,
      children: [
        SettingsItem(
          title: 'YoloAuth $yoloVersion',
          subtitle: yolo(
            context,
            'Неофициальный форк Ente Auth $upstreamVersion. '
                'Ente его не выпускает и не поддерживает.',
            'Unofficial fork of Ente Auth $upstreamVersion, '
                'not made or supported by Ente.',
          ),
          subtitleMaxLines: 4,
          icon: HugeIcons.strokeRoundedInformationCircle,
          showChevron: false,
        ),
        const SizedBox(height: Spacing.sm),
        SettingsItem(
          title: yolo(context, 'Исходный код Ente', 'Ente source code'),
          subtitle: 'AGPL-3.0',
          icon: HugeIcons.strokeRoundedSourceCode,
          onTap: () =>
              PlatformUtil.openUrlInBrowser('https://github.com/ente/ente'),
        ),
        const SizedBox(height: Spacing.sm),
        SettingsItem(
          title: l10n.faq,
          subtitle: 'ente.com',
          icon: HugeIcons.strokeRoundedHelpCircle,
          onTap: () =>
              PlatformUtil.openUrlInBrowser('https://ente.com/help/auth/faq'),
        ),
        const SizedBox(height: Spacing.sm),
        SettingsItem(
          title: yolo(context, 'Лицензии', 'Licences'),
          icon: HugeIcons.strokeRoundedFile01,
          onTap: () => showLicensePage(
            context: context,
            applicationName: 'YoloAuth',
            applicationVersion: yoloVersion,
            applicationIcon: const Padding(
              padding: EdgeInsets.all(16),
              child: YoloLogo(size: 72),
            ),
          ),
        ),
        const SizedBox(height: Spacing.sm),
        SettingsItem(
          title: l10n.exportLogs,
          subtitle: yolo(
            context,
            'Журнал хранится только на телефоне',
            'The log stays on the phone',
          ),
          icon: HugeIcons.strokeRoundedBug01,
          showOnlyLoadingState: true,
          onTap: () async {
            final zipFilePath = await getZippedLogsFile(context);
            if (context.mounted) await exportLogs(context, zipFilePath);
          },
        ),
      ],
    );
  }
}
