import 'package:ente_components/theme/colors.dart';
import 'package:ente_components/theme/yolo_paints.dart';
import 'package:flutter/material.dart';

/// How far the generated palette strays from the seed colour.
enum YoloVariant {
  soft(DynamicSchemeVariant.tonalSpot),
  vivid(DynamicSchemeVariant.vibrant),
  playful(DynamicSchemeVariant.expressive),
  exact(DynamicSchemeVariant.fidelity),
  calm(DynamicSchemeVariant.neutral),
  mono(DynamicSchemeVariant.monochrome);

  const YoloVariant(this.scheme);

  final DynamicSchemeVariant scheme;
}

/// The one source of colours and shapes for the Yolo apps.
///
/// Every token set in the app is derived from [scheme], so a single seed
/// colour restyles all screens, including the ones inherited from upstream.
class YoloStyle extends ChangeNotifier {
  YoloStyle._();

  static final YoloStyle instance = YoloStyle._();

  static const Color defaultSeed = Color(0xFF6750A4);
  static const List<Color> presets = [
    Color(0xFF6750A4),
    Color(0xFF3B5BDB),
    Color(0xFF1C7ED6),
    Color(0xFF0B7285),
    Color(0xFF2B8A3E),
    Color(0xFF66A80F),
    Color(0xFFF08C00),
    Color(0xFFE8590C),
    Color(0xFFC92A2A),
    Color(0xFFD6336C),
    Color(0xFF9C36B5),
    Color(0xFF495057),
  ];

  static const double minCornerScale = 0.3;
  static const double maxCornerScale = 1.4;

  Color _seed = defaultSeed;
  YoloVariant _variant = YoloVariant.soft;
  bool _amoled = false;
  double _cornerScale = 1;
  int _density = 1;
  bool _material = false;

  final Map<Brightness, ColorScheme> _schemes = {};
  final Map<Brightness, ColorTokens> _tokens = {};

  /// Changes whenever derived colours must be rebuilt.
  int get revision => _revision;
  int _revision = 0;

  Color get seed => _seed;
  YoloVariant get variant => _variant;
  bool get amoled => _amoled;
  double get cornerScale => _cornerScale;

  /// The look before neobrutalism: no outlines and soft colours.
  bool get material => _material;

  /// 0 is compact, 1 is regular, 2 is spacious.
  int get density => _density;

  void update({
    Color? seed,
    YoloVariant? variant,
    bool? amoled,
    double? cornerScale,
    int? density,
    bool? material,
  }) {
    final nextCorner = (cornerScale ?? _cornerScale).clamp(
      minCornerScale,
      maxCornerScale,
    );
    final nextDensity = (density ?? _density).clamp(0, 2);
    if ((seed ?? _seed) == _seed &&
        (variant ?? _variant) == _variant &&
        (amoled ?? _amoled) == _amoled &&
        nextCorner == _cornerScale &&
        nextDensity == _density &&
        (material ?? _material) == _material) {
      return;
    }
    _seed = seed ?? _seed;
    _variant = variant ?? _variant;
    _amoled = amoled ?? _amoled;
    _cornerScale = nextCorner;
    _density = nextDensity;
    _material = material ?? _material;
    _schemes.clear();
    _tokens.clear();
    _revision++;
    notifyListeners();
  }

  static double corner(double base) => base * instance._cornerScale;

  static BorderRadius radius(double base) =>
      BorderRadius.circular(corner(base));

  /// Extra vertical room inside list rows.
  static double get rowPadding => 9.0 + instance._density * 4;

  /// A readable foreground for any accent, light or dark.
  static Color onColor(Color background) {
    return background.computeLuminance() > 0.36
        ? Color.lerp(background, Colors.black, 0.8)!
        : Colors.white;
  }

  ColorScheme scheme(Brightness brightness) {
    return _schemes[brightness] ??= _buildScheme(brightness);
  }

  ColorTokens tokens(Brightness brightness) {
    return _tokens[brightness] ??= _buildTokens(brightness);
  }

  ColorScheme _buildScheme(Brightness brightness) {
    final base = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
      dynamicSchemeVariant: _variant.scheme,
    );
    if (_material) return _buildMaterial(base);
    // The variant decides which accent the paints are made from.
    return YoloPaints.scheme(
      base,
      _variant == YoloVariant.soft ? _seed : base.primary,
      pureBlack: _amoled && brightness == Brightness.dark,
    );
  }

  ColorScheme _buildMaterial(ColorScheme base) {
    if (base.brightness == Brightness.light || !_amoled) return base;
    Color deepen(Color color, double amount) =>
        Color.lerp(color, Colors.black, amount)!;
    return base.copyWith(
      surface: Colors.black,
      surfaceDim: Colors.black,
      surfaceContainerLowest: Colors.black,
      surfaceContainerLow: deepen(base.surfaceContainerLow, 0.55),
      surfaceContainer: deepen(base.surfaceContainer, 0.45),
      surfaceContainerHigh: deepen(base.surfaceContainerHigh, 0.35),
      surfaceContainerHighest: deepen(base.surfaceContainerHighest, 0.25),
    );
  }

  /// The line around cards and buttons; Material has none.
  static BorderSide line(Brightness brightness) => instance._material
      ? BorderSide.none
      : BorderSide(color: YoloPaints.line(brightness), width: 2);

  ColorTokens _buildTokens(Brightness brightness) {
    final s = scheme(brightness);
    final dark = brightness == Brightness.dark;
    final original = dark ? colorTokensDark : colorTokensLight;
    // Pressed and hovered accents move towards the text colour.
    Color press(Color color, double amount) =>
        Color.lerp(color, s.onSurface, amount)!;

    return ColorTokens(
      primaryLight: s.primaryContainer,
      primaryLightHover: press(s.primaryContainer, 0.06),
      primaryLightPressed: press(s.primaryContainer, 0.12),
      primaryStroke: s.primary.withValues(alpha: 0.4),
      primary: s.primary,
      primaryDark: press(s.primary, 0.1),
      primaryDarker: press(s.primary, 0.18),
      greenLight: s.primaryContainer,
      greenLightHover: press(s.primaryContainer, 0.06),
      greenLightPressed: press(s.primaryContainer, 0.12),
      greenStroke: s.primary.withValues(alpha: 0.4),
      green: s.primary,
      greenDark: press(s.primary, 0.1),
      greenDarker: press(s.primary, 0.18),
      blueLight: original.blueLight,
      blueLightHover: original.blueLightHover,
      blueLightPressed: original.blueLightPressed,
      blueStroke: original.blueStroke,
      blue: original.blue,
      blueDark: original.blueDark,
      blueDarker: original.blueDarker,
      purpleLight: original.purpleLight,
      purpleLightHover: original.purpleLightHover,
      purpleLightPressed: original.purpleLightPressed,
      purpleStroke: original.purpleStroke,
      purple: original.purple,
      purpleDark: original.purpleDark,
      purpleDarker: original.purpleDarker,
      warningLight: s.errorContainer,
      warning: s.error,
      warningDark: press(s.error, 0.1),
      warningDarker: press(s.error, 0.18),
      cautionLight: s.tertiaryContainer,
      caution: original.caution,
      textLight: s.onSurfaceVariant,
      textBase: s.onSurface,
      textDark: s.onSurface,
      textDarker: s.onSurface,
      textLighter: s.outline,
      textLightest: s.outlineVariant,
      textReverse: s.onInverseSurface,
      iconColor: s.onSurface,
      backgroundBase: s.surface,
      fillLight: s.surfaceContainer,
      fillBase: s.inverseSurface,
      fillDark: s.surfaceContainerHigh,
      fillDarker: s.surfaceContainerHighest,
      fillDarkest: press(s.surfaceContainerHighest, 0.1),
      strokeDark: s.outlineVariant,
      strokeFaint: s.outlineVariant.withValues(alpha: 0.5),
      accentOrangeLight: original.accentOrangeLight,
      accentPinkLight: original.accentPinkLight,
      accentTealLight: original.accentTealLight,
      accentOrange: original.accentOrange,
      accentPink: original.accentPink,
      accentTeal: original.accentTeal,
      specialContentReverse: original.specialContentReverse,
      specialScrim: original.specialScrim,
      specialWhite: original.specialWhite,
      specialWhiteOverlay: original.specialWhiteOverlay,
    );
  }
}
