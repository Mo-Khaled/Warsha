/** Small helpers shared by the customer screens. */
import type { TFunction } from 'i18next';
import type { BookingDto } from '@warsha/api';
import { confirmSheet } from '@/components/ui/Sheet';
import i18n from '@/i18n';
import { localizeDigits } from '@/lib/locale';

/** Confirmation bottom sheet (ConfirmDialog.show): the risky action first, red when destructive. */
export function confirm(opts: { title: string; message: string; confirmText: string; cancelText: string; destructive?: boolean; onConfirm: () => void }) {
  void confirmSheet({ title: opts.title, message: opts.message, confirmLabel: opts.confirmText, cancelLabel: opts.cancelText, destructive: opts.destructive }).then((ok) => {
    if (ok) opts.onConfirm();
  });
}

export function confirmCancelBooking(t: TFunction, onConfirm: () => void) {
  confirm({
    title: t('cancelBookingTitle'),
    message: t('cancelBookingWarning'),
    confirmText: t('cancel'),
    cancelText: t('keepLabel'),
    destructive: true,
    onConfirm,
  });
}

/** "2026-05-07" -> localized date, e.g. "Thu, May 7" / "الخميس ٧ مايو". */
export function formatDate(isoDate: string | null | undefined, lang = i18n.language): string {
  if (!isoDate) return '';
  const d = new Date(isoDate.length <= 10 ? `${isoDate}T00:00:00` : isoDate);
  if (Number.isNaN(d.getTime())) return isoDate;
  return d.toLocaleDateString(lang === 'ar' ? 'ar-EG' : 'en-GB', { weekday: 'short', day: 'numeric', month: 'short', year: 'numeric' });
}

/** Day and month only, for compact list rows: "3 Dec" / "٣ ديسمبر"; the year is added when it isn't this year. */
export function formatShortDate(iso: string | null | undefined, lang = i18n.language, now = new Date()): string {
  if (!iso) return '';
  const d = new Date(iso.length <= 10 ? `${iso}T00:00:00` : iso);
  if (Number.isNaN(d.getTime())) return iso;
  const year = d.getFullYear() !== now.getFullYear() ? { year: 'numeric' as const } : {};
  return d.toLocaleDateString(lang === 'ar' ? 'ar-EG' : 'en-GB', { day: 'numeric', month: 'long', ...year });
}

/** "14:30" or "14:30:00" -> "2:30 PM" / "٢:٣٠ م". */
export function formatTime(hhmm: string | null | undefined, lang = i18n.language): string {
  if (!hhmm) return '';
  const [h, m] = hhmm.split(':').map(Number);
  if (h == null || m == null || Number.isNaN(h) || Number.isNaN(m)) return hhmm;
  const d = new Date(2000, 0, 1, h, m);
  return d.toLocaleTimeString(lang === 'ar' ? 'ar-EG' : 'en-US', { hour: 'numeric', minute: '2-digit' });
}

export function formatBookingWhen(b: Pick<BookingDto, 'bookingDate' | 'bookingTime'>, t: TFunction): string {
  const date = formatDate(b.bookingDate);
  const time = formatTime(b.bookingTime);
  return date && time ? t('dateAtTime', { date, time }) : date || time;
}

/**
 * Relative time ("5 minutes ago") for notifications, via Intl when the engine
 * has RelativeTimeFormat (Hermes builds may not), else short translated
 * phrases. Older than 30 days, or in the future, shows the date.
 */
export function timeAgo(iso: string | null | undefined, lang = i18n.language, now = Date.now()): string {
  if (!iso) return '';
  const then = new Date(iso).getTime();
  if (Number.isNaN(then)) return '';
  const sec = Math.round((then - now) / 1000);
  const abs = Math.abs(sec);
  if (abs >= 2592000) return formatDate(iso, lang);
  const [value, unit] =
    abs < 60 ? [sec, 'second' as const] : abs < 3600 ? [Math.round(sec / 60), 'minute' as const] : abs < 86400 ? [Math.round(sec / 3600), 'hour' as const] : [Math.round(sec / 86400), 'day' as const];
  if (typeof Intl.RelativeTimeFormat === 'function') {
    return new Intl.RelativeTimeFormat(lang, { numeric: 'auto' }).format(value, unit);
  }
  if (sec > 0) return formatDate(iso, lang);
  const n = localizeDigits(Math.abs(value), lang);
  const t = i18n.getFixedT(lang);
  return unit === 'second' ? t('timeAgoNow') : unit === 'minute' ? t('timeAgoMinutes', { n }) : unit === 'hour' ? t('timeAgoHours', { n }) : t('timeAgoDays', { n });
}

export const localYear = (year: number | undefined) => (year ? localizeDigits(year) : '');
