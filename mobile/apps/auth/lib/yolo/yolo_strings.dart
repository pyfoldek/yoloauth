import 'package:flutter/widgets.dart';

/// Picks the Russian or English text for screens that exist only in YoloAuth.
String yolo(BuildContext context, String ru, String en) =>
    Localizations.localeOf(context).languageCode == 'ru' ? ru : en;

/// "3 кода" / "3 codes".
String yoloCodes(BuildContext context, int count) {
  final last = count % 10;
  final teen = count % 100 >= 11 && count % 100 <= 14;
  final ru = !teen && last == 1
      ? 'код'
      : !teen && last >= 2 && last <= 4
      ? 'кода'
      : 'кодов';
  return yolo(context, '$count $ru', count == 1 ? '1 code' : '$count codes');
}
