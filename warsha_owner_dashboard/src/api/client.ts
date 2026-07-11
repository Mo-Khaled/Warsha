import axios, { type AxiosError, type InternalAxiosRequestConfig } from 'axios';

const accessTokenKey = 'warsha_owner_access_token';
const refreshTokenKey = 'warsha_owner_refresh_token';
const sessionStores: Storage[] = [localStorage, sessionStorage];

const configuredApiUrl = import.meta.env.VITE_API_URL;
if (!configuredApiUrl) {
  // This module is imported before React ever mounts, so a plain throw here
  // leaves the page blank with no feedback. Render a visible message instead
  // of silently falling back to a hardcoded URL that could go stale.
  document.body.innerHTML =
    '<div style="font-family:sans-serif;padding:2rem;max-width:640px;margin:0 auto">' +
    '<h1>Configuration error</h1>' +
    '<p>VITE_API_URL is not set. Create a <code>.env</code> file from <code>.env.example</code> ' +
    'for local development, or set VITE_API_URL as a build environment variable on your hosting platform.</p>' +
    '</div>';
  throw new Error('VITE_API_URL is not configured. Set it in your .env file (see .env.example).');
}
const baseURL = import.meta.env.DEV ? '/api' : configuredApiUrl;

export const apiClient = axios.create({
  baseURL,
  headers: { 'Content-Type': 'application/json' },
});

apiClient.interceptors.request.use((config) => {
  const accessToken = tokenStorage.accessToken();
  if (accessToken) {
    config.headers.Authorization = `Bearer ${accessToken}`;
  }
  return config;
});

type RetryableRequestConfig = InternalAxiosRequestConfig & { retried?: boolean };

apiClient.interceptors.response.use(undefined, async (error: AxiosError) => {
  const originalRequest = error.config as RetryableRequestConfig | undefined;
  const isAuthenticationRequest = originalRequest?.url?.startsWith('/Auth/') ?? false;

  if (!originalRequest || error.response?.status !== 401 || originalRequest.retried || isAuthenticationRequest) {
    return Promise.reject(error);
  }

  originalRequest.retried = true;
  const refreshToken = tokenStorage.refreshToken();
  if (!refreshToken) {
    return signOutAndReject(error);
  }

  try {
    const response = await axios.post(`${baseURL}/Auth/refresh`, { refreshToken });
    tokenStorage.store(response.data.accessToken, response.data.refreshToken, tokenStorage.isPersistent());
    originalRequest.headers.Authorization = `Bearer ${response.data.accessToken}`;
    return apiClient(originalRequest);
  } catch {
    return signOutAndReject(error);
  }
});

function signOutAndReject(error: unknown) {
  tokenStorage.clear();
  window.location.assign('/login');
  return Promise.reject(error);
}

/** Pulls the backend's `{ message }` error body out of a failed request, falling back when it's unavailable. */
export function extractErrorMessage(error: unknown, fallback: string): string {
  if (axios.isAxiosError(error)) {
    const message = (error.response?.data as { message?: string } | undefined)?.message;
    if (message) return message;
  }
  return fallback;
}

function tokenFromSession(key: string): string | null {
  return sessionStores.map((store) => store.getItem(key)).find((token) => token !== null) ?? null;
}

export const tokenStorage = {
  accessToken: () => tokenFromSession(accessTokenKey),
  refreshToken: () => tokenFromSession(refreshTokenKey),
  hasAccessToken: () => tokenFromSession(accessTokenKey) !== null,
  isPersistent: () => localStorage.getItem(accessTokenKey) !== null,
  store(accessToken: string, refreshToken: string, rememberMe: boolean) {
    const targetStore = rememberMe ? localStorage : sessionStorage;
    const otherStore = rememberMe ? sessionStorage : localStorage;
    otherStore.removeItem(accessTokenKey);
    otherStore.removeItem(refreshTokenKey);
    targetStore.setItem(accessTokenKey, accessToken);
    targetStore.setItem(refreshTokenKey, refreshToken);
  },
  clear() {
    for (const store of sessionStores) {
      store.removeItem(accessTokenKey);
      store.removeItem(refreshTokenKey);
    }
  },
};
