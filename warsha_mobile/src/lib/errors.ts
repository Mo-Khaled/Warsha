import type { TFunction } from 'i18next';
import { DEFAULT_ERROR_MESSAGE, isApiError, NO_CONNECTION_MESSAGE, TIMEOUT_MESSAGE } from '@warsha/api';

/**
 * User-facing text for an error. Backend messages are shown as-is (as the
 * Flutter app does); the client's own fallback messages are translated.
 */
export function errorMessage(e: unknown, t: TFunction): string {
  if (isApiError(e)) {
    if (e.message === NO_CONNECTION_MESSAGE || e.message === TIMEOUT_MESSAGE) return t('noConnection');
    if (e.message === DEFAULT_ERROR_MESSAGE) return t('unexpectedError');
    return e.message;
  }
  return t('unexpectedError');
}
