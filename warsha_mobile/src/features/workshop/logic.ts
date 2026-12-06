/**
 * Pure workshop-owner logic, ported from the Flutter owner screens
 * (working_hours_screen.dart, edit_workshop_screen.dart,
 * manage_branches_screen.dart, owner_dashboard_screen.dart) and the
 * subscription screens. No React here, so it is unit tested directly.
 */
import {
  ApiError,
  type SetWorkingHoursRequest,
  type WorkingHoursDto,
  type WorkshopBranchDto,
  type WorkshopDto,
  type WorkshopPhoneNumberRequest,
} from '@warsha/api';
import { latinDigits } from '@/lib/locale';

// ── Errors ───────────────────────────────────────────────────────────────

/** A 404 from /Workshop/my or the owner lists means "no workshop yet", not an error. */
export const isNotFound = (e: unknown) => e instanceof ApiError && (e.kind === 'notFound' || e.status === 404);

// ── Dashboard ────────────────────────────────────────────────────────────

export type ApprovalBanner = {
  tone: 'error' | 'warning';
  icon: 'cancel' | 'block' | 'edit-note' | 'warning-amber';
  /** i18n key used when the admin left no notes. */
  fallbackKey: string;
  action: 'none' | 'contactUs' | 'editAndResubmit';
};

/** The banner shown above the dashboard while the workshop isn't approved. */
export function approvalBanner(status: string | null | undefined): ApprovalBanner | null {
  switch ((status ?? '').toUpperCase()) {
    case 'APPROVED':
      return null;
    case 'REJECTED':
      return { tone: 'error', icon: 'cancel', fallbackKey: 'workshopRejectedMessage', action: 'contactUs' };
    case 'SUSPENDED':
      return { tone: 'error', icon: 'block', fallbackKey: 'workshopSuspendedMessage', action: 'contactUs' };
    case 'NEEDS_CHANGES':
      return { tone: 'warning', icon: 'edit-note', fallbackKey: 'workshopNeedsChangesMessage', action: 'editAndResubmit' };
    default:
      return { tone: 'warning', icon: 'warning-amber', fallbackKey: 'workshopPendingApprovalMessage', action: 'none' };
  }
}

/** Customers can't find a workshop without coordinates and a maps link. */
export const isMissingLocation = (w: Pick<WorkshopDto, 'latitude' | 'longitude' | 'mapsUrl'>) =>
  w.latitude == null || w.longitude == null || !w.mapsUrl?.trim();

// ── Working hours ────────────────────────────────────────────────────────

/** Flutter's day order: dayOfWeek 0 = Monday … 6 = Sunday. */
export const DAY_KEYS = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'] as const;

export interface DaySchedule {
  dayOfWeek: number;
  isClosed: boolean;
  openTime: string;
  closeTime: string;
}

const DEFAULT_OPEN = '09:00';
const DEFAULT_CLOSE = '18:00';

/** "09:00:00" → "09:00". */
const hhmm = (t: string | null | undefined, fallback: string) => (t ? t.slice(0, 5) : fallback);

/** A full week, filled in from whatever the server has. */
export function weekFromServer(hours: WorkingHoursDto[] | null | undefined): DaySchedule[] {
  const week = DAY_KEYS.map((_, i) => ({ dayOfWeek: i, isClosed: false, openTime: DEFAULT_OPEN, closeTime: DEFAULT_CLOSE }));
  for (const h of hours ?? []) {
    const i = h.dayOfWeek ?? -1;
    if (i < 0 || i > 6) continue;
    week[i] = { dayOfWeek: i, isClosed: !!h.isClosed, openTime: hhmm(h.openTime, DEFAULT_OPEN), closeTime: hhmm(h.closeTime, DEFAULT_CLOSE) };
  }
  return week;
}

/** "Copy Monday to all days": open days take Monday's hours; closed days stay closed. */
export function copyFirstDayToOpenDays(week: DaySchedule[]): DaySchedule[] {
  const [first] = week;
  if (!first) return week;
  return week.map((d, i) => (i === 0 || d.isClosed ? d : { ...d, openTime: first.openTime, closeTime: first.closeTime }));
}

export const toWorkingHoursRequest = (week: DaySchedule[]): SetWorkingHoursRequest[] =>
  week.map((d) => ({
    dayOfWeek: d.dayOfWeek,
    isClosed: d.isClosed,
    openTime: d.isClosed ? null : d.openTime,
    closeTime: d.isClosed ? null : d.closeTime,
  }));

/** Days whose closing time isn't after the opening time (Flutter didn't check). */
export const invalidDays = (week: DaySchedule[]) => week.filter((d) => !d.isClosed && d.closeTime <= d.openTime).map((d) => d.dayOfWeek);

export const timeToDate = (t: string) => {
  const [h = 0, m = 0] = t.split(':').map(Number);
  return new Date(2000, 0, 1, h, m);
};
export const dateToTime = (d: Date) => `${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`;

// ── Workshop form ────────────────────────────────────────────────────────

export const PHONE_TYPES = ['MOBILE', 'LANDLINE', 'HOTLINE'] as const;
export type PhoneType = (typeof PHONE_TYPES)[number];

export interface PhoneEntry {
  key: string;
  type: PhoneType;
  areaCode: string | null;
  number: string;
}

let phoneKey = 0;
export const newPhoneEntry = (type: PhoneType = 'MOBILE', number = ''): PhoneEntry => ({ key: `p${++phoneKey}`, type, areaCode: null, number });

/** Existing numbers come back whole; the area code is only a typing aid. */
export function phoneEntriesFrom(w: Pick<WorkshopDto, 'phoneNumbers'> | null | undefined): PhoneEntry[] {
  const list = (w?.phoneNumbers ?? []).filter((p) => p.number);
  if (!list.length) return [newPhoneEntry()];
  return list.map((p) => newPhoneEntry(PHONE_TYPES.includes(p.type as PhoneType) ? (p.type as PhoneType) : 'MOBILE', p.number ?? ''));
}

export const buildPhoneNumbers = (entries: PhoneEntry[]): WorkshopPhoneNumberRequest[] =>
  entries.map((e) => ({
    type: e.type,
    number: e.type === 'LANDLINE' && e.areaCode ? `${e.areaCode}${e.number.trim()}` : e.number.trim(),
  }));

export const optional = (s: string) => (s.trim() ? s.trim() : null);

type Service = { id?: string; categoryId?: string };

/** Service ids per category, for the category-level service picker. */
export function servicesByCategory(services: Service[]): Map<string, string[]> {
  const map = new Map<string, string[]>();
  for (const s of services) {
    if (!s.categoryId || !s.id) continue;
    map.set(s.categoryId, [...(map.get(s.categoryId) ?? []), s.id]);
  }
  return map;
}

/** A category counts as selected when every one of its services is. */
export const isCategorySelected = (ids: string[] | undefined, selected: Set<string>) => !!ids?.length && ids.every((id) => selected.has(id));

export function toggleCategory(ids: string[] | undefined, selected: Set<string>): Set<string> {
  const next = new Set(selected);
  if (isCategorySelected(ids, selected)) ids?.forEach((id) => next.delete(id));
  else ids?.forEach((id) => next.add(id));
  return next;
}

export type WorkshopFormError = 'selectAtLeastOneService' | 'selectAtLeastOneBrand' | null;

/** Checks that need more than a single field (Flutter's _onSave guards). */
export function validateWorkshopSelections(opts: { isCreate: boolean; serviceIds: Set<string>; brandIds: Set<string>; servesAllBrands: boolean }): WorkshopFormError {
  if (opts.isCreate && opts.serviceIds.size === 0) return 'selectAtLeastOneService';
  if (!opts.servesAllBrands && opts.brandIds.size === 0) return 'selectAtLeastOneBrand';
  return null;
}

// ── Branches ─────────────────────────────────────────────────────────────

/** The workshop's own address shown as the first, read-only "main branch". */
export function mainBranchOf(w: WorkshopDto): WorkshopBranchDto {
  return {
    id: w.id,
    name: w.name,
    city: w.city,
    street: w.street,
    postalCode: w.postalCode,
    landmark: w.landmark,
    mapsUrl: w.mapsUrl,
    latitude: w.latitude,
    longitude: w.longitude,
    phoneNumber: w.phoneNumbers?.[0]?.number ?? null,
    isActive: w.isActive,
  };
}

export function branchAddress(b: Pick<WorkshopBranchDto, 'street' | 'city'>): string | null {
  if (b.street && b.city) return `${b.street}, ${b.city}`;
  return b.street ?? b.city ?? null;
}

/**
 * The final price an owner types when completing a job: Arabic or Latin
 * digits, optional thousands separators and decimals. Null unless it's a
 * positive amount the API accepts (1 to 1,000,000 EGP).
 */
export function parsePrice(text: string): number | null {
  const s = latinDigits(text).replace(/[\s,،٬]/g, '').replace('٫', '.');
  if (!/^\d+(\.\d{1,2})?$/.test(s)) return null;
  const n = Number(s);
  return n >= 1 && n <= 1_000_000 ? n : null;
}
