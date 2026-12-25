import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The flat paints of all Yolo apps, the same as Palette.kt of the native ones:
/// a bright wall, white cards inside a black line, one paint per icon.
class YoloPaints {
  const YoloPaints._();

  static const Color ink = Color(0xFF141414);

  /// The bottom bar is black on every wall, its chosen item is white.
  static const Color dock = Color(0xFF1C1C1C);

  static const List<int> _hues = [38, 72, 118, 148, 232, 295, 330];
  static const List<double> _tones = [74, 82, 88, 90, 80, 75, 82];
  static const List<double> _strength = [.18, .15, .17, .12, .13, .15, .15];

  static final List<Color> all = [
    for (int i = 0; i < _hues.length; i++)
      tone(_hues[i].toDouble(), _strength[i], _tones[i]),
  ];

  /// The paint of an icon or another small thing, always the same for a key.
  static Color of(int key) => all[(key * 31 + 3) % all.length];

  /// The line around everything.
  static Color line(Brightness brightness) =>
      brightness == Brightness.dark ? const Color(0xFFEDEDED) : ink;

  static double _decode(int v) {
    final double s = v / 255;
    return s <= .04045
        ? s / 12.92
        : math.pow((s + .055) / 1.055, 2.4).toDouble();
  }

  static int _encode(double v) {
    final double x = v.clamp(0.0, 1.0).toDouble();
    final double s = x <= .0031308
        ? 12.92 * x
        : 1.055 * math.pow(x, 1 / 2.4).toDouble() - .055;
    return (s * 255).round().clamp(0, 255).toInt();
  }

  static double _cbrt(double v) => math.pow(v, 1 / 3).toDouble();

  /// Hue in degrees and chroma of a colour in OKLCH.
  static (double, double) oklch(Color color) {
    // ignore: deprecated_member_use
    final int argb = color.value;
    final double r = _decode((argb >> 16) & 0xFF);
    final double g = _decode((argb >> 8) & 0xFF);
    final double b = _decode(argb & 0xFF);
    final double l = _cbrt(.4122214708 * r + .5363325363 * g + .0514459929 * b);
    final double m = _cbrt(.2119034982 * r + .6806995451 * g + .1073969566 * b);
    final double s = _cbrt(.0883024619 * r + .2817188376 * g + .6299787005 * b);
    final double x = 1.9779984951 * l - 2.4285922050 * m + .4505937099 * s;
    final double y = .0259040371 * l + .7827717662 * m - .8086757660 * s;
    return (
      (math.atan2(y, x) * 180 / math.pi + 360) % 360,
      math.sqrt(x * x + y * y),
    );
  }

  /// A colour of the given lightness; chroma is lowered until it fits sRGB.
  static Color tone(double hue, double chroma, double tone) {
    final double y =
        tone > 8 ? math.pow((tone + 16) / 116, 3).toDouble() : tone / 903.3;
    final double l = _cbrt(y);
    final double h = hue * math.pi / 180;
    double c = chroma;
    while (true) {
      final double a = c * math.cos(h);
      final double b = c * math.sin(h);
      final double x =
          math.pow(l + .3963377774 * a + .2158037573 * b, 3).toDouble();
      final double v =
          math.pow(l - .1055613458 * a - .0638541728 * b, 3).toDouble();
      final double z =
          math.pow(l - .0894841775 * a - 1.2914855480 * b, 3).toDouble();
      final List<double> rgb = [
        4.0767416621 * x - 3.3077115913 * v + .2309699292 * z,
        -1.2684380046 * x + 2.6097574011 * v - .3413193965 * z,
        -.0041960863 * x - .7034186147 * v + 1.7076147010 * z,
      ];
      if (c < .002 || rgb.every((q) => q >= -.0005 && q <= 1.0005)) {
        return Color.fromARGB(
          255,
          _encode(rgb[0]),
          _encode(rgb[1]),
          _encode(rgb[2]),
        );
      }
      c -= .002;
    }
  }

  static double _far(double a, double b) =>
      ((a - b + 540) % 360 - 180).abs().toDouble();

  /// Paints ordered by how much they differ from the wall.
  static List<Color> away(double hue) {
    final List<int> order = List.generate(all.length, (i) => i)
      ..sort((a, b) {
        final int far = _far(_hues[b].toDouble(), hue)
            .compareTo(_far(_hues[a].toDouble(), hue));
        return far != 0 ? far : a - b;
      });
    return [for (final int i in order) all[i]];
  }

  /// Fills [base] with paints made from [seed].
  static ColorScheme scheme(
    ColorScheme base,
    Color seed, {
    bool pureBlack = false,
  }) {
    final (double hue, double chroma) = oklch(seed);
    final bool grey = chroma < .02;
    Color main(double t) =>
        tone(hue, grey ? 0 : chroma.clamp(.13, .20).toDouble(), t);
    Color soft(double t) => tone(hue, grey ? 0 : .035, t);
    Color neutral(double t) => tone(hue, grey ? 0 : .008, t);
    final List<Color> paints = away(hue);
    final Color coral = tone(33, .17, 74);
    final bool dark = base.brightness == Brightness.dark;
    final Color wall = dark
        ? (pureBlack ? Colors.black : neutral(9))
        : grey
            ? const Color(0xFFF1ECE0)
            : tone(hue, hue >= 155 && hue <= 260 ? .10 : .15, 80);
    final List<double> d =
        pureBlack ? const [0, 8, 11, 16, 21] : const [6, 13, 16, 22, 27];
    return base.copyWith(
      primary: main(dark ? 80 : 33),
      onPrimary: dark ? ink : Colors.white,
      primaryContainer: paints[0],
      onPrimaryContainer: ink,
      secondary: dark ? paints[1] : soft(28),
      onSecondary: dark ? ink : Colors.white,
      secondaryContainer: paints[1],
      onSecondaryContainer: ink,
      tertiary: main(dark ? 80 : 33),
      onTertiary: dark ? ink : Colors.white,
      tertiaryContainer: paints[2],
      onTertiaryContainer: ink,
      error: tone(29, .17, dark ? 80 : 36),
      onError: dark ? ink : Colors.white,
      errorContainer: coral,
      onErrorContainer: ink,
      surface: wall,
      onSurface: dark ? neutral(96) : ink,
      onSurfaceVariant: soft(dark ? 80 : 28),
      surfaceTint: Colors.transparent,
      inverseSurface: dark ? neutral(96) : dock,
      onInverseSurface: dark ? ink : Colors.white,
      inversePrimary: paints[0],
      outline: soft(dark ? 64 : 40),
      outlineVariant: soft(dark ? 34 : 70),
      surfaceDim: dark ? neutral(6) : soft(86),
      surfaceBright: dark ? neutral(28) : Colors.white,
      surfaceContainerLowest: dark ? neutral(d[0]) : Colors.white,
      surfaceContainerLow: dark ? neutral(d[1]) : soft(95),
      surfaceContainer: neutral(dark ? d[2] : 99),
      surfaceContainerHigh: dark ? neutral(d[3]) : soft(95),
      surfaceContainerHighest: dark ? neutral(d[4]) : soft(90),
    );
  }
}
