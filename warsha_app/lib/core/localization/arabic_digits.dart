import 'package:flutter/widgets.dart';

const List<String> _easternArabicDigits = [
  '٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩',
];

/// Renders [year] in Eastern Arabic-Indic numerals when the app is in
/// Arabic, plain Western digits otherwise. Scoped to the vehicle year only
/// — other numbers in the app (prices, dates, counts) intentionally stay
/// Western, matching existing behavior.
String localizeYear(BuildContext context, int year) {
  final text = '$year';
  if (Localizations.localeOf(context).languageCode != 'ar') return text;
  return text.split('').map((char) {
    final digit = int.tryParse(char);
    return digit == null ? char : _easternArabicDigits[digit];
  }).join();
}
