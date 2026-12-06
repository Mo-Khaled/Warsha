/**
 * Shared axios client with bearer auth and single-flight token refresh.
 *
 * Port of warsha_app/lib/core/network/auth_interceptor.dart. Platform specifics
 * (where tokens live, what "logged out" means) are injected, so the same client
 * works in the Expo app (expo-secure-store) and the web apps (localStorage).
 *
 * Refresh rules, matching the Flutter app:
 * - Public auth endpoints never carry a token and never trigger a refresh.
 * - On a 401 only one `POST /Auth/refresh` runs; concurrent 401s wait for it
 *   and are replayed with the new token.
 * - No refresh token, empty tokens in the refresh response, or a 401/403 from
 *   the refresh call end the session: tokens are cleared, `onAuthExpired` fires.
 * - Any other refresh failure (network, 5xx) fails the waiting requests but
 *   keeps the session, so a flaky connection doesn't log the user out.
 */
import axios, {
  AxiosError,
  type AxiosInstance,
  type AxiosRequestConfig,
  type InternalAxiosRequestConfig,
} from 'axios';
import { toApiError } from './errors';

export const DEFAULT_BASE_URL = 'https://disciplined-joy-production-ba6b.up.railway.app/api';
export const DEFAULT_TIMEOUT_MS = 15_000;

export const PUBLIC_AUTH_PATHS = [
  '/Auth/login',
  '/Auth/google',
  '/Auth/register',
  '/Auth/refresh',
  '/Auth/verify-otp',
  '/Auth/verify-login-otp',
  '/Auth/resend-otp',
  '/Auth/forgot-password',
  '/Auth/reset-password',
] as const;

const REFRESH_PATH = '/Auth/refresh';

export interface TokenStore {
  getAccessToken(): Promise<string | null>;
  getRefreshToken(): Promise<string | null>;
  setTokens(accessToken: string, refreshToken: string): Promise<void>;
  clear(): Promise<void>;
}

export interface ApiClientOptions {
  tokenStore: TokenStore;
  baseURL?: string;
  timeoutMs?: number;
  /** Called once the session is definitively over (after tokens are cleared). */
  onAuthExpired?: () => void;
  /** Extra headers for every request, e.g. Accept-Language. Read per request. */
  getHeaders?: () => Record<string, string | undefined>;
  /** Test seam: a custom axios adapter used for every request, including refresh. */
  adapter?: AxiosRequestConfig['adapter'];
}

interface RetriableConfig extends InternalAxiosRequestConfig {
  _authRetried?: boolean;
}

/** Path relative to the API base, without query string: '/Auth/login'. */
export function relativePath(url: string | undefined, baseURL: string): string {
  if (!url) return '';
  let path = url.startsWith(baseURL) ? url.slice(baseURL.length) : url;
  if (/^https?:\/\//.test(path)) {
    try {
      path = new URL(path).pathname.replace(/^\/api(?=\/)/, '');
    } catch {
      /* keep as is */
    }
  }
  const q = path.indexOf('?');
  if (q >= 0) path = path.slice(0, q);
  return path.startsWith('/') ? path : `/${path}`;
}

export function isPublicAuthPath(url: string | undefined, baseURL: string): boolean {
  const path = relativePath(url, baseURL).toLowerCase();
  return PUBLIC_AUTH_PATHS.some((p) => p.toLowerCase() === path);
}

class SessionExpiredError extends Error {}

export function createApiClient(opts: ApiClientOptions): AxiosInstance {
  const baseURL = opts.baseURL ?? DEFAULT_BASE_URL;
  const timeout = opts.timeoutMs ?? DEFAULT_TIMEOUT_MS;
  const { tokenStore } = opts;

  const instance = axios.create({
    baseURL,
    timeout,
    headers: { 'Content-Type': 'application/json' },
    adapter: opts.adapter,
  });

  instance.interceptors.request.use(async (config) => {
    const extra = opts.getHeaders?.() ?? {};
    for (const [k, v] of Object.entries(extra)) {
      if (v != null) config.headers.set(k, v);
    }
    if (!isPublicAuthPath(config.url, baseURL)) {
      const token = await tokenStore.getAccessToken();
      if (token) config.headers.set('Authorization', `Bearer ${token}`);
    }
    return config;
  });

  let refreshInFlight: Promise<string> | null = null;

  const endSession = async () => {
    await tokenStore.clear();
    opts.onAuthExpired?.();
  };

  /** Resolves with the new access token, or rejects. Only one runs at a time. */
  const refreshAccessToken = (): Promise<string> => {
    if (refreshInFlight) return refreshInFlight;
    refreshInFlight = (async () => {
      const refreshToken = await tokenStore.getRefreshToken();
      if (!refreshToken) {
        await endSession();
        throw new SessionExpiredError('No refresh token');
      }
      try {
        // Bare axios: must not go through this instance's interceptors.
        const res = await axios.post<{ accessToken?: string; refreshToken?: string }>(
          REFRESH_PATH,
          { refreshToken },
          { baseURL, timeout, headers: { 'Content-Type': 'application/json' }, adapter: opts.adapter },
        );
        const access = res.data?.accessToken ?? '';
        const refresh = res.data?.refreshToken ?? '';
        if (!access || !refresh) {
          await endSession();
          throw new SessionExpiredError('Refresh returned empty tokens');
        }
        await tokenStore.setTokens(access, refresh);
        return access;
      } catch (e) {
        if (e instanceof AxiosError && (e.response?.status === 401 || e.response?.status === 403)) {
          await endSession();
        }
        throw e;
      }
    })().finally(() => {
      refreshInFlight = null;
    });
    return refreshInFlight;
  };

  instance.interceptors.response.use(undefined, async (error: unknown) => {
    if (!(error instanceof AxiosError)) throw toApiError(error);
    const config = error.config as RetriableConfig | undefined;

    const canRefresh =
      error.response?.status === 401 &&
      config != null &&
      !config._authRetried &&
      !isPublicAuthPath(config.url, baseURL);

    if (!canRefresh) throw toApiError(error);

    let newToken: string;
    try {
      newToken = await refreshAccessToken();
    } catch {
      // The caller sees the original 401, as in the Flutter app.
      throw toApiError(error);
    }
    config._authRetried = true;
    config.headers.set('Authorization', `Bearer ${newToken}`);
    return instance.request(config);
  });

  return instance;
}

// ---------------------------------------------------------------------------
// Default instance used by the orval-generated functions.
// ---------------------------------------------------------------------------

let defaultInstance: AxiosInstance | null = null;

/** Call once at app start-up, before any generated hook runs. */
export function configureApiClient(opts: ApiClientOptions): AxiosInstance {
  defaultInstance = createApiClient(opts);
  return defaultInstance;
}

export function getApiClient(): AxiosInstance {
  if (!defaultInstance) {
    throw new Error('@warsha/api: call configureApiClient() before making requests');
  }
  return defaultInstance;
}

/** orval mutator: every generated endpoint function goes through this. */
export const apiRequest = <T>(config: AxiosRequestConfig, options?: AxiosRequestConfig): Promise<T> =>
  getApiClient()
    .request<T>({ ...config, ...options })
    .then((r) => r.data);

export type ErrorType<E = unknown> = AxiosError<E>;
export type BodyType<B> = B;
