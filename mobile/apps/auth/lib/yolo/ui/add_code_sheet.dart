import 'package:ente_components/ente_components.dart';
import 'package:ente_pure_utils/ente_pure_utils.dart';
import 'package:ente_strings/ente_strings.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

enum AddCodeAction { scan, manual, image }

Future<AddCodeAction?> showAddCodeSheet(BuildContext context) {
  return showBottomSheetComponent<AddCodeAction>(
    context: context,
    builder: (sheetContext) {
      final l10n = sheetContext.strings;
      SettingsItem item(
        AddCodeAction action,
        String title,
        List<List<dynamic>> icon,
      ) => SettingsItem(
        title: title,
        icon: icon,
        onTap: () => Navigator.of(sheetContext).pop(action),
      );
      return BottomSheetComponent(
        title: l10n.addCode,
        closeTooltip: l10n.close,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: Spacing.sm,
          children: [
            if (PlatformDetector.isMobile())
              item(
                AddCodeAction.scan,
                l10n.scanAQrCode,
                HugeIcons.strokeRoundedQrCode,
              ),
            item(
              AddCodeAction.manual,
              l10n.enterDetailsManually,
              HugeIcons.strokeRoundedEdit03,
            ),
            item(
              AddCodeAction.image,
              l10n.importFromGallery,
              HugeIcons.strokeRoundedAlbum02,
            ),
          ],
        ),
      );
    },
  );
}
