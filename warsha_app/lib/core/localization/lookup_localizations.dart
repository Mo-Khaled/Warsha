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

// Legacy fallback for color rows from before the API started returning an
// Arabic name directly (see localizeColor) — kept in case any such rows
// still exist without a backfilled NameAr.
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
  'beige': 'بيج',
  'bronze': 'برونزي',
  'champagne': 'شامبانيا',
  'cyan': 'سماوي',
  'dark blue': 'أزرق داكن',
  'dark green': 'أخضر داكن',
  'dark grey': 'رمادي داكن',
  'dark red': 'أحمر داكن',
  'eggplant': 'باذنجاني',
  'mocha': 'موكا',
  'olive': 'زيتوني',
  'petroleum': 'بترولي',
  'purple': 'بنفسجي',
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

// Subscription paywall feature bullets, built server-side in
// Warsha.API.Application/DTOs/Subscription/SubscriptionMappings.cs's
// BuildFeatureList() from a plan's boolean capability flags, as plain
// English with no Arabic variant. Only the Premium-plan phrasing is covered
// — the numeric free-tier templates ("5 AI messages/day") aren't reachable
// from any screen that renders `.features` today.
const Map<String, String> _planFeatureAr = {
  'unlimited ai chat': 'محادثة ذكاء اصطناعي غير محدودة',
  'photo uploads': 'رفع الصور',
  'unlimited vehicles': 'سيارات غير محدودة',
  'unlimited active bookings': 'حجوزات نشطة غير محدودة',
  'priority search listing': 'ظهور مميز في نتائج البحث',
  'advanced analytics': 'تحليلات متقدمة',
  'featured badge': 'شارة مميزة',
  'vehicle history export (csv/pdf)': 'تصدير سجل السيارة (CSV/PDF)',
  'business data export (csv/pdf)': 'تصدير بيانات النشاط (CSV/PDF)',
};

// The two Premium subscription plans' Description strings, seeded in
// Warsha.API.Infrastructure/Data/Seed/SeedData.cs.
const Map<String, String> _planDescriptionAr = {
  'unlock unlimited vehicles, ai chat, photo uploads, and data export':
      'افتح سيارات غير محدودة، محادثة الذكاء الاصطناعي، رفع الصور، وتصدير البيانات',
  'priority listing, advanced analytics, unlimited bookings, featured badge, and data export':
      'ظهور مميز، تحليلات متقدمة، حجوزات غير محدودة، شارة مميزة، وتصدير البيانات',
};

// Subscription tier, from Warsha.API.Domain.Enums.SubscriptionTier ("FREE"/
// "PREMIUM"), returned raw by the API with no localized variant.
const Map<String, String> _subscriptionTierAr = {
  'free': 'مجانية',
  'premium': 'مميزة',
};

/// Returns the Arabic rendering of [englishName] when the active locale is
/// Arabic and the value is mapped; otherwise returns [englishName] unchanged.
String _localize(
  BuildContext context,
  String? englishName,
  Map<String, String> map,
) {
  if (englishName == null || englishName.isEmpty) return englishName ?? '';
  if (Localizations.localeOf(context).languageCode != 'ar') return englishName;
  return map[englishName.toLowerCase()] ?? englishName;
}

String localizeServiceCategory(BuildContext context, String? name) =>
    _localize(context, name, _serviceCategoryAr);

String localizeColor(BuildContext context, String? name, [String? nameAr]) {
  if (Localizations.localeOf(context).languageCode == 'ar' &&
      (nameAr?.isNotEmpty ?? false)) {
    return nameAr!;
  }
  return _localize(context, name, _colorAr);
}

String localizeTransmission(BuildContext context, String? name) =>
    _localize(context, name, _transmissionAr);

String localizeServiceName(BuildContext context, String? name) =>
    _localize(context, name, _serviceNameAr);

String localizePlanFeature(BuildContext context, String? text) =>
    _localize(context, text, _planFeatureAr);

String localizePlanDescription(BuildContext context, String? text) =>
    _localize(context, text, _planDescriptionAr);

String localizeTier(BuildContext context, String tier) =>
    _localize(context, tier, _subscriptionTierAr);
