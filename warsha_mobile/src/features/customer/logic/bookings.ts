/**
 * Booking, job, review and AI rules ported from my_bookings_screen.dart,
 * customer_dashboard_screen.dart, create_booking_screen.dart,
 * ValidateReviewUseCase and ai_chat_screen.dart.
 */
import { ApiErrorCode, isApiError, type BookingDto, type JobDto, type NotificationDto } from '@warsha/api';

/** Status filter chips on My Bookings (null = all). */
export const BOOKING_STATUS_FILTERS = [null, 'PENDING', 'CONFIRMED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED'] as const;

const CLOSED = new Set(['cancelled', 'canceled', 'completed', 'rejected']);

/** The soonest booking that isn't finished, for the Home card. */
export function upcomingBooking(bookings: BookingDto[], now = new Date()): BookingDto | null {
  const today = toApiDate(now);
  const when = (b: BookingDto) => `${b.bookingDate ?? ''} ${b.bookingTime ?? ''}`;
  const open = bookings
    // Still open, and today or later: a request whose day passed isn't "upcoming".
    .filter((b) => !CLOSED.has((b.status ?? '').toLowerCase()) && (b.bookingDate ?? '') >= today)
    .sort((a, b) => when(a).localeCompare(when(b)));
  return open[0] ?? null;
}

/** Only pending bookings can be cancelled by the customer. */
/**
 * A request can always be withdrawn; a confirmed booking only while its job
 * is still waiting (the car isn't in the workshop yet). Lists don't load the
 * job, so there only requests show a cancel action.
 */
export const canCancelBooking = (b: BookingDto, job?: Pick<JobDto, 'status'>) => {
  const status = (b.status ?? '').toUpperCase();
  if (status === 'PENDING') return true;
  return status === 'CONFIRMED' && (job?.status ?? '').toUpperCase() === 'WAITING';
};

/** Days after the booking date a confirmed booking can be reviewed even if the workshop never closed the job. Mirrors the server. */
export const REVIEW_GRACE_DAYS = 3;

/** Completed bookings can be reviewed, and confirmed ones a few days past their date the workshop left open. */
export const canReviewBooking = (b: BookingDto, job?: Pick<JobDto, 'status'>, now = new Date()) => {
  const status = (b.status ?? '').toUpperCase();
  if (status === 'COMPLETED') return true;
  if (status !== 'CONFIRMED' || !b.bookingDate || (job?.status ?? '').toUpperCase() === 'CANCELLED') return false;
  const cutoff = new Date(now.getFullYear(), now.getMonth(), now.getDate() - REVIEW_GRACE_DAYS);
  return b.bookingDate.slice(0, 10) <= toApiDate(cutoff);
};

export const filterBookings = (bookings: BookingDto[], status: string | null) =>
  status ? bookings.filter((b) => (b.status ?? '').toUpperCase() === status) : bookings;

const pad = (n: number) => String(n).padStart(2, '0');
/** yyyy-MM-dd in local time, as the API expects. */
export const toApiDate = (d: Date) => `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
/** HH:mm, as the API expects. */
export const toApiTime = (d: Date) => `${pad(d.getHours())}:${pad(d.getMinutes())}`;

/** Bookings can be made from today up to 90 days ahead. */
export const BOOKING_WINDOW_DAYS = 90;
export function bookingDateRange(now = new Date()): { min: Date; max: Date } {
  const min = new Date(now.getFullYear(), now.getMonth(), now.getDate());
  const max = new Date(min);
  max.setDate(max.getDate() + BOOKING_WINDOW_DAYS);
  return { min, max };
}

/** "09:00" or "09:00:00" -> minutes after midnight, or null. */
function minutesOf(hhmm: string | null | undefined): number | null {
  const [h, m] = (hhmm ?? '').split(':').map(Number);
  return h == null || m == null || Number.isNaN(h) || Number.isNaN(m) ? null : h * 60 + m;
}

export interface DayHours {
  dayOfWeek?: number;
  isClosed?: boolean;
  openTime?: string | null;
  closeTime?: string | null;
}

/** Server day index for a date: the API counts from Monday (0) to Sunday (6), getDay() from Sunday. */
export const serverDayOf = (date: Date) => (date.getDay() + 6) % 7;

/** The workshop's hours for that date, if it published them. */
export const hoursFor = (hours: DayHours[] | null | undefined, date: Date) => hours?.find((h) => h.dayOfWeek === serverDayOf(date));

/**
 * Bookable start times ("HH:mm") on a date, every `step` minutes from opening
 * until `step` before closing; past times today are dropped. Null when the
 * hours are unknown (the screen then offers a free time picker); empty when
 * the workshop is closed that day.
 */
export function timeSlots(hours: DayHours[] | null | undefined, date: Date, now = new Date(), step = 30): string[] | null {
  const day = hoursFor(hours, date);
  if (!day) return null;
  if (day.isClosed) return [];
  const open = minutesOf(day.openTime);
  const close = minutesOf(day.closeTime);
  if (open == null || close == null || close <= open) return null;
  const today = toApiDate(date) === toApiDate(now);
  const earliest = today ? now.getHours() * 60 + now.getMinutes() : -1;
  const out: string[] = [];
  for (let m = open; m + step <= close; m += step) {
    if (m > earliest) out.push(`${pad(Math.floor(m / 60))}:${pad(m % 60)}`);
  }
  return out;
}

export type ReviewError = 'reviewRatingRange' | 'reviewCommentTooShort';
export const MIN_REVIEW_COMMENT = 10;

/** Rating 1–5; a comment is optional but at least 10 characters when given. */
export function validateReview(rating: number, comment: string): ReviewError | null {
  if (rating < 1 || rating > 5) return 'reviewRatingRange';
  const c = comment.trim();
  if (c && c.length < MIN_REVIEW_COMMENT) return 'reviewCommentTooShort';
  return null;
}

/**
 * The AI daily-limit error carries the limit as its message; Flutter showed
 * l10n.aiDailyLimitReached(limit). Returns that limit, or null for other errors.
 */
export function aiDailyLimit(e: unknown): number | null {
  if (!isApiError(e) || !e.is(ApiErrorCode.AiDailyLimitReached)) return null;
  const n = Number.parseInt(e.message, 10);
  return Number.isFinite(n) ? n : 0;
}

/** MaterialIcons name per notification type (notification_screen.dart). */
export function notificationIcon(type: NotificationDto['type']): 'calendar-today' | 'star' | 'alarm' | 'payment' | 'notifications' {
  switch (type) {
    case 'BOOKING':
      return 'calendar-today';
    case 'REVIEW':
      return 'star';
    case 'REMINDER':
      return 'alarm';
    case 'PAYMENT':
      return 'payment';
    default:
      return 'notifications';
  }
}

/** Booking and job events the server attaches to a notification (Notification.EventKey). */
export const NOTIFICATION_EVENTS = [
  'booking_new',
  'booking_confirmed',
  'booking_rejected',
  'booking_cancelled',
  'job_started',
  'job_completed',
  'job_cancelled',
] as const;
export type NotificationEvent = (typeof NOTIFICATION_EVENTS)[number];

export const notificationEvent = (n: Pick<NotificationDto, 'eventKey'>): NotificationEvent | null =>
  (NOTIFICATION_EVENTS as readonly string[]).includes(n.eventKey ?? '') ? (n.eventKey as NotificationEvent) : null;

/**
 * Where tapping a notification goes: the customer's booking, or the owner's
 * requests (new or withdrawn requests are the only events an owner gets).
 */
export function notificationTarget(
  n: Pick<NotificationDto, 'eventKey' | 'referenceId'>,
  isOwner: boolean,
): { pathname: '/customer/bookings/[id]'; params: { id: string } } | '/workshop/requests' | null {
  if (!notificationEvent(n)) return null;
  if (isOwner) return '/workshop/requests';
  return n.referenceId ? { pathname: '/customer/bookings/[id]', params: { id: n.referenceId } } : null;
}
