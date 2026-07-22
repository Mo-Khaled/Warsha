import 'package:flutter/widgets.dart';

/// Returns [nameAr] when the app is in Arabic and it's been set; otherwise
/// [fullName]. A person's name can't be reliably auto-translated, so this
/// only ever shows what the user typed themselves.
String displayName(BuildContext context, String fullName, String? nameAr) {
  if (Localizations.localeOf(context).languageCode == 'ar' &&
      (nameAr?.isNotEmpty ?? false)) {
    return nameAr!;
  }
  return fullName;
}
