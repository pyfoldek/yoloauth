import 'package:ente_components/theme/yolo_style.dart';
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

  static const _wideDisplay2 = TextStyle(
    fontFamily: 'Unbounded',
    package: fontPackage,
    fontSize: 25,
    height: 36 / 25,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );

  static const plainDisplay2 = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 30,
    height: 36 / 30,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );

  static TextStyle get display2 =>
      YoloStyle.instance.material ? plainDisplay2 : _wideDisplay2;

  static const _wideH1 = TextStyle(
    fontFamily: 'Unbounded',
    package: fontPackage,
    fontSize: 21,
    height: 30 / 24,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );

  static const plainH1 = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 24,
    height: 30 / 24,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );

  static TextStyle get h1 =>
      YoloStyle.instance.material ? plainH1 : _wideH1;

  static const _wideH1Bold = TextStyle(
    fontFamily: 'Unbounded',
    package: fontPackage,
    fontSize: 21,
    height: 30 / 24,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static const plainH1Bold = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 24,
    height: 30 / 24,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static TextStyle get h1Bold =>
      YoloStyle.instance.material ? plainH1Bold : _wideH1Bold;

  static const _wideH2 = TextStyle(
    fontFamily: 'Unbounded',
    package: fontPackage,
    fontSize: 17,
    height: 26 / 20,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static const plainH2 = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 20,
    height: 26 / 20,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static TextStyle get h2 =>
      YoloStyle.instance.material ? plainH2 : _wideH2;

  static const large = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static const _wideDisplay3 = TextStyle(
    fontFamily: 'Unbounded',
    package: fontPackage,
    fontSize: 18,
    height: 28 / 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static const plainDisplay3 = TextStyle(
    fontFamily: outfitFontFamily,
    package: fontPackage,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static TextStyle get display3 =>
      YoloStyle.instance.material ? plainDisplay3 : _wideDisplay3;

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
