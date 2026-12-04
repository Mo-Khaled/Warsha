/** Small helpers shared by the customer screens. */
import { Alert } from 'react-native';
import type { TFunction } from 'i18next';
import type { BookingDto } from '@warsha/api';
import i18n from '@/i18n';
import { localizeDigits } from '@/lib/locale';

/** Native confirm dialog (ConfirmDialog.show). */
export function confirm(opts: { title: string; message: string; confirmText: string; cancelText: string; destructive?: boolean; onConfirm: () => void }) {
  Alert.alert(opts.title, opts.message, [
    { text: opts.cancelText, style: 'cancel' },
    { text: opts.confirmText, style: opts.destructive ? 'destructive' : 'default', onPress: opts.onConfirm },
  ]);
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

/** Relative time ("5 minutes ago") for notifications, via Intl. */
export function timeAgo(iso: string | null | undefined, lang = i18n.language, now = Date.now()): string {
  if (!iso) return '';
  const then = new Date(iso).getTime();
  if (Number.isNaN(then)) return '';
  const rtf = new Intl.RelativeTimeFormat(lang, { numeric: 'auto' });
  const sec = Math.round((then - now) / 1000);
  const abs = Math.abs(sec);
  if (abs < 60) return rtf.format(sec, 'second');
  if (abs < 3600) return rtf.format(Math.round(sec / 60), 'minute');
  if (abs < 86400) return rtf.format(Math.round(sec / 3600), 'hour');
  if (abs < 2592000) return rtf.format(Math.round(sec / 86400), 'day');
  return formatDate(iso, lang);
}

export const localYear = (year: number | undefined) => (year ? localizeDigits(year) : '');
