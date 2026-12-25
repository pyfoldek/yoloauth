import 'package:flutter/material.dart';

// Figma: https://www.figma.com/design/BuBNPPytxlVnqfmCUW0mgz/Ente-Visual-Design?node-id=7672-54672&m=dev
class TextStyles {
  const TextStyles._();

  static const String fontFamily = 'Inter';
  static const String outfitFontFamily = 'Outfit';
  static const String fontPackage = 'ente_components';

  static const display1 = TextStyle(
    // Outfit has no Cyrillic, so large titles use Inter too.
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 36,
    height: 44 / 36,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );

  static const display2 = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 30,
    height: 36 / 30,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );

  static const h1 = TextStyle(
    fontFamily: 'Unbounded',
    package: fontPackage,
    fontSize: 21,
    height: 30 / 24,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );

  static const h1Bold = TextStyle(
    fontFamily: 'Unbounded',
    package: fontPackage,
    fontSize: 21,
    height: 30 / 24,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static const h2 = TextStyle(
    fontFamily: 'Unbounded',
    package: fontPackage,
    fontSize: 17,
    height: 26 / 20,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static const large = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static const display3 = TextStyle(
    fontFamily: outfitFontFamily,
    package: fontPackage,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static const bodyBold = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static const body = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
  );

  static const bodyLink = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    decoration: TextDecoration.underline,
  );

  static const mini = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 13.5,
    height: 18 / 13.5,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
  );

  static const tiny = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 11,
    height: 14 / 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
  );
}
