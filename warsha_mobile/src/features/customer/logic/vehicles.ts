/**
 * Vehicle rules ported from add_edit_vehicle_screen.dart, plate_format.dart and
 * egyptian_plate_widget.dart.
 */
import type { VehicleDto } from '@warsha/api';
import i18n from '@/i18n';
import { latinDigits, localizeDigits } from '@/lib/locale';

export const PLATE_TYPES = ['PRIVATE', 'TAXI', 'COMMERCIAL', 'BUS', 'TOURIST', 'DIPLOMATIC', 'CUSTOMS', 'POLICE'] as const;
export type PlateType = (typeof PLATE_TYPES)[number];

/** i18n keys for each plate type. */
export const PLATE_TYPE_LABEL_KEY: Record<PlateType, string> = {
  PRIVATE: 'plateTypePrivate',
  TAXI: 'plateTypeTaxi',
  COMMERCIAL: 'plateTypeCommercial',
  BUS: 'plateTypeBus',
  TOURIST: 'plateTypeTourist',
  DIPLOMATIC: 'plateTypeDiplomatic',
  CUSTOMS: 'plateTypeCustoms',
  POLICE: 'plateTypePolice',
};

/** Band colour per plate type (the real plates' colours). */
export const PLATE_BAND_COLOR: Record<PlateType, string> = {
  PRIVATE: '#6DB8FF',
  TAXI: '#FF9933',
  COMMERCIAL: '#CC3333',
  BUS: '#A6A6A6',
  TOURIST: '#E0CC99',
  DIPLOMATIC: '#008040',
  CUSTOMS: '#FFDD33',
  POLICE: '#003399',
};

/** Keeps only Arabic letters (U+0621–U+064A) and spaces. */
export const sanitizePlateLetters = (v: string) => v.replace(/[^\sء-ي]/g, '');
/** Keeps only Western/Eastern Arabic digits and spaces. */
export const sanitizePlateDigits = (v: string) => v.replace(/[^\s\d٠-٩]/g, '');

export type PlateError =
  | 'plateLetterRequired'
  | 'plateNumberRequired'
  | 'plateTooManyLetters'
  | 'plateTooManyDigits'
  | 'plateDigitsOnly';

/** Returns an i18n key for the first problem, or null. A blank plate is valid (it's optional). */
export function validatePlate(letters: string, numbers: string): PlateError | null {
  const l = letters.replace(/\s/g, '');
  const n = numbers.replace(/\s/g, '');
  if (!l && !n) return null;
  if (!l) return 'plateLetterRequired';
  if (!n) return 'plateNumberRequired';
  if (l.length > 3) return 'plateTooManyLetters';
  if (n.length > 4) return 'plateTooManyDigits';
  if (!/^[\d٠-٩]+$/.test(n)) return 'plateDigitsOnly';
  return null;
}

/** The API's plate string ("letters digits"), or null when no plate was entered. */
export function buildPlateNumber(letters: string, numbers: string): string | null {
  const l = letters.replace(/\s/g, '');
  const n = numbers.replace(/\s/g, '');
  return l || n ? `${l} ${n}`.trim() : null;
}

/** Splits a stored plate back into letters and digits. */
export function splitPlateNumber(raw: string | null | undefined): { letters: string; numbers: string } {
  const parts = (raw ?? '').trim().split(/\s+/).filter(Boolean);
  if (parts.length < 2) return { letters: parts[0] ?? '', numbers: '' };
  return { letters: parts.slice(0, -1).join(''), numbers: parts[parts.length - 1]! };
}

/** "أبج 1234" -> "أ ب ج  1234", so it reads like a physical plate. */
export function formatPlateNumber(raw: string | null | undefined): string {
  const trimmed = (raw ?? '').trim();
  if (!trimmed) return '';
  const parts = trimmed.split(/\s+/);
  if (parts.length < 2) return trimmed;
  const numbers = parts[parts.length - 1]!;
  const letters = Array.from(parts.slice(0, -1).join('')).join(' ');
  return `${letters}  ${numbers}`;
}

/** Mileage input: digits only, shown with thousands separators. */
export function formatMileageInput(v: string): string {
  const digits = latinDigits(v).replace(/\D/g, '');
  return digits ? Number(digits).toLocaleString('en-US') : '';
}

export function parseMileage(v: string): number | null {
  const digits = latinDigits(v).replace(/\D/g, '');
  return digits ? Number(digits) : null;
}

/** Model years offered by the picker: next year down to 1970. */
export function modelYears(now = new Date()): number[] {
  const top = now.getFullYear() + 1;
  return Array.from({ length: top - 1970 + 1 }, (_, i) => top - i);
}

/** "Toyota Corolla" in the app language (Arabic names when present). */
export function vehicleDisplayName(v: Pick<VehicleDto, 'brandName' | 'brandNameAr' | 'modelName' | 'modelNameAr'>, lang = i18n.language): string {
  const ar = lang === 'ar';
  const brand = (ar && v.brandNameAr) || v.brandName || '';
  const model = (ar && v.modelNameAr) || v.modelName || '';
  return `${brand} ${model}`.trim();
}

export function vehicleTitleWithYear(v: VehicleDto, lang = i18n.language): string {
  return v.year ? `${vehicleDisplayName(v, lang)} (${localizeDigits(v.year, lang)})` : vehicleDisplayName(v, lang);
}

/** Text shared from the vehicle screens (share_helper.dart). */
export function vehicleShareText(intro: string, title: string, plate: string | null): string {
  return `${intro}\n${title}${plate ? `\n${plate}` : ''}\nhttps://warshaeg.app`;
}
