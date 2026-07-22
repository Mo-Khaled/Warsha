import 'package:flutter/widgets.dart';

/// Translates the fixed backend lookup vocabularies (service categories,
/// vehicle colors, transmission types) into Arabic on the client.
///
/// These values arrive from the API as a single English `name` with no
/// localized variant, so they can't switch language through the ARB system.
/// The sets are small and stable (seeded in the backend's SeedData), so a
/// client-side map is enough. Any value not in the map — including a
/// brand-new lookup added later — falls back to its original English text
/// rather than showing blank, and English locale always shows the original.
const Map<String, String> _transmissionAr = {
  'automatic': 'أوتوماتيك',
  'manual': 'مانيوال',
};

const Map<String, String> _colorAr = {
  'white': 'أبيض',
  'black': 'أسود',
  'silver': 'فضي',
  'gray': 'رمادي',
  'blue': 'أزرق',
  'red': 'أحمر',
  'green': 'أخضر',
  'brown': 'بني',
  'gold': 'ذهبي',
  'orange': 'برتقالي',
  'yellow': 'أصفر',
  'other': 'أخرى',
};

const Map<String, String> _serviceCategoryAr = {
  'maintenance': 'صيانة',
  'tires': 'إطارات',
  'brakes': 'فرامل',
  'electrical': 'كهرباء',
  'engine': 'محرك',
  'ac': 'تكييف',
  'suspension': 'نظام التعليق',
  'inspection': 'فحص',
  'other': 'أخرى',
};

const Map<String, String> _serviceNameAr = {
  // Maintenance
  'oil change': 'تغيير الزيت',
  'oil filter replacement': 'تغيير فلتر الزيت',
  'air filter replacement': 'تغيير فلتر الهواء',
  'cabin filter replacement': 'تغيير فلتر المقصورة',
  'coolant replacement': 'تغيير سائل التبريد',
  // Tires
  'tire replacement': 'تغيير الإطارات',
  'wheel alignment': 'ضبط زوايا العجلات',
  'wheel balancing': 'ترصيص العجلات',
  'tire rotation': 'تدوير الإطارات',
  // Brakes
  'brake inspection': 'فحص الفرامل',
  'brake pad replacement': 'تغيير تيل الفرامل',
  'brake disc replacement': 'تغيير ديسك الفرامل',
  'brake fluid replacement': 'تغيير زيت الفرامل',
  // Electrical
  'battery replacement': 'تغيير البطارية',
  'alternator inspection': 'فحص الدينامو',
  'starter inspection': 'فحص المارش',
  // Engine
  'engine diagnostics': 'تشخيص المحرك',
  'spark plug replacement': 'تغيير البواجي',
  'engine repair': 'إصلاح المحرك',
  // AC
  'ac inspection': 'فحص التكييف',
  'ac repair': 'إصلاح التكييف',
  'ac gas refill': 'شحن غاز التكييف',
  // Suspension
  'suspension inspection': 'فحص نظام التعليق',
  'shock absorber replacement': 'تغيير المساعدين',
  // Inspection
  'general inspection': 'فحص عام',
  'pre-purchase inspection': 'فحص ما قبل الشراء',
  // Other
  'other': 'أخرى',
};

/// Returns the Arabic rendering of [englishName] when the active locale is
/// Arabic and the value is mapped; otherwise returns [englishName] unchanged.
String _localize(BuildContext context, String? englishName, Map<String, String> map) {
  if (englishName == null || englishName.isEmpty) return englishName ?? '';
  if (Localizations.localeOf(context).languageCode != 'ar') return englishName;
  return map[englishName.toLowerCase()] ?? englishName;
}

String localizeServiceCategory(BuildContext context, String? name) =>
    _localize(context, name, _serviceCategoryAr);

String localizeColor(BuildContext context, String? name) =>
    _localize(context, name, _colorAr);

String localizeTransmission(BuildContext context, String? name) =>
    _localize(context, name, _transmissionAr);

String localizeServiceName(BuildContext context, String? name) =>
    _localize(context, name, _serviceNameAr);
