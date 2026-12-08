/**
 * Error model for every API call.
 *
 * Port of warsha_app/lib/core/network/error_interceptor.dart and
 * warsha_app/lib/core/error/failures.dart. The message-extraction order and the
 * status-code mapping intentionally match the Flutter app so both clients show
 * the same text for the same backend response.
 */
import { isAxiosError } from 'axios';

/** Stable `code` values from Warsha.API.Application/Exceptions/ApiErrorCodes.cs. */
export const ApiErrorCode = {
  PhoneAlreadyExists: 'PHONE_ALREADY_EXISTS',
  EmailAlreadyExists: 'EMAIL_ALREADY_EXISTS',
  AccountDisabled: 'ACCOUNT_DISABLED',
  InvalidGoogleToken: 'INVALID_GOOGLE_TOKEN',
  GoogleSignInUnavailable: 'GOOGLE_SIGN_IN_UNAVAILABLE',
  GoogleSignInNotForAdmins: 'GOOGLE_SIGN_IN_NOT_FOR_ADMINS',
  AiDailyLimitReached: 'AI_DAILY_LIMIT_REACHED',
  AiQuotaLockUnavailable: 'AI_QUOTA_LOCK_UNAVAILABLE',
  ContactInfoNotAllowed: 'CONTACT_INFO_NOT_ALLOWED',
  JobPriceRequired: 'JOB_PRICE_REQUIRED',
  BookingTimeInvalid: 'BOOKING_TIME_INVALID',
  BookingInPast: 'BOOKING_IN_PAST',
  BookingTooFarAhead: 'BOOKING_TOO_FAR_AHEAD',
  WorkshopClosedThatDay: 'WORKSHOP_CLOSED_THAT_DAY',
  OutsideWorkingHours: 'OUTSIDE_WORKING_HOURS',
  ServiceNotOffered: 'SERVICE_NOT_OFFERED',
  MapsLinkInvalid: 'MAPS_LINK_INVALID',
  TooManyPendingBookings: 'TOO_MANY_PENDING_BOOKINGS',
  DuplicatePendingBooking: 'DUPLICATE_PENDING_BOOKING',
  BookingCannotCancel: 'BOOKING_CANNOT_CANCEL',
  BookingLimitReached: 'BOOKING_LIMIT_REACHED',
  ReviewNotAllowedYet: 'REVIEW_NOT_ALLOWED_YET',
  PromotionLimitReached: 'PROMOTION_LIMIT_REACHED',
} as const;
export type ApiErrorCode = (typeof ApiErrorCode)[keyof typeof ApiErrorCode];

export type ApiErrorKind =
  | 'network'
  | 'validation'
  | 'unauthorized'
  | 'forbidden'
  | 'notFound'
  | 'conflict'
  | 'rateLimit'
  | 'server';

export const DEFAULT_ERROR_MESSAGE = 'An unexpected error occurred';
export const NO_CONNECTION_MESSAGE = 'No internet connection';
export const TIMEOUT_MESSAGE = 'Connection timed out';

export class ApiError extends Error {
  readonly kind: ApiErrorKind;
  readonly status?: number;
  readonly code?: string;
  readonly data?: unknown;

  constructor(
    kind: ApiErrorKind,
    message: string,
    opts: { status?: number; code?: string; data?: unknown; cause?: unknown } = {},
  ) {
    super(message, { cause: opts.cause });
    this.name = 'ApiError';
    this.kind = kind;
    this.status = opts.status;
    this.code = opts.code;
    this.data = opts.data;
  }

  /** True when the backend sent this stable error code. */
  is(code: ApiErrorCode): boolean {
    return this.code === code;
  }
}

export function isApiError(e: unknown): e is ApiError {
  return e instanceof ApiError;
}

/** Pull `{ message, code }` from a backend error body (order matches Flutter). */
export function extractErrorBody(data: unknown): { message: string; code?: string } {
  if (typeof data === 'string') {
    return { message: data.length > 0 ? data : DEFAULT_ERROR_MESSAGE };
  }
  if (data === null || typeof data !== 'object' || Array.isArray(data)) {
    return { message: DEFAULT_ERROR_MESSAGE };
  }
  const body = data as Record<string, unknown>;
  const code = 'code' in body && body.code != null ? String(body.code) : undefined;

  let message = DEFAULT_ERROR_MESSAGE;
  if ('error' in body) {
    message = String(body.error);
  } else if ('message' in body) {
    message = String(body.message);
  } else if ('errors' in body) {
    // .NET validation problem details: prefer field errors over the generic title.
    const errors = body.errors;
    if (errors && typeof errors === 'object' && !Array.isArray(errors) && Object.keys(errors).length > 0) {
      message = Object.values(errors as Record<string, unknown>)
        .flatMap((v) => (Array.isArray(v) ? v : [v]))
        .map(String)
        .join(', ');
    } else if ('title' in body) {
      message = String(body.title);
    }
  } else if ('title' in body) {
    message = String(body.title);
  }
  return { message, code };
}

function kindForStatus(status: number | undefined): ApiErrorKind {
  switch (status) {
    case 400:
    case 422:
      return 'validation';
    case 401:
      return 'unauthorized';
    case 403:
      return 'forbidden';
    case 404:
      return 'notFound';
    case 409:
      return 'conflict';
    case 429:
      return 'rateLimit';
    default:
      return 'server';
  }
}

/** Convert anything thrown by axios (or our own code) into an ApiError. */
export function toApiError(e: unknown): ApiError {
  if (isApiError(e)) return e;

  if (isAxiosError(e)) {
    if (e.code === 'ECONNABORTED' || e.code === 'ETIMEDOUT') {
      return new ApiError('network', TIMEOUT_MESSAGE, { cause: e });
    }
    if (!e.response) {
      // No response at all: DNS failure, offline, connection refused.
      return new ApiError('network', NO_CONNECTION_MESSAGE, { cause: e });
    }
    const status = e.response.status;
    const { message, code } = extractErrorBody(e.response.data);
    return new ApiError(kindForStatus(status), message, {
      status,
      code,
      data: e.response.data,
      cause: e,
    });
  }

  const message = e instanceof Error && e.message ? e.message : DEFAULT_ERROR_MESSAGE;
  return new ApiError('server', message, { cause: e });
}
