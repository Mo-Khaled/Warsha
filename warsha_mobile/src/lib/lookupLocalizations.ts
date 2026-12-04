/**
 * Port of warsha_app/lib/core/localization/lookup_localizations.dart.
 * The backend sends these fixed vocabularies in English only; Arabic comes from
 * these maps, and anything unmapped falls back to the English text.
 * Generated from the Dart file; keep the maps in sync with the backend seed data.
 */
import i18n from '@/i18n';

const transmissionAr: Record<string, string> = {
  'automatic': 'أوتوماتيك',
  'manual': 'مانيوال',
};

const colorAr: Record<string, string> = {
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

const serviceCategoryAr: Record<string, string> = {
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

const serviceNameAr: Record<string, string> = {
  'oil change': 'تغيير الزيت',
  'oil filter replacement': 'تغيير فلتر الزيت',
  'air filter replacement': 'تغيير فلتر الهواء',
  'cabin filter replacement': 'تغيير فلتر المقصورة',
  'coolant replacement': 'تغيير سائل التبريد',
  'tire replacement': 'تغيير الإطارات',
  'wheel alignment': 'ضبط زوايا العجلات',
  'wheel balancing': 'ترصيص العجلات',
  'tire rotation': 'تدوير الإطارات',
  'brake inspection': 'فحص الفرامل',
  'brake pad replacement': 'تغيير تيل الفرامل',
  'brake disc replacement': 'تغيير ديسك الفرامل',
  'brake fluid replacement': 'تغيير زيت الفرامل',
  'battery replacement': 'تغيير البطارية',
  'alternator inspection': 'فحص الدينامو',
  'starter inspection': 'فحص المارش',
  'engine diagnostics': 'تشخيص المحرك',
  'spark plug replacement': 'تغيير البواجي',
  'engine repair': 'إصلاح المحرك',
  'ac inspection': 'فحص التكييف',
  'ac repair': 'إصلاح التكييف',
  'ac gas refill': 'شحن غاز التكييف',
  'suspension inspection': 'فحص نظام التعليق',
  'shock absorber replacement': 'تغيير المساعدين',
  'general inspection': 'فحص عام',
  'pre-purchase inspection': 'فحص ما قبل الشراء',
  'other': 'أخرى',
};

const planFeatureAr: Record<string, string> = {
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

const planDescriptionAr: Record<string, string> = {
  'unlock unlimited vehicles, ai chat, photo uploads, and data export': 'افتح سيارات غير محدودة، محادثة الذكاء الاصطناعي، رفع الصور، وتصدير البيانات',
  'priority listing, advanced analytics, unlimited bookings, featured badge, and data export': 'ظهور مميز، تحليلات متقدمة، حجوزات غير محدودة، شارة مميزة، وتصدير البيانات',
};

const subscriptionTierAr: Record<string, string> = {
  'free': 'مجانية',
  'premium': 'مميزة',
};

function localize(name: string | null | undefined, map: Record<string, string>, lang = i18n.language): string {
  if (!name) return name ?? '';
  if (lang !== 'ar') return name;
  return map[name.toLowerCase()] ?? name;
}

export const localizeServiceCategory = (name?: string | null) => localize(name, serviceCategoryAr);
export const localizeTransmission = (name?: string | null) => localize(name, transmissionAr);
export const localizeServiceName = (name?: string | null) => localize(name, serviceNameAr);
export const localizePlanFeature = (text?: string | null) => localize(text, planFeatureAr);
export const localizePlanDescription = (text?: string | null) => localize(text, planDescriptionAr);
export const localizeTier = (tier: string) => localize(tier, subscriptionTierAr);

/** Prefers the API's own Arabic name when present. */
export function localizeColor(name?: string | null, nameAr?: string | null): string {
  if (i18n.language === 'ar' && nameAr) return nameAr;
  return localize(name, colorAr);
}
