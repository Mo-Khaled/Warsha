/**
 * Booking, job, review and AI rules ported from my_bookings_screen.dart,
 * customer_dashboard_screen.dart, create_booking_screen.dart,
 * ValidateReviewUseCase and ai_chat_screen.dart.
 */
import { ApiErrorCode, isApiError, type BookingDto, type NotificationDto } from '@warsha/api';

/** Status filter chips on My Bookings (null = all). */
export const BOOKING_STATUS_FILTERS = [null, 'PENDING', 'CONFIRMED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED'] as const;

const CLOSED = new Set(['cancelled', 'canceled', 'completed', 'rejected']);

/** The soonest booking that isn't finished, for the Home card. */
export function upcomingBooking(bookings: BookingDto[]): BookingDto | null {
  const open = bookings
    .filter((b) => !CLOSED.has((b.status ?? '').toLowerCase()))
    .sort((a, b) => (a.bookingDate ?? '').localeCompare(b.bookingDate ?? ''));
  return open[0] ?? null;
}

/** Only pending bookings can be cancelled by the customer. */
export const canCancelBooking = (b: BookingDto) => (b.status ?? '').toUpperCase() === 'PENDING';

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
