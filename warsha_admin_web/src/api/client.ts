import axios from 'axios';

const TOKEN_KEY         = 'warsha_admin_token';
const REFRESH_TOKEN_KEY = 'warsha_admin_refresh_token';

export const apiClient = axios.create({
  baseURL: import.meta.env.VITE_API_URL ?? 'https://disciplined-joy-production-ba6b.up.railway.app/api',
  headers: { 'Content-Type': 'application/json' },
});

// ── Request interceptor — attach JWT ────────────────────────────────────────

apiClient.interceptors.request.use((config) => {
  const token = localStorage.getItem(TOKEN_KEY);
  if (token) config.headers.Authorization = `Bearer ${token}`;
  return config;
});

// ── Response interceptor — handle 401 ──────────────────────────────────────

apiClient.interceptors.response.use(
  (response) => response,
  async (error) => {
    const originalRequest = error.config as typeof error.config & { _retry?: boolean };

    if (error.response?.status === 401 && !originalRequest._retry) {
      originalRequest._retry = true;

      try {
        const refreshToken = localStorage.getItem(REFRESH_TOKEN_KEY);
        if (!refreshToken) throw new Error('No refresh token');
        const refreshRes = await axios.post(
          `${import.meta.env.VITE_API_URL ?? 'https://disciplined-joy-production-ba6b.up.railway.app/api'}/Auth/refresh`,
          { refreshToken },
        );
        const newToken: string = refreshRes.data.accessToken;
        const newRefresh: string = refreshRes.data.refreshToken;
        localStorage.setItem(TOKEN_KEY, newToken);
        localStorage.setItem(REFRESH_TOKEN_KEY, newRefresh);
        originalRequest.headers.Authorization = `Bearer ${newToken}`;
        return apiClient(originalRequest);
      } catch {
        localStorage.removeItem(TOKEN_KEY);
        localStorage.removeItem(REFRESH_TOKEN_KEY);
        window.location.href = '/login';
      }
    }

    return Promise.reject(error);
  },
);

export const TOKEN_STORAGE_KEY         = TOKEN_KEY;
export const REFRESH_TOKEN_STORAGE_KEY = REFRESH_TOKEN_KEY;
