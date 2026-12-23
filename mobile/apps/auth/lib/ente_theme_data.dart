import 'package:ente_auth/theme/ente_theme.dart';
import 'package:ente_components/theme/colors.dart' show ComponentApp;
import 'package:ente_components/theme/text_styles.dart' as component;
import 'package:ente_components/theme/theme.dart'
    show ComponentColorTokens, ComponentTheme;
import 'package:ente_components/theme/yolo_style.dart';
import 'package:ente_ui/theme/colors.dart' as ui;
import 'package:flutter/material.dart';

ThemeData get lightThemeData => _themeFor(Brightness.light);

ThemeData get darkThemeData => _themeFor(Brightness.dark);

final Map<Brightness, ThemeData> _themes = {};
int _themesRevision = -1;

ThemeData _themeFor(Brightness brightness) {
  final style = YoloStyle.instance;
  if (_themesRevision != style.revision) {
    _themes.clear();
    _themesRevision = style.revision;
  }
  return _themes[brightness] ??= _buildTheme(style, brightness);
}

ThemeData _buildTheme(YoloStyle style, Brightness brightness) {
  final s = style.scheme(brightness);
  final rounded = RoundedRectangleBorder(borderRadius: YoloStyle.radius(28));
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    brightness: brightness,
    colorScheme: s,
    scaffoldBackgroundColor: s.surface,
    canvasColor: s.surface,
    cardColor: s.surfaceContainer,
    hintColor: s.onSurfaceVariant,
    primaryColor: s.primary,
    primaryColorLight: s.onSurfaceVariant,
    iconTheme: IconThemeData(color: s.onSurface),
    primaryIconTheme: IconThemeData(color: s.primary),
    textTheme: _buildTextTheme(s.onSurface),
    popupMenuTheme: PopupMenuThemeData(
      color: s.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: YoloStyle.radius(22)),
      elevation: 3,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: s.surface,
      foregroundColor: s.onSurface,
      iconTheme: IconThemeData(color: s.onSurface),
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: s.surfaceContainer,
      elevation: 0,
      shape: rounded,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: s.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        fontFamily: 'Inter',
        color: s.onSurface,
        fontSize: 24,
        fontWeight: FontWeight.w600,
      ),
      contentTextStyle: TextStyle(
        fontFamily: 'Inter',
        color: s.onSurfaceVariant,
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(borderRadius: YoloStyle.radius(32)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: s.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(YoloStyle.corner(36)),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: YoloStyle.radius(20)),
    ),
    outlinedButtonTheme: buildOutlinedButtonThemeData(
      bgDisabled: s.surfaceContainerHighest,
      bgEnabled: s.primary,
      fgDisabled: s.outline,
      fgEnabled: s.onPrimary,
    ),
    elevatedButtonTheme: buildElevatedButtonThemeData(
      onPrimary: s.onPrimary,
      primary: s.primary,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: s.primary, width: 2),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
    ),
    extensions: [
      ComponentColorTokens(
        ComponentTheme.colorsForApp(ComponentApp.auth, brightness: brightness),
      ),
      ui.EnteColorScheme.fromScheme(s),
    ],
  );
}

TextTheme _buildTextTheme(Color textColor) {
  return const TextTheme().copyWith(
    headlineMedium: TextStyle(
      color: textColor,
      fontSize: 32,
      fontWeight: FontWeight.w600,
      fontFamily: 'Inter',
    ),
    headlineSmall: TextStyle(
      color: textColor,
      fontSize: 24,
      fontWeight: FontWeight.w600,
      fontFamily: 'Inter',
    ),
    titleLarge: component.TextStyles.h2.copyWith(color: textColor),
    titleMedium: component.TextStyles.large.copyWith(color: textColor),
    titleSmall: component.TextStyles.body.copyWith(color: textColor),
    bodyLarge: component.TextStyles.large.copyWith(color: textColor),
    bodyMedium: component.TextStyles.body.copyWith(color: textColor),
    bodySmall: component.TextStyles.body.copyWith(
      color: textColor.withValues(alpha: 0.6),
    ),
    labelSmall: component.TextStyles.bodyLink.copyWith(color: textColor),
  );
}

extension CustomColorScheme on ColorScheme {
  Color get defaultBackgroundColor => surface;

  Color get inverseBackgroundColor => inverseSurface;

  Color get fabForegroundColor => onPrimary;

  Color get fabBackgroundColor => primary;

  Color get defaultTextColor => onSurface;

  Color get inverseTextColor => onInverseSurface;

  Color get boxSelectColor => primaryContainer;

  Color get boxUnSelectColor => surfaceContainer;

  Color get alternativeColor => primary;

  Color get dynamicFABBackgroundColor => primary;

  Color get dynamicFABTextColor => onPrimary;

  Color get recoveryKeyBoxColor => primaryContainer;

  Color get frostyBlurBackdropFilterColor => surface.withValues(alpha: 0.5);

  Color get iconColor => onSurface;

  Color get bgColorForQuestions => surfaceContainer;

  Color get greenText => primary;

  Color get cupertinoPickerTopColor => surfaceContainerHigh;

  Color get stepProgressUnselectedColor => outlineVariant;

  Color get gNavBackgroundColor => surfaceContainerHigh;

  Color get gNavBarActiveColor => primaryContainer;

  Color get gNavIconColor => onSurfaceVariant;

  Color get gNavActiveIconColor => onPrimaryContainer;

  Color get galleryThumbBackgroundColor => surfaceContainerHigh;

  Color get galleryThumbDrawColor => onSurfaceVariant;

  Color get backupEnabledBgColor => surfaceContainer;

  Color get dotsIndicatorActiveColor => primary;

  Color get dotsIndicatorInactiveColor => outlineVariant;

  Color get toastTextColor => onInverseSurface;

  Color get toastBackgroundColor => inverseSurface;

  Color get subTextColor => onSurfaceVariant;

  Color get themeSwitchInactiveIconColor => outline;

  Color get searchResultsColor => surfaceContainer;

  Color get mutedTextColor => onSurfaceVariant;

  Color get searchResultsBackgroundColor => scrim.withValues(alpha: 0.5);

  Color get codeCardBackgroundColor => surfaceContainer;

  Color get primaryColor => primary;

  ButtonStyle? get optionalActionButtonStyle => buildElevatedButtonThemeData(
    onPrimary: onSecondaryContainer,
    primary: secondaryContainer,
    elevation: 0,
  ).style;

  EnteTheme get enteTheme =>
      brightness == Brightness.light ? lightTheme : darkTheme;

  EnteTheme get inverseEnteTheme =>
      brightness == Brightness.light ? darkTheme : lightTheme;
}

OutlinedButtonThemeData buildOutlinedButtonThemeData({
  required Color bgDisabled,
  required Color bgEnabled,
  required Color fgDisabled,
  required Color fgEnabled,
}) {
  return OutlinedButtonThemeData(
    style:
        OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: YoloStyle.radius(28)),
          alignment: Alignment.center,
          padding: const EdgeInsets.fromLTRB(50, 16, 50, 16),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: 'Inter-SemiBold',
            fontSize: 18,
          ),
        ).copyWith(
          backgroundColor: WidgetStateProperty.resolveWith<Color>((
            Set<WidgetState> states,
          ) {
            if (states.contains(WidgetState.disabled)) {
              return bgDisabled;
            }
            return bgEnabled;
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color>((
            Set<WidgetState> states,
          ) {
            if (states.contains(WidgetState.disabled)) {
              return fgDisabled;
            }
            return fgEnabled;
          }),
          alignment: Alignment.center,
        ),
  );
}

ElevatedButtonThemeData buildElevatedButtonThemeData({
  required Color onPrimary,
  required Color primary,
  double elevation = 2,
}) {
  return ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      foregroundColor: onPrimary,
      backgroundColor: primary,
      elevation: elevation,
      alignment: Alignment.center,
      textStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        fontFamily: 'Inter-SemiBold',
        fontSize: 18,
      ),
      padding: const EdgeInsets.symmetric(vertical: 18),
      shape: RoundedRectangleBorder(borderRadius: YoloStyle.radius(28)),
    ),
  );
}
