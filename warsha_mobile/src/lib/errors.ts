import type { TFunction } from 'i18next';
import { DEFAULT_ERROR_MESSAGE, isApiError, NO_CONNECTION_MESSAGE, TIMEOUT_MESSAGE } from '@warsha/api';

/**
 * User-facing text for an error. Backend messages are shown as-is (as the
 * Flutter app does); the client's own fallback messages are translated.
 */
/** Backend codes with their own translated text (the API's messages are English only). */
const CODE_MESSAGES: Record<string, string> = {
  CONTACT_INFO_NOT_ALLOWED: 'contactInfoNotAllowed',
  JOB_PRICE_REQUIRED: 'jobPriceRequired',
  BOOKING_TIME_INVALID: 'bookingTimeInvalid',
  BOOKING_IN_PAST: 'pickFutureTime',
  BOOKING_TOO_FAR_AHEAD: 'bookingTooFarAhead',
  WORKSHOP_CLOSED_THAT_DAY: 'workshopClosedThatDay',
  OUTSIDE_WORKING_HOURS: 'outsideWorkingHours',
  SERVICE_NOT_OFFERED: 'serviceNotOffered',
  MAPS_LINK_INVALID: 'mapsLinkInvalid',
  TOO_MANY_PENDING_BOOKINGS: 'tooManyPendingBookings',
  DUPLICATE_PENDING_BOOKING: 'duplicatePendingBooking',
  BOOKING_CANNOT_CANCEL: 'bookingCannotCancel',
  BOOKING_LIMIT_REACHED: 'bookingLimitReached',
  REVIEW_NOT_ALLOWED_YET: 'reviewNotAllowedYet',
  PROMOTION_LIMIT_REACHED: 'promotionLimitReached',
};

export function errorMessage(e: unknown, t: TFunction): string {
  if (isApiError(e)) {
    const key = e.code ? CODE_MESSAGES[e.code] : undefined;
    if (key) return t(key);
    if (e.message === NO_CONNECTION_MESSAGE || e.message === TIMEOUT_MESSAGE) return t('noConnection');
    if (e.message === DEFAULT_ERROR_MESSAGE) return t('unexpectedError');
    return e.message;
  }
  return t('unexpectedError');
}
