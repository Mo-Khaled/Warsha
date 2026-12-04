/** Ported from warsha_app/test/core/network/error_interceptor_test.dart. */
import { AxiosError, type InternalAxiosRequestConfig } from 'axios';
import { describe, expect, it } from 'vitest';
import { ApiError, ApiErrorCode, DEFAULT_ERROR_MESSAGE, extractErrorBody, toApiError } from './errors';

const config = { headers: {} } as InternalAxiosRequestConfig;

function httpError(status: number, data?: unknown) {
  return new AxiosError('x', 'ERR_BAD_RESPONSE', config, {}, {
    status,
    statusText: '',
    data,
    headers: {},
    config,
  });
}

describe('network errors', () => {
  it.each(['ECONNABORTED', 'ETIMEDOUT'])('%s maps to a network timeout', (code) => {
    const e = toApiError(new AxiosError('timeout', code, config));
    expect(e.kind).toBe('network');
    expect(e.message).toBe('Connection timed out');
  });

  it('a request with no response maps to no connection', () => {
    const e = toApiError(new AxiosError('Network Error', 'ERR_NETWORK', config));
    expect(e.kind).toBe('network');
    expect(e.message).toBe('No internet connection');
  });
});

describe('status mapping', () => {
  it.each([
    [400, 'validation'],
    [401, 'unauthorized'],
    [403, 'forbidden'],
    [404, 'notFound'],
    [409, 'conflict'],
    [422, 'validation'],
    [429, 'rateLimit'],
    [500, 'server'],
    [418, 'server'],
  ] as const)('%i -> %s', (status, kind) => {
    const e = toApiError(httpError(status, { message: 'm' }));
    expect(e).toBeInstanceOf(ApiError);
    expect(e.kind).toBe(kind);
    expect(e.status).toBe(status);
  });

  it('keeps the backend code', () => {
    const e = toApiError(httpError(409, { message: 'taken', code: 'PHONE_ALREADY_EXISTS' }));
    expect(e.is(ApiErrorCode.PhoneAlreadyExists)).toBe(true);
  });
});

describe('message extraction', () => {
  it('prefers error over message', () => {
    expect(extractErrorBody({ error: 'E', message: 'M' }).message).toBe('E');
  });

  it('uses message', () => {
    expect(extractErrorBody({ message: 'M', title: 'T' }).message).toBe('M');
  });

  it('joins .NET validation field errors', () => {
    const body = { title: 'One or more validation errors occurred.', errors: { Email: ['Bad email'], Phone: ['Too short', 'Digits only'] } };
    expect(extractErrorBody(body).message).toBe('Bad email, Too short, Digits only');
  });

  it('falls back to title when errors is empty', () => {
    expect(extractErrorBody({ errors: {}, title: 'T' }).message).toBe('T');
  });

  it('uses a plain-string body', () => {
    expect(extractErrorBody('Plain text').message).toBe('Plain text');
  });

  it('uses the default when the body has no known key', () => {
    expect(extractErrorBody({ foo: 'bar' }).message).toBe(DEFAULT_ERROR_MESSAGE);
  });

  it('uses the default when the body is not an object', () => {
    expect(extractErrorBody(42).message).toBe(DEFAULT_ERROR_MESSAGE);
    expect(extractErrorBody(null).message).toBe(DEFAULT_ERROR_MESSAGE);
  });
});
