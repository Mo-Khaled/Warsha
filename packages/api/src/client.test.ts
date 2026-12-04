/**
 * Ported from warsha_app/test/core/network/auth_interceptor_test.dart, plus the
 * refresh-queue cases the Flutter suite didn't cover.
 */
import { AxiosError, AxiosHeaders, type AxiosAdapter, type InternalAxiosRequestConfig } from 'axios';
import { describe, expect, it, vi } from 'vitest';
import { createApiClient, isPublicAuthPath, type TokenStore } from './client';
import { isApiError } from './errors';

const BASE = 'https://api.test/api';

function memoryStore(access: string | null, refresh: string | null) {
  const state = { access, refresh };
  const store: TokenStore & { state: typeof state } = {
    state,
    getAccessToken: async () => state.access,
    getRefreshToken: async () => state.refresh,
    setTokens: async (a, r) => {
      state.access = a;
      state.refresh = r;
    },
    clear: vi.fn(async () => {
      state.access = null;
      state.refresh = null;
    }),
  };
  return store;
}

type Handler = (config: InternalAxiosRequestConfig) => { status: number; data?: unknown };

/** Fake transport: routes by path, records every request it sees. */
function fakeAdapter(handler: Handler) {
  const calls: InternalAxiosRequestConfig[] = [];
  const adapter: AxiosAdapter = async (config) => {
    calls.push(config);
    const { status, data } = handler(config);
    const response = {
      data,
      status,
      statusText: String(status),
      headers: {},
      config,
      request: {},
    };
    if (status >= 400) {
      throw new AxiosError(`HTTP ${status}`, 'ERR_BAD_RESPONSE', config, {}, response);
    }
    return response;
  };
  return { adapter, calls };
}

const auth = (c: InternalAxiosRequestConfig) => AxiosHeaders.from(c.headers).get('Authorization');

describe('public path detection', () => {
  it.each([
    '/Auth/login',
    '/Auth/register',
    '/Auth/refresh',
    '/Auth/verify-otp',
    '/Auth/verify-login-otp',
    '/Auth/resend-otp',
    '/Auth/forgot-password',
    '/Auth/reset-password',
  ])('%s is public', (path) => {
    expect(isPublicAuthPath(path, BASE)).toBe(true);
    expect(isPublicAuthPath(`${BASE}${path}`, BASE)).toBe(true);
    expect(isPublicAuthPath(`${path}?x=1`, BASE)).toBe(true);
  });

  it('other paths are not public', () => {
    expect(isPublicAuthPath('/Auth/logout', BASE)).toBe(false);
    expect(isPublicAuthPath('/User/me', BASE)).toBe(false);
  });
});

describe('token attachment', () => {
  it('skips the auth header on public paths', async () => {
    const { adapter, calls } = fakeAdapter(() => ({ status: 200, data: {} }));
    const client = createApiClient({ baseURL: BASE, tokenStore: memoryStore('tok', 'ref'), adapter });
    await client.post('/Auth/login', {});
    expect(auth(calls[0]!)).toBeUndefined();
  });

  it('attaches the bearer token to other paths', async () => {
    const { adapter, calls } = fakeAdapter(() => ({ status: 200, data: {} }));
    const client = createApiClient({ baseURL: BASE, tokenStore: memoryStore('tok', 'ref'), adapter });
    await client.get('/User/me');
    expect(auth(calls[0]!)).toBe('Bearer tok');
  });

  it('sends no header when no token is stored', async () => {
    const { adapter, calls } = fakeAdapter(() => ({ status: 200, data: {} }));
    const client = createApiClient({ baseURL: BASE, tokenStore: memoryStore(null, null), adapter });
    await client.get('/User/me');
    expect(auth(calls[0]!)).toBeUndefined();
  });
});

describe('401 handling', () => {
  it('does not refresh on a public-path 401', async () => {
    const { adapter, calls } = fakeAdapter(() => ({ status: 401, data: { message: 'Bad credentials' } }));
    const client = createApiClient({ baseURL: BASE, tokenStore: memoryStore('tok', 'ref'), adapter });
    await expect(client.post('/Auth/login', {})).rejects.toMatchObject({ kind: 'unauthorized', message: 'Bad credentials' });
    expect(calls).toHaveLength(1);
  });

  it('passes non-401 errors through without refreshing', async () => {
    const { adapter, calls } = fakeAdapter(() => ({ status: 500, data: {} }));
    const client = createApiClient({ baseURL: BASE, tokenStore: memoryStore('tok', 'ref'), adapter });
    await expect(client.get('/User/me')).rejects.toMatchObject({ kind: 'server', status: 500 });
    expect(calls).toHaveLength(1);
  });

  it('clears the session when there is no refresh token', async () => {
    const store = memoryStore('tok', null);
    const onAuthExpired = vi.fn();
    const { adapter } = fakeAdapter(() => ({ status: 401 }));
    const client = createApiClient({ baseURL: BASE, tokenStore: store, adapter, onAuthExpired });
    await expect(client.get('/User/me')).rejects.toMatchObject({ kind: 'unauthorized' });
    expect(store.clear).toHaveBeenCalledOnce();
    expect(onAuthExpired).toHaveBeenCalledOnce();
  });

  it('refreshes once and retries with the new token', async () => {
    const store = memoryStore('old', 'ref');
    const { adapter, calls } = fakeAdapter((c) => {
      if (c.url === '/Auth/refresh') return { status: 200, data: { accessToken: 'new', refreshToken: 'ref2' } };
      return auth(c) === 'Bearer new' ? { status: 200, data: { ok: true } } : { status: 401 };
    });
    const client = createApiClient({ baseURL: BASE, tokenStore: store, adapter });
    const res = await client.get('/User/me');
    expect(res.data).toEqual({ ok: true });
    expect(store.state).toEqual({ access: 'new', refresh: 'ref2' });
    expect(calls.map((c) => c.url)).toEqual(['/User/me', '/Auth/refresh', '/User/me']);
    expect(JSON.parse(String(calls[1]!.data))).toEqual({ refreshToken: 'ref' });
  });

  it('runs a single refresh for concurrent 401s and replays all of them', async () => {
    const store = memoryStore('old', 'ref');
    let refreshes = 0;
    const { adapter } = fakeAdapter((c) => {
      if (c.url === '/Auth/refresh') {
        refreshes++;
        return { status: 200, data: { accessToken: 'new', refreshToken: 'ref2' } };
      }
      return auth(c) === 'Bearer new' ? { status: 200, data: c.url } : { status: 401 };
    });
    const client = createApiClient({ baseURL: BASE, tokenStore: store, adapter });
    const results = await Promise.all(['/A', '/B', '/C'].map((u) => client.get(u)));
    expect(results.map((r) => r.data)).toEqual(['/A', '/B', '/C']);
    expect(refreshes).toBe(1);
  });

  it('ends the session when refresh returns 401', async () => {
    const store = memoryStore('old', 'ref');
    const onAuthExpired = vi.fn();
    const { adapter } = fakeAdapter(() => ({ status: 401 }));
    const client = createApiClient({ baseURL: BASE, tokenStore: store, adapter, onAuthExpired });
    await expect(client.get('/User/me')).rejects.toMatchObject({ kind: 'unauthorized' });
    expect(onAuthExpired).toHaveBeenCalledOnce();
    expect(store.state).toEqual({ access: null, refresh: null });
  });

  it('ends the session when refresh returns empty tokens', async () => {
    const store = memoryStore('old', 'ref');
    const onAuthExpired = vi.fn();
    const { adapter } = fakeAdapter((c) =>
      c.url === '/Auth/refresh' ? { status: 200, data: { accessToken: '', refreshToken: '' } } : { status: 401 },
    );
    const client = createApiClient({ baseURL: BASE, tokenStore: store, adapter, onAuthExpired });
    await expect(client.get('/User/me')).rejects.toMatchObject({ kind: 'unauthorized' });
    expect(onAuthExpired).toHaveBeenCalledOnce();
  });

  it('keeps the session when refresh fails with a server error', async () => {
    const store = memoryStore('old', 'ref');
    const onAuthExpired = vi.fn();
    const { adapter } = fakeAdapter((c) => (c.url === '/Auth/refresh' ? { status: 503 } : { status: 401 }));
    const client = createApiClient({ baseURL: BASE, tokenStore: store, adapter, onAuthExpired });
    const err = await client.get('/User/me').catch((e: unknown) => e);
    expect(isApiError(err) && err.kind).toBe('unauthorized');
    expect(onAuthExpired).not.toHaveBeenCalled();
    expect(store.state).toEqual({ access: 'old', refresh: 'ref' });
  });

  it('does not loop when the retried request is still 401', async () => {
    const store = memoryStore('old', 'ref');
    let refreshes = 0;
    const { adapter, calls } = fakeAdapter((c) => {
      if (c.url === '/Auth/refresh') {
        refreshes++;
        return { status: 200, data: { accessToken: 'new', refreshToken: 'ref2' } };
      }
      return { status: 401 };
    });
    const client = createApiClient({ baseURL: BASE, tokenStore: store, adapter });
    await expect(client.get('/User/me')).rejects.toMatchObject({ kind: 'unauthorized' });
    expect(refreshes).toBe(1);
    expect(calls).toHaveLength(3);
  });
});
