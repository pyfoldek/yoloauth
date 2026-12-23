import 'package:ente_auth/ui/settings/data/import_page.dart';
import 'package:ente_auth/yolo/ui/yolo_logo.dart';
import 'package:ente_components/ente_components.dart';
import 'package:ente_pure_utils/ente_pure_utils.dart';
import 'package:ente_strings/ente_strings.dart';
import 'package:flutter/material.dart';

class HomeEmptyStateWidget extends StatelessWidget {
  final VoidCallback? onScanTap;
  final VoidCallback? onImportImageTap;
  final VoidCallback? onManuallySetupTap;

  const HomeEmptyStateWidget({
    super.key,
    required this.onScanTap,
    required this.onImportImageTap,
    required this.onManuallySetupTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.strings;
    final colors = context.componentColors;
    final isMobile = PlatformDetector.isMobile();
    return Semantics(
      container: true,
      identifier: 'auth_empty_state',
      child: Center(
        child: SingleChildScrollView(
          // Leaves room for the floating navigation bar.
          padding: EdgeInsets.fromLTRB(
            Spacing.xl,
            Spacing.lg,
            Spacing.xl,
            108 + MediaQuery.paddingOf(context).bottom,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: YoloLogo(size: 128)),
                const SizedBox(height: Spacing.xxl),
                Text(
                  l10n.setupFirstAccount,
                  textAlign: TextAlign.center,
                  style: TextStyles.h1.copyWith(color: colors.textBase),
                ),
                const SizedBox(height: Spacing.xxl),
                if (isMobile)
                  Semantics(
                    button: true,
                    identifier: 'auth_empty_scan',
                    child: ButtonComponent(
                      label: l10n.scanAQrCode,
                      onTap: onScanTap,
                    ),
                  )
                else
                  Semantics(
                    button: true,
                    identifier: 'auth_empty_gallery',
                    child: ButtonComponent(
                      label: l10n.importFromGallery,
                      onTap: onImportImageTap,
                    ),
                  ),
                const SizedBox(height: Spacing.md),
                Semantics(
                  button: true,
                  identifier: 'auth_empty_manual_setup',
                  child: ButtonComponent(
                    label: l10n.importEnterSetupKey,
                    variant: ButtonComponentVariant.secondary,
                    onTap: onManuallySetupTap,
                  ),
                ),
                const SizedBox(height: Spacing.md),
                ButtonComponent(
                  label: l10n.importCodes,
                  variant: ButtonComponentVariant.link,
                  onTap: () => routeToPage(context, const ImportCodePage()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
