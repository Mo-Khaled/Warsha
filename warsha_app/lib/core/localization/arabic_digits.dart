import 'package:flutter/widgets.dart';

const List<String> _easternArabicDigits = [
  '٠',
  '١',
  '٢',
  '٣',
  '٤',
  '٥',
  '٦',
  '٧',
  '٨',
  '٩',
];

/// Converts Western digits in [text] to Eastern Arabic-Indic numerals when
/// the selected app locale is Arabic.
String localizeDigits(BuildContext context, String text) {
  if (Localizations.localeOf(context).languageCode != 'ar') return text;
  return text.split('').map((char) {
    final digit = int.tryParse(char);
    return digit == null ? char : _easternArabicDigits[digit];
  }).join();
}

String localizeYear(BuildContext context, int year) =>
    localizeDigits(context, '$year');
