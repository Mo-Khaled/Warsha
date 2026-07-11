import axios, { type AxiosError, type InternalAxiosRequestConfig } from 'axios';

const accessTokenKey = 'warsha_owner_access_token';
const refreshTokenKey = 'warsha_owner_refresh_token';

const baseURL = import.meta.env.VITE_API_URL;
if (!baseURL) {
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

export const apiClient = axios.create({
  baseURL,
  headers: { 'Content-Type': 'application/json' },
});

apiClient.interceptors.request.use((config) => {
  const accessToken = localStorage.getItem(accessTokenKey);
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
  const refreshToken = localStorage.getItem(refreshTokenKey);
  if (!refreshToken) {
    return signOutAndReject(error);
  }

  try {
    const response = await axios.post(`${baseURL}/Auth/refresh`, { refreshToken });
    localStorage.setItem(accessTokenKey, response.data.accessToken);
    localStorage.setItem(refreshTokenKey, response.data.refreshToken);
    originalRequest.headers.Authorization = `Bearer ${response.data.accessToken}`;
    return apiClient(originalRequest);
  } catch {
    return signOutAndReject(error);
  }
});

function signOutAndReject(error: unknown) {
  localStorage.removeItem(accessTokenKey);
  localStorage.removeItem(refreshTokenKey);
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

export const tokenStorage = { accessTokenKey, refreshTokenKey };
